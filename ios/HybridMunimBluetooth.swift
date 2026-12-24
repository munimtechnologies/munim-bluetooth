//
//  HybridMunimBluetooth.swift
//  munim-bluetooth
//
//  Created by sheehanmunim on 11/12/2025.
//

import Foundation
import CoreBluetooth
import MultipeerConnectivity
import NitroModules
import React

private let centralRestoreIdentifier = "com.munimbluetooth.central"
private let peripheralRestoreIdentifier = "com.munimbluetooth.peripheral"

private final class PeripheralManagerDelegateProxy: NSObject, CBPeripheralManagerDelegate {
    weak var owner: HybridMunimBluetooth?

    init(owner: HybridMunimBluetooth) {
        self.owner = owner
    }

    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        owner?.handlePeripheralManagerDidUpdateState(peripheral)
    }

    func peripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) {
        owner?.handlePeripheralManagerDidStartAdvertising(peripheral, error: error)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didAdd service: CBService, error: Error?) {
        owner?.handlePeripheralManagerDidAddService(peripheral, service: service, error: error)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, willRestoreState dict: [String : Any]) {
        owner?.handlePeripheralManagerWillRestoreState(peripheral, state: dict)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest) {
        owner?.handlePeripheralManagerDidReceiveRead(peripheral, request: request)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveWrite requests: [CBATTRequest]) {
        owner?.handlePeripheralManagerDidReceiveWrite(peripheral, requests: requests)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral, didSubscribeTo characteristic: CBCharacteristic) {
        owner?.handlePeripheralManagerDidSubscribe(peripheral, central: central, characteristic: characteristic)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, central: CBCentral, didUnsubscribeFrom characteristic: CBCharacteristic) {
        owner?.handlePeripheralManagerDidUnsubscribe(peripheral, central: central, characteristic: characteristic)
    }

    func peripheralManagerIsReady(toUpdateSubscribers peripheral: CBPeripheralManager) {
        owner?.handlePeripheralManagerIsReadyToUpdateSubscribers(peripheral)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didPublishL2CAPChannel PSM: CBL2CAPPSM, error: Error?) {
        owner?.handlePeripheralManagerDidPublishL2CAPChannel(peripheral, psm: PSM, error: error)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didUnpublishL2CAPChannel PSM: CBL2CAPPSM, error: Error?) {
        owner?.handlePeripheralManagerDidUnpublishL2CAPChannel(peripheral, psm: PSM, error: error)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didOpen channel: CBL2CAPChannel?, error: Error?) {
        owner?.handlePeripheralManagerDidOpenL2CAPChannel(peripheral, channel: channel, error: error)
    }
}

private final class CentralManagerDelegateProxy: NSObject, CBCentralManagerDelegate {
    weak var owner: HybridMunimBluetooth?

    init(owner: HybridMunimBluetooth) {
        self.owner = owner
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        owner?.handleCentralManagerDidUpdateState(central)
    }

    func centralManager(_ central: CBCentralManager, willRestoreState dict: [String : Any]) {
        owner?.handleCentralManagerWillRestoreState(central, state: dict)
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        owner?.handleCentralManagerDidDiscover(central, peripheral: peripheral, advertisementData: advertisementData, rssi: RSSI)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        owner?.handleCentralManagerDidConnect(central, peripheral: peripheral)
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        owner?.handleCentralManagerDidDisconnectPeripheral(central, peripheral: peripheral, error: error)
    }

    // On iOS 17+ CoreBluetooth calls this variant instead of the one above;
    // older releases never call it. It uses no iOS 17 types, so it needs no
    // availability annotation (which a protocol witness may not carry here).
    func centralManager(
        _ central: CBCentralManager,
        didDisconnectPeripheral peripheral: CBPeripheral,
        timestamp: CFAbsoluteTime,
        isReconnecting: Bool,
        error: Error?
    ) {
        owner?.handleCentralManagerDidDisconnectPeripheral(
            central,
            peripheral: peripheral,
            error: error,
            isReconnecting: isReconnecting
        )
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        owner?.handleCentralManagerDidFailToConnect(central, peripheral: peripheral, error: error)
    }

    func centralManager(_ central: CBCentralManager, connectionEventDidOccur event: CBConnectionEvent, for peripheral: CBPeripheral) {
        owner?.handleSystemConnectionEvent(peripheral, connected: event == .peerConnected)
    }

    func centralManager(_ central: CBCentralManager, didUpdateANCSAuthorizationFor peripheral: CBPeripheral) {
        owner?.handleANCSAuthorizationUpdate(peripheral)
    }
}

private final class PeripheralDelegateProxy: NSObject, CBPeripheralDelegate {
    weak var owner: HybridMunimBluetooth?

    init(owner: HybridMunimBluetooth) {
        self.owner = owner
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        owner?.handlePeripheralDidDiscoverServices(peripheral, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        owner?.handlePeripheralDidDiscoverCharacteristics(peripheral, service: service, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverIncludedServicesFor service: CBService, error: Error?) {
        owner?.handlePeripheralDidDiscoverIncludedServices(peripheral, service: service, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverDescriptorsFor characteristic: CBCharacteristic, error: Error?) {
        owner?.handlePeripheralDidDiscoverDescriptors(peripheral, characteristic: characteristic, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        owner?.handlePeripheralDidUpdateValue(peripheral, characteristic: characteristic, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor descriptor: CBDescriptor, error: Error?) {
        owner?.handlePeripheralDidUpdateDescriptorValue(peripheral, descriptor: descriptor, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor characteristic: CBCharacteristic, error: Error?) {
        owner?.handlePeripheralDidWriteValue(peripheral, characteristic: characteristic, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didWriteValueFor descriptor: CBDescriptor, error: Error?) {
        owner?.handlePeripheralDidWriteDescriptorValue(peripheral, descriptor: descriptor, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateNotificationStateFor characteristic: CBCharacteristic, error: Error?) {
        owner?.handlePeripheralDidUpdateNotificationState(peripheral, characteristic: characteristic, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didReadRSSI RSSI: NSNumber, error: Error?) {
        owner?.handlePeripheralDidReadRSSI(peripheral, rssi: RSSI, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didOpen channel: CBL2CAPChannel?, error: Error?) {
        owner?.handlePeripheralDidOpenL2CAPChannel(peripheral, channel: channel, error: error)
    }

    func peripheral(_ peripheral: CBPeripheral, didModifyServices invalidatedServices: [CBService]) {
        owner?.handlePeripheralDidModifyServices(peripheral, invalidatedServices: invalidatedServices)
    }

    func peripheralDidUpdateName(_ peripheral: CBPeripheral) {
        owner?.handlePeripheralDidUpdateName(peripheral)
    }

    func peripheralIsReady(toSendWriteWithoutResponse peripheral: CBPeripheral) {
        owner?.handlePeripheralIsReadyToSendWriteWithoutResponse(peripheral)
    }

#if compiler(>=6.4) && os(iOS) && !targetEnvironment(macCatalyst)
    @available(iOS 27, *)
    func peripheral(_ peripheral: CBPeripheral, didReceive results: CBChannelSoundingProcedureResults?, error: Error?) {
        owner?.handleChannelSoundingResults(peripheral, distance: results?.distance, error: error)
    }

    @available(iOS 27, *)
    func peripheral(_ peripheral: CBPeripheral, didCompleteChannelSoundingSession error: Error?) {
        owner?.handleChannelSoundingCompleted(peripheral, error: error)
    }
#endif
}

private final class L2CAPStreamDelegateProxy: NSObject, StreamDelegate {
    weak var owner: HybridMunimBluetooth?

    init(owner: HybridMunimBluetooth) {
        self.owner = owner
    }

    func stream(_ aStream: Stream, handle eventCode: Stream.Event) {
        owner?.handleL2CAPStream(aStream, eventCode: eventCode)
    }
}

private final class MultipeerSessionDelegateProxy: NSObject, MCSessionDelegate {
    weak var owner: HybridMunimBluetooth?

    init(owner: HybridMunimBluetooth) {
        self.owner = owner
    }

    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        owner?.handleMultipeerStateChanged(peerID: peerID, state: state)
    }

    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        owner?.handleMultipeerReceivedData(data, fromPeer: peerID)
    }

    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}

    func session(
        _ session: MCSession,
        didStartReceivingResourceWithName resourceName: String,
        fromPeer peerID: MCPeerID,
        with progress: Progress
    ) {}

    func session(
        _ session: MCSession,
        didFinishReceivingResourceWithName resourceName: String,
        fromPeer peerID: MCPeerID,
        at localURL: URL?,
        withError error: Error?
    ) {}
}

private final class MultipeerAdvertiserDelegateProxy: NSObject, MCNearbyServiceAdvertiserDelegate {
    weak var owner: HybridMunimBluetooth?

    init(owner: HybridMunimBluetooth) {
        self.owner = owner
    }

    func advertiser(
        _ advertiser: MCNearbyServiceAdvertiser,
        didReceiveInvitationFromPeer peerID: MCPeerID,
        withContext context: Data?,
        invitationHandler: @escaping (Bool, MCSession?) -> Void
    ) {
        owner?.handleMultipeerInvitation(fromPeer: peerID, invitationHandler: invitationHandler)
    }

    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        owner?.handleMultipeerStartFailed(error: error)
    }
}

private final class MultipeerBrowserDelegateProxy: NSObject, MCNearbyServiceBrowserDelegate {
    weak var owner: HybridMunimBluetooth?

    init(owner: HybridMunimBluetooth) {
        self.owner = owner
    }

    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        owner?.handleMultipeerFoundPeer(peerID, discoveryInfo: info)
    }

    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        owner?.handleMultipeerLostPeer(peerID)
    }

    func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        owner?.handleMultipeerStartFailed(error: error)
    }
}

private struct PendingMultipeerInvitation {
    let peerID: MCPeerID
    let invitationHandler: (Bool, MCSession?) -> Void
    let expiresAt: Date
}

private final class QueuedGattOperation {
    let kind: String
    let target: String
    let start: () -> Bool
    let reject: (Error) -> Void
    var startedAt: Date?

    init(
        kind: String,
        target: String,
        start: @escaping () -> Bool,
        reject: @escaping (Error) -> Void
    ) {
        self.kind = kind
        self.target = target
        self.start = start
        self.reject = reject
    }
}

/// A queued characteristic read; resolved with the raw value.
private struct PendingRead {
    let resolve: (Data, CBCharacteristic) -> Void
    let fail: (Error) -> Void

    func reject(withError error: Error) {
        fail(error)
    }
}

/// A notification/indication waiting for room in CoreBluetooth's queue.
private struct PendingSubscriberUpdate {
    let characteristic: CBMutableCharacteristic
    let value: Data
    let centrals: [CBCentral]?
    let completion: (() -> Void)?
}

private struct PendingWriteWithoutResponse {
    let data: Data
    let characteristic: CBCharacteristic
    let promise: Promise<Void>
}

private struct PendingL2CAPWrite {
    let data: Data
    var offset: Int
    let promise: Promise<Void>
}

class HybridMunimBluetooth: HybridMunimBluetoothSpec {
    // Peripheral Manager
    private var peripheralManager: CBPeripheralManager?
    private var peripheralServices: [CBMutableService] = []
    private var configuredServices: [GATTService] = []
    private var peripheralCharacteristicValues: [String: Data] = [:]
    private var subscribedCentrals: [String: [CBCentral]] = [:]
    private var pendingSubscriberUpdates: [PendingSubscriberUpdate] = []
    private var currentAdvertisingData: AdvertisingDataTypes?
    private var peripheralRequestMode: PeripheralRequestMode = .automatic
    private var peripheralRequestTimeout: TimeInterval = 10.0
    private var pendingPeripheralReadRequests: [String: (request: CBATTRequest, timeout: DispatchWorkItem)] = [:]
    private var pendingPeripheralWriteRequests: [String: (requests: [CBATTRequest], timeout: DispatchWorkItem)] = [:]
    private var pendingL2CAPPublishPromises: [Promise<L2CAPChannel>] = []
    private var publishedL2CAPPSMs: Set<CBL2CAPPSM> = []

    // Central Manager
    private var centralManager: CBCentralManager?
    private var discoveredPeripherals: [String: CBPeripheral] = [:]
    private var connectedPeripherals: [String: CBPeripheral] = [:]
    private var peripheralCharacteristics: [String: [CBCharacteristic]] = [:]
    private var pendingConnectionPromises: [String: Promise<Void>] = [:]
    private var pendingServiceDiscoveryPromises: [String: Promise<[GATTService]>] = [:]
    /// Devices whose GATT database changed since the last discovery; their
    /// cached services must not satisfy discoverServices().
    private var devicesNeedingServiceRediscovery: Set<String> = []
    private var pendingCharacteristicDiscoveryCounts: [String: Int] = [:]
    private var pendingReadPromises: [String: PendingRead] = [:]
    private var notificationBatcher: MunimBatcher<CharacteristicNotification>?
    private var scanResultsBatcher: MunimBatcher<BLEDevice>?
    private var legacyListenerCounts: [String: Int] = [:]
    private lazy var accessoryPicker = MunimAccessoryPicker(queue: bleQueue)
    private var pendingWritePromises: [String: Promise<Void>] = [:]
    private var pendingDescriptorReadPromises: [String: Promise<DescriptorValue>] = [:]
    private var pendingDescriptorWritePromises: [String: Promise<Void>] = [:]
    private var pendingDescriptorWriteValues: [String: Data] = [:]
    private var pendingNotificationStatePromises: [String: Promise<Void>] = [:]
    private var pendingRSSIPromises: [String: Promise<Double>] = [:]
    /// Write-without-response values waiting for CoreBluetooth's transmit
    /// buffer (canSendWriteWithoutResponse) per device.
    private var writeWithoutResponseQueues: [String: [PendingWriteWithoutResponse]] = [:]
    private var gattOperationQueues: [String: [QueuedGattOperation]] = [:]
    private var activeGattOperations: [String: QueuedGattOperation] = [:]
    private var gattOperationTimeouts: [String: DispatchWorkItem] = [:]
    private var pendingL2CAPOpenPromises: [String: Promise<L2CAPChannel>] = [:]
    private var pendingL2CAPOpenPSMs: [String: CBL2CAPPSM] = [:]
    private var l2capChannels: [String: CBL2CAPChannel] = [:]
    private var l2capInputStreamIds: [ObjectIdentifier: String] = [:]
    private var l2capOutputStreamIds: [ObjectIdentifier: String] = [:]
    private var l2capOutboundWrites: [String: [PendingL2CAPWrite]] = [:]
    private var l2capOutboundBufferedBytes: [String: Int] = [:]
    private var inboundL2CAPChannelIds: Set<String> = []
    private var connectionTimeouts: [String: DispatchWorkItem] = [:]
    private var operationTimeouts: [String: DispatchWorkItem] = [:]
    private var scanOptions: ScanOptions?
    /// Parsed in-process scan filters (CoreBluetooth only filters by service).
    private var scanDeviceNameFilter: String?
    private var scanManufacturerFilter: (companyId: UInt16, data: Data?, mask: Data?)?
    private var isScanning = false
    private var isBackgroundSessionActive = false
    private lazy var peripheralManagerDelegateProxy = PeripheralManagerDelegateProxy(owner: self)
    private lazy var centralManagerDelegateProxy = CentralManagerDelegateProxy(owner: self)
    private lazy var peripheralDelegateProxy = PeripheralDelegateProxy(owner: self)
    private lazy var l2capStreamDelegateProxy = L2CAPStreamDelegateProxy(owner: self)

    // Apple Multipeer Connectivity
    private var multipeerPeerID: MCPeerID?
    private var multipeerSession: MCSession?
    private var multipeerAdvertiser: MCNearbyServiceAdvertiser?
    private var multipeerBrowser: MCNearbyServiceBrowser?
    private var multipeerServiceType: String?
    private var multipeerAutoInvite = false
    private var multipeerAutoAcceptInvitations = false
    private var multipeerInviteTimeout: TimeInterval = 30
    private var multipeerLocalRuntimePeerId = UUID().uuidString
    private var multipeerPeerIds: [MCPeerID: String] = [:]
    private var multipeerPeersById: [String: MCPeerID] = [:]
    private var multipeerDiscoveryInfoById: [String: [MultipeerDiscoveryInfoEntry]] = [:]
    private var multipeerStatesById: [String: MultipeerPeerState] = [:]
    private var pendingMultipeerInvitations: [String: PendingMultipeerInvitation] = [:]
    private lazy var multipeerSessionDelegateProxy = MultipeerSessionDelegateProxy(owner: self)
    private lazy var multipeerAdvertiserDelegateProxy = MultipeerAdvertiserDelegateProxy(owner: self)
    private lazy var multipeerBrowserDelegateProxy = MultipeerBrowserDelegateProxy(owner: self)

    /// Every CoreBluetooth manager, delegate callback, L2CAP stream event,
    /// Multipeer callback and timer runs on this private serial queue, and
    /// every piece of mutable state below is only touched on it.
    private let bleQueue = DispatchQueue(label: "com.munimbluetooth.ble", qos: .userInitiated)
    private static let bleQueueKey = DispatchSpecificKey<UnsafeMutableRawPointer>()
    private var bleQueueToken: UnsafeMutableRawPointer { Unmanaged.passUnretained(self).toOpaque() }

    override init() {
        super.init()
        bleQueue.setSpecific(key: Self.bleQueueKey, value: bleQueueToken)
        // Creating a CBCentralManager/CBPeripheralManager is what shows the
        // Bluetooth permission prompt, so managers are created lazily on
        // first use. When permission was already granted there is no prompt
        // to trigger, so create them now: CoreBluetooth state restoration
        // needs the managers to exist early after a background relaunch, and
        // the first startScan()/startAdvertising() should not race a manager
        // still reporting .unknown.
        bleQueue.sync {
            if CBManager.authorization == .allowedAlways {
                _ = ensureCentralManager()
                _ = ensurePeripheralManager()
            }
        }
    }

    // MARK: - Event Emission
    private func emitDeviceFound(
        device: CBPeripheral,
        advertisementData: [String: Any],
        rssi: NSNumber,
        eventNames: [String] = HybridMunimBluetooth.deviceFoundEvents
    ) {
        let advertisingPayload = advertisingDataPayload(from: advertisementData)

        // Build device data dictionary
        var deviceData: [String: Any] = [
            "id": device.identifier.uuidString,
            "rssi": rssi.intValue
        ]

        // Add device name if available
        if let name = device.name {
            deviceData["name"] = name
        }

        // Extract and add advertising data
        if let localName = advertisingPayload["completeLocalName"] as? String {
            deviceData["localName"] = localName
        }

        if let serviceUUIDs = advertisingPayload["serviceUUIDs"] as? [String] {
            deviceData["serviceUUIDs"] = serviceUUIDs
        }

        if let manufacturerData = advertisingPayload["manufacturerData"] as? String {
            deviceData["manufacturerData"] = manufacturerData
        }

        if let manufacturerEntries = advertisingPayload["manufacturerDataEntries"] as? [[String: Any]] {
            deviceData["manufacturerDataEntries"] = manufacturerEntries
        }

        if let txPowerLevel = advertisingPayload["txPowerLevel"] as? Double {
            deviceData["txPowerLevel"] = Int(txPowerLevel)
        }

        if let isConnectable = advertisingPayload["isConnectable"] as? Bool {
            deviceData["isConnectable"] = isConnectable
        }

        deviceData["advertisingData"] = advertisingPayload

        // Emit event through the event emitter
        for eventName in eventNames {
            emit(eventName, body: deviceData)
        }
    }

    /// Typed counterpart of emitDeviceFound()'s payload for the batched
    /// scan listener. Field semantics match the legacy event.
    private func scanDevice(peripheral: CBPeripheral, advertisementData: [String: Any], rssi: NSNumber) -> BLEDevice {
        let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let serviceUUIDs = (advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID])?.map { $0.uuidString }
        let overflowUUIDs = (advertisementData[CBAdvertisementDataOverflowServiceUUIDsKey] as? [CBUUID])?.map { $0.uuidString }
        let solicitedUUIDs = (advertisementData[CBAdvertisementDataSolicitedServiceUUIDsKey] as? [CBUUID])?.map { $0.uuidString }
        let serviceData = (advertisementData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data])?
            .map { ServiceDataEntry(uuid: $0.key.uuidString, data: MunimHex.encode($0.value)) }
            .sorted { $0.uuid < $1.uuid }
        let rawManufacturerData = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data
        var manufacturerEntries: [ManufacturerDataEntry]?
        var manufacturerCompanyId: Double?
        if let raw = rawManufacturerData, raw.count >= 2 {
            let companyId = UInt16(raw[raw.startIndex]) | (UInt16(raw[raw.startIndex + 1]) << 8)
            manufacturerCompanyId = Double(companyId)
            manufacturerEntries = [ManufacturerDataEntry(
                companyId: Double(companyId),
                data: MunimHex.encode(raw.dropFirst(2))
            )]
        }
        let manufacturerHex = rawManufacturerData.map { MunimHex.encode($0) }
        let txPower = (advertisementData[CBAdvertisementDataTxPowerLevelKey] as? NSNumber)?.doubleValue
        let isConnectable = (advertisementData[CBAdvertisementDataIsConnectable] as? NSNumber)?.boolValue

        func bucket(_ uuids: [String]?, width: Int) -> [String]? {
            let matching = uuids?.filter { uuidBitWidth($0) == width } ?? []
            return matching.isEmpty ? nil : matching
        }
        func dataBucket(width: Int) -> [ServiceDataEntry]? {
            let matching = serviceData?.filter { uuidBitWidth($0.uuid) == width } ?? []
            return matching.isEmpty ? nil : matching
        }

        let advertising = AdvertisingDataTypes(
            flags: nil,
            incompleteServiceUUIDs16: bucket(overflowUUIDs, width: 16),
            completeServiceUUIDs16: bucket(serviceUUIDs, width: 16),
            incompleteServiceUUIDs32: bucket(overflowUUIDs, width: 32),
            completeServiceUUIDs32: bucket(serviceUUIDs, width: 32),
            incompleteServiceUUIDs128: bucket(overflowUUIDs, width: 128),
            completeServiceUUIDs128: bucket(serviceUUIDs, width: 128),
            shortenedLocalName: nil,
            completeLocalName: localName,
            txPowerLevel: txPower,
            serviceSolicitationUUIDs16: bucket(solicitedUUIDs, width: 16),
            serviceSolicitationUUIDs128: bucket(solicitedUUIDs, width: 128),
            serviceData16: dataBucket(width: 16),
            serviceData32: dataBucket(width: 32),
            serviceData128: dataBucket(width: 128),
            appearance: nil,
            serviceSolicitationUUIDs32: bucket(solicitedUUIDs, width: 32),
            manufacturerData: manufacturerHex,
            manufacturerCompanyId: manufacturerCompanyId,
            manufacturerDataEntries: manufacturerEntries
        )

        return BLEDevice(
            id: peripheral.identifier.uuidString,
            name: peripheral.name,
            localName: localName,
            rssi: rssi.doubleValue,
            advertisingData: advertising,
            serviceUUIDs: serviceUUIDs,
            serviceData: serviceData,
            manufacturerData: manufacturerHex,
            manufacturerCompanyId: manufacturerCompanyId,
            manufacturerDataEntries: manufacturerEntries,
            txPowerLevel: txPower,
            isConnectable: isConnectable,
            // CoreBluetooth does not say how an advertisement was sent.
            primaryPhy: nil,
            secondaryPhy: nil,
            advertisingSid: nil,
            periodicAdvertisingIntervalMs: nil
        )
    }

    private func hasLegacyListeners(_ eventName: String) -> Bool {
        (legacyListenerCounts[eventName] ?? 0) > 0
    }

    // MARK: - Batched listeners

    func setEventListenerCount(eventName: String, count: Double) throws {
        try onBluetoothThread {
            legacyListenerCounts[eventName] = max(Int(count), 0)
        }
    }

    func setCharacteristicNotificationListener(
        listener: @escaping ([CharacteristicNotification]) -> Void,
        batchIntervalMs: Double
    ) throws {
        try onBluetoothThread {
            notificationBatcher?.close()
            notificationBatcher = MunimBatcher<CharacteristicNotification>(
                intervalMs: batchIntervalMs,
                maxBatchSize: Self.maxNotificationBatch,
                queue: bleQueue,
                keyOf: nil,
                deliver: listener
            )
        }
    }

    func removeCharacteristicNotificationListener() throws {
        try onBluetoothThread {
            notificationBatcher?.close()
            notificationBatcher = nil
        }
    }

    func setScanResultsListener(
        listener: @escaping ([BLEDevice]) -> Void,
        batchIntervalMs: Double
    ) throws {
        try onBluetoothThread {
            scanResultsBatcher?.close()
            scanResultsBatcher = MunimBatcher<BLEDevice>(
                intervalMs: batchIntervalMs,
                maxBatchSize: Self.maxScanBatch,
                queue: bleQueue,
                keyOf: { $0.id },
                deliver: listener
            )
        }
    }

    func removeScanResultsListener() throws {
        try onBluetoothThread {
            scanResultsBatcher?.close()
            scanResultsBatcher = nil
        }
    }

    // MARK: - Peripheral Features

    func startAdvertising(options: AdvertisingOptions) throws {
        settlePeripheralManager()
        try onBluetoothThread {
            let peripheralManager = ensurePeripheralManager()
            guard peripheralManager.state == .poweredOn else {
                throw notPoweredOnError(peripheralManager.state)
            }

            // Stop any existing advertising first
            if peripheralManager.isAdvertising {
                NSLog("[MunimBluetooth] Stopping existing advertising")
                peripheralManager.stopAdvertising()
            }

            var advertisingData: [String: Any] = [:]

            // Service UUIDs - ALLOWED
            if !options.serviceUUIDs.isEmpty {
                let uuids = try options.serviceUUIDs.map { try makeCBUUID($0) }
                advertisingData[CBAdvertisementDataServiceUUIDsKey] = uuids
    #if DEBUG
                NSLog("[MunimBluetooth] Advertising service UUIDs: %@", options.serviceUUIDs)
    #endif
            }

            // Local name - ALLOWED
            if let localName = options.localName {
                advertisingData[CBAdvertisementDataLocalNameKey] = localName
    #if DEBUG
                NSLog("[MunimBluetooth] Advertising local name: %@", localName)
    #endif
            }

            // Manufacturer data - NOT ALLOWED by iOS for peripheral advertising
            // This can only be included when you're a central scanning for peripherals
            if options.manufacturerData != nil || options.manufacturerDataEntries?.isEmpty == false {
                NSLog("[MunimBluetooth] ⚠️ WARNING: Manufacturer data cannot be advertised on iOS")
                NSLog("[MunimBluetooth] iOS only allows localName and serviceUUIDs in peripheral advertisements")
                // Don't add it to advertisingData - it will cause a warning/error.
                // The values are still stored so getAdvertisingData() can return them.
            }

            // Advertising data types - Most are NOT ALLOWED
            if let advertisingDataTypes = options.advertisingData {
                // Only process allowed fields
                try processAdvertisingData(advertisingDataTypes, into: &advertisingData)
                if let completeLocalName = advertisingDataTypes.completeLocalName {
                    advertisingData[CBAdvertisementDataLocalNameKey] = completeLocalName
    #if DEBUG
                    NSLog("[MunimBluetooth] Using complete local name from advertising data: %@", completeLocalName)
    #endif
                }

                // Warn about unsupported fields
                if advertisingDataTypes.txPowerLevel != nil {
                    NSLog("[MunimBluetooth] ⚠️ WARNING: txPowerLevel cannot be set in peripheral advertisements on iOS")
                }
                if advertisingDataTypes.flags != nil {
                    NSLog("[MunimBluetooth] ⚠️ WARNING: flags cannot be set in peripheral advertisements on iOS")
                }
            }

            currentAdvertisingData = normalizeAdvertisingData(
                options.advertisingData,
                serviceUUIDs: options.serviceUUIDs,
                localName: options.localName,
                manufacturerData: options.manufacturerData,
                manufacturerCompanyId: options.manufacturerCompanyId,
                manufacturerDataEntries: options.manufacturerDataEntries
            )

    #if DEBUG
            NSLog("[MunimBluetooth] Starting advertising with %ld fields", advertisingData.count)
    #endif
            peripheralManager.startAdvertising(advertisingData)
        }
    }

    func updateAdvertisingData(advertisingData: AdvertisingDataTypes) throws {
        settlePeripheralManager()
        try onBluetoothThread {
            let peripheralManager = ensurePeripheralManager()
            guard peripheralManager.state == .poweredOn else {
                throw notPoweredOnError(peripheralManager.state, code: 1)
            }

            peripheralManager.stopAdvertising()

            var newAdvertisingData: [String: Any] = [:]
            try processAdvertisingData(advertisingData, into: &newAdvertisingData)

            currentAdvertisingData = normalizeAdvertisingData(advertisingData, serviceUUIDs: nil, localName: nil)
            peripheralManager.startAdvertising(newAdvertisingData)
        }
    }

    func getAdvertisingData() throws -> Promise<AdvertisingDataTypes> {
        try onBluetoothThread {
            let promise = Promise<AdvertisingDataTypes>()
            promise.resolve(withResult: self.currentAdvertisingData ?? AdvertisingDataTypes())
            return promise
        }
    }

    func stopAdvertising() throws {
        try onBluetoothThread {
            peripheralManager?.stopAdvertising()
            peripheralManager?.removeAllServices()
            rejectAllPeripheralRequests()
            peripheralServices.removeAll()
            peripheralCharacteristicValues.removeAll()
            subscribedCentrals.removeAll()
            settlePendingSubscriberUpdates()
            currentAdvertisingData = nil
        }
    }

    func setServices(services: [GATTService], requestOptions: PeripheralRequestOptions) throws {
        let requestOptions: PeripheralRequestOptions? = requestOptions
        settlePeripheralManager()
        try onBluetoothThread {
            let peripheralManager = ensurePeripheralManager()
            guard peripheralManager.state == .poweredOn else {
                throw notPoweredOnError(peripheralManager.state)
            }

            peripheralRequestMode = requestOptions?.mode ?? .automatic
            let timeoutMs = requestOptions?.timeoutMs ?? Self.defaultPeripheralRequestTimeoutMs
            peripheralRequestTimeout = min(max(timeoutMs, 100), 30_000) / 1_000.0
            rejectAllPeripheralRequests()

            // Remove existing services first
            peripheralManager.removeAllServices()
            peripheralServices.removeAll()
            configuredServices = services
            peripheralCharacteristicValues.removeAll()
            subscribedCentrals.removeAll()
            settlePendingSubscriberUpdates()

            NSLog("[MunimBluetooth] Setting up %d services", services.count)

            var createdServices: [(GATTService, CBMutableService)] = []

            for service in services {
                let serviceUUID = try makeCBUUID(service.uuid)
                let mutableService = CBMutableService(type: serviceUUID, primary: true)

                var characteristics: [CBMutableCharacteristic] = []

                NSLog("[MunimBluetooth] Service %@: %d characteristics", service.uuid, service.characteristics.count)

                for characteristic in service.characteristics {
                    let charUUID = try makeCBUUID(characteristic.uuid)

                    var properties: CBCharacteristicProperties = []
                    for prop in characteristic.properties {
                        switch prop {
                        case "read":
                            properties.insert(.read)
                        case "write":
                            properties.insert(.write)
                        case "writeWithoutResponse":
                            properties.insert(.writeWithoutResponse)
                        case "notify":
                            properties.insert(.notify)
                        case "indicate":
                            properties.insert(.indicate)
                        default:
                            throw NSError(
                                domain: "MunimBluetooth",
                                code: 3,
                                userInfo: [NSLocalizedDescriptionKey: "Unsupported GATT characteristic property '\(prop)' on \(characteristic.uuid)"]
                            )
                        }
                    }

                    let initialValue = characteristic.value.flatMap { hexStringToData($0) }
                    let characteristicValueKey = peripheralCharacteristicKey(
                        serviceUUID: service.uuid,
                        characteristicUUID: characteristic.uuid
                    )
                    if let initialValue = initialValue {
                        peripheralCharacteristicValues[characteristicValueKey] = initialValue
                    }

                    let permissions = try attributePermissions(
                        for: characteristic,
                        properties: properties
                    )

                    let mutableChar = CBMutableCharacteristic(
                        type: charUUID,
                        properties: properties,
                        value: nil,
                        permissions: permissions
                    )
                    mutableChar.descriptors = try characteristic.descriptors?.compactMap {
                        try makeMutableDescriptor(from: $0)
                    }

                    characteristics.append(mutableChar)
                    NSLog("[MunimBluetooth] Characteristic added: %@ with properties: %lu, hasValue: %@",
                          characteristic.uuid, properties.rawValue, initialValue != nil ? "YES" : "NO")
                }

                mutableService.characteristics = characteristics
                createdServices.append((service, mutableService))
            }

            // GATT allows several instances of one service UUID, which
            // `uniqueKeysWithValues` would trap on; includes resolve to the first.
            let servicesByUUID = Dictionary(
                createdServices.map { ($0.0.uuid.lowercased(), $0.1) },
                uniquingKeysWith: { first, _ in first }
            )

            for (service, mutableService) in createdServices {
                mutableService.includedServices = service.includedServices?.compactMap {
                    servicesByUUID[$0.lowercased()]
                }
                peripheralServices.append(mutableService)

                NSLog("[MunimBluetooth] Adding service to peripheral manager: %@", service.uuid)
                peripheralManager.add(mutableService)
            }

            NSLog("[MunimBluetooth] All services added successfully")
        }
    }

    func updateCharacteristicValue(serviceUUID: String, characteristicUUID: String, value: String, notify: Bool?) throws -> Promise<Void> {
        try onBluetoothThread {
            guard let data = hexStringToData(value) else {
                let promise = Promise<Void>()
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Value must be a hex string"]))
                return promise
            }
            return updateLocalCharacteristic(serviceUUID: serviceUUID, characteristicUUID: characteristicUUID, data: data, notify: notify == true)
        }
    }

    func updateCharacteristicValueBytes(serviceUUID: String, characteristicUUID: String, value: ArrayBuffer, notify: Bool) throws -> Promise<Void> {
        let data = value.munimCopyToData()
        return try onBluetoothThread {
            updateLocalCharacteristic(serviceUUID: serviceUUID, characteristicUUID: characteristicUUID, data: data, notify: notify)
        }
    }

    /// Must run on `bleQueue`. With `notify`, resolves once the value was
    /// handed to CoreBluetooth, which paces callers to the link.
    private func updateLocalCharacteristic(serviceUUID: String, characteristicUUID: String, data: Data, notify: Bool) -> Promise<Void> {
        let promise = Promise<Void>()
        guard data.count <= Self.maxAttributeValueLength else {
            promise.reject(withError: Self.attributeTooLongError(data.count))
            return promise
        }
        let key = peripheralCharacteristicKey(serviceUUID: serviceUUID, characteristicUUID: characteristicUUID)
        peripheralCharacteristicValues[key] = data

        if notify {
            guard let characteristic = findLocalMutableCharacteristic(serviceUUID: serviceUUID, characteristicUUID: characteristicUUID) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 2, userInfo: [NSLocalizedDescriptionKey: "Local characteristic not found"]))
                return promise
            }

            guard characteristic.properties.contains(.notify) || characteristic.properties.contains(.indicate) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 3, userInfo: [NSLocalizedDescriptionKey: "Characteristic does not support notify or indicate"]))
                return promise
            }

            let queued = sendValueToSubscribedCentrals(characteristic: characteristic, value: data) {
                promise.resolve(withResult: ())
            }
            if !queued {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 4, userInfo: [NSLocalizedDescriptionKey: "Notification queue is full; await updateCharacteristicValue() before sending more"]))
            }
            return promise
        }

        promise.resolve(withResult: ())
        return promise
    }

    func respondToPeripheralReadRequest(requestId: String, value: String, useStoredValue: Bool, status: PeripheralRequestStatus) throws -> Promise<Void> {
        let value: String? = useStoredValue ? nil : value
        let status: PeripheralRequestStatus? = status
        return try onBluetoothThread {
            let promise = Promise<Void>()
            guard let pending = pendingPeripheralReadRequests.removeValue(forKey: requestId) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Peripheral read request is unknown or expired"]))
                return promise
            }
            pending.timeout.cancel()

            guard let peripheralManager = peripheralManager else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 2, userInfo: [NSLocalizedDescriptionKey: "Peripheral manager not initialized"]))
                return promise
            }

            let result = attErrorCode(for: status ?? .success)
            guard result == .success else {
                peripheralManager.respond(to: pending.request, withResult: result)
                promise.resolve(withResult: ())
                return promise
            }

            let fullValue: Data
            if let value = value {
                guard let data = hexStringToData(value) else {
                    peripheralManager.respond(to: pending.request, withResult: .unlikelyError)
                    promise.reject(withError: NSError(domain: "MunimBluetooth", code: 3, userInfo: [NSLocalizedDescriptionKey: "Value must be a hex string"]))
                    return promise
                }
                fullValue = data
            } else {
                let key = peripheralCharacteristicKey(pending.request.characteristic)
                fullValue = peripheralCharacteristicValues[key] ?? Data()
            }

            guard pending.request.offset <= fullValue.count else {
                peripheralManager.respond(to: pending.request, withResult: .invalidOffset)
                promise.resolve(withResult: ())
                return promise
            }

            pending.request.value = fullValue.subdata(in: pending.request.offset..<fullValue.count)
            peripheralManager.respond(to: pending.request, withResult: .success)
            promise.resolve(withResult: ())
            return promise
        }
    }

    func respondToPeripheralWriteRequest(requestId: String, accept: Bool, status: PeripheralRequestStatus) throws -> Promise<Void> {
        let status: PeripheralRequestStatus? = status
        return try onBluetoothThread {
            let promise = Promise<Void>()
            guard let pending = pendingPeripheralWriteRequests.removeValue(forKey: requestId) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Peripheral write request is unknown or expired"]))
                return promise
            }
            pending.timeout.cancel()

            guard let peripheralManager = peripheralManager,
                  let first = pending.requests.first else {
                promise.resolve(withResult: ())
                return promise
            }

            let result = accept
                ? attErrorCode(for: status ?? .success)
                : attErrorCode(for: status ?? .writenotpermitted)
            if result == .success {
                pending.requests.forEach { applyPeripheralWrite(request: $0) }
            }
            peripheralManager.respond(to: first, withResult: result)
            promise.resolve(withResult: ())
            return promise
        }
    }

    func respondToPeripheralExecuteWriteRequest(requestId: String, accept: Bool) throws -> Promise<Void> {
        try onBluetoothThread {
            // CoreBluetooth delivers executed prepared writes as a single didReceiveWrite
            // batch, so execute-write responses map onto the pending write batch. When the
            // request is unknown this resolves for cross-platform API parity with Android.
            let promise = Promise<Void>()
            guard let pending = pendingPeripheralWriteRequests.removeValue(forKey: requestId) else {
                promise.resolve(withResult: ())
                return promise
            }
            pending.timeout.cancel()

            if let peripheralManager = peripheralManager,
               let first = pending.requests.first {
                if accept {
                    pending.requests.forEach { applyPeripheralWrite(request: $0) }
                    peripheralManager.respond(to: first, withResult: .success)
                } else {
                    peripheralManager.respond(to: first, withResult: .writeNotPermitted)
                }
            }
            promise.resolve(withResult: ())
            return promise
        }
    }

    // MARK: - Central/Manager Features

    func isBluetoothEnabled() throws -> Promise<Bool> {
        try onBluetoothThread {
            let promise = Promise<Bool>()
            // A new manager reports .unknown until CoreBluetooth delivers its
            // first state (and for as long as the permission prompt is up).
            // Answer once the state is known instead of reporting "off".
            let central = ensureCentralManager()
            whenReady(
                timeout: Self.adapterStateTimeout,
                condition: { central.state != .unknown }
            ) {
                promise.resolve(withResult: central.state == .poweredOn)
            }
            return promise
        }
    }

    func requestEnable() throws -> Promise<Bool> {
        // iOS offers no way for an app to switch Bluetooth on; report the
        // current power state once it is known.
        try isBluetoothEnabled()
    }

    func requestBluetoothPermission(permissions: [String]?) throws -> Promise<Bool> {
        try onBluetoothThread {
            let promise = Promise<Bool>()
            switch CBManager.authorization {
            case .allowedAlways:
                ensureCentralManager()
                ensurePeripheralManager()
                promise.resolve(withResult: true)
            case .denied, .restricted:
                promise.resolve(withResult: false)
            default:
                // Creating the manager shows the system prompt; the
                // authorization is decided once the user answers it.
                ensureCentralManager()
                whenReady(
                    timeout: Self.permissionPromptTimeout,
                    condition: { CBManager.authorization != .notDetermined }
                ) { [weak self] in
                    let granted = CBManager.authorization == .allowedAlways
                    if granted {
                        self?.ensurePeripheralManager()
                    }
                    promise.resolve(withResult: granted)
                }
            }
            return promise
        }
    }

    func getCapabilities() throws -> Promise<BluetoothCapabilities> {
        try onBluetoothThread {
            let promise = Promise<BluetoothCapabilities>()
            promise.resolve(withResult: BluetoothCapabilities(
                platform: "ios",
                supportsBleCentral: true,
                supportsBlePeripheral: true,
                supportsDescriptors: true,
                supportsIncludedServices: true,
                supportsMtu: false,
                supportsPhy: false,
                supportsBonding: false,
                supportsExtendedAdvertising: false,
                supportsL2cap: true,
                supportsClassicBluetooth: false,
                supportsBackgroundBle: true,
                supportsMultipeerConnectivity: true,
                supportsChannelSounding: Self.isChannelSoundingSupported(),
                supportsRssiRanging: false,
                supportsExtendedScan: CBCentralManager.supports(.extendedScanAndConnect),
                supportsPeriodicAdvertising: false,
                supportsDevicePresence: false,
                supportsLeHighDataThroughputPhy: false,
                supportsConnectionSubrating: false,
                supportsDevicePicker: MunimAccessoryPicker.isSupported
            ))
            return promise
        }
    }

    func startScan(options: ScanOptions) throws {
        let options: ScanOptions? = options
        settleCentralManager()
        try onBluetoothThread {
            let centralManager = ensureCentralManager()
            guard centralManager.state == .poweredOn else {
                throw notPoweredOnError(centralManager.state, code: 1)
            }

            let manufacturerFilter = try Self.parseManufacturerFilter(
                companyId: options?.manufacturerId,
                data: options?.manufacturerData,
                mask: options?.manufacturerDataMask
            )
            let serviceUUIDs = try options?.serviceUUIDs?.map { try makeCBUUID($0) }
            scanOptions = options
            scanDeviceNameFilter = options?.deviceName.flatMap { $0.isEmpty ? nil : $0 }
            scanManufacturerFilter = manufacturerFilter
            isScanning = true

            var scanOptions: [String: Any] = [:]
            if let options = options {
                scanOptions[CBCentralManagerScanOptionAllowDuplicatesKey] = options.allowDuplicates ?? false
            }

            centralManager.scanForPeripherals(
                withServices: serviceUUIDs?.isEmpty == false ? serviceUUIDs : nil,
                options: scanOptions as [String : Any]
            )
        }
    }

    /// CoreBluetooth can only filter scans by service UUID, so the
    /// manufacturer filter is parsed once here and applied per result.
    /// Shared by scan filters and the accessory picker's filters.
    static func parseManufacturerFilter(
        companyId: Double?,
        data dataHex: String?,
        mask maskHex: String?
    ) throws -> (companyId: UInt16, data: Data?, mask: Data?)? {
        let invalid = { (message: String) in
            NSError(domain: "MunimBluetooth", code: 400, userInfo: [NSLocalizedDescriptionKey: message])
        }
        guard let companyId else {
            if dataHex != nil || maskHex != nil {
                throw invalid("manufacturerData/manufacturerDataMask require manufacturerId")
            }
            return nil
        }
        guard companyId.isFinite, companyId >= 0, companyId <= Double(UInt16.max), companyId.rounded(.towardZero) == companyId else {
            throw invalid("manufacturerId must be an integer between 0 and 65535")
        }
        var data: Data?
        if let hex = dataHex, !hex.isEmpty {
            guard let parsed = MunimHex.decode(hex) else { throw invalid("manufacturerData must be a hex string") }
            data = parsed
        }
        var mask: Data?
        if let hex = maskHex, !hex.isEmpty {
            guard let parsed = MunimHex.decode(hex) else { throw invalid("manufacturerDataMask must be a hex string") }
            guard let data, parsed.count == data.count else {
                throw invalid("manufacturerDataMask must be the same length as manufacturerData")
            }
            mask = parsed
        }
        return (UInt16(companyId), data, mask)
    }

    private func matchesManufacturerFilter(_ advertisementData: [String: Any]) -> Bool {
        guard let filter = scanManufacturerFilter else { return true }
        // CoreBluetooth reports manufacturer data with the little-endian
        // company identifier still in front of the payload.
        guard let raw = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data,
              raw.count >= 2 else {
            return false
        }
        let bytes = [UInt8](raw)
        let companyId = UInt16(bytes[0]) | (UInt16(bytes[1]) << 8)
        guard companyId == filter.companyId else { return false }
        guard let expected = filter.data else { return true }
        let payload = Array(bytes.dropFirst(2))
        guard payload.count >= expected.count else { return false }
        let expectedBytes = [UInt8](expected)
        let maskBytes = filter.mask.map { [UInt8]($0) }
        for index in 0..<expectedBytes.count {
            let mask = maskBytes?[index] ?? 0xFF
            if payload[index] & mask != expectedBytes[index] & mask {
                return false
            }
        }
        return true
    }

    func stopScan() throws {
        try onBluetoothThread {
            scanResultsBatcher?.flush()
            centralManager?.stopScan()
            isScanning = false
            scanDeviceNameFilter = nil
            scanManufacturerFilter = nil
        }
    }

    func connect(deviceId: String, options: ConnectOptions) throws -> Promise<Void> {
        let options: ConnectOptions? = options
        settleCentralManager()
        return try onBluetoothThread {
            let promise = Promise<Void>()
            if connectedPeripherals[deviceId] != nil {
                promise.resolve(withResult: ())
                return promise
            }

            let centralManager = ensureCentralManager()
            guard centralManager.state == .poweredOn else {
                promise.reject(withError: notPoweredOnError(centralManager.state, code: 1))
                return promise
            }

            guard let peripheral = resolvePeripheral(deviceId: deviceId) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not found"]))
                return promise
            }

            let autoConnect = options?.autoConnect ?? false
            pendingConnectionPromises[deviceId] = promise
            // CoreBluetooth connection attempts never time out on their own.
            let timeoutMs = options?.timeoutMs ?? (autoConnect ? 0 : Self.defaultConnectionTimeoutMs)
            if timeoutMs > 0 {
                scheduleConnectionTimeout(deviceId: deviceId, peripheral: peripheral, timeout: timeoutMs / 1_000)
            } else {
                connectionTimeouts.removeValue(forKey: deviceId)?.cancel()
            }
            peripheral.delegate = peripheralDelegateProxy

            var connectOptions: [String: Any] = [:]
            if autoConnect, #available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, visionOS 1.0, *) {
                connectOptions[CBConnectPeripheralOptionEnableAutoReconnect] = true
            }
            if options?.notifyOnConnection == true {
                connectOptions[CBConnectPeripheralOptionNotifyOnConnectionKey] = true
            }
            if options?.notifyOnDisconnection == true {
                connectOptions[CBConnectPeripheralOptionNotifyOnDisconnectionKey] = true
            }
            if options?.notifyOnNotification == true {
                connectOptions[CBConnectPeripheralOptionNotifyOnNotificationKey] = true
            }
            if let delayMs = options?.startDelayMs, delayMs > 0 {
                connectOptions[CBConnectPeripheralOptionStartDelayKey] = NSNumber(value: Int((delayMs / 1_000).rounded(.up)))
            }
#if os(iOS)
            if options?.requiresANCS == true {
                connectOptions[CBConnectPeripheralOptionRequiresANCS] = true
            }
            if options?.enableTransportBridging == true {
                connectOptions[CBConnectPeripheralOptionEnableTransportBridgingKey] = true
            }
#endif
            centralManager.connect(peripheral, options: connectOptions.isEmpty ? nil : connectOptions)
            return promise
        }
    }

    func disconnect(deviceId: String) throws {
        try onBluetoothThread {
            let peripheral = connectedPeripherals[deviceId] ?? discoveredPeripherals[deviceId]
            if let peripheral = peripheral {
                centralManager?.cancelPeripheralConnection(peripheral)
            }
            connectedPeripherals.removeValue(forKey: deviceId)
            connectionTimeouts.removeValue(forKey: deviceId)?.cancel()
            rejectPendingOperations(for: deviceId, error: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Disconnected from \(deviceId)"]))
        }
    }

    func discoverServices(deviceId: String) throws -> Promise<[GATTService]> {
        try onBluetoothThread {
            let promise = Promise<[GATTService]>()
            guard let peripheral = self.connectedPeripherals[deviceId] else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
                return promise
            }

            if !devicesNeedingServiceRediscovery.contains(deviceId),
               let services = peripheral.services,
               services.allSatisfy({ $0.characteristics != nil && $0.includedServices != nil }) {
                promise.resolve(withResult: buildGATTServices(from: services))
                return promise
            }

            enqueueGattOperation(
                deviceId: deviceId,
                kind: "discoverServices",
                target: deviceId,
                start: { [weak self] in
                    self?.pendingServiceDiscoveryPromises[deviceId] = promise
                    peripheral.discoverServices(nil)
                    return true
                },
                reject: { [weak self] error in
                    self?.pendingServiceDiscoveryPromises.removeValue(forKey: deviceId)
                    self?.pendingCharacteristicDiscoveryCounts.removeValue(forKey: deviceId)
                    promise.reject(withError: error)
                }
            )
            return promise
        }
    }

    func readCharacteristic(deviceId: String, serviceUUID: String, characteristicUUID: String) throws -> Promise<CharacteristicValue> {
        try onBluetoothThread {
            let promise = Promise<CharacteristicValue>()
            enqueueCharacteristicRead(
                deviceId: deviceId,
                serviceUUID: serviceUUID,
                characteristicUUID: characteristicUUID,
                read: PendingRead(
                    resolve: { data, characteristic in
                        promise.resolve(withResult: CharacteristicValue(
                            value: MunimHex.encode(data),
                            serviceUUID: characteristic.service?.uuid.uuidString ?? serviceUUID,
                            characteristicUUID: characteristic.uuid.uuidString
                        ))
                    },
                    fail: { error in promise.reject(withError: error) }
                )
            )
            return promise
        }
    }

    func readCharacteristicBytes(deviceId: String, serviceUUID: String, characteristicUUID: String) throws -> Promise<ArrayBuffer> {
        try onBluetoothThread {
            let promise = Promise<ArrayBuffer>()
            enqueueCharacteristicRead(
                deviceId: deviceId,
                serviceUUID: serviceUUID,
                characteristicUUID: characteristicUUID,
                read: PendingRead(
                    resolve: { data, _ in promise.resolve(withResult: ArrayBuffer.munimCopy(data)) },
                    fail: { error in promise.reject(withError: error) }
                )
            )
            return promise
        }
    }

    /// Must run on `bleQueue`.
    private func enqueueCharacteristicRead(
        deviceId: String,
        serviceUUID: String,
        characteristicUUID: String,
        read promise: PendingRead
    ) {
        guard let peripheral = connectedPeripherals[deviceId] else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
            return
        }

        guard let characteristic = findCharacteristic(
            deviceId: deviceId,
            serviceUUID: serviceUUID,
            characteristicUUID: characteristicUUID
        ) else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Characteristic not found"]))
            return
        }

        // Key by CoreBluetooth's own UUID strings (what the delegate callbacks
        // use), not the caller's spelling: "0000180d-…" and "180D" are the
        // same characteristic.
        let key = characteristicKey(
            deviceId: deviceId,
            serviceUUID: characteristic.service?.uuid.uuidString ?? serviceUUID,
            characteristicUUID: characteristic.uuid.uuidString
        )
        enqueueGattOperation(
            deviceId: deviceId,
            kind: "readCharacteristic",
            target: key,
            start: { [weak self] in
                self?.pendingReadPromises[key] = promise
                peripheral.readValue(for: characteristic)
                return true
            },
            reject: { [weak self] error in
                self?.pendingReadPromises.removeValue(forKey: key)
                promise.reject(withError: error)
            }
        )
    }

    func readDescriptor(deviceId: String, serviceUUID: String, characteristicUUID: String, descriptorUUID: String) throws -> Promise<DescriptorValue> {
        try onBluetoothThread {
            let promise = Promise<DescriptorValue>()
            guard let peripheral = connectedPeripherals[deviceId],
                  let characteristic = findCharacteristic(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristicUUID) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device, service, or characteristic not found"]))
                return promise
            }

            let key = descriptorKey(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristicUUID, descriptorUUID: descriptorUUID)
            enqueueGattOperation(
                deviceId: deviceId,
                kind: "readDescriptor",
                target: key,
                start: { [weak self] in
                    self?.pendingDescriptorReadPromises[key] = promise
                    if let descriptor = self?.findDescriptor(characteristic: characteristic, descriptorUUID: descriptorUUID) {
                        peripheral.readValue(for: descriptor)
                    } else {
                        peripheral.discoverDescriptors(for: characteristic)
                    }
                    return true
                },
                reject: { [weak self] error in
                    self?.pendingDescriptorReadPromises.removeValue(forKey: key)
                    promise.reject(withError: error)
                }
            )
            return promise
        }
    }

    func writeCharacteristic(deviceId: String, serviceUUID: String, characteristicUUID: String, value: String, writeType: WriteType) throws -> Promise<Void> {
        try onBluetoothThread {
            guard let data = hexStringToData(value) else {
                let promise = Promise<Void>()
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid hex string for characteristic write"]))
                return promise
            }
            return writeCharacteristicData(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristicUUID, data: data, writeType: writeType)
        }
    }

    func writeCharacteristicBytes(deviceId: String, serviceUUID: String, characteristicUUID: String, value: ArrayBuffer, writeType: WriteType) throws -> Promise<Void> {
        // Copy on the JS thread; the buffer must not be read from bleQueue.
        let data = value.munimCopyToData()
        return try onBluetoothThread {
            writeCharacteristicData(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristicUUID, data: data, writeType: writeType)
        }
    }

    /// Must run on `bleQueue`.
    private func writeCharacteristicData(deviceId: String, serviceUUID: String, characteristicUUID: String, data: Data, writeType: WriteType) -> Promise<Void> {
        let promise = Promise<Void>()

        guard let peripheral = connectedPeripherals[deviceId] else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
            return promise
        }

        guard let characteristic = findCharacteristic(
            deviceId: deviceId,
            serviceUUID: serviceUUID,
            characteristicUUID: characteristicUUID
        ) else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Characteristic not found"]))
            return promise
        }

        let cbWriteType: CBCharacteristicWriteType = writeType == .writewithoutresponse ? .withoutResponse : .withResponse
        if cbWriteType == .withoutResponse {
            guard characteristic.properties.contains(.writeWithoutResponse) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Characteristic does not support writeWithoutResponse"]))
                return promise
            }
            let maximumLength = min(peripheral.maximumWriteValueLength(for: .withoutResponse), Self.maxAttributeValueLength)
            guard data.count <= maximumLength else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 413, userInfo: [NSLocalizedDescriptionKey: "Value is \(data.count) bytes but write-without-response is limited to \(maximumLength) bytes on this connection; use getMaximumWriteLength() to chunk it"]))
                return promise
            }
            var queue = writeWithoutResponseQueues[deviceId] ?? []
            guard queue.count < Self.maxQueuedWritesWithoutResponse else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 3, userInfo: [NSLocalizedDescriptionKey: "Write-without-response queue is full for \(deviceId)"]))
                return promise
            }
            // CoreBluetooth silently drops writes-without-response once its
            // transmit buffer is full. Queue them and hand each one over
            // only while canSendWriteWithoutResponse is true; the promise
            // resolves when the value has been handed to CoreBluetooth.
            queue.append(PendingWriteWithoutResponse(data: data, characteristic: characteristic, promise: promise))
            writeWithoutResponseQueues[deviceId] = queue
            drainWritesWithoutResponse(deviceId: deviceId, peripheral: peripheral)
            return promise
        }

        guard characteristic.properties.contains(.write) else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Characteristic does not support write"]))
            return promise
        }
        guard data.count <= Self.maxAttributeValueLength else {
            promise.reject(withError: Self.attributeTooLongError(data.count))
            return promise
        }

        // Key by CoreBluetooth's own UUID strings (what the delegate callbacks
        // use), not the caller's spelling: "0000180d-…" and "180D" are the
        // same characteristic.
        let key = characteristicKey(
            deviceId: deviceId,
            serviceUUID: characteristic.service?.uuid.uuidString ?? serviceUUID,
            characteristicUUID: characteristic.uuid.uuidString
        )
        enqueueGattOperation(
            deviceId: deviceId,
            kind: "writeCharacteristic",
            target: key,
            start: { [weak self] in
                self?.pendingWritePromises[key] = promise
                peripheral.writeValue(data, for: characteristic, type: .withResponse)
                return true
            },
            reject: { [weak self] error in
                self?.pendingWritePromises.removeValue(forKey: key)
                promise.reject(withError: error)
            }
        )
        return promise
    }

    func writeDescriptor(deviceId: String, serviceUUID: String, characteristicUUID: String, descriptorUUID: String, value: String) throws -> Promise<Void> {
        try onBluetoothThread {
            let promise = Promise<Void>()
            guard let peripheral = connectedPeripherals[deviceId],
                  let characteristic = findCharacteristic(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristicUUID) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device, service, or characteristic not found"]))
                return promise
            }
            guard let data = hexStringToData(value) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid hex string for descriptor write"]))
                return promise
            }
            // CoreBluetooth raises an uncatchable exception when the Client
            // Characteristic Configuration descriptor is written directly.
            guard !isClientCharacteristicConfiguration(descriptorUUID) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "iOS does not allow writing the Client Characteristic Configuration descriptor (0x2902); use subscribeToCharacteristic() or unsubscribeFromCharacteristic()"]))
                return promise
            }

            let key = descriptorKey(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristicUUID, descriptorUUID: descriptorUUID)
            enqueueGattOperation(
                deviceId: deviceId,
                kind: "writeDescriptor",
                target: key,
                start: { [weak self] in
                    self?.pendingDescriptorWritePromises[key] = promise
                    self?.pendingDescriptorWriteValues[key] = data
                    if let descriptor = self?.findDescriptor(characteristic: characteristic, descriptorUUID: descriptorUUID) {
                        peripheral.writeValue(data, for: descriptor)
                    } else {
                        peripheral.discoverDescriptors(for: characteristic)
                    }
                    return true
                },
                reject: { [weak self] error in
                    self?.pendingDescriptorWriteValues.removeValue(forKey: key)
                    self?.pendingDescriptorWritePromises.removeValue(forKey: key)
                    promise.reject(withError: error)
                }
            )
            return promise
        }
    }

    func subscribeToCharacteristic(deviceId: String, serviceUUID: String, characteristicUUID: String) throws -> Promise<Void> {
        try onBluetoothThread {
            setNotificationState(
                enabled: true,
                kind: "subscribe",
                deviceId: deviceId,
                serviceUUID: serviceUUID,
                characteristicUUID: characteristicUUID
            )
        }
    }

    func unsubscribeFromCharacteristic(deviceId: String, serviceUUID: String, characteristicUUID: String) throws -> Promise<Void> {
        try onBluetoothThread {
            setNotificationState(
                enabled: false,
                kind: "unsubscribe",
                deviceId: deviceId,
                serviceUUID: serviceUUID,
                characteristicUUID: characteristicUUID
            )
        }
    }

    private func setNotificationState(
        enabled: Bool,
        kind: String,
        deviceId: String,
        serviceUUID: String,
        characteristicUUID: String
    ) -> Promise<Void> {
        let promise = Promise<Void>()
        guard let peripheral = connectedPeripherals[deviceId] else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
            return promise
        }

        guard let characteristic = findCharacteristic(
            deviceId: deviceId,
            serviceUUID: serviceUUID,
            characteristicUUID: characteristicUUID
        ) else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Characteristic not found"]))
            return promise
        }

        guard characteristic.properties.contains(.notify) || characteristic.properties.contains(.indicate) else {
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Characteristic does not support notify or indicate"]))
            return promise
        }

        // Key by CoreBluetooth's own UUID strings (what the delegate callbacks
        // use), not the caller's spelling: "0000180d-…" and "180D" are the
        // same characteristic.
        let key = characteristicKey(
            deviceId: deviceId,
            serviceUUID: characteristic.service?.uuid.uuidString ?? serviceUUID,
            characteristicUUID: characteristic.uuid.uuidString
        )
        enqueueGattOperation(
            deviceId: deviceId,
            kind: kind,
            target: key,
            start: { [weak self] in
                self?.pendingNotificationStatePromises[key] = promise
                peripheral.setNotifyValue(enabled, for: characteristic)
                return true
            },
            reject: { [weak self] error in
                self?.pendingNotificationStatePromises.removeValue(forKey: key)
                promise.reject(withError: error)
            }
        )
        return promise
    }

    func refreshGattCache(deviceId: String) throws -> Promise<Bool> {
        // CoreBluetooth has no public cache-clearing API; it handles the
        // Service Changed indication itself (see didModifyServices).
        let promise = Promise<Bool>()
        promise.resolve(withResult: false)
        return promise
    }

    func getGattQueueDiagnostics() throws -> Promise<[GATTQueueDiagnostic]> {
        try onBluetoothThread {
            let promise = Promise<[GATTQueueDiagnostic]>()
            let now = Date()
            let deviceIds = Set(gattOperationQueues.keys).union(activeGattOperations.keys).sorted()
            let diagnostics = deviceIds.map { deviceId -> GATTQueueDiagnostic in
                let active = activeGattOperations[deviceId]
                return GATTQueueDiagnostic(
                    deviceId: deviceId,
                    activeOperation: active?.kind,
                    activeTarget: active?.target,
                    queuedOperations: Double(gattOperationQueues[deviceId]?.count ?? 0),
                    activeDurationMs: active?.startedAt.map { max(now.timeIntervalSince($0) * 1_000, 0) }
                )
            }
            promise.resolve(withResult: diagnostics)
            return promise
        }
    }

    func getSystemConnectedDevices(serviceUUIDs: [String]) throws -> Promise<[SystemConnectedDevice]> {
        let services = try serviceUUIDs.map { try makeCBUUID($0) }
        settleCentralManager()
        return try onBluetoothThread {
            let promise = Promise<[SystemConnectedDevice]>()
            guard !services.isEmpty else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 400, userInfo: [NSLocalizedDescriptionKey: "iOS needs at least one service UUID to list system-connected peripherals"]))
                return promise
            }
            let centralManager = ensureCentralManager()
            guard centralManager.state == .poweredOn else {
                promise.reject(withError: notPoweredOnError(centralManager.state, code: 1))
                return promise
            }
            let devices = centralManager.retrieveConnectedPeripherals(withServices: services).map { peripheral in
                let id = peripheral.identifier.uuidString
                discoveredPeripherals[id] = peripheral
                return SystemConnectedDevice(id: id, name: peripheral.name)
            }
            promise.resolve(withResult: devices)
            return promise
        }
    }

    func showDevicePicker(options: DevicePickerOptions) throws -> Promise<AssociatedDevice> {
        accessoryPicker.show(options: options)
    }

    func getAssociatedDevices() throws -> Promise<[AssociatedDevice]> {
        accessoryPicker.associations()
    }

    func removeAssociatedDevice(associationId: String) throws -> Promise<Void> {
        accessoryPicker.remove(associationId: associationId)
    }

    func renameAssociatedDevice(associationId: String) throws -> Promise<Void> {
        accessoryPicker.rename(associationId: associationId)
    }

    func startObservingDevicePresence(associationId: String) throws -> Promise<Void> {
        unsupportedPromise("iOS has no device presence service; use connect() with autoConnect to be woken when a device comes into range")
    }

    func stopObservingDevicePresence(associationId: String) throws -> Promise<Void> {
        unsupportedPromise("iOS has no device presence service")
    }

    // MARK: - Connection events, ANCS and peripheral-role details

    func startSystemConnectionEvents(options: SystemConnectionEventOptions) throws -> Promise<Void> {
        let services = try (options.serviceUUIDs ?? []).map { try makeCBUUID($0) }
        let identifiers = try (options.deviceIds ?? []).map { id -> UUID in
            guard let uuid = UUID(uuidString: id) else {
                throw NSError(domain: "MunimBluetooth", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid device id: \(id)"])
            }
            return uuid
        }
        settleCentralManager()
        return try onBluetoothThread {
            let promise = Promise<Void>()
            guard !services.isEmpty || !identifiers.isEmpty else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 400, userInfo: [NSLocalizedDescriptionKey: "iOS needs serviceUUIDs or deviceIds to report system connections"]))
                return promise
            }
            let centralManager = ensureCentralManager()
            guard centralManager.state == .poweredOn else {
                promise.reject(withError: notPoweredOnError(centralManager.state, code: 1))
                return promise
            }
            var matching: [CBConnectionEventMatchingOption: Any] = [:]
            if !services.isEmpty {
                matching[.serviceUUIDs] = services
            }
            if !identifiers.isEmpty {
                matching[.peripheralUUIDs] = identifiers
            }
            centralManager.registerForConnectionEvents(options: matching)
            promise.resolve(withResult: ())
            return promise
        }
    }

    func stopSystemConnectionEvents() throws {
        try onBluetoothThread {
            // nil clears the registration; without a manager there is none.
            centralManager?.registerForConnectionEvents(options: nil)
        }
    }

    func handleSystemConnectionEvent(_ peripheral: CBPeripheral, connected: Bool) {
        let id = peripheral.identifier.uuidString
        // Keeps the peripheral alive so connect(id) works from the event.
        discoveredPeripherals[id] = peripheral
        var body: [String: Any] = ["deviceId": id, "connected": connected]
        if let name = peripheral.name {
            body["name"] = name
        }
        emit("systemConnectionChanged", body: body)
    }

    func handlePeripheralDidUpdateName(_ peripheral: CBPeripheral) {
        guard let name = peripheral.name else { return }
        emit("deviceNameChanged", body: ["deviceId": peripheral.identifier.uuidString, "name": name])
    }

    func getAncsAuthorization(deviceId: String) throws -> Promise<Bool> {
        try onBluetoothThread {
            let promise = Promise<Bool>()
#if os(iOS)
            if let peripheral = connectedPeripherals[deviceId] {
                promise.resolve(withResult: peripheral.ancsAuthorized)
            } else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
            }
#else
            promise.reject(withError: NSError(domain: "MunimBluetooth", code: 501, userInfo: [NSLocalizedDescriptionKey: "ANCS authorization is only available on iOS"]))
#endif
            return promise
        }
    }

    func handleANCSAuthorizationUpdate(_ peripheral: CBPeripheral) {
#if os(iOS)
        emit("ancsAuthorizationChanged", body: [
            "deviceId": peripheral.identifier.uuidString,
            "authorized": peripheral.ancsAuthorized
        ])
#endif
    }

    /// CoreBluetooth only hands out a CBCentral once it subscribed.
    private func subscribedCentral(_ centralId: String) -> CBCentral? {
        subscribedCentrals.values.joined().first {
            $0.identifier.uuidString.caseInsensitiveCompare(centralId) == .orderedSame
        }
    }

    private func centralNotSubscribedError(_ centralId: String) -> NSError {
        NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Central not subscribed: \(centralId)"])
    }

    func getMaximumUpdateValueLength(centralId: String) throws -> Promise<Double> {
        try onBluetoothThread {
            let promise = Promise<Double>()
            if let central = subscribedCentral(centralId) {
                promise.resolve(withResult: Double(min(central.maximumUpdateValueLength, 512)))
            } else {
                promise.reject(withError: centralNotSubscribedError(centralId))
            }
            return promise
        }
    }

    func setDesiredConnectionLatency(centralId: String, latency: ConnectionLatency) throws -> Promise<Void> {
        try onBluetoothThread {
            let promise = Promise<Void>()
            guard let peripheralManager, let central = subscribedCentral(centralId) else {
                promise.reject(withError: centralNotSubscribedError(centralId))
                return promise
            }
            let nativeLatency: CBPeripheralManagerConnectionLatency
            switch latency {
            case .low: nativeLatency = .low
            case .medium: nativeLatency = .medium
            case .high: nativeLatency = .high
            }
            peripheralManager.setDesiredConnectionLatency(nativeLatency, for: central)
            promise.resolve(withResult: ())
            return promise
        }
    }

    func getConnectedDevices() throws -> Promise<[String]> {
        try onBluetoothThread {
            let promise = Promise<[String]>()
            promise.resolve(withResult: Array(self.connectedPeripherals.keys))
            return promise
        }
    }

    func readRSSI(deviceId: String) throws -> Promise<Double> {
        try onBluetoothThread {
            let promise = Promise<Double>()
            guard let peripheral = self.connectedPeripherals[deviceId] else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
                return promise
            }

            enqueueGattOperation(
                deviceId: deviceId,
                kind: "readRSSI",
                target: deviceId,
                start: { [weak self] in
                    self?.pendingRSSIPromises[deviceId] = promise
                    peripheral.readRSSI()
                    return true
                },
                reject: { [weak self] error in
                    self?.pendingRSSIPromises.removeValue(forKey: deviceId)
                    promise.reject(withError: error)
                }
            )
            return promise
        }
    }

    func requestMTU(deviceId: String, mtu: Double) throws -> Promise<Double> {
        try onBluetoothThread {
            // CoreBluetooth negotiates the ATT MTU itself and has no API to
            // request one. Report the MTU in effect (the write-without-response
            // payload limit plus the 3-byte ATT header).
            let promise = Promise<Double>()
            guard let peripheral = connectedPeripherals[deviceId] else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
                return promise
            }
            let effectiveMtu = peripheral.maximumWriteValueLength(for: .withoutResponse) + 3
            promise.resolve(withResult: Double(effectiveMtu))
            return promise
        }
    }

    func getMaximumWriteLength(deviceId: String, type: WriteLengthType) throws -> Promise<Double> {
        try onBluetoothThread {
            let promise = Promise<Double>()
            guard let peripheral = connectedPeripherals[deviceId] else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
                return promise
            }
            let writeType: CBCharacteristicWriteType = type == .withoutresponse ? .withoutResponse : .withResponse
            // A characteristic value is at most 512 bytes (ATT), even when
            // MTU - 3 is larger (MTU 517 gives 514).
            let length = min(peripheral.maximumWriteValueLength(for: writeType), Self.maxAttributeValueLength)
            promise.resolve(withResult: Double(length))
            return promise
        }
    }

    private func drainWritesWithoutResponse(deviceId: String, peripheral: CBPeripheral) {
        guard var queue = writeWithoutResponseQueues[deviceId], !queue.isEmpty else {
            writeWithoutResponseQueues.removeValue(forKey: deviceId)
            return
        }
        while !queue.isEmpty, peripheral.canSendWriteWithoutResponse {
            let write = queue.removeFirst()
            peripheral.writeValue(write.data, for: write.characteristic, type: .withoutResponse)
            write.promise.resolve(withResult: ())
        }
        writeWithoutResponseQueues[deviceId] = queue.isEmpty ? nil : queue
    }

    private func rejectWritesWithoutResponse(deviceId: String, error: Error) {
        writeWithoutResponseQueues.removeValue(forKey: deviceId)?.forEach {
            $0.promise.reject(withError: error)
        }
    }

    func handlePeripheralDidModifyServices(_ peripheral: CBPeripheral, invalidatedServices: [CBService]) {
        let deviceId = peripheral.identifier.uuidString
        let invalidatedUUIDs = invalidatedServices.map { $0.uuid.uuidString }
        peripheralCharacteristics.removeValue(forKey: deviceId)
        devicesNeedingServiceRediscovery.insert(deviceId)

        // Queued no-response writes may target characteristics that no
        // longer exist; fail them rather than writing to stale handles.
        let invalidated = Set(invalidatedUUIDs.map { $0.lowercased() })
        if var queue = writeWithoutResponseQueues[deviceId] {
            let error = NSError(domain: "MunimBluetooth", code: 410, userInfo: [NSLocalizedDescriptionKey: "Remote GATT services changed; rediscover services before writing"])
            queue.removeAll { write in
                let serviceUUID = write.characteristic.service?.uuid.uuidString.lowercased() ?? ""
                guard invalidated.contains(serviceUUID) else { return false }
                write.promise.reject(withError: error)
                return true
            }
            writeWithoutResponseQueues[deviceId] = queue.isEmpty ? nil : queue
        }

        NSLog("Bluetooth: services changed peripheral=%@ invalidated=%@", deviceId, invalidatedUUIDs.joined(separator: ","))
        emit("servicesChanged", body: [
            "deviceId": deviceId,
            "invalidatedServices": invalidatedUUIDs
        ])
    }

    func handlePeripheralIsReadyToSendWriteWithoutResponse(_ peripheral: CBPeripheral) {
        drainWritesWithoutResponse(deviceId: peripheral.identifier.uuidString, peripheral: peripheral)
    }

    func requestConnectionPriority(deviceId: String, priority: ConnectionPriority) throws -> Promise<Bool> {
        // CoreBluetooth chooses connection parameters itself and exposes no
        // way to influence them; report that nothing was applied.
        let promise = Promise<Bool>()
        promise.resolve(withResult: false)
        return promise
    }

    func setPreferredPhy(deviceId: String, txPhy: BluetoothPhy, rxPhy: BluetoothPhy, phyOption: BluetoothPhyOption) throws -> Promise<Void> {
        unsupportedPromise("setPreferredPhy is not exposed by CoreBluetooth on iOS")
    }

    func readPhy(deviceId: String) throws -> Promise<PhyStatus> {
        unsupportedPromise("readPhy is not exposed by CoreBluetooth on iOS")
    }

    func getBondState(deviceId: String) throws -> Promise<BondState> {
        let promise = Promise<BondState>()
        promise.resolve(withResult: .unsupported)
        return promise
    }

    func createBond(deviceId: String) throws -> Promise<BondState> {
        unsupportedPromise("Explicit bonding is handled by iOS and is not exposed through CoreBluetooth")
    }

    func getBondedDevices() throws -> Promise<[BondedDevice]> {
        // iOS keeps pairings private to the system.
        let promise = Promise<[BondedDevice]>()
        promise.resolve(withResult: [])
        return promise
    }

    func removeBond(deviceId: String) throws -> Promise<BondState> {
        unsupportedPromise("Removing bonds is not exposed by iOS public APIs")
    }

    func requestSubrateMode(deviceId: String, mode: SubrateMode) throws -> Promise<Void> {
        unsupportedPromise("Connection subrating is not exposed by CoreBluetooth; iOS manages connection parameters itself")
    }

    // MARK: - Link details (Android only)

    func getLinkStatus(deviceId: String, transport: LinkTransport) throws -> Promise<LinkStatus> {
        unsupportedPromise("Link encryption and bond details are not exposed by CoreBluetooth")
    }

    func cancelBond(deviceId: String) throws -> Promise<Void> {
        unsupportedPromise("Pairing is handled by iOS and is not exposed through CoreBluetooth")
    }

    func disconnectAcl(deviceId: String, transport: AclTransport) throws -> Promise<Void> {
        unsupportedPromise("iOS apps can only drop their own connection; use disconnect()")
    }

    func getAppearance(deviceId: String) throws -> Promise<Double> {
        unsupportedPromise("The GAP appearance is not exposed by CoreBluetooth")
    }

    // MARK: - Ranging

    func getRangingCapabilities() throws -> Promise<RangingCapabilities> {
        let promise = Promise<RangingCapabilities>()
        promise.resolve(withResult: RangingCapabilities(
            channelSounding: Self.isChannelSoundingSupported() ? .available : .unsupported,
            rssi: .unsupported,
            channelSoundingSecurityLevels: []
        ))
        return promise
    }

    func startRangingSession(deviceId: String, options: RangingOptions) throws -> Promise<Void> {
        if options.technology == .rssi {
            return unsupportedPromise("iOS has no RSSI ranging sessions; use readRSSI()")
        }
        if options.role == .responder {
            return unsupportedPromise("iOS only supports the initiator role")
        }
        return try startChannelSoundingSession(deviceId: deviceId)
    }

    func stopRangingSession(deviceId: String) throws -> Promise<Void> {
        try stopChannelSoundingSession(deviceId: deviceId)
    }

    // MARK: - Channel Sounding (iOS 27)

    /// CBCentralManager.supports(.channelSounding): N1-chip hardware in a
    /// region that allows Channel Sounding. Needs no manager instance, so it
    /// never triggers the Bluetooth permission prompt.
    private static func isChannelSoundingSupported() -> Bool {
#if compiler(>=6.4) && os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 27, *) {
            return CBCentralManager.supports(.channelSounding)
        }
#endif
        return false
    }

    private static var channelSoundingUnavailableMessage: String {
#if compiler(>=6.4) && os(iOS) && !targetEnvironment(macCatalyst)
        return "Bluetooth Channel Sounding requires iOS 27 or newer"
#else
        return "Bluetooth Channel Sounding requires iOS 27 and an app built with Xcode 27 or newer"
#endif
    }

    func startChannelSoundingSession(deviceId: String) throws -> Promise<Void> {
#if compiler(>=6.4) && os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 27, *) {
            return try onBluetoothThread {
                let promise = Promise<Void>()
                guard CBCentralManager.supports(.channelSounding) else {
                    promise.reject(withError: NSError(domain: "MunimBluetooth", code: 501, userInfo: [
                        NSLocalizedDescriptionKey: "Bluetooth Channel Sounding is not supported on this device or in this region"
                    ]))
                    return promise
                }
                guard let peripheral = connectedPeripherals[deviceId] else {
                    promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
                    return promise
                }
                peripheral.delegate = peripheralDelegateProxy
                peripheral.startChannelSoundingSession(CBChannelSoundingSessionConfiguration(role: .initiator))
                emit("rangingStarted", body: ["deviceId": deviceId, "technology": "channelSounding"])
                promise.resolve(withResult: ())
                return promise
            }
        }
#endif
        return unsupportedPromise(Self.channelSoundingUnavailableMessage)
    }

    func stopChannelSoundingSession(deviceId: String) throws -> Promise<Void> {
#if compiler(>=6.4) && os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 27, *) {
            return try onBluetoothThread {
                let promise = Promise<Void>()
                guard let peripheral = connectedPeripherals[deviceId] else {
                    promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
                    return promise
                }
                // Cancelling without an active session is a no-op; the end of
                // a real session is reported by channelSoundingCompleted.
                peripheral.cancelChannelSoundingSession()
                promise.resolve(withResult: ())
                return promise
            }
        }
#endif
        return unsupportedPromise(Self.channelSoundingUnavailableMessage)
    }

    func handleChannelSoundingResults(_ peripheral: CBPeripheral, distance: Double?, error: Error?) {
        var body: [String: Any] = ["deviceId": peripheral.identifier.uuidString]
        if let error {
            body["error"] = error.localizedDescription
            body["errorCode"] = (error as NSError).code
        } else if let distance {
            body["distance"] = distance
        }
        emit("channelSoundingResults", body: body)
        body["technology"] = "channelSounding"
        emit("rangingResults", body: body)
    }

    func handleChannelSoundingCompleted(_ peripheral: CBPeripheral, error: Error?) {
        var body: [String: Any] = ["deviceId": peripheral.identifier.uuidString]
        if let error {
            body["error"] = error.localizedDescription
            body["errorCode"] = (error as NSError).code
        }
        emit("channelSoundingCompleted", body: body)
        body["technology"] = "channelSounding"
        body["reason"] = error == nil ? "stopped" : "unknown"
        emit("rangingStopped", body: body)
    }

    func startExtendedAdvertising(options: ExtendedAdvertisingOptions) throws -> Promise<String> {
        unsupportedPromise("BLE extended advertising is not exposed by CoreBluetooth on iOS")
    }

    func stopExtendedAdvertising(advertisingId: String) throws {}

    func updateExtendedAdvertising(advertisingId: String, update: ExtendedAdvertisingUpdate) throws -> Promise<Void> {
        unsupportedPromise("BLE extended advertising is not exposed by CoreBluetooth on iOS")
    }

    func setExtendedAdvertisingEnabled(advertisingId: String, enabled: Bool, durationMs: Double, maxEvents: Double) throws -> Promise<Void> {
        unsupportedPromise("BLE extended advertising is not exposed by CoreBluetooth on iOS")
    }

    func setExtendedAdvertisingParameters(advertisingId: String, options: ExtendedAdvertisingOptions) throws -> Promise<Void> {
        unsupportedPromise("BLE extended advertising is not exposed by CoreBluetooth on iOS")
    }

    func setPeriodicAdvertisingEnabled(advertisingId: String, enabled: Bool) throws -> Promise<Void> {
        unsupportedPromise("Periodic advertising is not exposed by CoreBluetooth on iOS")
    }

    func publishL2CAPChannel(encryptionRequired: Bool?) throws -> Promise<L2CAPChannel> {
        settlePeripheralManager()
        return try onBluetoothThread {
            let promise = Promise<L2CAPChannel>()
            let peripheralManager = ensurePeripheralManager()
            guard peripheralManager.state == .poweredOn else {
                promise.reject(withError: notPoweredOnError(peripheralManager.state, code: 1))
                return promise
            }

            pendingL2CAPPublishPromises.append(promise)
            peripheralManager.publishL2CAPChannel(withEncryption: encryptionRequired ?? true)
            return promise
        }
    }

    func unpublishL2CAPChannel(psm: Double) throws {
        try onBluetoothThread {
            let psmValue = try validatedPSM(psm)
            peripheralManager?.unpublishL2CAPChannel(psmValue)
            publishedL2CAPPSMs.remove(psmValue)
        }
    }

    func openL2CAPChannel(deviceId: String, psm: Double, encryptionRequired: Bool?) throws -> Promise<L2CAPChannel> {
        try onBluetoothThread {
            // encryptionRequired is ignored on iOS — CoreBluetooth has no insecure L2CAP variant;
            let promise = Promise<L2CAPChannel>()
            guard let peripheral = connectedPeripherals[deviceId] else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Device not connected"]))
                return promise
            }

            let psmValue: CBL2CAPPSM
            do {
                psmValue = try validatedPSM(psm)
            } catch {
                promise.reject(withError: error)
                return promise
            }
            pendingL2CAPOpenPromises[deviceId] = promise
            pendingL2CAPOpenPSMs[deviceId] = psmValue
            scheduleOperationTimeout(key: "l2capOpen|\(deviceId.lowercased())", message: "L2CAP open timed out for \(deviceId)") { [weak self] in
                self?.pendingL2CAPOpenPSMs.removeValue(forKey: deviceId)
                self?.pendingL2CAPOpenPromises.removeValue(forKey: deviceId)?.reject(withError: NSError(
                    domain: "MunimBluetooth",
                    code: 408,
                    userInfo: [NSLocalizedDescriptionKey: "L2CAP open timed out for \(deviceId)"]
                ))
            }
            peripheral.openL2CAPChannel(psmValue)
            return promise
        }
    }

    func closeL2CAPChannel(channelId: String) throws {
        try onBluetoothThread {
            closeL2CAPChannelInternal(channelId: channelId, emitEvent: true)
        }
    }

    func sendL2CAPData(channelId: String, value: String) throws -> Promise<Void> {
        try onBluetoothThread {
            let promise = Promise<Void>()
            guard l2capChannels[channelId] != nil else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "L2CAP channel not open"]))
                return promise
            }
            guard let data = hexStringToData(value) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 2, userInfo: [NSLocalizedDescriptionKey: "Value must be a hex string"]))
                return promise
            }

            let bufferedBytes = l2capOutboundBufferedBytes[channelId] ?? 0
            guard bufferedBytes + data.count <= Self.maxL2CAPOutboundBufferBytes else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 3, userInfo: [NSLocalizedDescriptionKey: "L2CAP outbound buffer is full"]))
                return promise
            }

            l2capOutboundWrites[channelId, default: []].append(
                PendingL2CAPWrite(data: data, offset: 0, promise: promise)
            )
            l2capOutboundBufferedBytes[channelId] = bufferedBytes + data.count
            drainL2CAPOutbound(channelId: channelId)
            return promise
        }
    }

    private func drainL2CAPOutbound(channelId: String) {
        guard let channel = l2capChannels[channelId] else {
            return
        }

        var writes = l2capOutboundWrites[channelId] ?? []
        while !writes.isEmpty, channel.outputStream.hasSpaceAvailable {
            var write = writes[0]
            let remaining = write.data.count - write.offset
            let written = write.data.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) -> Int in
                guard let baseAddress = buffer.baseAddress else { return 0 }
                return channel.outputStream.write(
                    baseAddress.advanced(by: write.offset).assumingMemoryBound(to: UInt8.self),
                    maxLength: remaining
                )
            }

            if written < 0 {
                l2capOutboundWrites[channelId] = writes
                closeL2CAPChannelInternal(channelId: channelId, emitEvent: true)
                return
            }
            if written == 0 {
                break
            }

            l2capOutboundBufferedBytes[channelId] = max((l2capOutboundBufferedBytes[channelId] ?? 0) - written, 0)
            write.offset += written
            if write.offset >= write.data.count {
                writes.removeFirst()
                write.promise.resolve(withResult: ())
            } else {
                writes[0] = write
            }
        }

        if writes.isEmpty {
            l2capOutboundWrites.removeValue(forKey: channelId)
            l2capOutboundBufferedBytes.removeValue(forKey: channelId)
        } else {
            l2capOutboundWrites[channelId] = writes
        }
    }

    func startClassicScan() throws {
        throw NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Classic Bluetooth is not available to iOS apps through public APIs"])
    }

    func stopClassicScan() throws {}

    func connectClassic(deviceId: String, serviceUUID: String?) throws -> Promise<Void> {
        unsupportedPromise("Classic Bluetooth is not available to iOS apps through public APIs")
    }

    func startClassicServer(serviceUUID: String?, serviceName: String?) throws -> Promise<Void> {
        unsupportedPromise("Classic Bluetooth is not available to iOS apps through public APIs")
    }

    func stopClassicServer(serviceUUID: String?) throws {}

    func disconnectClassic(deviceId: String) throws {}

    func writeClassic(deviceId: String, value: String) throws -> Promise<Void> {
        unsupportedPromise("Classic Bluetooth is not available to iOS apps through public APIs")
    }

    func startBackgroundSession(options: BackgroundSessionOptions) throws {
        settlePeripheralManager()
        settleCentralManager()
        try onBluetoothThread {
            isBackgroundSessionActive = true

            do {
                let advertisingOptions = AdvertisingOptions(
                    serviceUUIDs: options.serviceUUIDs,
                    localName: options.localName,
                    manufacturerData: nil,
                    manufacturerCompanyId: nil,
                    manufacturerDataEntries: nil,
                    advertisingData: nil
                )

                try startAdvertising(options: advertisingOptions)
                try startScan(
                    options: ScanOptions(
                        serviceUUIDs: options.serviceUUIDs,
                        allowDuplicates: options.allowDuplicates,
                        scanMode: options.scanMode,
                        rssiThreshold: nil,
                        namePrefix: nil,
                        deviceName: nil,
                        deviceAddress: nil,
                        manufacturerId: nil,
                        manufacturerData: nil,
                        manufacturerDataMask: nil,
                        reportDelayMs: nil,
                        callbackType: nil,
                        matchMode: nil,
                        legacy: nil,
                        phy: nil,
                        scanType: nil
                    )
                )
                emit("backgroundSessionStarted", body: [
                    "platform": "ios",
                    "serviceUUIDs": options.serviceUUIDs,
                    "localName": options.localName ?? NSNull()
                ])
            } catch {
                isBackgroundSessionActive = false
                emit("backgroundSessionStartFailed", body: [
                    "platform": "ios",
                    "error": error.localizedDescription
                ])
                throw error
            }
        }
    }

    func stopBackgroundSession() throws {
        try onBluetoothThread {
            isBackgroundSessionActive = false
            try stopScan()
            try stopAdvertising()
            emit("backgroundSessionStopped", body: ["platform": "ios"])
        }
    }

    func requestLocalNetworkPermission(timeoutMs: Double?) throws -> Promise<LocalNetworkPermissionState> {
        let timeout = timeoutMs ?? 30_000
        guard timeout.isFinite, timeout >= 1_000, timeout <= 120_000 else {
            throw NSError(domain: "MunimBluetooth", code: 1005, userInfo: [NSLocalizedDescriptionKey: "timeoutMs must be between 1000 and 120000"])
        }
        let promise = Promise<LocalNetworkPermissionState>()
        LocalNetworkPermissionProbe().run(timeout: timeout / 1_000) { state in
            promise.resolve(withResult: state)
        }
        return promise
    }

    func startMultipeerSession(options: MultipeerSessionOptions) throws {
        try onBluetoothThread {
            do {
                let serviceType = try validateMultipeerServiceType(options.serviceType)
                stopMultipeerSessionInternal(emitEvent: false)

                let peerID = MCPeerID(displayName: normalizedMultipeerDisplayName(options.displayName))
                let session = MCSession(
                    peer: peerID,
                    securityIdentity: nil,
                    encryptionPreference: multipeerEncryptionPreference(options.encryptionPreference)
                )
                session.delegate = multipeerSessionDelegateProxy

                multipeerPeerID = peerID
                multipeerSession = session
                multipeerServiceType = serviceType
                multipeerAutoInvite = options.autoInvite ?? false
                multipeerAutoAcceptInvitations = options.autoAcceptInvitations ?? false
                multipeerInviteTimeout = TimeInterval(max(1, options.inviteTimeout ?? 30))
                multipeerLocalRuntimePeerId = UUID().uuidString

                let advertiser = MCNearbyServiceAdvertiser(
                    peer: peerID,
                    discoveryInfo: multipeerDiscoveryInfoDictionary(options.discoveryInfo),
                    serviceType: serviceType
                )
                advertiser.delegate = multipeerAdvertiserDelegateProxy
                multipeerAdvertiser = advertiser

                let browser = MCNearbyServiceBrowser(peer: peerID, serviceType: serviceType)
                browser.delegate = multipeerBrowserDelegateProxy
                multipeerBrowser = browser

                advertiser.startAdvertisingPeer()
                browser.startBrowsingForPeers()

                NSLog("[MunimBluetooth] Multipeer started service=%@ peer=%@", serviceType, peerID.displayName)

                emit("multipeerStarted", body: [
                    "platform": "ios",
                    "serviceType": serviceType,
                    "peerId": multipeerLocalRuntimePeerId,
                    "displayName": peerID.displayName
                ])
            } catch {
                emit("multipeerStartFailed", body: [
                    "platform": "ios",
                    "error": error.localizedDescription
                ])
                throw error
            }
        }
    }

    func stopMultipeerSession() throws {
        try onBluetoothThread {
            stopMultipeerSessionInternal(emitEvent: true)
        }
    }

    func inviteMultipeerPeer(peerId: String) throws {
        try onBluetoothThread {
            guard let browser = multipeerBrowser,
                  let session = multipeerSession else {
                throw NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Multipeer session is not active"])
            }

            guard let peerID = multipeerPeersById[peerId] else {
                throw NSError(domain: "MunimBluetooth", code: 2, userInfo: [NSLocalizedDescriptionKey: "Multipeer peer not found"])
            }

            browser.invitePeer(peerID, to: session, withContext: nil, timeout: multipeerInviteTimeout)
        }
    }

    func acceptMultipeerInvitation(invitationId: String) throws {
        try respondToMultipeerInvitation(invitationId: invitationId, accept: true)
    }

    func rejectMultipeerInvitation(invitationId: String) throws {
        try respondToMultipeerInvitation(invitationId: invitationId, accept: false)
    }

    func getMultipeerPeers() throws -> Promise<[MultipeerPeer]> {
        try onBluetoothThread {
            let promise = Promise<[MultipeerPeer]>()
            let peers = multipeerPeersById.values.map { multipeerPeerPayload(for: $0) }
                .sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
            promise.resolve(withResult: peers)
            return promise
        }
    }

    func sendMultipeerMessage(value: String, peerIds: [String]?, reliable: Bool?) throws -> Promise<Void> {
        try onBluetoothThread {
            let promise = Promise<Void>()

            guard let session = multipeerSession else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Multipeer session is not active"]))
                return promise
            }

            guard let data = hexStringToData(value) else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 2, userInfo: [NSLocalizedDescriptionKey: "Value must be a hex string"]))
                return promise
            }

            let targetPeers: [MCPeerID]
            if let peerIds = peerIds, !peerIds.isEmpty {
                let requestedPeers = peerIds.compactMap { multipeerPeersById[$0] }
                targetPeers = session.connectedPeers.filter { requestedPeers.contains($0) }
            } else {
                targetPeers = session.connectedPeers
            }

            guard !targetPeers.isEmpty else {
                promise.reject(withError: NSError(domain: "MunimBluetooth", code: 3, userInfo: [NSLocalizedDescriptionKey: "No connected Multipeer peers to send to"]))
                return promise
            }

            do {
                try session.send(data, toPeers: targetPeers, with: (reliable ?? true) ? .reliable : .unreliable)
                promise.resolve(withResult: ())
            } catch {
                promise.reject(withError: error)
            }

            return promise
        }
    }

    func addListener(eventName: String) throws {
        // Event management
    }

    func removeListeners(count: Double) throws {
        // Event management
    }

    // MARK: - Threading

    private var isOnBluetoothQueue: Bool {
        DispatchQueue.getSpecific(key: Self.bleQueueKey) == bleQueueToken
    }

    /// Nitro invokes the public methods on the JS thread while CoreBluetooth
    /// delivers delegate callbacks on `bleQueue`. Running method bodies on
    /// that same serial queue keeps the bookkeeping single-threaded. Nothing
    /// on `bleQueue` ever waits on the JS or main thread, so a synchronous hop
    /// cannot deadlock (unlike the previous `DispatchQueue.main.sync`, which
    /// could stall whenever main was itself waiting on the JS thread).
    private func onBluetoothThread<T>(_ body: () throws -> T) throws -> T {
        if isOnBluetoothQueue {
            return try body()
        }
        return try bleQueue.sync { try body() }
    }

    /// Runs `completion` on `bleQueue` once `condition` holds or `timeout`
    /// elapses. Must be called on `bleQueue`.
    private func whenReady(
        timeout: TimeInterval,
        condition: @escaping () -> Bool,
        completion: @escaping () -> Void
    ) {
        if condition() {
            completion()
            return
        }
        let deadline = Date().addingTimeInterval(timeout)
        func poll() {
            bleQueue.asyncAfter(deadline: .now() + 0.05) {
                if condition() || Date() >= deadline {
                    completion()
                } else {
                    poll()
                }
            }
        }
        poll()
    }

    /// A freshly created manager reports `.unknown` for a few milliseconds
    /// even when permission is already granted. Synchronous entry points
    /// (startScan, startAdvertising, ...) give it a short grace period from
    /// the calling thread, never from `bleQueue`, which must stay free to
    /// deliver the state update. With permission undetermined the system
    /// prompt is showing, so there is nothing worth waiting for.
    private func settleManager(_ state: @escaping () -> CBManagerState) {
        guard !isOnBluetoothQueue else { return }
        let deadline = Date().addingTimeInterval(Self.managerSettleTimeout)
        while true {
            let settled = bleQueue.sync {
                state() != .unknown || CBManager.authorization != .allowedAlways
            }
            if settled || Date() >= deadline {
                return
            }
            Thread.sleep(forTimeInterval: 0.02)
        }
    }

    private func settleCentralManager() {
        settleManager { [unowned self] in self.ensureCentralManager().state }
    }

    private func settlePeripheralManager() {
        settleManager { [unowned self] in self.ensurePeripheralManager().state }
    }

    private func notPoweredOnError(_ state: CBManagerState, code: Int = 2) -> NSError {
        let message: String
        if state == .unknown && CBManager.authorization == .notDetermined {
            message = "Bluetooth permission has not been granted yet. Call requestBluetoothPermission() first."
        } else {
            message = "Bluetooth is not powered on. Current state: \(adapterStateString(state))"
        }
        return NSError(domain: "MunimBluetooth", code: code, userInfo: [NSLocalizedDescriptionKey: message])
    }

    /// L2CAP PSMs are 16-bit; a JS number outside that range would trap in `UInt16(_:)`.
    private func validatedPSM(_ psm: Double) throws -> CBL2CAPPSM {
        guard psm.isFinite, psm >= 0, psm <= Double(UInt16.max), psm.rounded(.towardZero) == psm else {
            throw NSError(
                domain: "MunimBluetooth",
                code: 400,
                userInfo: [NSLocalizedDescriptionKey: "PSM must be an integer between 0 and 65535"]
            )
        }
        return CBL2CAPPSM(UInt16(psm))
    }

    /// Per-packet logging is compiled out of release builds: scan results and
    /// notifications can arrive hundreds of times per second.
    private func debugLog(_ message: @autoclosure () -> String) {
#if DEBUG
        NSLog("[MunimBluetooth] %@", message())
#endif
    }

    // MARK: - Helper Methods

    private func validateMultipeerServiceType(_ serviceType: String) throws -> String {
        let trimmed = serviceType.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowedCharacters = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyz0123456789-")

        guard !trimmed.isEmpty, trimmed.count <= 15 else {
            throw NSError(domain: "MunimBluetooth", code: 1001, userInfo: [NSLocalizedDescriptionKey: "Multipeer serviceType must be 1-15 characters"])
        }

        guard trimmed.unicodeScalars.allSatisfy({ allowedCharacters.contains($0) }),
              trimmed.first != "-",
              trimmed.last != "-" else {
            throw NSError(domain: "MunimBluetooth", code: 1002, userInfo: [NSLocalizedDescriptionKey: "Multipeer serviceType may contain only lowercase letters, numbers, and interior hyphens"])
        }

        return trimmed
    }

    private func normalizedMultipeerDisplayName(_ displayName: String?) -> String {
        var value = displayName?.trimmingCharacters(in: .whitespacesAndNewlines)
        if value?.isEmpty != false {
            value = ProcessInfo.processInfo.processName
        }

        var result = value ?? "Munim Peer"
        while result.utf8.count > 63 {
            result.removeLast()
        }

        return result.isEmpty ? "Munim Peer" : result
    }

    private func multipeerDiscoveryInfoDictionary(_ entries: [MultipeerDiscoveryInfoEntry]?) -> [String: String]? {
        guard let entries else {
            return nil
        }

        var dictionary: [String: String] = [:]
        for entry in entries {
            let key = entry.key.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !key.isEmpty else {
                continue
            }
            dictionary[key] = entry.value
        }

        return dictionary.isEmpty ? nil : dictionary
    }

    private func multipeerDiscoveryInfoEntries(_ dictionary: [String: String]?) -> [MultipeerDiscoveryInfoEntry]? {
        guard let dictionary, !dictionary.isEmpty else {
            return nil
        }

        return dictionary.keys.sorted().map { key in
            MultipeerDiscoveryInfoEntry(key: key, value: dictionary[key] ?? "")
        }
    }

    private func multipeerEncryptionPreference(_ preference: MultipeerEncryptionPreference?) -> MCEncryptionPreference {
        switch preference {
        case .some(.none):
            return .none
        case .some(.optional):
            return .optional
        case .some(.required), nil:
            return .required
        }
    }

    private func attributePermissions(
        for characteristic: GATTCharacteristic,
        properties: CBCharacteristicProperties
    ) throws -> CBAttributePermissions {
        let hasReadProperty = properties.contains(.read)
        let hasWriteProperty = properties.contains(.write) || properties.contains(.writeWithoutResponse)

        guard let configuredPermissions = characteristic.permissions else {
            var permissions: CBAttributePermissions = []
            if hasReadProperty {
                permissions.insert(.readable)
            }
            if hasWriteProperty {
                permissions.insert(.writeable)
            }
            return permissions
        }

        let readPermissions = configuredPermissions.filter {
            $0 == .read || $0 == .readencrypted || $0 == .readencryptedmitm
        }
        let writePermissions = configuredPermissions.filter {
            $0 == .write || $0 == .writeencrypted || $0 == .writeencryptedmitm
        }

        guard readPermissions.count == (hasReadProperty ? 1 : 0) else {
            throw NSError(
                domain: "MunimBluetooth",
                code: 4,
                userInfo: [NSLocalizedDescriptionKey: "Characteristic \(characteristic.uuid) must specify exactly one read permission when and only when it has the read property"]
            )
        }
        guard writePermissions.count == (hasWriteProperty ? 1 : 0) else {
            throw NSError(
                domain: "MunimBluetooth",
                code: 5,
                userInfo: [NSLocalizedDescriptionKey: "Characteristic \(characteristic.uuid) must specify exactly one write permission when and only when it has a write property"]
            )
        }

        if configuredPermissions.contains(.readencryptedmitm) ||
            configuredPermissions.contains(.writeencryptedmitm) {
            throw NSError(
                domain: "MunimBluetooth",
                code: 501,
                userInfo: [NSLocalizedDescriptionKey: "Authenticated-MITM GATT permissions are not exposed by CoreBluetooth; use encrypted permissions on iOS or handle this platform explicitly"]
            )
        }

        var permissions: CBAttributePermissions = []
        for permission in configuredPermissions {
            switch permission {
            case .read:
                permissions.insert(.readable)
            case .write:
                permissions.insert(.writeable)
            case .readencrypted:
                permissions.insert(.readEncryptionRequired)
            case .writeencrypted:
                permissions.insert(.writeEncryptionRequired)
            case .readencryptedmitm, .writeencryptedmitm:
                break
            }
        }
        return permissions
    }

    private func multipeerPeerState(_ state: MCSessionState) -> MultipeerPeerState {
        switch state {
        case .connected:
            return .connected
        case .connecting:
            return .connecting
        case .notConnected:
            return .notconnected
        @unknown default:
            return .notconnected
        }
    }

    private func multipeerRuntimeId(for peerID: MCPeerID) -> String {
        if let id = multipeerPeerIds[peerID] {
            return id
        }

        let id = UUID().uuidString
        multipeerPeerIds[peerID] = id
        multipeerPeersById[id] = peerID
        if multipeerStatesById[id] == nil {
            multipeerStatesById[id] = .notconnected
        }
        return id
    }

    private func multipeerPeerPayload(for peerID: MCPeerID) -> MultipeerPeer {
        let id = multipeerRuntimeId(for: peerID)
        return MultipeerPeer(
            id: id,
            displayName: peerID.displayName,
            state: multipeerStatesById[id] ?? .notconnected,
            discoveryInfo: multipeerDiscoveryInfoById[id]
        )
    }

    private func multipeerPeerEventBody(for peerID: MCPeerID) -> [String: Any] {
        let peer = multipeerPeerPayload(for: peerID)
        var body: [String: Any] = [
            "id": peer.id,
            "displayName": peer.displayName,
            "state": peer.state.stringValue
        ]

        if let discoveryInfo = peer.discoveryInfo {
            body["discoveryInfo"] = discoveryInfo.map { ["key": $0.key, "value": $0.value] }
        }

        return body
    }

    private func stopMultipeerSessionInternal(emitEvent: Bool) {
        let wasActive = multipeerSession != nil || multipeerAdvertiser != nil || multipeerBrowser != nil

        multipeerBrowser?.stopBrowsingForPeers()
        multipeerBrowser?.delegate = nil
        multipeerBrowser = nil

        multipeerAdvertiser?.stopAdvertisingPeer()
        multipeerAdvertiser?.delegate = nil
        multipeerAdvertiser = nil

        multipeerSession?.disconnect()
        multipeerSession?.delegate = nil
        multipeerSession = nil

        let pendingInvitations = Array(pendingMultipeerInvitations.values)
        pendingMultipeerInvitations.removeAll()
        pendingInvitations.forEach { $0.invitationHandler(false, nil) }

        multipeerPeerID = nil
        multipeerServiceType = nil
        multipeerPeerIds.removeAll()
        multipeerPeersById.removeAll()
        multipeerDiscoveryInfoById.removeAll()
        multipeerStatesById.removeAll()

        if emitEvent && wasActive {
            emit("multipeerStopped", body: ["platform": "ios"])
        }
    }

    /// `CBUUID(string:)` raises an Objective-C exception (which Swift cannot
    /// catch) for anything that is not a 16/32-bit hex UUID or a full UUID, so
    /// strings coming from JS are checked first.
    private func makeCBUUID(_ value: String) throws -> CBUUID {
        let isShortForm = value.range(
            of: "^(0[xX])?[0-9A-Fa-f]{4}([0-9A-Fa-f]{4})?$",
            options: .regularExpression
        ) != nil
        guard isShortForm || UUID(uuidString: value) != nil else {
            throw NSError(
                domain: "MunimBluetooth",
                code: 3,
                userInfo: [NSLocalizedDescriptionKey: "Invalid Bluetooth UUID: '\(value)'. Use a 4 or 8 digit hex UUID or a full 128-bit UUID."]
            )
        }
        return CBUUID(string: value)
    }

    /// The Client Characteristic Configuration descriptor (0x2902) in any of
    /// the forms JS may pass it.
    private func isClientCharacteristicConfiguration(_ uuid: String) -> Bool {
        let normalized = uuid.lowercased()
        return normalized == "2902" || normalized == "00002902" ||
            normalized == "00002902-0000-1000-8000-00805f9b34fb"
    }

    private func hexStringToData(_ hex: String) -> Data? {
        MunimHex.decode(hex)
    }

    /// Returns the central manager, creating it on first use. Must be called
    /// on `bleQueue`. Creation shows the Bluetooth permission prompt when the
    /// user has not decided yet.
    @discardableResult
    private func ensureCentralManager() -> CBCentralManager {
        if let centralManager {
            return centralManager
        }
        let manager = CBCentralManager(
            delegate: centralManagerDelegateProxy,
            queue: bleQueue,
            options: coreBluetoothOptions(
                restoreIdentifier: centralRestoreIdentifier,
                requiredBackgroundMode: "bluetooth-central",
                optionKey: CBCentralManagerOptionRestoreIdentifierKey
            )
        )
        centralManager = manager
        return manager
    }

    /// Returns the peripheral manager, creating it on first use. Must be
    /// called on `bleQueue`.
    @discardableResult
    private func ensurePeripheralManager() -> CBPeripheralManager {
        if let peripheralManager {
            return peripheralManager
        }
        let manager = CBPeripheralManager(
            delegate: peripheralManagerDelegateProxy,
            queue: bleQueue,
            options: coreBluetoothOptions(
                restoreIdentifier: peripheralRestoreIdentifier,
                requiredBackgroundMode: "bluetooth-peripheral",
                optionKey: CBPeripheralManagerOptionRestoreIdentifierKey
            )
        )
        peripheralManager = manager
        return manager
    }

    private func coreBluetoothOptions(
        restoreIdentifier: String,
        requiredBackgroundMode: String,
        optionKey: String
    ) -> [String: Any]? {
        guard let backgroundModes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String],
              backgroundModes.contains(requiredBackgroundMode) else {
            return nil
        }

        return [optionKey: restoreIdentifier]
    }

    private func dataToHexString(_ data: Data) -> String {
        MunimHex.encode(data)
    }

    private func advertisingDataPayload(from advertisementData: [String: Any]) -> [String: Any] {
        var payload: [String: Any] = [:]

        if let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String {
            payload["completeLocalName"] = localName
        }

        if let serviceUUIDs = advertisementData[CBAdvertisementDataServiceUUIDsKey] as? [CBUUID] {
            let uuidStrings = serviceUUIDs.map { $0.uuidString }
            payload["serviceUUIDs"] = uuidStrings
            addServiceUUIDBuckets(uuidStrings, to: &payload)
        }

        if let overflowServiceUUIDs = advertisementData[CBAdvertisementDataOverflowServiceUUIDsKey] as? [CBUUID] {
            let uuidStrings = overflowServiceUUIDs.map { $0.uuidString }
            payload["overflowServiceUUIDs"] = uuidStrings
            addIncompleteServiceUUIDBuckets(uuidStrings, to: &payload)
        }

        if let solicitedServiceUUIDs = advertisementData[CBAdvertisementDataSolicitedServiceUUIDsKey] as? [CBUUID] {
            addSolicitedServiceUUIDBuckets(solicitedServiceUUIDs.map { $0.uuidString }, to: &payload)
        }

        if let serviceData = advertisementData[CBAdvertisementDataServiceDataKey] as? [CBUUID: Data] {
            let entries = serviceData.map { uuid, data in
                ["uuid": uuid.uuidString, "data": dataToHexString(data)]
            }.sorted { lhs, rhs in
                (lhs["uuid"] ?? "") < (rhs["uuid"] ?? "")
            }

            if !entries.isEmpty {
                payload["serviceData"] = entries
                addServiceDataBuckets(entries, to: &payload)
            }
        }

        if let manufacturerData = advertisementData[CBAdvertisementDataManufacturerDataKey] as? Data {
            payload["manufacturerData"] = dataToHexString(manufacturerData)

            if let entry = manufacturerDataEntry(from: manufacturerData) {
                payload["manufacturerDataEntries"] = [entry]
            }
        }

        if let txPowerLevel = advertisementData[CBAdvertisementDataTxPowerLevelKey] as? NSNumber {
            payload["txPowerLevel"] = txPowerLevel.doubleValue
        }

        if let isConnectable = advertisementData[CBAdvertisementDataIsConnectable] as? NSNumber {
            payload["isConnectable"] = isConnectable.boolValue
        }

        return payload
    }

    // CoreBluetooth prefixes the payload with the little-endian company identifier.
    private func manufacturerDataEntry(from manufacturerData: Data) -> [String: Any]? {
        guard manufacturerData.count >= 2 else { return nil }

        let bytes = [UInt8](manufacturerData)
        let companyId = UInt16(bytes[0]) | (UInt16(bytes[1]) << 8)

        return [
            "companyId": Int(companyId),
            "data": dataToHexString(Data(bytes.dropFirst(2)))
        ]
    }

    private func addServiceUUIDBuckets(_ uuidStrings: [String], to payload: inout [String: Any]) {
        addUUIDBuckets(
            uuidStrings,
            key16: "completeServiceUUIDs16",
            key32: "completeServiceUUIDs32",
            key128: "completeServiceUUIDs128",
            to: &payload
        )
    }

    private func addIncompleteServiceUUIDBuckets(_ uuidStrings: [String], to payload: inout [String: Any]) {
        addUUIDBuckets(
            uuidStrings,
            key16: "incompleteServiceUUIDs16",
            key32: "incompleteServiceUUIDs32",
            key128: "incompleteServiceUUIDs128",
            to: &payload
        )
    }

    private func addSolicitedServiceUUIDBuckets(_ uuidStrings: [String], to payload: inout [String: Any]) {
        addUUIDBuckets(
            uuidStrings,
            key16: "serviceSolicitationUUIDs16",
            key32: "serviceSolicitationUUIDs32",
            key128: "serviceSolicitationUUIDs128",
            to: &payload
        )
    }

    private func addUUIDBuckets(
        _ uuidStrings: [String],
        key16: String,
        key32: String,
        key128: String,
        to payload: inout [String: Any]
    ) {
        let uuid16 = uuidStrings.filter { uuidBitWidth($0) == 16 }
        let uuid32 = uuidStrings.filter { uuidBitWidth($0) == 32 }
        let uuid128 = uuidStrings.filter { uuidBitWidth($0) == 128 }

        if !uuid16.isEmpty {
            payload[key16] = uuid16
        }
        if !uuid32.isEmpty {
            payload[key32] = uuid32
        }
        if !uuid128.isEmpty {
            payload[key128] = uuid128
        }
    }

    private func addServiceDataBuckets(_ entries: [[String: String]], to payload: inout [String: Any]) {
        let serviceData16 = entries.filter { uuidBitWidth($0["uuid"] ?? "") == 16 }
        let serviceData32 = entries.filter { uuidBitWidth($0["uuid"] ?? "") == 32 }
        let serviceData128 = entries.filter { uuidBitWidth($0["uuid"] ?? "") == 128 }

        if !serviceData16.isEmpty {
            payload["serviceData16"] = serviceData16
        }
        if !serviceData32.isEmpty {
            payload["serviceData32"] = serviceData32
        }
        if !serviceData128.isEmpty {
            payload["serviceData128"] = serviceData128
        }
    }

    private func uuidBitWidth(_ uuidString: String) -> Int {
        switch uuidString.replacingOccurrences(of: "-", with: "").count {
        case 4:
            return 16
        case 8:
            return 32
        default:
            return 128
        }
    }

    private func processAdvertisingData(_ data: AdvertisingDataTypes, into advertisingData: inout [String: Any]) throws {
        if let localName = data.completeLocalName ?? data.shortenedLocalName {
            advertisingData[CBAdvertisementDataLocalNameKey] = localName
        }

        var serviceUUIDs: [String] = []
        serviceUUIDs.append(contentsOf: data.incompleteServiceUUIDs16 ?? [])
        serviceUUIDs.append(contentsOf: data.completeServiceUUIDs16 ?? [])
        serviceUUIDs.append(contentsOf: data.incompleteServiceUUIDs32 ?? [])
        serviceUUIDs.append(contentsOf: data.completeServiceUUIDs32 ?? [])
        serviceUUIDs.append(contentsOf: data.incompleteServiceUUIDs128 ?? [])
        serviceUUIDs.append(contentsOf: data.completeServiceUUIDs128 ?? [])

        if !serviceUUIDs.isEmpty {
            advertisingData[CBAdvertisementDataServiceUUIDsKey] = try serviceUUIDs.map { try makeCBUUID($0) }
        }
    }

    private func normalizeAdvertisingData(
        _ data: AdvertisingDataTypes?,
        serviceUUIDs: [String]?,
        localName: String?,
        manufacturerData: String? = nil,
        manufacturerCompanyId: Double? = nil,
        manufacturerDataEntries: [ManufacturerDataEntry]? = nil
    ) -> AdvertisingDataTypes {
        AdvertisingDataTypes(
            flags: nil,
            incompleteServiceUUIDs16: nil,
            completeServiceUUIDs16: data?.completeServiceUUIDs16,
            incompleteServiceUUIDs32: nil,
            completeServiceUUIDs32: data?.completeServiceUUIDs32,
            incompleteServiceUUIDs128: nil,
            completeServiceUUIDs128: serviceUUIDs ?? data?.completeServiceUUIDs128,
            shortenedLocalName: nil,
            completeLocalName: data?.completeLocalName ?? localName,
            txPowerLevel: nil,
            serviceSolicitationUUIDs16: nil,
            serviceSolicitationUUIDs128: nil,
            serviceData16: nil,
            serviceData32: nil,
            serviceData128: nil,
            appearance: nil,
            serviceSolicitationUUIDs32: nil,
            manufacturerData: data?.manufacturerData ?? manufacturerData,
            manufacturerCompanyId: data?.manufacturerCompanyId ?? manufacturerCompanyId,
            manufacturerDataEntries: data?.manufacturerDataEntries ?? manufacturerDataEntries
        )
    }

    private func makeMutableDescriptor(from descriptor: GATTDescriptor) throws -> CBMutableDescriptor? {
        let descriptorUUID = try makeCBUUID(descriptor.uuid)
        let normalizedUUID = descriptorUUID.uuidString.lowercased()
        let userDescriptionUUID = CBUUID(string: CBUUIDCharacteristicUserDescriptionString).uuidString.lowercased()
        let formatUUID = CBUUID(string: CBUUIDCharacteristicFormatString).uuidString.lowercased()

        if normalizedUUID == userDescriptionUUID {
            return CBMutableDescriptor(
                type: descriptorUUID,
                value: descriptorStringValue(descriptor.value) as NSString
            )
        }

        if normalizedUUID == formatUUID {
            return CBMutableDescriptor(
                type: descriptorUUID,
                value: descriptor.value.flatMap { hexStringToData($0) } as NSData?
            )
        }

        NSLog(
            "[MunimBluetooth] Skipping descriptor %@ on iOS. CoreBluetooth only supports local mutable user-description and characteristic-format descriptors.",
            descriptor.uuid
        )
        return nil
    }

    private func descriptorStringValue(_ value: String?) -> String {
        guard let value = value else {
            return ""
        }

        if let data = hexStringToData(value),
           let decoded = String(data: data, encoding: .utf8) {
            return decoded
        }

        return value
    }

    private func emit(_ eventName: String, body: [String: Any]) {
        MunimBluetoothEventEmitter.emitOrQueue(eventName, body: body)
    }

    private func characteristicKey(deviceId: String, serviceUUID: String, characteristicUUID: String) -> String {
        "\(deviceId.lowercased())|\(serviceUUID.lowercased())|\(characteristicUUID.lowercased())"
    }

    private func descriptorKey(deviceId: String, serviceUUID: String, characteristicUUID: String, descriptorUUID: String) -> String {
        "\(characteristicKey(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristicUUID))|\(descriptorUUID.lowercased())"
    }

    private func peripheralCharacteristicKey(serviceUUID: String, characteristicUUID: String) -> String {
        "\(serviceUUID.lowercased())|\(characteristicUUID.lowercased())"
    }

    private func peripheralCharacteristicKey(_ characteristic: CBCharacteristic) -> String {
        peripheralCharacteristicKey(
            serviceUUID: characteristic.service?.uuid.uuidString ?? "",
            characteristicUUID: characteristic.uuid.uuidString
        )
    }

    private func resolvePeripheral(deviceId: String) -> CBPeripheral? {
        if let uuid = UUID(uuidString: deviceId),
           let centralManager = centralManager {
            let peripherals = centralManager.retrievePeripherals(withIdentifiers: [uuid])
            if let peripheral = peripherals.first {
                discoveredPeripherals[deviceId] = peripheral
                return peripheral
            }
        }

        return discoveredPeripherals[deviceId]
    }

    private func scheduleConnectionTimeout(deviceId: String, peripheral: CBPeripheral, timeout: TimeInterval) {
        connectionTimeouts.removeValue(forKey: deviceId)?.cancel()

        let workItem = DispatchWorkItem { [weak self, weak peripheral] in
            guard let self = self,
                  let pendingPromise = self.pendingConnectionPromises.removeValue(forKey: deviceId) else {
                return
            }

            self.connectionTimeouts.removeValue(forKey: deviceId)
            if let peripheral = peripheral {
                self.centralManager?.cancelPeripheralConnection(peripheral)
            }
            self.connectedPeripherals.removeValue(forKey: deviceId)
            pendingPromise.reject(withError: NSError(
                domain: "MunimBluetooth",
                code: 408,
                userInfo: [NSLocalizedDescriptionKey: "Connection timed out for \(deviceId)"]
            ))
        }

        connectionTimeouts[deviceId] = workItem
        bleQueue.asyncAfter(deadline: .now() + timeout, execute: workItem)
    }

    private func scheduleOperationTimeout(key: String, message: String, onTimeout: @escaping () -> Void) {
        operationTimeouts.removeValue(forKey: key)?.cancel()

        let workItem = DispatchWorkItem { [weak self] in
            _ = message
            onTimeout()
            self?.operationTimeouts.removeValue(forKey: key)
        }

        operationTimeouts[key] = workItem
        bleQueue.asyncAfter(deadline: .now() + 15.0, execute: workItem)
    }

    private func cancelOperationTimeout(key: String) {
        operationTimeouts.removeValue(forKey: key)?.cancel()
    }

    private func cancelOperationTimeouts(for deviceId: String) {
        let normalizedDeviceId = deviceId.lowercased()
        for key in Array(operationTimeouts.keys) where key == "services|\(normalizedDeviceId)" ||
            key == "rssi|\(normalizedDeviceId)" ||
            key == "l2capOpen|\(normalizedDeviceId)" ||
            key.contains("|\(normalizedDeviceId)|") {
            operationTimeouts.removeValue(forKey: key)?.cancel()
        }
    }

    // MARK: - Serialized GATT Operation Queue

    private func enqueueGattOperation(
        deviceId: String,
        kind: String,
        target: String,
        start: @escaping () -> Bool,
        reject: @escaping (Error) -> Void
    ) {
        let operation = QueuedGattOperation(kind: kind, target: target, start: start, reject: reject)
        gattOperationQueues[deviceId, default: []].append(operation)
        startNextGattOperation(deviceId: deviceId)
    }

    private func startNextGattOperation(deviceId: String) {
        guard activeGattOperations[deviceId] == nil else {
            return
        }
        guard var queue = gattOperationQueues[deviceId], !queue.isEmpty else {
            gattOperationQueues.removeValue(forKey: deviceId)
            return
        }

        let operation = queue.removeFirst()
        gattOperationQueues[deviceId] = queue
        guard connectedPeripherals[deviceId] != nil else {
            operation.reject(NSError(
                domain: "MunimBluetooth",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Device not connected: \(deviceId)"]
            ))
            startNextGattOperation(deviceId: deviceId)
            return
        }

        operation.startedAt = Date()
        activeGattOperations[deviceId] = operation
        guard operation.start() else {
            activeGattOperations.removeValue(forKey: deviceId)
            let error = NSError(
                domain: "MunimBluetooth",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to start \(operation.kind) for \(operation.target)"]
            )
            operation.reject(error)
            emitGattOperationResult(deviceId: deviceId, operation: operation, error: error.localizedDescription)
            startNextGattOperation(deviceId: deviceId)
            return
        }

        gattOperationTimeouts.removeValue(forKey: deviceId)?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.timeoutGattOperation(deviceId: deviceId, expected: operation)
        }
        gattOperationTimeouts[deviceId] = workItem
        bleQueue.asyncAfter(deadline: .now() + Self.gattOperationTimeout, execute: workItem)
    }

    private func timeoutGattOperation(deviceId: String, expected: QueuedGattOperation) {
        guard activeGattOperations[deviceId] === expected else {
            return
        }
        gattOperationTimeouts.removeValue(forKey: deviceId)
        activeGattOperations.removeValue(forKey: deviceId)
        let error = NSError(
            domain: "MunimBluetooth",
            code: 408,
            userInfo: [NSLocalizedDescriptionKey: "\(expected.kind) timed out for \(expected.target)"]
        )
        expected.reject(error)
        emitGattOperationResult(deviceId: deviceId, operation: expected, error: error.localizedDescription)
        startNextGattOperation(deviceId: deviceId)
    }

    @discardableResult
    private func completeGattOperation(deviceId: String, kinds: Set<String>, target: String) -> Bool {
        guard let operation = activeGattOperations[deviceId],
              kinds.contains(operation.kind),
              operation.target == target else {
            return false
        }
        gattOperationTimeouts.removeValue(forKey: deviceId)?.cancel()
        activeGattOperations.removeValue(forKey: deviceId)
        emitGattOperationResult(deviceId: deviceId, operation: operation, error: nil)
        startNextGattOperation(deviceId: deviceId)
        return true
    }

    private func emitGattOperationResult(deviceId: String, operation: QueuedGattOperation, error: String?) {
        let durationMs = operation.startedAt.map { max(Date().timeIntervalSince($0) * 1_000, 0) } ?? 0
        emit("gattOperationCompleted", body: [
            "deviceId": deviceId,
            "operation": operation.kind,
            "target": operation.target,
            "durationMs": durationMs,
            "error": error ?? NSNull()
        ])
    }

    private func rejectGattOperationsForDevice(deviceId: String, error: Error) {
        gattOperationTimeouts.removeValue(forKey: deviceId)?.cancel()
        activeGattOperations.removeValue(forKey: deviceId)?.reject(error)
        gattOperationQueues.removeValue(forKey: deviceId)?.forEach { $0.reject(error) }
    }

    // MARK: - Peripheral Manual Request Handling

    private func attErrorCode(for status: PeripheralRequestStatus) -> CBATTError.Code {
        switch status {
        case .success:
            return .success
        case .invalidoffset:
            return .invalidOffset
        case .readnotpermitted:
            return .readNotPermitted
        case .writenotpermitted:
            return .writeNotPermitted
        case .requestnotsupported:
            return .requestNotSupported
        case .unlikelyerror:
            return .unlikelyError
        }
    }

    private func schedulePeripheralRequestTimeout(
        requestId: String,
        onTimeout: @escaping () -> Void
    ) -> DispatchWorkItem {
        let workItem = DispatchWorkItem { [weak self] in
            guard let self = self else {
                return
            }
            if self.pendingPeripheralReadRequests.removeValue(forKey: requestId) != nil ||
                self.pendingPeripheralWriteRequests.removeValue(forKey: requestId) != nil {
                onTimeout()
            }
        }
        bleQueue.asyncAfter(deadline: .now() + peripheralRequestTimeout, execute: workItem)
        return workItem
    }

    private func rejectAllPeripheralRequests() {
        let reads = pendingPeripheralReadRequests
        pendingPeripheralReadRequests.removeAll()
        for pending in reads.values {
            pending.timeout.cancel()
            peripheralManager?.respond(to: pending.request, withResult: .unlikelyError)
        }

        let writes = pendingPeripheralWriteRequests
        pendingPeripheralWriteRequests.removeAll()
        for pending in writes.values {
            pending.timeout.cancel()
            if let first = pending.requests.first {
                peripheralManager?.respond(to: first, withResult: .unlikelyError)
            }
        }
    }

    private func applyPeripheralWrite(request: CBATTRequest) {
        let key = peripheralCharacteristicKey(request.characteristic)
        let incomingValue = request.value ?? Data()
        var value = peripheralCharacteristicValues[key] ?? Data()

        if request.offset == 0 {
            value = incomingValue
        } else if request.offset >= value.count {
            value.append(incomingValue)
        } else {
            let replaceEnd = min(request.offset + incomingValue.count, value.count)
            value.replaceSubrange(request.offset..<replaceEnd, with: incomingValue)
        }
        peripheralCharacteristicValues[key] = value

        if let mutableCharacteristic = request.characteristic as? CBMutableCharacteristic,
           mutableCharacteristic.properties.contains(.notify) || mutableCharacteristic.properties.contains(.indicate) {
            sendValueToSubscribedCentrals(characteristic: mutableCharacteristic, value: value)
        }
    }

    /// Hands `value` to CoreBluetooth for the subscribed centrals, or queues
    /// it (in order) while CoreBluetooth's transmit queue is full. Returns
    /// false, without queueing, when the backlog is at its limit.
    @discardableResult
    private func sendValueToSubscribedCentrals(
        characteristic: CBMutableCharacteristic,
        value: Data,
        completion: (() -> Void)? = nil
    ) -> Bool {
        let key = peripheralCharacteristicKey(characteristic)
        let centrals = subscribedCentrals[key]
        if centrals?.isEmpty ?? true {
            // No known subscriber (or subscriptions not seen since a state
            // restoration): try once, but never queue: with nobody listening
            // CoreBluetooth would not report readiness to drain it.
            _ = peripheralManager?.updateValue(value, for: characteristic, onSubscribedCentrals: nil)
            completion?()
            return true
        }
        // Keep ordering: never jump ahead of values already waiting.
        if pendingSubscriberUpdates.isEmpty,
           peripheralManager?.updateValue(value, for: characteristic, onSubscribedCentrals: centrals) == true {
            completion?()
            return true
        }
        guard pendingSubscriberUpdates.count < Self.maxPendingSubscriberUpdates else {
            return false
        }
        pendingSubscriberUpdates.append(PendingSubscriberUpdate(
            characteristic: characteristic,
            value: value,
            centrals: centrals,
            completion: completion
        ))
        return true
    }

    /// Completes (without sending) every queued subscriber update.
    private func settlePendingSubscriberUpdates() {
        let updates = pendingSubscriberUpdates
        pendingSubscriberUpdates.removeAll()
        updates.forEach { $0.completion?() }
    }

    private func buildGATTServices(from services: [CBService]) -> [GATTService] {
        services.map { service in
            GATTService(
                uuid: service.uuid.uuidString,
                characteristics: (service.characteristics ?? []).map { characteristic in
                    GATTCharacteristic(
                        uuid: characteristic.uuid.uuidString,
                        properties: mapProperties(characteristic.properties),
                        permissions: nil,
                        value: characteristic.value.map { MunimHex.encode($0) },
                        descriptors: characteristic.descriptors?.map { descriptor in
                            GATTDescriptor(
                                uuid: descriptor.uuid.uuidString,
                                value: descriptor.value.flatMap { descriptorValueToHex($0) },
                                permissions: nil
                            )
                        }
                    )
                },
                includedServices: service.includedServices?.map { $0.uuid.uuidString }
            )
        }
    }

    private func servicePayload(_ services: [GATTService]) -> [[String: Any]] {
        services.map { service -> [String: Any] in
            let characteristicPayloads: [[String: Any]] = service.characteristics.map { characteristic in
                let descriptorPayloads: [[String: Any]] = (characteristic.descriptors ?? []).map { descriptor in
                    var descriptorPayload: [String: Any] = ["uuid": descriptor.uuid]
                    descriptorPayload["value"] = descriptor.value ?? NSNull()
                    descriptorPayload["permissions"] = descriptor.permissions ?? NSNull()
                    return descriptorPayload
                }

                var characteristicPayload: [String: Any] = [
                    "uuid": characteristic.uuid,
                    "properties": characteristic.properties,
                    "descriptors": descriptorPayloads
                ]
                characteristicPayload["value"] = characteristic.value ?? NSNull()
                return characteristicPayload
            }

            return [
                "uuid": service.uuid,
                "characteristics": characteristicPayloads,
                "includedServices": service.includedServices ?? []
            ]
        }
    }

    private func completeServiceDiscoveryStep(peripheral: CBPeripheral, deviceId: String) {
        guard let remaining = pendingCharacteristicDiscoveryCounts[deviceId] else {
            return
        }

        let nextRemaining = max(remaining - 1, 0)
        if nextRemaining > 0 {
            pendingCharacteristicDiscoveryCounts[deviceId] = nextRemaining
            return
        }

        pendingCharacteristicDiscoveryCounts.removeValue(forKey: deviceId)
        devicesNeedingServiceRediscovery.remove(deviceId)
        let promise = pendingServiceDiscoveryPromises.removeValue(forKey: deviceId)
        completeGattOperation(deviceId: deviceId, kinds: ["discoverServices"], target: deviceId)
        let services = buildGATTServices(from: peripheral.services ?? [])
        promise?.resolve(withResult: services)
        emit("servicesDiscovered", body: [
            "deviceId": deviceId,
            "services": servicePayload(services)
        ])
    }

    private func mapProperties(_ properties: CBCharacteristicProperties) -> [String] {
        var result: [String] = []
        if properties.contains(.read) {
            result.append("read")
        }
        if properties.contains(.write) {
            result.append("write")
        }
        if properties.contains(.writeWithoutResponse) {
            result.append("writeWithoutResponse")
        }
        if properties.contains(.notify) {
            result.append("notify")
        }
        if properties.contains(.indicate) {
            result.append("indicate")
        }
        return result
    }

    private func findCharacteristic(deviceId: String, serviceUUID: String, characteristicUUID: String) -> CBCharacteristic? {
        guard let peripheral = connectedPeripherals[deviceId],
              let services = peripheral.services else {
            return nil
        }

        let matchingService = services.first {
            $0.uuid.uuidString.caseInsensitiveCompare(serviceUUID) == .orderedSame
        }
        let matchingCharacteristic = matchingService?.characteristics?.first {
            $0.uuid.uuidString.caseInsensitiveCompare(characteristicUUID) == .orderedSame
        }
        return matchingCharacteristic
    }

    private func findDescriptor(characteristic: CBCharacteristic, descriptorUUID: String) -> CBDescriptor? {
        characteristic.descriptors?.first {
            $0.uuid.uuidString.caseInsensitiveCompare(descriptorUUID) == .orderedSame
        }
    }

    private func findLocalMutableCharacteristic(serviceUUID: String, characteristicUUID: String) -> CBMutableCharacteristic? {
        let matchingService = peripheralServices.first {
            $0.uuid.uuidString.caseInsensitiveCompare(serviceUUID) == .orderedSame
        }
        return matchingService?.characteristics?.compactMap { $0 as? CBMutableCharacteristic }.first {
            $0.uuid.uuidString.caseInsensitiveCompare(characteristicUUID) == .orderedSame
        }
    }

    private func descriptorValueToHex(_ value: Any) -> String? {
        if let data = value as? Data {
            return MunimHex.encode(data)
        }
        if let string = value as? String {
            return string.data(using: .utf8).map { MunimHex.encode($0) }
        }
        if let number = value as? NSNumber {
            return String(format: "%02x", number.uint8Value)
        }
        return nil
    }

    private func dataToHex(_ data: Data) -> String {
        MunimHex.encode(data)
    }

    private func registerL2CAPChannel(
        _ channel: CBL2CAPChannel,
        deviceId: String?,
        inbound: Bool = false
    ) -> L2CAPChannel {
        let channelId = UUID().uuidString
        l2capChannels[channelId] = channel
        if inbound {
            inboundL2CAPChannelIds.insert(channelId)
        }
        l2capInputStreamIds[ObjectIdentifier(channel.inputStream)] = channelId
        l2capOutputStreamIds[ObjectIdentifier(channel.outputStream)] = channelId

        // Deliver stream events on bleQueue (there is no run loop to schedule
        // on); NSStream is toll-free bridged to CFReadStream/CFWriteStream.
        channel.inputStream.delegate = l2capStreamDelegateProxy
        CFReadStreamSetDispatchQueue(unsafeBitCast(channel.inputStream, to: CFReadStream.self), bleQueue)
        channel.inputStream.open()
        channel.outputStream.delegate = l2capStreamDelegateProxy
        CFWriteStreamSetDispatchQueue(unsafeBitCast(channel.outputStream, to: CFWriteStream.self), bleQueue)
        channel.outputStream.open()

        let l2capChannel = L2CAPChannel(id: channelId, psm: Double(channel.psm), deviceId: deviceId)
        emit("l2capChannelOpened", body: [
            "channelId": channelId,
            "psm": Double(channel.psm),
            "deviceId": deviceId ?? NSNull()
        ])
        return l2capChannel
    }

    private func closeL2CAPChannelInternal(channelId: String, emitEvent: Bool) {
        guard let channel = l2capChannels.removeValue(forKey: channelId) else {
            return
        }

        inboundL2CAPChannelIds.remove(channelId)
        l2capInputStreamIds.removeValue(forKey: ObjectIdentifier(channel.inputStream))
        l2capOutputStreamIds.removeValue(forKey: ObjectIdentifier(channel.outputStream))
        channel.inputStream.delegate = nil
        CFReadStreamSetDispatchQueue(unsafeBitCast(channel.inputStream, to: CFReadStream.self), nil)
        channel.inputStream.close()
        channel.outputStream.delegate = nil
        CFWriteStreamSetDispatchQueue(unsafeBitCast(channel.outputStream, to: CFWriteStream.self), nil)
        channel.outputStream.close()

        let failedWrites = l2capOutboundWrites.removeValue(forKey: channelId) ?? []
        l2capOutboundBufferedBytes.removeValue(forKey: channelId)
        if !failedWrites.isEmpty {
            let error = NSError(
                domain: "MunimBluetooth",
                code: 4,
                userInfo: [NSLocalizedDescriptionKey: "L2CAP channel closed before write completed"]
            )
            failedWrites.forEach { $0.promise.reject(withError: error) }
        }

        if emitEvent {
            emit("l2capChannelClosed", body: [
                "channelId": channelId,
                "psm": Double(channel.psm),
                "deviceId": channel.peer.identifier.uuidString
            ])
        }
    }

    private func closeL2CAPChannels(for deviceId: String) {
        let channelIds = l2capChannels.compactMap { entry -> String? in
            entry.value.peer.identifier.uuidString == deviceId ? entry.key : nil
        }
        for channelId in channelIds {
            closeL2CAPChannelInternal(channelId: channelId, emitEvent: true)
        }
    }

    func handleL2CAPStream(_ aStream: Stream, eventCode: Stream.Event) {
        if let outputChannelId = l2capOutputStreamIds[ObjectIdentifier(aStream)] {
            switch eventCode {
            case .hasSpaceAvailable:
                drainL2CAPOutbound(channelId: outputChannelId)
            case .endEncountered, .errorOccurred:
                closeL2CAPChannelInternal(channelId: outputChannelId, emitEvent: true)
            default:
                break
            }
            return
        }

        guard let channelId = l2capInputStreamIds[ObjectIdentifier(aStream)] else {
            return
        }

        switch eventCode {
        case .hasBytesAvailable:
            guard let inputStream = aStream as? InputStream,
                  let channel = l2capChannels[channelId] else {
                return
            }
            var buffer = [UInt8](repeating: 0, count: 4096)
            while inputStream.hasBytesAvailable {
                let count = inputStream.read(&buffer, maxLength: buffer.count)
                if count > 0 {
                    let data = Data(buffer.prefix(count))
                    emit("l2capDataReceived", body: [
                        "channelId": channelId,
                        "psm": Double(channel.psm),
                        "deviceId": channel.peer.identifier.uuidString,
                        "value": dataToHex(data)
                    ])
                } else if count < 0 {
                    closeL2CAPChannelInternal(channelId: channelId, emitEvent: true)
                    break
                } else {
                    break
                }
            }

        case .endEncountered, .errorOccurred:
            closeL2CAPChannelInternal(channelId: channelId, emitEvent: true)

        default:
            break
        }
    }

    func handleMultipeerFoundPeer(_ peerID: MCPeerID, discoveryInfo: [String: String]?) {
        guard isOnBluetoothQueue else {
            bleQueue.async { [weak self] in
                self?.handleMultipeerFoundPeer(peerID, discoveryInfo: discoveryInfo)
            }
            return
        }

        if let localPeerID = multipeerPeerID, peerID == localPeerID {
            return
        }

        let peerId = multipeerRuntimeId(for: peerID)
        multipeerDiscoveryInfoById[peerId] = multipeerDiscoveryInfoEntries(discoveryInfo)
        if multipeerStatesById[peerId] == nil {
            multipeerStatesById[peerId] = .notconnected
        }

        emit("multipeerPeerFound", body: multipeerPeerEventBody(for: peerID))

        if multipeerAutoInvite,
           multipeerStatesById[peerId] != .connected,
           let browser = multipeerBrowser,
           let session = multipeerSession {
            NSLog("[MunimBluetooth] Multipeer inviting peer=%@ id=%@", peerID.displayName, peerId)
            browser.invitePeer(peerID, to: session, withContext: nil, timeout: multipeerInviteTimeout)
        }
    }

    func handleMultipeerLostPeer(_ peerID: MCPeerID) {
        guard isOnBluetoothQueue else {
            bleQueue.async { [weak self] in
                self?.handleMultipeerLostPeer(peerID)
            }
            return
        }

        guard let peerId = multipeerPeerIds[peerID] else {
            return
        }

        emit("multipeerPeerLost", body: ["peerId": peerId])

        if multipeerStatesById[peerId] != .connected {
            multipeerPeerIds.removeValue(forKey: peerID)
            multipeerPeersById.removeValue(forKey: peerId)
            multipeerDiscoveryInfoById.removeValue(forKey: peerId)
            multipeerStatesById.removeValue(forKey: peerId)
        }
    }

    func handleMultipeerInvitation(fromPeer peerID: MCPeerID, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        guard isOnBluetoothQueue else {
            bleQueue.async { [weak self] in
                self?.handleMultipeerInvitation(fromPeer: peerID, invitationHandler: invitationHandler)
            }
            return
        }

        let peerId = multipeerRuntimeId(for: peerID)
        emit("multipeerPeerFound", body: multipeerPeerEventBody(for: peerID))

        if multipeerAutoAcceptInvitations {
            invitationHandler(true, multipeerSession)
            return
        }

        if pendingMultipeerInvitations.count >= Self.maxPendingMultipeerInvitations,
           let oldestInvitationId = pendingMultipeerInvitations.min(by: {
               $0.value.expiresAt < $1.value.expiresAt
           })?.key,
           let oldestInvitation = pendingMultipeerInvitations.removeValue(forKey: oldestInvitationId) {
            oldestInvitation.invitationHandler(false, nil)
        }

        let invitationId = UUID().uuidString
        let ttl = min(max(multipeerInviteTimeout, 1), Self.maxMultipeerInvitationTTL)
        let expiresAt = Date().addingTimeInterval(ttl)
        pendingMultipeerInvitations[invitationId] = PendingMultipeerInvitation(
            peerID: peerID,
            invitationHandler: invitationHandler,
            expiresAt: expiresAt
        )
        emit("multipeerInvitationReceived", body: [
            "invitationId": invitationId,
            "peerId": peerId,
            "displayName": peerID.displayName,
            "expiresAt": expiresAt.timeIntervalSince1970 * 1_000
        ])

        bleQueue.asyncAfter(deadline: .now() + ttl) { [weak self] in
            guard let invitation = self?.pendingMultipeerInvitations.removeValue(forKey: invitationId) else {
                return
            }
            invitation.invitationHandler(false, nil)
        }
    }

    func handleMultipeerStateChanged(peerID: MCPeerID, state: MCSessionState) {
        guard isOnBluetoothQueue else {
            bleQueue.async { [weak self] in
                self?.handleMultipeerStateChanged(peerID: peerID, state: state)
            }
            return
        }

        let peerId = multipeerRuntimeId(for: peerID)
        multipeerStatesById[peerId] = multipeerPeerState(state)
        NSLog("[MunimBluetooth] Multipeer peer=%@ state=%@", peerID.displayName, multipeerPeerState(state).stringValue)
        emit("multipeerPeerStateChanged", body: multipeerPeerEventBody(for: peerID))
    }

    func handleMultipeerReceivedData(_ data: Data, fromPeer peerID: MCPeerID) {
        guard isOnBluetoothQueue else {
            bleQueue.async { [weak self] in
                self?.handleMultipeerReceivedData(data, fromPeer: peerID)
            }
            return
        }

        emit("multipeerMessageReceived", body: [
            "peerId": multipeerRuntimeId(for: peerID),
            "displayName": peerID.displayName,
            "value": dataToHex(data)
        ])
        debugLog("Multipeer received \(data.count) bytes from peer=\(peerID.displayName)")
    }

    func handleMultipeerStartFailed(error: Error) {
        guard isOnBluetoothQueue else {
            bleQueue.async { [weak self] in
                self?.handleMultipeerStartFailed(error: error)
            }
            return
        }

        NSLog("[MunimBluetooth] Multipeer failed: %@", error.localizedDescription)
        emit("multipeerStartFailed", body: [
            "platform": "ios",
            "error": error.localizedDescription
        ])
        stopMultipeerSessionInternal(emitEvent: false)
    }

    private func unsupportedPromise<T>(_ message: String) -> Promise<T> {
        let promise = Promise<T>()
        promise.reject(withError: NSError(domain: "MunimBluetooth", code: 501, userInfo: [NSLocalizedDescriptionKey: message]))
        return promise
    }

    private func rejectPendingOperations(for deviceId: String, error: Error) {
        connectionTimeouts.removeValue(forKey: deviceId)?.cancel()
        cancelOperationTimeouts(for: deviceId)
        rejectGattOperationsForDevice(deviceId: deviceId, error: error)
        pendingConnectionPromises.removeValue(forKey: deviceId)?.reject(withError: error)
        pendingServiceDiscoveryPromises.removeValue(forKey: deviceId)?.reject(withError: error)
        pendingCharacteristicDiscoveryCounts.removeValue(forKey: deviceId)
        pendingRSSIPromises.removeValue(forKey: deviceId)?.reject(withError: error)
        rejectWritesWithoutResponse(deviceId: deviceId, error: error)
        devicesNeedingServiceRediscovery.remove(deviceId)

        let prefix = "\(deviceId.lowercased())|"
        for key in Array(pendingReadPromises.keys) where key.hasPrefix(prefix) {
            pendingReadPromises.removeValue(forKey: key)?.reject(withError: error)
        }
        for key in Array(pendingWritePromises.keys) where key.hasPrefix(prefix) {
            pendingWritePromises.removeValue(forKey: key)?.reject(withError: error)
        }
        for key in Array(pendingNotificationStatePromises.keys) where key.hasPrefix(prefix) {
            pendingNotificationStatePromises.removeValue(forKey: key)?.reject(withError: error)
        }
        for key in Array(pendingDescriptorReadPromises.keys) where key.hasPrefix(prefix) {
            pendingDescriptorReadPromises.removeValue(forKey: key)?.reject(withError: error)
        }
        for key in Array(pendingDescriptorWritePromises.keys) where key.hasPrefix(prefix) {
            pendingDescriptorWritePromises.removeValue(forKey: key)?.reject(withError: error)
            pendingDescriptorWriteValues.removeValue(forKey: key)
        }

        pendingL2CAPOpenPromises.removeValue(forKey: deviceId)?.reject(withError: error)
        pendingL2CAPOpenPSMs.removeValue(forKey: deviceId)
        closeL2CAPChannels(for: deviceId)
    }

    // MARK: - CoreBluetooth Delegate Forwarding

    func handlePeripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        // Peripheral-only apps never create the central manager, so report
        // adapter changes from here in that case (the central reports them
        // otherwise, to avoid duplicate events).
        guard centralManager == nil else { return }
        emit("adapterStateChanged", body: [
            "state": adapterStateString(peripheral.state),
            "authorization": adapterAuthorizationString()
        ])
    }

    func handlePeripheralManagerWillRestoreState(_ peripheral: CBPeripheralManager, state: [String: Any]) {
        isBackgroundSessionActive = true

        if let restoredServices = state[CBPeripheralManagerRestoredStateServicesKey] as? [CBMutableService] {
            peripheralServices = restoredServices
            for service in restoredServices {
                for characteristic in service.characteristics ?? [] {
                    guard let mutableCharacteristic = characteristic as? CBMutableCharacteristic,
                          let value = mutableCharacteristic.value else {
                        continue
                    }
                    peripheralCharacteristicValues[peripheralCharacteristicKey(mutableCharacteristic)] = value
                }
            }
        }

        let restoredServiceUUIDs = peripheralServices.map { $0.uuid.uuidString }
        emit("backgroundSessionRestored", body: [
            "platform": "ios",
            "role": "peripheral",
            "isAdvertising": peripheral.isAdvertising,
            "serviceUUIDs": restoredServiceUUIDs
        ])
    }

    func handlePeripheralManagerDidStartAdvertising(_ peripheral: CBPeripheralManager, error: Error?) {
        if let error = error {
            emit("advertisingStartFailed", body: ["error": error.localizedDescription])
            NSLog("Bluetooth: advertising failed - %@", error.localizedDescription)
        } else {
            emit("advertisingStarted", body: [:])
            NSLog("Bluetooth: advertising started")
        }
    }

    func handlePeripheralManagerDidAddService(_ peripheral: CBPeripheralManager, service: CBService, error: Error?) {
        if let error = error {
            NSLog("Bluetooth: didAdd service failed - %@", error.localizedDescription)
        } else {
            NSLog("Bluetooth: didAdd service succeeded")
        }
    }

    func handlePeripheralManagerDidReceiveRead(_ peripheral: CBPeripheralManager, request: CBATTRequest) {
        guard request.characteristic.properties.contains(.read) else {
            peripheral.respond(to: request, withResult: .readNotPermitted)
            return
        }

        let key = peripheralCharacteristicKey(request.characteristic)
        let value = peripheralCharacteristicValues[key] ?? Data()
        let requestId = UUID().uuidString

        if peripheralRequestMode == .automatic {
            guard request.offset <= value.count else {
                peripheral.respond(to: request, withResult: .invalidOffset)
                return
            }
            request.value = value.subdata(in: request.offset..<value.count)
            peripheral.respond(to: request, withResult: .success)
        } else {
            let timeout = schedulePeripheralRequestTimeout(requestId: requestId) { [weak peripheral] in
                peripheral?.respond(to: request, withResult: .unlikelyError)
            }
            pendingPeripheralReadRequests[requestId] = (request, timeout)
        }

        debugLog("peripheral read central=\(request.central.identifier.uuidString) characteristic=\(request.characteristic.uuid.uuidString) bytes=\(value.count)")
        emit("peripheralReadRequest", body: [
            "requestId": requestId,
            "centralId": request.central.identifier.uuidString,
            "serviceUUID": request.characteristic.service?.uuid.uuidString ?? "",
            "characteristicUUID": request.characteristic.uuid.uuidString,
            "value": dataToHexString(value),
            "offset": request.offset,
            "responseRequired": peripheralRequestMode == .manual
        ])
    }

    func handlePeripheralManagerDidReceiveWrite(_ peripheral: CBPeripheralManager, requests: [CBATTRequest]) {
        guard let first = requests.first else {
            return
        }

        for request in requests {
            let canWrite = request.characteristic.properties.contains(.write) ||
                request.characteristic.properties.contains(.writeWithoutResponse)
            guard canWrite else {
                peripheral.respond(to: first, withResult: .writeNotPermitted)
                return
            }
        }

        let requestId = UUID().uuidString
        // CoreBluetooth hands over prepared (long) writes as a multi-request batch.
        let preparedWrite = requests.count > 1

        if peripheralRequestMode == .automatic {
            for request in requests {
                let key = peripheralCharacteristicKey(request.characteristic)
                let value = peripheralCharacteristicValues[key] ?? Data()
                guard request.offset <= value.count else {
                    peripheral.respond(to: first, withResult: .invalidOffset)
                    return
                }
            }
            requests.forEach { applyPeripheralWrite(request: $0) }
            peripheral.respond(to: first, withResult: .success)
        } else {
            let timeout = schedulePeripheralRequestTimeout(requestId: requestId) { [weak peripheral] in
                peripheral?.respond(to: first, withResult: .unlikelyError)
            }
            pendingPeripheralWriteRequests[requestId] = (requests, timeout)
        }

        for request in requests {
            let incomingValue = request.value ?? Data()
            emit("peripheralWriteRequest", body: [
                "requestId": requestId,
                "centralId": request.central.identifier.uuidString,
                "serviceUUID": request.characteristic.service?.uuid.uuidString ?? "",
                "characteristicUUID": request.characteristic.uuid.uuidString,
                "value": dataToHexString(incomingValue),
                "offset": request.offset,
                "preparedWrite": preparedWrite,
                "responseRequired": peripheralRequestMode == .manual
            ])
            debugLog("peripheral write central=\(request.central.identifier.uuidString) characteristic=\(request.characteristic.uuid.uuidString) bytes=\(incomingValue.count)")
        }
    }

    func handlePeripheralManagerDidSubscribe(_ peripheral: CBPeripheralManager, central: CBCentral, characteristic: CBCharacteristic) {
        let key = peripheralCharacteristicKey(characteristic)
        var centrals = subscribedCentrals[key] ?? []
        if !centrals.contains(where: { $0.identifier == central.identifier }) {
            centrals.append(central)
        }
        subscribedCentrals[key] = centrals
        emit("peripheralSubscribed", body: [
            "centralId": central.identifier.uuidString,
            "serviceUUID": characteristic.service?.uuid.uuidString ?? "",
            "characteristicUUID": characteristic.uuid.uuidString
        ])
        NSLog(
            "Bluetooth: peripheral subscribed central=%@ characteristic=%@",
            central.identifier.uuidString,
            characteristic.uuid.uuidString
        )
    }

    func handlePeripheralManagerDidUnsubscribe(_ peripheral: CBPeripheralManager, central: CBCentral, characteristic: CBCharacteristic) {
        let key = peripheralCharacteristicKey(characteristic)
        subscribedCentrals[key] = subscribedCentrals[key]?.filter { $0.identifier != central.identifier }
        emit("peripheralUnsubscribed", body: [
            "centralId": central.identifier.uuidString,
            "serviceUUID": characteristic.service?.uuid.uuidString ?? "",
            "characteristicUUID": characteristic.uuid.uuidString
        ])
        NSLog(
            "Bluetooth: peripheral unsubscribed central=%@ characteristic=%@",
            central.identifier.uuidString,
            characteristic.uuid.uuidString
        )
    }

    func handlePeripheralManagerIsReadyToUpdateSubscribers(_ peripheral: CBPeripheralManager) {
        // Send in order until CoreBluetooth's queue is full again; whatever
        // is left (including the update that did not fit) stays queued. The
        // previous version kept only the failed update and silently dropped
        // everything queued behind it.
        var sentCount = 0
        for update in pendingSubscriberUpdates {
            guard peripheral.updateValue(update.value, for: update.characteristic, onSubscribedCentrals: update.centrals) else {
                break
            }
            sentCount += 1
        }
        guard sentCount > 0 else { return }
        let sent = pendingSubscriberUpdates.prefix(sentCount)
        pendingSubscriberUpdates.removeFirst(sentCount)
        sent.forEach { $0.completion?() }
    }

    func handlePeripheralManagerDidPublishL2CAPChannel(_ peripheral: CBPeripheralManager, psm: CBL2CAPPSM, error: Error?) {
        guard !pendingL2CAPPublishPromises.isEmpty else {
            return
        }

        let promise = pendingL2CAPPublishPromises.removeFirst()
        if let error = error {
            promise.reject(withError: error)
            emit("l2capChannelPublishFailed", body: [
                "psm": Double(psm),
                "error": error.localizedDescription
            ])
            return
        }

        publishedL2CAPPSMs.insert(psm)
        let channel = L2CAPChannel(id: "server:\(psm)", psm: Double(psm), deviceId: nil)
        promise.resolve(withResult: channel)
        emit("l2capChannelPublished", body: [
            "channelId": channel.id,
            "psm": Double(psm)
        ])
    }

    func handlePeripheralManagerDidUnpublishL2CAPChannel(_ peripheral: CBPeripheralManager, psm: CBL2CAPPSM, error: Error?) {
        publishedL2CAPPSMs.remove(psm)
        emit("l2capChannelUnpublished", body: [
            "psm": Double(psm),
            "error": error?.localizedDescription ?? NSNull()
        ])
    }

    func handlePeripheralManagerDidOpenL2CAPChannel(_ peripheral: CBPeripheralManager, channel: CBL2CAPChannel?, error: Error?) {
        if let error = error {
            emit("l2capChannelOpenFailed", body: ["error": error.localizedDescription])
            return
        }
        guard let channel = channel else {
            emit("l2capChannelOpenFailed", body: ["error": "No L2CAP channel was provided"])
            return
        }

        let peerId = channel.peer.identifier.uuidString
        let inboundForPeer = inboundL2CAPChannelIds.reduce(into: 0) { count, channelId in
            if l2capChannels[channelId]?.peer.identifier.uuidString == peerId {
                count += 1
            }
        }
        guard inboundL2CAPChannelIds.count < Self.maxInboundL2CAPChannels,
              inboundForPeer < Self.maxInboundL2CAPChannelsPerPeer else {
            channel.inputStream.close()
            channel.outputStream.close()
            emit("l2capChannelOpenFailed", body: [
                "deviceId": peerId,
                "error": "Inbound L2CAP channel limit exceeded"
            ])
            return
        }

        _ = registerL2CAPChannel(channel, deviceId: peerId, inbound: true)
    }

    func handleCentralManagerDidUpdateState(_ central: CBCentralManager) {
        NSLog("Bluetooth: central state updated - %ld", central.state.rawValue)
        if CBManager.authorization == .allowedAlways && peripheralManager == nil {
            // Permission was just granted: the peripheral manager can be
            // created without another prompt, so it is ready (not .unknown)
            // by the time the app calls startAdvertising()/setServices().
            ensurePeripheralManager()
        }
        emit("adapterStateChanged", body: [
            "state": adapterStateString(central.state),
            "authorization": adapterAuthorizationString()
        ])
    }

    private func adapterStateString(_ state: CBManagerState) -> String {
        switch state {
        case .poweredOn:
            return "poweredOn"
        case .poweredOff:
            return "poweredOff"
        case .resetting:
            return "resetting"
        case .unauthorized:
            return "unauthorized"
        case .unsupported:
            return "unsupported"
        case .unknown:
            return "unknown"
        @unknown default:
            return "unknown"
        }
    }

    private func adapterAuthorizationString() -> String {
        switch CBManager.authorization {
        case .allowedAlways:
            return "allowedAlways"
        case .denied:
            return "denied"
        case .restricted:
            return "restricted"
        case .notDetermined:
            return "notDetermined"
        @unknown default:
            return "unknown"
        }
    }

    func handleCentralManagerWillRestoreState(_ central: CBCentralManager, state: [String: Any]) {
        var restoredPeripheralIds: [String] = []

        if let restoredPeripherals = state[CBCentralManagerRestoredStatePeripheralsKey] as? [CBPeripheral] {
            for peripheral in restoredPeripherals {
                let deviceId = peripheral.identifier.uuidString
                peripheral.delegate = peripheralDelegateProxy
                discoveredPeripherals[deviceId] = peripheral
                restoredPeripheralIds.append(deviceId)

                if peripheral.state == .connected {
                    connectedPeripherals[deviceId] = peripheral
                }
            }
        }

        if let scanServices = state[CBCentralManagerRestoredStateScanServicesKey] as? [CBUUID] {
            scanOptions = ScanOptions(
                serviceUUIDs: scanServices.map { $0.uuidString },
                allowDuplicates: nil,
                scanMode: nil,
                rssiThreshold: nil,
                namePrefix: nil,
                deviceName: nil,
                deviceAddress: nil,
                manufacturerId: nil,
                manufacturerData: nil,
                manufacturerDataMask: nil,
                reportDelayMs: nil,
                callbackType: nil,
                matchMode: nil,
                legacy: nil,
                phy: nil,
                scanType: nil
            )
            isScanning = true
            isBackgroundSessionActive = true
        }

        isBackgroundSessionActive = true
        emit("backgroundSessionRestored", body: [
            "platform": "ios",
            "role": "central",
            "isScanning": isScanning,
            "serviceUUIDs": scanOptions?.serviceUUIDs ?? [],
            "deviceIds": restoredPeripheralIds
        ])
    }

    func handleCentralManagerDidDiscover(_ central: CBCentralManager, peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        // Apply in-process scan filters. RSSI 127 means "unavailable" and is not filtered.
        if let threshold = scanOptions?.rssiThreshold,
           RSSI.intValue != 127,
           RSSI.doubleValue < threshold {
            return
        }
        if let prefix = scanOptions?.namePrefix, !prefix.isEmpty {
            let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
            let matchesPrefix = peripheral.name?.hasPrefix(prefix) == true ||
                localName?.hasPrefix(prefix) == true
            guard matchesPrefix else {
                return
            }
        }

        if let expectedName = scanDeviceNameFilter {
            let localName = advertisementData[CBAdvertisementDataLocalNameKey] as? String
            guard peripheral.name == expectedName || localName == expectedName else {
                return
            }
        }
        guard matchesManufacturerFilter(advertisementData) else {
            return
        }

        let deviceId = peripheral.identifier.uuidString
        discoveredPeripherals[deviceId] = peripheral

        if let batcher = scanResultsBatcher {
            batcher.add(scanDevice(peripheral: peripheral, advertisementData: advertisementData, rssi: RSSI))
            let legacyNames = Self.deviceFoundEvents.filter { hasLegacyListeners($0) }
            if !legacyNames.isEmpty {
                emitDeviceFound(device: peripheral, advertisementData: advertisementData, rssi: RSSI, eventNames: legacyNames)
            }
        } else {
            emitDeviceFound(device: peripheral, advertisementData: advertisementData, rssi: RSSI)
        }

        debugLog("deviceFound \(deviceId)")
    }

    func handleCentralManagerDidConnect(_ central: CBCentralManager, peripheral: CBPeripheral) {
        let deviceId = peripheral.identifier.uuidString
        connectionTimeouts.removeValue(forKey: deviceId)?.cancel()
        connectedPeripherals[deviceId] = peripheral
        peripheral.delegate = peripheralDelegateProxy
        pendingConnectionPromises.removeValue(forKey: deviceId)?.resolve(withResult: ())
        emit("deviceConnected", body: ["deviceId": deviceId])
        emit("connectionStateChanged", body: [
            "deviceId": deviceId,
            "state": "connected"
        ])

        NSLog("Bluetooth: connected peripheral=%@", deviceId)
    }

    func handleCentralManagerDidDisconnectPeripheral(
        _ central: CBCentralManager,
        peripheral: CBPeripheral,
        error: Error?,
        isReconnecting: Bool = false
    ) {
        let deviceId = peripheral.identifier.uuidString
        connectedPeripherals.removeValue(forKey: deviceId)
        peripheralCharacteristics.removeValue(forKey: deviceId)
        connectionTimeouts.removeValue(forKey: deviceId)?.cancel()
        rejectPendingOperations(
            for: deviceId,
            error: error ?? NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Disconnected from \(deviceId)"])
        )
        let reason = error?.localizedDescription ?? "remoteOrLinkLoss"
        emit("deviceDisconnected", body: [
            "deviceId": deviceId,
            "reason": reason,
            "isReconnecting": isReconnecting
        ])
        emit("connectionStateChanged", body: [
            "deviceId": deviceId,
            "state": "disconnected",
            "reason": reason
        ])
        if isReconnecting {
            // CBConnectPeripheralOptionEnableAutoReconnect: the system is
            // already re-establishing the link; didConnect follows.
            emit("connectionStateChanged", body: [
                "deviceId": deviceId,
                "state": "connecting",
                "reason": "autoReconnect"
            ])
        }

        NSLog("Bluetooth: disconnected peripheral=%@", deviceId)
    }

    func handleCentralManagerDidFailToConnect(_ central: CBCentralManager, peripheral: CBPeripheral, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        connectionTimeouts.removeValue(forKey: deviceId)?.cancel()
        rejectPendingOperations(
            for: deviceId,
            error: error ?? NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to connect to \(deviceId)"])
        )
        emit("connectionStateChanged", body: [
            "deviceId": deviceId,
            "state": "disconnected",
            "reason": "connectionFailed"
        ])
        NSLog("Bluetooth: connection failed peripheral=%@", deviceId)
    }

    func handlePeripheralDidDiscoverServices(_ peripheral: CBPeripheral, error: Error?) {
        let deviceId = peripheral.identifier.uuidString

        if let error = error {
            let promise = pendingServiceDiscoveryPromises.removeValue(forKey: deviceId)
            pendingCharacteristicDiscoveryCounts.removeValue(forKey: deviceId)
            completeGattOperation(deviceId: deviceId, kinds: ["discoverServices"], target: deviceId)
            promise?.reject(withError: error)
            return
        }

        guard let services = peripheral.services, !services.isEmpty else {
            let promise = pendingServiceDiscoveryPromises.removeValue(forKey: deviceId)
            pendingCharacteristicDiscoveryCounts.removeValue(forKey: deviceId)
            completeGattOperation(deviceId: deviceId, kinds: ["discoverServices"], target: deviceId)
            promise?.resolve(withResult: [])
            return
        }

        pendingCharacteristicDiscoveryCounts[deviceId] = services.count * 2
        for service in services {
            peripheral.discoverIncludedServices(nil, for: service)
            peripheral.discoverCharacteristics(nil, for: service)
        }

        NSLog("Bluetooth: discovered %d service(s) for %@", services.count, deviceId)
    }

	    func handlePeripheralDidDiscoverCharacteristics(_ peripheral: CBPeripheral, service: CBService, error: Error?) {
        let deviceId = peripheral.identifier.uuidString

        if let error = error {
            let promise = pendingServiceDiscoveryPromises.removeValue(forKey: deviceId)
            pendingCharacteristicDiscoveryCounts.removeValue(forKey: deviceId)
            completeGattOperation(deviceId: deviceId, kinds: ["discoverServices"], target: deviceId)
            promise?.reject(withError: error)
            return
        }

        if peripheralCharacteristics[deviceId] == nil {
            peripheralCharacteristics[deviceId] = []
        }
        peripheralCharacteristics[deviceId]?.append(contentsOf: service.characteristics ?? [])
        completeServiceDiscoveryStep(peripheral: peripheral, deviceId: deviceId)

	        NSLog(
                "Bluetooth: discovered %d characteristic(s) for service %@",
                service.characteristics?.count ?? 0,
                service.uuid.uuidString
            )
	    }

    func handlePeripheralDidDiscoverIncludedServices(_ peripheral: CBPeripheral, service: CBService, error: Error?) {
        let deviceId = peripheral.identifier.uuidString

        if let error = error {
            let promise = pendingServiceDiscoveryPromises.removeValue(forKey: deviceId)
            pendingCharacteristicDiscoveryCounts.removeValue(forKey: deviceId)
            completeGattOperation(deviceId: deviceId, kinds: ["discoverServices"], target: deviceId)
            promise?.reject(withError: error)
            return
        }

        completeServiceDiscoveryStep(peripheral: peripheral, deviceId: deviceId)
    }

    func handlePeripheralDidDiscoverDescriptors(_ peripheral: CBPeripheral, characteristic: CBCharacteristic, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        let serviceUUID = characteristic.service?.uuid.uuidString ?? ""
        let prefix = characteristicKey(deviceId: deviceId, serviceUUID: serviceUUID, characteristicUUID: characteristic.uuid.uuidString) + "|"

        if let error = error {
            for key in Array(pendingDescriptorReadPromises.keys) where key.hasPrefix(prefix) {
                let promise = pendingDescriptorReadPromises.removeValue(forKey: key)
                completeGattOperation(deviceId: deviceId, kinds: ["readDescriptor"], target: key)
                promise?.reject(withError: error)
            }
            for key in Array(pendingDescriptorWritePromises.keys) where key.hasPrefix(prefix) {
                let promise = pendingDescriptorWritePromises.removeValue(forKey: key)
                pendingDescriptorWriteValues.removeValue(forKey: key)
                completeGattOperation(deviceId: deviceId, kinds: ["writeDescriptor"], target: key)
                promise?.reject(withError: error)
            }
            return
        }

        for key in Array(pendingDescriptorReadPromises.keys) where key.hasPrefix(prefix) {
            let descriptorUUID = String(key.split(separator: "|").last ?? "")
            if let descriptor = findDescriptor(characteristic: characteristic, descriptorUUID: descriptorUUID) {
                peripheral.readValue(for: descriptor)
            } else {
                let promise = pendingDescriptorReadPromises.removeValue(forKey: key)
                completeGattOperation(deviceId: deviceId, kinds: ["readDescriptor"], target: key)
                promise?.reject(withError: NSError(
                    domain: "MunimBluetooth",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "Descriptor not found: \(descriptorUUID)"]
                ))
            }
        }
        for key in Array(pendingDescriptorWritePromises.keys) where key.hasPrefix(prefix) {
            let descriptorUUID = String(key.split(separator: "|").last ?? "")
            if let descriptor = findDescriptor(characteristic: characteristic, descriptorUUID: descriptorUUID),
               let value = pendingDescriptorWriteValues[key] {
                peripheral.writeValue(value, for: descriptor)
            } else {
                let promise = pendingDescriptorWritePromises.removeValue(forKey: key)
                pendingDescriptorWriteValues.removeValue(forKey: key)
                completeGattOperation(deviceId: deviceId, kinds: ["writeDescriptor"], target: key)
                promise?.reject(withError: NSError(
                    domain: "MunimBluetooth",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "Descriptor not found: \(descriptorUUID)"]
                ))
            }
        }
    }

	    func handlePeripheralDidUpdateValue(_ peripheral: CBPeripheral, characteristic: CBCharacteristic, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        let serviceUUID = characteristic.service?.uuid.uuidString ?? ""

        if let error = error {
            let key = characteristicKey(
                deviceId: deviceId,
                serviceUUID: serviceUUID,
                characteristicUUID: characteristic.uuid.uuidString
            )
            // Take the promise before completing: completing starts the next queued
            // operation, which may store its own promise under the same key.
            let promise = pendingReadPromises.removeValue(forKey: key)
            completeGattOperation(deviceId: deviceId, kinds: ["readCharacteristic"], target: key)
            promise?.reject(withError: error)
            return
        }

        let data = characteristic.value ?? Data()

        let key = characteristicKey(
            deviceId: deviceId,
            serviceUUID: serviceUUID,
            characteristicUUID: characteristic.uuid.uuidString
        )
        let pendingRead = pendingReadPromises.removeValue(forKey: key)
        // A value with no read waiting for it is a notification/indication
        // (CoreBluetooth reports both through this callback).
        let isRead = completeGattOperation(deviceId: deviceId, kinds: ["readCharacteristic"], target: key) || pendingRead != nil
        pendingRead?.resolve(data, characteristic)

        if !isRead, let batcher = notificationBatcher {
            batcher.add(CharacteristicNotification(
                deviceId: deviceId,
                serviceUUID: serviceUUID,
                characteristicUUID: characteristic.uuid.uuidString,
                value: ArrayBuffer.munimCopy(data)
            ))
            if !hasLegacyListeners("characteristicValueChanged") {
                return
            }
        }

        emit("characteristicValueChanged", body: [
            "deviceId": deviceId,
            "serviceUUID": serviceUUID,
            "characteristicUUID": characteristic.uuid.uuidString,
            "value": MunimHex.encode(data)
        ])

            debugLog("characteristic value peripheral=\(deviceId) characteristic=\(characteristic.uuid.uuidString) bytes=\(data.count)")
        }

    func handlePeripheralDidUpdateDescriptorValue(_ peripheral: CBPeripheral, descriptor: CBDescriptor, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        guard let characteristic = descriptor.characteristic else {
            return
        }
        let serviceUUID = characteristic.service?.uuid.uuidString ?? ""
        let key = descriptorKey(
            deviceId: deviceId,
            serviceUUID: serviceUUID,
            characteristicUUID: characteristic.uuid.uuidString,
            descriptorUUID: descriptor.uuid.uuidString
        )

        let promise = pendingDescriptorReadPromises.removeValue(forKey: key)
        completeGattOperation(deviceId: deviceId, kinds: ["readDescriptor"], target: key)
        if let error = error {
            promise?.reject(withError: error)
            return
        }

        promise?.resolve(withResult: DescriptorValue(
            value: descriptor.value.flatMap { descriptorValueToHex($0) } ?? "",
            serviceUUID: serviceUUID,
            characteristicUUID: characteristic.uuid.uuidString,
            descriptorUUID: descriptor.uuid.uuidString
        ))
    }

	    func handlePeripheralDidWriteValue(_ peripheral: CBPeripheral, characteristic: CBCharacteristic, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        let serviceUUID = characteristic.service?.uuid.uuidString ?? ""
        let key = characteristicKey(
            deviceId: deviceId,
            serviceUUID: serviceUUID,
            characteristicUUID: characteristic.uuid.uuidString
        )

        let promise = pendingWritePromises.removeValue(forKey: key)
        completeGattOperation(deviceId: deviceId, kinds: ["writeCharacteristic"], target: key)
        if let error = error {
            promise?.reject(withError: error)
            NSLog("Bluetooth: writeError")
        } else {
            promise?.resolve(withResult: ())
            debugLog("write succeeded characteristic=\(characteristic.uuid.uuidString)")
	        }
	    }

    func handlePeripheralDidWriteDescriptorValue(_ peripheral: CBPeripheral, descriptor: CBDescriptor, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        guard let characteristic = descriptor.characteristic else {
            return
        }
        let key = descriptorKey(
            deviceId: deviceId,
            serviceUUID: characteristic.service?.uuid.uuidString ?? "",
            characteristicUUID: characteristic.uuid.uuidString,
            descriptorUUID: descriptor.uuid.uuidString
        )
        pendingDescriptorWriteValues.removeValue(forKey: key)
        let promise = pendingDescriptorWritePromises.removeValue(forKey: key)
        completeGattOperation(deviceId: deviceId, kinds: ["writeDescriptor"], target: key)
        if let error = error {
            promise?.reject(withError: error)
        } else {
            promise?.resolve(withResult: ())
        }
    }

    func handlePeripheralDidUpdateNotificationState(_ peripheral: CBPeripheral, characteristic: CBCharacteristic, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        let key = characteristicKey(
            deviceId: deviceId,
            serviceUUID: characteristic.service?.uuid.uuidString ?? "",
            characteristicUUID: characteristic.uuid.uuidString
        )
        let promise = pendingNotificationStatePromises.removeValue(forKey: key)
        completeGattOperation(deviceId: deviceId, kinds: ["subscribe", "unsubscribe"], target: key)

        if let error = error {
            promise?.reject(withError: error)
            NSLog("Bluetooth: notification state error - %@", error.localizedDescription)
        } else {
            promise?.resolve(withResult: ())
            NSLog(
                "Bluetooth: notification state updated characteristic=%@ notifying=%@",
                characteristic.uuid.uuidString,
                characteristic.isNotifying ? "YES" : "NO"
            )
        }
    }

    func handlePeripheralDidOpenL2CAPChannel(_ peripheral: CBPeripheral, channel: CBL2CAPChannel?, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        cancelOperationTimeout(key: "l2capOpen|\(deviceId.lowercased())")
        let promise = pendingL2CAPOpenPromises.removeValue(forKey: deviceId)
        pendingL2CAPOpenPSMs.removeValue(forKey: deviceId)

        if let error = error {
            promise?.reject(withError: error)
            emit("l2capChannelOpenFailed", body: [
                "deviceId": deviceId,
                "error": error.localizedDescription
            ])
            return
        }

        guard let channel = channel else {
            let error = NSError(domain: "MunimBluetooth", code: 1, userInfo: [NSLocalizedDescriptionKey: "No L2CAP channel was provided"])
            promise?.reject(withError: error)
            emit("l2capChannelOpenFailed", body: [
                "deviceId": deviceId,
                "error": error.localizedDescription
            ])
            return
        }

        let l2capChannel = registerL2CAPChannel(channel, deviceId: deviceId)
        promise?.resolve(withResult: l2capChannel)
    }

    func handlePeripheralDidReadRSSI(_ peripheral: CBPeripheral, rssi RSSI: NSNumber, error: Error?) {
        let deviceId = peripheral.identifier.uuidString
        let promise = pendingRSSIPromises.removeValue(forKey: deviceId)
        completeGattOperation(deviceId: deviceId, kinds: ["readRSSI"], target: deviceId)

        if let error = error {
            promise?.reject(withError: error)
            NSLog("Bluetooth: RSSI error peripheral=%@ error=%@", deviceId, error.localizedDescription)
            return
        }

        promise?.resolve(withResult: RSSI.doubleValue)
        emit("rssiUpdated", body: ["deviceId": deviceId, "rssi": RSSI.doubleValue])
        debugLog("RSSI peripheral=\(deviceId) value=\(RSSI)")
    }

    private func respondToMultipeerInvitation(invitationId: String, accept: Bool) throws {
        try onBluetoothThread {
            try respondToMultipeerInvitationOnQueue(invitationId: invitationId, accept: accept)
        }
    }

    private func respondToMultipeerInvitationOnQueue(invitationId: String, accept: Bool) throws {
        guard let invitation = pendingMultipeerInvitations.removeValue(forKey: invitationId) else {
            throw NSError(
                domain: "MunimBluetooth",
                code: 1003,
                userInfo: [NSLocalizedDescriptionKey: "Multipeer invitation is unknown or has expired"]
            )
        }
        guard invitation.expiresAt > Date() else {
            invitation.invitationHandler(false, nil)
            throw NSError(
                domain: "MunimBluetooth",
                code: 1004,
                userInfo: [NSLocalizedDescriptionKey: "Multipeer invitation has expired"]
            )
        }

        invitation.invitationHandler(accept, accept ? multipeerSession : nil)
    }

    private static let maxPendingMultipeerInvitations = 32
    private static let maxMultipeerInvitationTTL: TimeInterval = 60
    private static let maxInboundL2CAPChannels = 16
    private static let maxInboundL2CAPChannelsPerPeer = 4
    private static let defaultPeripheralRequestTimeoutMs: Double = 10_000
    private static let gattOperationTimeout: TimeInterval = 15.0
    private static let managerSettleTimeout: TimeInterval = 2.0
    private static let defaultConnectionTimeoutMs: Double = 15_000
    private static let adapterStateTimeout: TimeInterval = 10.0
    private static let permissionPromptTimeout: TimeInterval = 60.0
    private static let maxL2CAPOutboundBufferBytes = 1_048_576
    private static let maxQueuedWritesWithoutResponse = 1_024
    private static let maxPendingSubscriberUpdates = 1_024
    /// ATT limit on a characteristic value, independent of the MTU.
    private static let maxAttributeValueLength = 512

    private static func attributeTooLongError(_ size: Int) -> NSError {
        NSError(domain: "MunimBluetooth", code: 413, userInfo: [NSLocalizedDescriptionKey: "Value is \(size) bytes; a characteristic value is at most \(maxAttributeValueLength) bytes. Split it with writeCharacteristicChunks() or getMaximumWriteLength()"])
    }

    private static let maxNotificationBatch = 256
    private static let maxScanBatch = 128
    static let deviceFoundEvents = ["deviceFound", "onDeviceFound", "scanResult"]
}
