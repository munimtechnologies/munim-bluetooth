package com.munimbluetooth

import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.ranging.RangingCapabilities as SystemRangingCapabilities
import android.ranging.RangingData
import android.ranging.RangingDevice
import android.ranging.RangingManager
import android.ranging.RangingPreference
import android.ranging.RangingSession
import android.ranging.SessionConfig
import android.ranging.ble.BleSpecificData
import android.ranging.ble.cs.BleCsRangingCapabilities
import android.ranging.ble.cs.BleCsRangingParams
import android.ranging.ble.rssi.BleRssiRangingParams
import android.ranging.raw.RawInitiatorRangingConfig
import android.ranging.raw.RawRangingDevice
import android.ranging.raw.RawResponderRangingConfig
import android.util.Log
import androidx.annotation.RequiresApi
import com.margelo.nitro.core.Promise
import com.margelo.nitro.munimbluetooth.RangingAvailability
import com.margelo.nitro.munimbluetooth.RangingCapabilities
import com.margelo.nitro.munimbluetooth.RangingEnvironment
import com.margelo.nitro.munimbluetooth.RangingOptions
import com.margelo.nitro.munimbluetooth.RangingRole
import com.margelo.nitro.munimbluetooth.RangingSight
import com.margelo.nitro.munimbluetooth.RangingTechnology
import com.margelo.nitro.munimbluetooth.RangingUpdateRate
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executor
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Bluetooth Channel Sounding and RSSI ranging through android.ranging
 * (Android 16, API 36). Raw sessions, one per peer: Bluetooth needs no
 * parameters beyond the address, so there is nothing to exchange out of band.
 */
@RequiresApi(Build.VERSION_CODES.BAKLAVA)
internal class RangingController(
    private val tag: String,
    private val emit: (eventName: String, payload: Map<String, Any?>) -> Unit
) {
    private val sessions = ConcurrentHashMap<String, ActiveSession>()
    // Serial, so results and the end of a session stay in order.
    private val executor: Executor = Executors.newSingleThreadExecutor()

    fun start(context: Context, deviceId: String, options: RangingOptions): Promise<Unit> {
        val manager = context.getSystemService(RangingManager::class.java)
            ?: return Promise.rejected(UnsupportedOperationException("This device has no ranging service"))
        val preference = try {
            buildPreference(deviceId, options)
        } catch (error: IllegalArgumentException) {
            return Promise.rejected(error)
        }

        val active = ActiveSession(deviceId, options.technology ?: RangingTechnology.CHANNELSOUNDING)
        if (sessions.putIfAbsent(deviceId, active) != null) {
            return Promise.rejected(IllegalStateException("A ranging session with $deviceId is already running"))
        }
        try {
            val session = manager.createRangingSession(executor, active)
                ?: throw IllegalStateException("The system did not create a ranging session")
            active.session = session
            session.start(preference)
        } catch (error: RuntimeException) {
            sessions.remove(deviceId, active)
            active.fail(error)
        }
        return active.promise
    }

    fun stop(deviceId: String): Promise<Unit> {
        val active = sessions[deviceId]
            ?: return Promise.rejected(IllegalStateException("No ranging session with $deviceId"))
        return try {
            active.session?.stop()
            Promise.resolved(Unit)
        } catch (error: RuntimeException) {
            Promise.rejected(error)
        }
    }

    /**
     * The system only reports capabilities through a callback, which fires
     * once on registration and again on changes.
     */
    fun capabilities(context: Context): Promise<RangingCapabilities> {
        val manager = context.getSystemService(RangingManager::class.java)
            ?: return Promise.resolved(unsupportedCapabilities())
        val promise = Promise<RangingCapabilities>()
        val settled = AtomicBoolean(false)
        val callback = object : RangingManager.RangingCapabilitiesCallback {
            override fun onRangingCapabilities(capabilities: SystemRangingCapabilities) {
                if (!settled.compareAndSet(false, true)) return
                promise.resolve(convert(capabilities))
                unregister(manager, this)
            }
        }
        try {
            manager.registerCapabilitiesCallback(executor, callback)
        } catch (error: RuntimeException) {
            return Promise.rejected(error)
        }
        Handler(Looper.getMainLooper()).postDelayed({
            if (settled.compareAndSet(false, true)) {
                unregister(manager, callback)
                promise.reject(IllegalStateException("The system did not report its ranging capabilities"))
            }
        }, CAPABILITIES_TIMEOUT_MS)
        return promise
    }

    private fun unregister(manager: RangingManager, callback: RangingManager.RangingCapabilitiesCallback) {
        try {
            manager.unregisterCapabilitiesCallback(callback)
        } catch (error: RuntimeException) {
            Log.w(tag, "Unable to unregister the ranging capabilities callback", error)
        }
    }

    private fun convert(capabilities: SystemRangingCapabilities): RangingCapabilities {
        val availability = capabilities.technologyAvailability
        return RangingCapabilities(
            channelSounding = availabilityOf(availability[RangingManager.BLE_CS]),
            rssi = availabilityOf(availability[RangingManager.BLE_RSSI]),
            channelSoundingSecurityLevels = capabilities.csCapabilities?.supportedSecurityLevels
                .orEmpty()
                .mapNotNull { level ->
                    when (level) {
                        BleCsRangingCapabilities.CS_SECURITY_LEVEL_ONE -> 1.0
                        BleCsRangingCapabilities.CS_SECURITY_LEVEL_FOUR -> 4.0
                        else -> null
                    }
                }
                .sorted()
                .toDoubleArray()
        )
    }

    private fun availabilityOf(value: Int?): RangingAvailability {
        return when (value) {
            SystemRangingCapabilities.ENABLED -> RangingAvailability.AVAILABLE
            SystemRangingCapabilities.DISABLED_USER -> RangingAvailability.DISABLEDBYUSER
            SystemRangingCapabilities.DISABLED_REGULATORY -> RangingAvailability.DISABLEDBYREGULATION
            SystemRangingCapabilities.DISABLED_USER_RESTRICTIONS -> RangingAvailability.DISABLEDBYPOLICY
            else -> RangingAvailability.UNSUPPORTED
        }
    }

    private fun buildPreference(deviceId: String, options: RangingOptions): RangingPreference {
        val rate = when (options.updateRate) {
            RangingUpdateRate.INFREQUENT -> RawRangingDevice.UPDATE_RATE_INFREQUENT
            RangingUpdateRate.FREQUENT -> RawRangingDevice.UPDATE_RATE_FREQUENT
            else -> RawRangingDevice.UPDATE_RATE_NORMAL
        }
        val device = RawRangingDevice.Builder().setRangingDevice(RangingDevice.Builder().build())
        // The params builders throw IllegalArgumentException for a bad address.
        if (options.technology == RangingTechnology.RSSI) {
            device.setBleRssiRangingParams(
                BleRssiRangingParams.Builder(deviceId).setRangingUpdateRate(rate).build()
            )
        } else {
            device.setCsRangingParams(channelSoundingParams(deviceId, options, rate))
        }

        val session = SessionConfig.Builder()
        options.measurementLimit?.let { limit ->
            require(limit % 1.0 == 0.0 && limit in 1.0..65_535.0) {
                "measurementLimit must be an integer between 1 and 65535"
            }
            session.setRangingMeasurementsLimit(limit.toInt())
        }

        val preference = if (options.role == RangingRole.RESPONDER) {
            RangingPreference.Builder(
                RangingPreference.DEVICE_ROLE_RESPONDER,
                RawResponderRangingConfig.Builder().setRawRangingDevice(device.build()).build()
            )
        } else {
            RangingPreference.Builder(
                RangingPreference.DEVICE_ROLE_INITIATOR,
                RawInitiatorRangingConfig.Builder().addRawRangingDevice(device.build()).build()
            )
        }
        return preference.setSessionConfig(session.build()).build()
    }

    private fun channelSoundingParams(deviceId: String, options: RangingOptions, rate: Int): BleCsRangingParams {
        val securityLevel = when (options.securityLevel) {
            null, 1.0 -> BleCsRangingCapabilities.CS_SECURITY_LEVEL_ONE
            4.0 -> BleCsRangingCapabilities.CS_SECURITY_LEVEL_FOUR
            else -> throw IllegalArgumentException("securityLevel must be 1 or 4")
        }
        return BleCsRangingParams.Builder(deviceId)
            .setRangingUpdateRate(rate)
            .setSecurityLevel(securityLevel)
            .setLocationType(
                when (options.environment) {
                    RangingEnvironment.INDOOR -> BleCsRangingParams.LOCATION_TYPE_INDOOR
                    RangingEnvironment.OUTDOOR -> BleCsRangingParams.LOCATION_TYPE_OUTDOOR
                    else -> BleCsRangingParams.LOCATION_TYPE_UNKNOWN
                }
            )
            .setSightType(
                when (options.sight) {
                    RangingSight.LINEOFSIGHT -> BleCsRangingParams.SIGHT_TYPE_LINE_OF_SIGHT
                    RangingSight.NONLINEOFSIGHT -> BleCsRangingParams.SIGHT_TYPE_NON_LINE_OF_SIGHT
                    else -> BleCsRangingParams.SIGHT_TYPE_UNKNOWN
                }
            )
            .build()
    }

    private fun resultPayload(active: ActiveSession, data: RangingData): Map<String, Any?> {
        val payload = mutableMapOf<String, Any?>(
            "deviceId" to active.deviceId,
            "technology" to active.technologyName
        )
        data.distance?.let { distance ->
            payload["distance"] = distance.measurement
            payload["confidence"] = when (distance.confidence) {
                android.ranging.RangingMeasurement.CONFIDENCE_HIGH -> "high"
                android.ranging.RangingMeasurement.CONFIDENCE_MEDIUM -> "medium"
                else -> "low"
            }
        }
        if (data.hasRssi()) payload["rssi"] = data.rssi
        if (ApiLevel.isAtLeast36_1() && data.hasDistanceStandardDeviation()) {
            payload["standardDeviation"] = data.distanceStandardDeviationMeters
        }
        if (Build.VERSION.SDK_INT >= ApiLevel.CINNAMON_BUN) {
            data.rangingDataExtras?.bleSpecificData?.let { extras ->
                payload["delaySpread"] = extras.delaySpreadMeters
                extras.remoteTxPowerDbm
                    .takeIf { it != BleSpecificData.INVALID_TX_POWER_DBM }
                    ?.let { payload["remoteTxPower"] = it }
            }
        }
        return payload
    }

    private inner class ActiveSession(
        val deviceId: String,
        val technology: RangingTechnology
    ) : RangingSession.Callback {
        val promise = Promise<Unit>()
        @Volatile var session: RangingSession? = null
        private val opened = AtomicBoolean(false)
        private val isChannelSounding = technology == RangingTechnology.CHANNELSOUNDING
        val technologyName = if (isChannelSounding) "channelSounding" else "rssi"

        /** Rejects start(), unless it already settled. */
        fun fail(error: Throwable) {
            if (opened.compareAndSet(false, true)) promise.reject(error)
        }

        override fun onOpened() {
            if (opened.compareAndSet(false, true)) promise.resolve(Unit)
        }

        override fun onOpenFailed(reason: Int) {
            sessions.remove(deviceId, this)
            fail(IllegalStateException("The ranging session could not start: ${reasonText(reason)}"))
        }

        override fun onStarted(peer: RangingDevice, technology: Int) {
            emit("rangingStarted", mapOf("deviceId" to deviceId, "technology" to technologyName))
        }

        override fun onStopped(peer: RangingDevice, technology: Int) {
            // onClosed follows: these sessions have a single peer.
        }

        override fun onResults(peer: RangingDevice, data: RangingData) {
            val payload = resultPayload(this, data)
            emit("rangingResults", payload)
            if (isChannelSounding) {
                emit(
                    "channelSoundingResults",
                    mapOf("deviceId" to deviceId, "distance" to payload["distance"]).filterValues { it != null }
                )
            }
        }

        override fun onClosed(reason: Int) {
            sessions.remove(deviceId, this)
            if (opened.compareAndSet(false, true)) {
                promise.reject(IllegalStateException("The ranging session closed: ${reasonText(reason)}"))
                return
            }
            emit(
                "rangingStopped",
                mapOf("deviceId" to deviceId, "technology" to technologyName, "reason" to reasonName(reason))
            )
            if (isChannelSounding) {
                val payload = mutableMapOf<String, Any?>("deviceId" to deviceId)
                if (reason != RangingSession.Callback.REASON_LOCAL_REQUEST) {
                    payload["error"] = reasonText(reason)
                    payload["errorCode"] = reason
                }
                emit("channelSoundingCompleted", payload)
            }
        }
    }

    private fun reasonName(reason: Int): String {
        return when (reason) {
            RangingSession.Callback.REASON_LOCAL_REQUEST -> "stopped"
            RangingSession.Callback.REASON_REMOTE_REQUEST -> "remoteRequest"
            RangingSession.Callback.REASON_UNSUPPORTED -> "unsupported"
            RangingSession.Callback.REASON_SYSTEM_POLICY -> "systemPolicy"
            RangingSession.Callback.REASON_NO_PEERS_FOUND -> "noPeersFound"
            else -> "unknown"
        }
    }

    private fun reasonText(reason: Int): String {
        return when (reason) {
            RangingSession.Callback.REASON_LOCAL_REQUEST -> "stopped by the app"
            RangingSession.Callback.REASON_REMOTE_REQUEST -> "ended by the other device"
            RangingSession.Callback.REASON_UNSUPPORTED -> "these parameters are not supported"
            RangingSession.Callback.REASON_SYSTEM_POLICY ->
                "stopped by the system (for example because the app is in the background)"
            RangingSession.Callback.REASON_NO_PEERS_FOUND -> "the other device did not answer"
            else -> "unknown reason"
        }
    }

    companion object {
        private const val CAPABILITIES_TIMEOUT_MS = 5_000L

        fun unsupportedCapabilities() = RangingCapabilities(
            channelSounding = RangingAvailability.UNSUPPORTED,
            rssi = RangingAvailability.UNSUPPORTED,
            channelSoundingSecurityLevels = doubleArrayOf()
        )
    }
}
