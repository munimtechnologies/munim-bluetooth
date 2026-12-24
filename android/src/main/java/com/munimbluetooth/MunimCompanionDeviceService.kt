package com.munimbluetooth

import android.companion.AssociationInfo
import android.companion.CompanionDeviceManager
import android.companion.CompanionDeviceService
import android.companion.DevicePresenceEvent
import android.os.Build
import androidx.annotation.RequiresApi

/**
 * The system binds this service when a device watched through
 * startObservingDevicePresence() appears or disappears, starting the app
 * process if needed. Apps opt in by declaring it in their manifest (the config
 * plugin's `androidDevicePresence` option).
 */
@RequiresApi(Build.VERSION_CODES.S)
class MunimCompanionDeviceService : CompanionDeviceService() {
    // API 36+.
    override fun onDevicePresenceEvent(event: DevicePresenceEvent) {
        val name = when (event.event) {
            DevicePresenceEvent.EVENT_BLE_APPEARED -> "appeared"
            DevicePresenceEvent.EVENT_BLE_DISAPPEARED -> "disappeared"
            DevicePresenceEvent.EVENT_BT_CONNECTED -> "connected"
            DevicePresenceEvent.EVENT_BT_DISCONNECTED -> "disconnected"
            EVENT_ASSOCIATION_REMOVED -> "associationRemoved"
            else -> return
        }
        val address = getSystemService(CompanionDeviceManager::class.java)
            ?.myAssociations
            ?.firstOrNull { it.id == event.associationId }
            ?.deviceMacAddress?.toString()?.uppercase()
        DevicePresenceEvents.report(event.associationId.toString(), address, name)
    }

    // API 33-35. Android 16+ may call these next to onDevicePresenceEvent.
    @Deprecated("Replaced by onDevicePresenceEvent on API 36")
    override fun onDeviceAppeared(associationInfo: AssociationInfo) = reportLegacy(associationInfo, "appeared")

    @Deprecated("Replaced by onDevicePresenceEvent on API 36")
    override fun onDeviceDisappeared(associationInfo: AssociationInfo) = reportLegacy(associationInfo, "disappeared")

    // API 31-32, where the address is the association id.
    @Deprecated("Replaced by the AssociationInfo overload on API 33")
    override fun onDeviceAppeared(address: String) = reportLegacy(address, "appeared")

    @Deprecated("Replaced by the AssociationInfo overload on API 33")
    override fun onDeviceDisappeared(address: String) = reportLegacy(address, "disappeared")

    private fun reportLegacy(info: AssociationInfo, name: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) return
        DevicePresenceEvents.report(info.id.toString(), info.deviceMacAddress?.toString()?.uppercase(), name)
    }

    private fun reportLegacy(address: String, name: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) return
        DevicePresenceEvents.report(address, address, name)
    }

    private companion object {
        /** DevicePresenceEvent.EVENT_ASSOCIATION_REMOVED, API 36.1. */
        const val EVENT_ASSOCIATION_REMOVED = 6
    }
}

/**
 * Hands presence events from the service to the JS listeners, holding them
 * back while there are none: the system can start the process before React
 * Native is up.
 */
internal object DevicePresenceEvents {
    private const val MAX_PENDING = 64
    private val pending = ArrayDeque<Map<String, Any?>>()
    private var sink: ((Map<String, Any?>) -> Unit)? = null

    @Synchronized
    fun report(associationId: String, deviceId: String?, event: String) {
        val payload = mapOf("associationId" to associationId, "deviceId" to deviceId, "event" to event)
            .filterValues { it != null }
        val target = sink
        if (target != null) {
            target(payload)
            return
        }
        if (pending.size >= MAX_PENDING) pending.removeFirst()
        pending.addLast(payload)
    }

    @Synchronized
    fun setSink(target: ((Map<String, Any?>) -> Unit)?) {
        sink = target
        if (target == null) return
        while (pending.isNotEmpty()) target(pending.removeFirst())
    }
}
