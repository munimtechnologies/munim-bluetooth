package com.munimbluetooth

import android.bluetooth.le.AdvertisingSet
import android.bluetooth.le.AdvertisingSetCallback
import android.os.Build
import androidx.annotation.RequiresApi
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withTimeoutOrNull

/**
 * One extended advertising set. AdvertisingSet methods return immediately and
 * report through this callback, so changes run one at a time and suspend until
 * the controller answered.
 */
@RequiresApi(Build.VERSION_CODES.O)
internal class ManagedAdvertisingSet(
    private val onStarted: (status: Int) -> Unit,
    private val onEnabledChanged: (enabled: Boolean, status: Int) -> Unit
) : AdvertisingSetCallback() {
    enum class Change {
        DATA, SCAN_RESPONSE, PARAMETERS, ENABLE, DISABLE, PERIODIC_DATA, PERIODIC_ENABLE, PERIODIC_DISABLE
    }

    private class PendingChange(val change: Change, val status: CompletableDeferred<Int>)

    private val mutex = Mutex()
    @Volatile private var advertisingSet: AdvertisingSet? = null
    @Volatile private var pending: PendingChange? = null
    @Volatile private var stopped = false

    /** Runs [action] and waits for the callback that confirms [change]. */
    suspend fun apply(change: Change, action: (AdvertisingSet) -> Unit) {
        mutex.withLock {
            val set = advertisingSet
            check(set != null && !stopped) { "The advertising set is not running" }
            val current = PendingChange(change, CompletableDeferred())
            pending = current
            try {
                action(set)
                val status = withTimeoutOrNull(CHANGE_TIMEOUT_MS) { current.status.await() }
                    ?: throw IllegalStateException("Advertising set change timed out ($change)")
                check(status == ADVERTISE_SUCCESS) {
                    "Advertising set change failed ($change): ${statusName(status)} ($status)"
                }
            } finally {
                pending = null
            }
        }
    }

    /** The app stopped the set; anything still waiting fails now. */
    fun markStopped() {
        stopped = true
        pending?.status?.completeExceptionally(IllegalStateException("The advertising set was stopped"))
    }

    private fun settle(change: Change, status: Int) {
        pending?.takeIf { it.change == change }?.status?.complete(status)
    }

    override fun onAdvertisingSetStarted(advertisingSet: AdvertisingSet?, txPower: Int, status: Int) {
        val failed = status == ADVERTISE_SUCCESS && advertisingSet == null
        if (status == ADVERTISE_SUCCESS) this.advertisingSet = advertisingSet
        onStarted(if (failed) ADVERTISE_FAILED_INTERNAL_ERROR else status)
    }

    override fun onAdvertisingSetStopped(advertisingSet: AdvertisingSet?) = markStopped()

    override fun onAdvertisingEnabled(advertisingSet: AdvertisingSet?, enable: Boolean, status: Int) {
        settle(if (enable) Change.ENABLE else Change.DISABLE, status)
        onEnabledChanged(enable, status)
    }

    override fun onAdvertisingDataSet(advertisingSet: AdvertisingSet?, status: Int) =
        settle(Change.DATA, status)

    override fun onScanResponseDataSet(advertisingSet: AdvertisingSet?, status: Int) =
        settle(Change.SCAN_RESPONSE, status)

    override fun onAdvertisingParametersUpdated(advertisingSet: AdvertisingSet?, txPower: Int, status: Int) =
        settle(Change.PARAMETERS, status)

    override fun onPeriodicAdvertisingDataSet(advertisingSet: AdvertisingSet?, status: Int) =
        settle(Change.PERIODIC_DATA, status)

    override fun onPeriodicAdvertisingEnabled(advertisingSet: AdvertisingSet?, enable: Boolean, status: Int) =
        settle(if (enable) Change.PERIODIC_ENABLE else Change.PERIODIC_DISABLE, status)

    private fun statusName(status: Int): String {
        return when (status) {
            ADVERTISE_FAILED_DATA_TOO_LARGE -> "data too large"
            ADVERTISE_FAILED_TOO_MANY_ADVERTISERS -> "too many advertisers"
            ADVERTISE_FAILED_ALREADY_STARTED -> "already started"
            ADVERTISE_FAILED_FEATURE_UNSUPPORTED -> "not supported"
            else -> "internal error"
        }
    }

    private companion object {
        const val CHANGE_TIMEOUT_MS = 5_000L
    }
}
