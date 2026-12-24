import { NitroModules } from 'react-native-nitro-modules'
import {
  DeviceEventEmitter,
  NativeEventEmitter,
  NativeModules,
  Platform,
} from 'react-native'
import type {
  MunimBluetooth as MunimBluetoothSpec,
  AdvertisingDataTypes,
  ManufacturerDataEntry,
  BLEDevice,
  BackgroundSessionOptions,
  MultipeerSessionOptions,
  LocalNetworkPermissionState,
  MultipeerPeer,
  MultipeerDiscoveryInfoEntry,
  MultipeerEncryptionPreference,
  MultipeerPeerState,
  ScanOptions,
  GATTService,
  GATTCharacteristicPermission,
  GATTDescriptor,
  CharacteristicValue,
  DescriptorValue,
  BluetoothCapabilities,
  BluetoothPhy,
  BluetoothPhyOption,
  BondState,
  PhyStatus,
  ExtendedAdvertisingOptions,
  L2CAPChannel,
  PeripheralRequestOptions,
  PeripheralRequestStatus,
  GATTQueueDiagnostic,
  WriteLengthType,
  ConnectionPriority,
  ConnectOptions,
  ScanCallbackType,
  ScanMatchMode,
  ScanPhy,
  BondedDevice,
  BluetoothDeviceType,
  SubrateMode,
  CharacteristicNotification,
  SystemConnectedDevice,
  DevicePickerFilter,
  DevicePickerOptions,
  AssociatedDevice,
  WriteType,
  DevicePickerTimeout,
  ScanType,
  LinkTransport,
  AclTransport,
  LinkStatus,
  RangingTechnology,
  RangingRole,
  RangingUpdateRate,
  RangingEnvironment,
  RangingSight,
  RangingAvailability,
  RangingOptions,
  RangingCapabilities,
  ConnectionLatency,
  SystemConnectionEventOptions,
  PeriodicAdvertisingOptions,
  ExtendedAdvertisingUpdate,
} from './specs/munim-bluetooth.nitro'
import {
  BatchedListenerHub,
  EventListenerCounter,
  chunkRanges,
  runWindowed,
  writeChunkSize,
} from './fanout'
import {
  bytesToHex,
  hexToBytes,
  toArrayBuffer,
  type BytesLike,
} from './bytes'

export { bytesToHex, hexToBytes, toArrayBuffer }
export type { BytesLike } from './bytes'

export { BluetoothDeviceClass } from './deviceClass'
export type { BluetoothDeviceClassName } from './deviceClass'

/**
 * Role startChannelSoundingSession() takes. Android can also be the responder
 * through startRangingSession().
 */
export type ChannelSoundingRole = 'initiator'

export interface ChannelSoundingOptions {
  /** Defaults to `initiator`, the only role iOS 27 supports. */
  role?: ChannelSoundingRole
}

/** How sure Android is about a measured distance. */
export type RangingConfidence = 'low' | 'medium' | 'high'

/** Why a ranging session ended. iOS reports `stopped` or `unknown`. */
export type RangingStopReason =
  | 'stopped'
  | 'remoteRequest'
  | 'unsupported'
  | 'systemPolicy'
  | 'noPeersFound'
  | 'unknown'

/** What happened to a device watched by startObservingDevicePresence(). */
export type DevicePresenceEventName =
  | 'appeared'
  | 'disappeared'
  | 'connected'
  | 'disconnected'
  | 'associationRemoved'

/** Why Android dropped a bond (API 36.1+ EXTRA_BOND_LOSS_REASON). */
export type BondLossReason =
  | 'unknown'
  | 'bredrAuthFailure'
  | 'bredrIncomingPairing'
  | 'leEncryptFailure'
  | 'leIncomingPairing'

/** Encryption algorithm reported by Android 16+ ACTION_ENCRYPTION_CHANGE. */
export type EncryptionAlgorithm = 'none' | 'e0' | 'aes' | 'unknown'

/** Link transport reported with Android encryption changes. */
export type BluetoothTransport = 'auto' | 'bredr' | 'le' | 'unknown'

/**
 * Subrate mode reported by `subrateChanged`. Besides the requestable modes,
 * Android reports `systemUpdate` when the stack changed the mode itself and
 * `notUpdated` when a request did not change it.
 */
export type ReportedSubrateMode =
  | SubrateMode
  | 'systemUpdate'
  | 'notUpdated'
  | 'unknown'

/** Android Bluetooth Class of Device metadata reported during Classic discovery. */
export interface ClassicBluetoothClass {
  /**
   * Raw major and minor device class bits from BluetoothClass.getDeviceClass().
   * Compare with BluetoothDeviceClass, for example
   * `BluetoothDeviceClass.AUDIO_VIDEO_HEARING_AID`.
   */
  deviceClass: number
  /** Raw major device class bits from BluetoothClass.getMajorDeviceClass(). */
  majorDeviceClass: number
  /** Reported Android BluetoothClass.Service bit flags. */
  serviceClasses: number[]
}

/** A device reported by Android Classic Bluetooth discovery. */
export interface ClassicDevice {
  id: string
  name: string | null
  bondState: BondState
  rssi?: number
  bluetoothClass?: ClassicBluetoothClass
  /** Cached SDP UUIDs, when Android already knows them for this device. */
  serviceUUIDs?: string[]
}

export type BluetoothEventMap = {
  deviceFound: BLEDevice
  onDeviceFound: BLEDevice
  scanResult: BLEDevice
  scanFailed: {
    errorCode: number
    message: string
    /** Android throttle (errorCode 6): when the next start will be allowed. */
    retryAfterMs?: number
  }
  /** Android callbackType 'matchLost': a matching device stopped advertising. */
  deviceLost: { id: string; rssi?: number }
  advertisingStarted: Record<string, never>
  advertisingStartFailed: { error?: string; errorCode?: number; message?: string }
  classicDeviceFound: ClassicDevice
  classicScanFailed: { message: string }
  classicScanFinished: Record<string, never>
  classicConnected: { deviceId: string }
  classicDisconnected: { deviceId: string }
  classicConnectionReceived: { deviceId: string }
  classicServerStarted: { serviceUUID: string; serviceName: string }
  classicServerStopped: { serviceUUID: string }
  classicDataReceived: { deviceId: string; value: string }
  adapterStateChanged: {
    /** `turningOn`/`turningOff` are Android-only transitional states. */
    state:
      | 'unknown'
      | 'resetting'
      | 'unsupported'
      | 'unauthorized'
      | 'poweredOff'
      | 'poweredOn'
      | 'turningOn'
      | 'turningOff'
    authorization: 'notDetermined' | 'restricted' | 'denied' | 'allowedAlways' | 'unknown'
  }
  deviceConnected: { deviceId: string; status?: number }
  deviceDisconnected: {
    deviceId: string
    status?: number
    reason?: string
    /** iOS 17+ with autoConnect: the system is already reconnecting. */
    isReconnecting?: boolean
  }
  connectionStateChanged: {
    deviceId: string
    state: 'connecting' | 'connected' | 'disconnecting' | 'disconnected'
    status?: number
    reason?: string
  }
  servicesDiscovered: { deviceId: string; services: GATTService[] }
  /**
   * The remote GATT database changed (Service Changed indication). Cached
   * characteristics are dropped; call discoverServices() again before further
   * GATT operations. iOS lists the invalidated service UUIDs.
   */
  servicesChanged: { deviceId: string; invalidatedServices?: string[] }
  characteristicValueChanged: CharacteristicValue & { deviceId: string }
  l2capChannelPublished: { channelId: string; psm: number }
  l2capChannelPublishFailed: { psm?: number; error: string }
  l2capChannelUnpublished: { psm: number; error?: string }
  l2capChannelOpened: { channelId: string; psm: number; deviceId?: string }
  l2capChannelOpenFailed: { deviceId?: string; error: string }
  l2capChannelClosed: { channelId: string; psm?: number; deviceId?: string }
  l2capDataReceived: {
    channelId: string
    psm?: number
    deviceId?: string
    value: string
  }
  peripheralReadRequest: CharacteristicValue & {
    requestId: string
    centralId: string
    offset: number
    responseRequired: boolean
  }
  peripheralWriteRequest: CharacteristicValue & {
    requestId: string
    centralId: string
    offset: number
    preparedWrite: boolean
    responseRequired: boolean
  }
  peripheralExecuteWriteRequest: {
    requestId: string
    centralId: string
    execute: boolean
    preparedRequestIds: string[]
  }
  peripheralSubscribed: {
    centralId: string
    serviceUUID: string
    characteristicUUID: string
  }
  peripheralUnsubscribed: {
    centralId: string
    serviceUUID: string
    characteristicUUID: string
  }
  rssiUpdated: { deviceId: string; rssi: number }
  bondStateChanged: {
    deviceId: string
    bondState: BondState
    previousBondState?: BondState
    /**
     * Android 16 QPR2+ (API 36.1): why an existing bond was lost, when the
     * system reports it with the transition to `none`.
     */
    bondLossReason?: BondLossReason
  }
  /**
   * Android 16+ (API 36): the remote device no longer has the bond keys
   * (ACTION_KEY_MISSING). Android 16 keeps the bond and disconnects; Android
   * 17 first tries to re-pair on its own and only reports this if that fails.
   */
  bondKeyMissing: { deviceId: string }
  /** Android 16+ (API 36): link encryption changed (ACTION_ENCRYPTION_CHANGE). */
  encryptionChanged: {
    deviceId: string
    /** Android status code; 0 means the change succeeded. */
    status: number
    enabled: boolean
    algorithm?: EncryptionAlgorithm
    /** Encryption key size in bytes. */
    keySize?: number
    transport?: BluetoothTransport
  }
  /** Android 16 QPR2+ (API 36.1): BluetoothGattCallback.onSubrateChange. */
  subrateChanged: {
    deviceId: string
    mode: ReportedSubrateMode
    /** GATT status; 0 means success. */
    status: number
  }
  /**
   * iOS 27+, Android 16+: one Channel Sounding procedure finished. `distance` is in
   * metres; `error` is set (and `distance` absent) when the procedure failed.
   */
  channelSoundingResults: {
    deviceId: string
    distance?: number
    error?: string
    errorCode?: number
  }
  /**
   * iOS 27+, Android 16+: a Channel Sounding session ended (cancelled or
   * failed).
   */
  channelSoundingCompleted: {
    deviceId: string
    error?: string
    errorCode?: number
  }
  /** A ranging session started measuring. */
  rangingStarted: { deviceId: string; technology: RangingTechnology }
  /** One ranging measurement; distances are in metres. */
  rangingResults: {
    deviceId: string
    technology: RangingTechnology
    distance?: number
    /** Android 16+. */
    confidence?: RangingConfidence
    /** Android 16 QPR2+ (API 36.1): standard deviation of `distance`. */
    standardDeviation?: number
    /** Android: dBm. For Channel Sounding, as measured by the other device. */
    rssi?: number
    /** Android 17+ (API 37): multipath delay spread in metres. */
    delaySpread?: number
    /** Android 17+ (API 37): TX power of the other device in dBm. */
    remoteTxPower?: number
    /** iOS: the measurement failed. */
    error?: string
    errorCode?: number
  }
  /** A ranging session ended. */
  rangingStopped: {
    deviceId: string
    technology: RangingTechnology
    reason: RangingStopReason
    error?: string
    errorCode?: number
  }
  /**
   * Android 17 QPR2+ (API 37.2): the parameters of an LE connection changed.
   * `role` is this device's role: `central` for connect(), `peripheral` for a
   * central connected to the local GATT server.
   */
  connectionParametersChanged: {
    deviceId: string
    role: 'central' | 'peripheral'
    intervalMs: number
    /** Connection events the peripheral may skip. */
    latency: number
    supervisionTimeoutMs: number
    /** GATT status; 0 means success. */
    status: number
  }
  /** Android 17 QPR2+ (API 37.2): GAP appearance of a bonded device changed. */
  appearanceChanged: { deviceId: string; appearance: number }
  /** The remote device reported a new name. */
  deviceNameChanged: { deviceId: string; name: string }
  /**
   * A device connected to or disconnected from the phone through any app,
   * after startSystemConnectionEvents().
   */
  systemConnectionChanged: {
    deviceId: string
    name?: string
    connected: boolean
    /** Android 13+. */
    transport?: LinkTransport
  }
  /** iOS: the user changed the notification access of an accessory. */
  ancsAuthorizationChanged: { deviceId: string; authorized: boolean }
  /**
   * Android 8+: an advertising set was paused or resumed, or ended by itself
   * after `durationMs` / `maxEvents`.
   */
  extendedAdvertisingStateChanged: {
    advertisingId: string
    enabled: boolean
    status: number
  }
  /**
   * Android 12+: a device watched by startObservingDevicePresence() came or
   * went. Events from before JS listened are delivered to the first listener.
   */
  devicePresenceChanged: {
    associationId: string
    deviceId?: string
    event: DevicePresenceEventName
  }
  /**
   * iOS 18+: AccessorySetupKit added, removed or changed an accessory. Starts
   * after the first showDevicePicker() or getAssociatedDevices() call.
   */
  associatedDevicesChanged: AssociatedDevice & {
    change: 'added' | 'removed' | 'changed'
  }
  mtuChanged: { deviceId: string; mtu: number; status?: number }
  phyChanged: {
    deviceId: string
    txPhy: BluetoothPhy
    rxPhy: BluetoothPhy
    status?: number
  }
  gattOperationCompleted: {
    deviceId: string
    operation: string
    target: string
    durationMs: number
    status?: number
    error?: string
  }
  backgroundSessionStarted: {
    platform: string
    serviceUUIDs?: string[]
    localName?: string | null
  }
  backgroundSessionStopped: { platform: string }
  backgroundSessionRestored: {
    platform: string
    role?: 'central' | 'peripheral'
    isScanning?: boolean
    isAdvertising?: boolean
    serviceUUIDs?: string[]
    deviceIds?: string[]
  }
  backgroundSessionStartFailed: { platform: string; error: string }
  multipeerStarted: {
    platform: string
    serviceType: string
    peerId: string
    displayName: string
  }
  multipeerStopped: { platform: string }
  multipeerStartFailed: { platform: string; error: string }
  multipeerPeerFound: MultipeerPeer
  multipeerPeerLost: { peerId: string }
  multipeerPeerStateChanged: MultipeerPeer
  multipeerInvitationReceived: {
    invitationId: string
    peerId: string
    displayName: string
    expiresAt: number
  }
  multipeerMessageReceived: {
    peerId: string
    displayName: string
    value: string
  }
}

/** `ranging` is the Android 16+ RANGING permission; declare it to use it. */
export type AndroidBluetoothPermission =
  | 'scan'
  | 'connect'
  | 'advertise'
  | 'ranging'

export type BluetoothEventName = keyof BluetoothEventMap

const MunimBluetooth =
  NitroModules.createHybridObject<MunimBluetoothSpec>('MunimBluetooth')

// Android emits through DeviceEventEmitter from the Nitro module itself.
// iOS exposes a dedicated RCTEventEmitter module.
const nativeEventModule =
  Platform.OS === 'ios' ? NativeModules.MunimBluetoothEventEmitter : null

let eventEmitter: Pick<NativeEventEmitter, 'addListener'> | null = null

if (Platform.OS === 'android') {
  eventEmitter = DeviceEventEmitter
} else if (nativeEventModule) {
  try {
    eventEmitter = new NativeEventEmitter(nativeEventModule)
  } catch (error) {
    console.error(
      '[munim-bluetooth] Failed to initialize event emitter:',
      error
    )
  }
}

// Native code skips building these payloads while a batched listener is set
// and no JS listener for the legacy event exists.
const listenerCounter = new EventListenerCounter(
  new Set([
    'deviceFound',
    'onDeviceFound',
    'scanResult',
    'characteristicValueChanged',
    // Not high-rate: native code holds these back until someone listens.
    'devicePresenceChanged',
  ]),
  (eventName, count) => MunimBluetooth.setEventListenerCount(eventName, count)
)

// ========== Peripheral Features ==========

/**
 * Start advertising as a Bluetooth peripheral with platform-aware advertising data.
 *
 * @param options - An object with serviceUUIDs (string[]) and advertising data types.
 *                  iOS only advertises local name and service UUIDs.
 */
export function startAdvertising(options: {
  serviceUUIDs: string[]
  localName?: string
  manufacturerData?: string
  manufacturerCompanyId?: number
  manufacturerDataEntries?: ManufacturerDataEntry[]
  advertisingData?: AdvertisingDataTypes
}): void {
  return MunimBluetooth.startAdvertising(options)
}

/**
 * Update advertising data while advertising is active.
 *
 * @param advertisingData - The new advertising data to use.
 */
export function updateAdvertisingData(
  advertisingData: AdvertisingDataTypes
): void {
  return MunimBluetooth.updateAdvertisingData(advertisingData)
}

/**
 * Get current advertising data.
 *
 * @returns Promise resolving to current advertising data.
 */
export function getAdvertisingData(): Promise<AdvertisingDataTypes> {
  return MunimBluetooth.getAdvertisingData()
}

/**
 * Stop BLE advertising.
 */
export function stopAdvertising(): void {
  return MunimBluetooth.stopAdvertising()
}

/**
 * Set GATT services and characteristics for the Bluetooth peripheral.
 *
 * @param services - An array of service objects, each with a uuid and an array of characteristics.
 */
export function setServices(
  services: GATTService[],
  requestOptions?: PeripheralRequestOptions
): void {
  return MunimBluetooth.setServices(services, requestOptions ?? {})
}

/**
 * Update a local peripheral characteristic value and optionally notify/indicate
 * subscribed centrals.
 */
export function updateCharacteristicValue(
  serviceUUID: string,
  characteristicUUID: string,
  value: string,
  notify?: boolean
): Promise<void> {
  return MunimBluetooth.updateCharacteristicValue(
    serviceUUID,
    characteristicUUID,
    value,
    notify
  )
}

export function respondToPeripheralReadRequest(
  requestId: string,
  value?: string,
  status?: PeripheralRequestStatus
): Promise<void> {
  return MunimBluetooth.respondToPeripheralReadRequest(
    requestId,
    value ?? '',
    value === undefined,
    status ?? 'success'
  )
}

export function respondToPeripheralWriteRequest(
  requestId: string,
  accept: boolean,
  status?: PeripheralRequestStatus
): Promise<void> {
  return MunimBluetooth.respondToPeripheralWriteRequest(
    requestId,
    accept,
    status ?? (accept ? 'success' : 'writeNotPermitted')
  )
}

export function respondToPeripheralExecuteWriteRequest(
  requestId: string,
  accept: boolean
): Promise<void> {
  return MunimBluetooth.respondToPeripheralExecuteWriteRequest(requestId, accept)
}

// ========== Central/Manager Features ==========

/**
 * Check if Bluetooth is enabled on the device.
 *
 * @returns Promise resolving to true if Bluetooth is enabled, false otherwise.
 */
export function isBluetoothEnabled(): Promise<boolean> {
  return MunimBluetooth.isBluetoothEnabled()
}

/**
 * Ask the user to turn Bluetooth on (Android system dialog). Resolves true
 * when Bluetooth is on afterwards. iOS cannot enable Bluetooth and resolves
 * with the current state.
 */
export function requestEnable(): Promise<boolean> {
  return MunimBluetooth.requestEnable()
}

/**
 * Request selected Bluetooth permissions (Android) or check authorization status (iOS).
 *
 * @param permissions - Android capabilities to request. Defaults to central-mode permissions.
 * @returns Promise resolving to true if permissions are granted, false otherwise.
 */
export function requestBluetoothPermission(
  permissions: AndroidBluetoothPermission[] = ['scan', 'connect']
): Promise<boolean> {
  return MunimBluetooth.requestBluetoothPermission(permissions)
}

/**
 * Return the Bluetooth feature set supported by the current platform/device.
 */
export function getCapabilities(): Promise<BluetoothCapabilities> {
  return MunimBluetooth.getCapabilities()
}

/**
 * Start scanning for BLE devices.
 *
 * @param options - Optional scan configuration including service UUIDs to filter by.
 */
export function startScan(options?: ScanOptions): void {
  return MunimBluetooth.startScan(options ?? {})
}

/**
 * Stop scanning for BLE devices.
 */
export function stopScan(): void {
  return MunimBluetooth.stopScan()
}

/**
 * Connect to a BLE device.
 *
 * @param deviceId - The unique identifier of the device to connect to.
 * @param options - Optional `timeoutMs` (default 15000; 0 = none) and
 *   `autoConnect` (Android background connect / iOS 17+ auto-reconnect).
 * @returns Promise resolving when connection is established or rejected.
 */
export function connect(
  deviceId: string,
  options?: ConnectOptions
): Promise<void> {
  return MunimBluetooth.connect(deviceId, options ?? {})
}

/**
 * Disconnect from a BLE device.
 *
 * @param deviceId - The unique identifier of the device to disconnect from.
 */
export function disconnect(deviceId: string): void {
  return MunimBluetooth.disconnect(deviceId)
}

/**
 * Discover GATT services for a connected device.
 *
 * @param deviceId - The unique identifier of the connected device.
 * @returns Promise resolving to array of discovered services.
 */
export function discoverServices(deviceId: string): Promise<GATTService[]> {
  return MunimBluetooth.discoverServices(deviceId)
}

/**
 * Read a characteristic value from a connected device.
 *
 * @param deviceId - The unique identifier of the connected device.
 * @param serviceUUID - The UUID of the service containing the characteristic.
 * @param characteristicUUID - The UUID of the characteristic to read.
 * @returns Promise resolving to the characteristic value.
 */
export function readCharacteristic(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string
): Promise<CharacteristicValue> {
  return MunimBluetooth.readCharacteristic(
    deviceId,
    serviceUUID,
    characteristicUUID
  )
}

/**
 * Read a descriptor value from a connected device.
 */
export function readDescriptor(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string,
  descriptorUUID: string
): Promise<DescriptorValue> {
  return MunimBluetooth.readDescriptor(
    deviceId,
    serviceUUID,
    characteristicUUID,
    descriptorUUID
  )
}

/**
 * Write a value to a characteristic on a connected device.
 *
 * @param deviceId - The unique identifier of the connected device.
 * @param serviceUUID - The UUID of the service containing the characteristic.
 * @param characteristicUUID - The UUID of the characteristic to write.
 * @param value - The value to write (hex string).
 * @param writeType - Optional write type: 'write' or 'writeWithoutResponse'. Defaults to 'write'.
 * @returns Promise resolving when write is complete.
 */
export function writeCharacteristic(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string,
  value: string,
  writeType?: 'write' | 'writeWithoutResponse'
): Promise<void> {
  return MunimBluetooth.writeCharacteristic(
    deviceId,
    serviceUUID,
    characteristicUUID,
    value,
    writeType ?? 'write'
  )
}

/**
 * Write a descriptor value to a connected device.
 */
export function writeDescriptor(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string,
  descriptorUUID: string,
  value: string
): Promise<void> {
  return MunimBluetooth.writeDescriptor(
    deviceId,
    serviceUUID,
    characteristicUUID,
    descriptorUUID,
    value
  )
}

/**
 * Subscribe to notifications/indications from a characteristic.
 *
 * @param deviceId - The unique identifier of the connected device.
 * @param serviceUUID - The UUID of the service containing the characteristic.
 * @param characteristicUUID - The UUID of the characteristic to subscribe to.
 */
export function subscribeToCharacteristic(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string
): Promise<void> {
  return MunimBluetooth.subscribeToCharacteristic(
    deviceId,
    serviceUUID,
    characteristicUUID
  )
}

/**
 * Unsubscribe from notifications/indications from a characteristic.
 *
 * @param deviceId - The unique identifier of the connected device.
 * @param serviceUUID - The UUID of the service containing the characteristic.
 * @param characteristicUUID - The UUID of the characteristic to unsubscribe from.
 */
export function unsubscribeFromCharacteristic(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string
): Promise<void> {
  return MunimBluetooth.unsubscribeFromCharacteristic(
    deviceId,
    serviceUUID,
    characteristicUUID
  )
}

/**
 * Clear the OS GATT cache for a connected device (Android). The next
 * discoverServices() call re-reads the remote database. iOS resolves false.
 */
export function refreshGattCache(deviceId: string): Promise<boolean> {
  return MunimBluetooth.refreshGattCache(deviceId)
}

export function getGattQueueDiagnostics(): Promise<GATTQueueDiagnostic[]> {
  return MunimBluetooth.getGattQueueDiagnostics()
}

/**
 * Get list of currently connected devices.
 *
 * @returns Promise resolving to array of connected device IDs.
 */
export function getConnectedDevices(): Promise<string[]> {
  return MunimBluetooth.getConnectedDevices()
}

/**
 * Read RSSI (signal strength) for a connected device.
 *
 * @param deviceId - The unique identifier of the connected device.
 * @returns Promise resolving to RSSI value in dBm.
 */
export function readRSSI(deviceId: string): Promise<number> {
  return MunimBluetooth.readRSSI(deviceId)
}

/**
 * Request an ATT MTU. Android negotiates the requested value; iOS negotiates
 * the MTU itself and resolves with the MTU currently in effect.
 */
export function requestMTU(deviceId: string, mtu: number): Promise<number> {
  return MunimBluetooth.requestMTU(deviceId, mtu)
}

/**
 * Largest value (bytes) one characteristic write of the given type can carry
 * on this connection. Use it to chunk write-without-response payloads.
 */
export function getMaximumWriteLength(
  deviceId: string,
  type: WriteLengthType
): Promise<number> {
  return MunimBluetooth.getMaximumWriteLength(deviceId, type)
}

/**
 * Request a connection interval profile ('high' for throughput/latency,
 * 'lowPower' to save battery). Android only; iOS resolves false.
 */
export function requestConnectionPriority(
  deviceId: string,
  priority: ConnectionPriority
): Promise<boolean> {
  return MunimBluetooth.requestConnectionPriority(deviceId, priority)
}

/**
 * Set preferred BLE PHY. Android 8+ supports this when hardware allows it.
 */
export function setPreferredPhy(
  deviceId: string,
  txPhy: BluetoothPhy,
  rxPhy: BluetoothPhy,
  phyOption?: BluetoothPhyOption
): Promise<void> {
  return MunimBluetooth.setPreferredPhy(deviceId, txPhy, rxPhy, phyOption ?? 'none')
}

/**
 * Read current BLE PHY. Android 8+ supports this when hardware allows it.
 */
export function readPhy(deviceId: string): Promise<PhyStatus> {
  return MunimBluetooth.readPhy(deviceId)
}

/**
 * Return current platform bond state for a device.
 */
export function getBondState(deviceId: string): Promise<BondState> {
  return MunimBluetooth.getBondState(deviceId)
}

/**
 * Start platform pairing/bonding for a device.
 */
export function createBond(deviceId: string): Promise<BondState> {
  return MunimBluetooth.createBond(deviceId)
}

/**
 * List devices bonded with this phone (Android). iOS resolves [].
 */
export function getBondedDevices(): Promise<BondedDevice[]> {
  return MunimBluetooth.getBondedDevices()
}

/**
 * Remove a platform bond where supported.
 */
export function removeBond(deviceId: string): Promise<BondState> {
  return MunimBluetooth.removeBond(deviceId)
}

/**
 * Ask for an LE connection subrate mode (Android 16 QPR2+ / API 36.1).
 * Resolves when the stack accepted the request; the result arrives as a
 * `subrateChanged` event. Check `getCapabilities().supportsConnectionSubrating`
 * first: iOS and older Android reject as unsupported.
 */
export function requestSubrateMode(
  deviceId: string,
  mode: SubrateMode
): Promise<void> {
  return MunimBluetooth.requestSubrateMode(deviceId, mode)
}

/**
 * Start a Bluetooth Channel Sounding (distance ranging) session with a
 * connected peripheral (iOS 27+, `supportsChannelSounding` hardware,
 * foreground only). Distances arrive as `channelSoundingResults` events.
 */
export function startChannelSoundingSession(
  deviceId: string,
  options?: ChannelSoundingOptions
): Promise<void> {
  const role = options?.role ?? 'initiator'
  if (role !== 'initiator') {
    return Promise.reject(
      new Error(`Unsupported Channel Sounding role: ${String(role)}`)
    )
  }
  return MunimBluetooth.startChannelSoundingSession(deviceId)
}

/**
 * Cancel the active Channel Sounding session with a peripheral (iOS 27+).
 */
export function stopChannelSoundingSession(deviceId: string): Promise<void> {
  return MunimBluetooth.stopChannelSoundingSession(deviceId)
}

/** Whether each ranging technology can be used right now. */
export function getRangingCapabilities(): Promise<RangingCapabilities> {
  return MunimBluetooth.getRangingCapabilities()
}

/**
 * Measure the distance to a device with Bluetooth Channel Sounding (iOS 27+,
 * Android 16+) or RSSI (Android 16+). Android needs the RANGING permission:
 * requestBluetoothPermission(['ranging']).
 *
 * @returns Promise resolving once the session is open. `rangingResults` events
 * follow until stopRangingSession() or a `rangingStopped` event.
 */
export function startRangingSession(
  deviceId: string,
  options?: RangingOptions
): Promise<void> {
  return MunimBluetooth.startRangingSession(deviceId, options ?? {})
}

/** End the ranging session with a device. */
export function stopRangingSession(deviceId: string): Promise<void> {
  return MunimBluetooth.stopRangingSession(deviceId)
}

/**
 * Encryption and bond details of the link to a device. Android 16 QPR2+
 * (API 36.1).
 */
export function getLinkStatus(
  deviceId: string,
  transport: LinkTransport = 'le'
): Promise<LinkStatus> {
  return MunimBluetooth.getLinkStatus(deviceId, transport)
}

/** Cancel a bonding attempt started with createBond(). Android 17+. */
export function cancelBond(deviceId: string): Promise<void> {
  return MunimBluetooth.cancelBond(deviceId)
}

/**
 * Drop the physical link to a device, including connections of other apps.
 * Android 17 QPR2+ (API 37.2), only for devices associated through
 * showDevicePicker().
 */
export function disconnectAcl(
  deviceId: string,
  transport: AclTransport = 'auto'
): Promise<void> {
  return MunimBluetooth.disconnectAcl(deviceId, transport)
}

/**
 * GAP appearance value the system cached for a device, 0 when unknown.
 * Android 17 QPR2+ (API 37.2).
 */
export function getAppearance(deviceId: string): Promise<number> {
  return MunimBluetooth.getAppearance(deviceId)
}

/**
 * Report devices connecting to or disconnecting from the phone through any
 * app, as `systemConnectionChanged` events. iOS needs serviceUUIDs or
 * deviceIds.
 */
export function startSystemConnectionEvents(
  options?: SystemConnectionEventOptions
): Promise<void> {
  return MunimBluetooth.startSystemConnectionEvents(options ?? {})
}

/** Stop `systemConnectionChanged` events. */
export function stopSystemConnectionEvents(): void {
  return MunimBluetooth.stopSystemConnectionEvents()
}

/** iOS: whether the user lets this accessory read notifications (ANCS). */
export function getAncsAuthorization(deviceId: string): Promise<boolean> {
  return MunimBluetooth.getAncsAuthorization(deviceId)
}

/**
 * Peripheral role: longest value, in bytes, that one notification to this
 * central can carry.
 */
export function getMaximumUpdateValueLength(
  centralId: string
): Promise<number> {
  return MunimBluetooth.getMaximumUpdateValueLength(centralId)
}

/**
 * Peripheral role, iOS: ask for a connection latency with a subscribed
 * central.
 */
export function setDesiredConnectionLatency(
  centralId: string,
  latency: ConnectionLatency
): Promise<void> {
  return MunimBluetooth.setDesiredConnectionLatency(centralId, latency)
}

/**
 * Start BLE extended advertising where supported.
 */
export function startExtendedAdvertising(
  options: ExtendedAdvertisingOptions
): Promise<string> {
  return MunimBluetooth.startExtendedAdvertising(options)
}

/**
 * Stop a BLE extended advertising set.
 */
export function stopExtendedAdvertising(advertisingId: string): void {
  return MunimBluetooth.stopExtendedAdvertising(advertisingId)
}

/**
 * Replace payloads of a running advertising set without restarting it.
 * Payloads left out stay as they are. Android 8+.
 */
export function updateExtendedAdvertising(
  advertisingId: string,
  update: ExtendedAdvertisingUpdate
): Promise<void> {
  return MunimBluetooth.updateExtendedAdvertising(advertisingId, update)
}

/**
 * Pause or resume an advertising set. Android 8+.
 *
 * @param limits - When resuming: stop again after a time or a number of events.
 */
export function setExtendedAdvertisingEnabled(
  advertisingId: string,
  enabled: boolean,
  limits?: { durationMs?: number; maxEvents?: number }
): Promise<void> {
  return MunimBluetooth.setExtendedAdvertisingEnabled(
    advertisingId,
    enabled,
    limits?.durationMs ?? 0,
    limits?.maxEvents ?? 0
  )
}

/**
 * Change PHY, interval, TX power and the other parameters of a paused
 * advertising set. Data fields of the options are ignored. Android 8+.
 */
export function setExtendedAdvertisingParameters(
  advertisingId: string,
  options: ExtendedAdvertisingOptions
): Promise<void> {
  return MunimBluetooth.setExtendedAdvertisingParameters(advertisingId, options)
}

/**
 * Start or stop the periodic train of a set started with `periodic`.
 * Android 8+.
 */
export function setPeriodicAdvertisingEnabled(
  advertisingId: string,
  enabled: boolean
): Promise<void> {
  return MunimBluetooth.setPeriodicAdvertisingEnabled(advertisingId, enabled)
}

/**
 * Publish a local BLE L2CAP channel where supported. Encryption is required by
 * default; pass false explicitly to publish an insecure channel.
 */
export function publishL2CAPChannel(
  encryptionRequired: boolean = true
): Promise<L2CAPChannel> {
  return MunimBluetooth.publishL2CAPChannel(encryptionRequired)
}

/**
 * Stop a local BLE L2CAP channel.
 */
export function unpublishL2CAPChannel(psm: number): void {
  return MunimBluetooth.unpublishL2CAPChannel(psm)
}

/**
 * Open an outbound BLE L2CAP channel.
 */
export function openL2CAPChannel(
  deviceId: string,
  psm: number,
  encryptionRequired: boolean = true
): Promise<L2CAPChannel> {
  return MunimBluetooth.openL2CAPChannel(deviceId, psm, encryptionRequired)
}

/**
 * Close an L2CAP channel.
 */
export function closeL2CAPChannel(channelId: string): void {
  return MunimBluetooth.closeL2CAPChannel(channelId)
}

/**
 * Send hex data over an open L2CAP channel.
 */
export function sendL2CAPData(
  channelId: string,
  value: string
): Promise<void> {
  return MunimBluetooth.sendL2CAPData(channelId, value)
}

/**
 * Start Classic Bluetooth discovery where supported.
 */
export function startClassicScan(): void {
  return MunimBluetooth.startClassicScan()
}

/**
 * Stop Classic Bluetooth discovery.
 */
export function stopClassicScan(): void {
  return MunimBluetooth.stopClassicScan()
}

/**
 * Connect to a Classic Bluetooth RFCOMM service where supported.
 */
export function connectClassic(
  deviceId: string,
  serviceUUID?: string
): Promise<void> {
  return MunimBluetooth.connectClassic(deviceId, serviceUUID)
}

/**
 * Listen for incoming Classic Bluetooth RFCOMM connections on Android.
 */
export function startClassicServer(
  serviceUUID?: string,
  serviceName?: string
): Promise<void> {
  return MunimBluetooth.startClassicServer(serviceUUID, serviceName)
}

/**
 * Stop a Classic Bluetooth RFCOMM listener on Android.
 */
export function stopClassicServer(serviceUUID?: string): void {
  return MunimBluetooth.stopClassicServer(serviceUUID)
}

/**
 * Disconnect a Classic Bluetooth device.
 */
export function disconnectClassic(deviceId: string): void {
  return MunimBluetooth.disconnectClassic(deviceId)
}

/**
 * Write hex data to a Classic Bluetooth RFCOMM connection.
 */
export function writeClassic(
  deviceId: string,
  value: string
): Promise<void> {
  return MunimBluetooth.writeClassic(deviceId, value)
}

/**
 * Start a best-effort background BLE session.
 *
 * Android uses a foreground service and restores scan/advertising/configured
 * GATT services after normal service process recreation. iOS relies on the host
 * app's Bluetooth background modes and CoreBluetooth state restoration, with
 * terminated-state relaunch still limited by Apple's current relaunch rules.
 * User force-quit/force-stop is controlled by the OS and cannot be bypassed.
 */
export function startBackgroundSession(
  options: BackgroundSessionOptions
): void {
  return MunimBluetooth.startBackgroundSession(options)
}

/**
 * Stop the active background BLE session.
 */
export function stopBackgroundSession(): void {
  return MunimBluetooth.stopBackgroundSession()
}

/**
 * iOS: trigger (or re-check) the Local Network privacy prompt that Apple
 * Multipeer Connectivity needs. Resolves 'granted', 'denied', or
 * 'notDetermined' if the user has not answered within `timeoutMs` (default
 * 30000). With access denied, Multipeer finds no peers and reports no error.
 * Needs "_munimbluetooth._tcp" in NSBonjourServices (the config plugin adds
 * it). Android resolves 'granted'.
 */
export function requestLocalNetworkPermission(
  timeoutMs?: number
): Promise<LocalNetworkPermissionState> {
  return MunimBluetooth.requestLocalNetworkPermission(timeoutMs)
}

/**
 * Start Apple Multipeer Connectivity transport. This is iOS/iPadOS/macOS/tvOS
 * only; Android cannot join Apple Multipeer sessions. Automatic outgoing and
 * incoming invitations both default to false.
 */
export function startMultipeerSession(
  options: MultipeerSessionOptions
): void {
  return MunimBluetooth.startMultipeerSession(options)
}

/**
 * Stop the active Apple Multipeer Connectivity session.
 */
export function stopMultipeerSession(): void {
  return MunimBluetooth.stopMultipeerSession()
}

/**
 * Invite a discovered Multipeer peer by runtime peer id.
 */
export function inviteMultipeerPeer(peerId: string): void {
  return MunimBluetooth.inviteMultipeerPeer(peerId)
}

/**
 * Accept a pending incoming Multipeer invitation by opaque runtime id.
 */
export function acceptMultipeerInvitation(invitationId: string): void {
  return MunimBluetooth.acceptMultipeerInvitation(invitationId)
}

/**
 * Reject a pending incoming Multipeer invitation by opaque runtime id.
 */
export function rejectMultipeerInvitation(invitationId: string): void {
  return MunimBluetooth.rejectMultipeerInvitation(invitationId)
}

/**
 * Return discovered/connected Apple Multipeer peers.
 */
export function getMultipeerPeers(): Promise<MultipeerPeer[]> {
  return MunimBluetooth.getMultipeerPeers()
}

/**
 * Send hex data over Apple Multipeer Connectivity. Omit peerIds to broadcast
 * to all connected peers.
 */
export function sendMultipeerMessage(
  value: string,
  peerIds?: string[],
  reliable?: boolean
): Promise<void> {
  return MunimBluetooth.sendMultipeerMessage(value, peerIds, reliable)
}

// ========== Binary fast path ==========

export interface BatchedListenerOptions {
  /**
   * Collect values natively for this many milliseconds and deliver them in
   * one call. 0 (the default for notifications) delivers each value as soon
   * as it arrives; scan results default to 100 ms. When several listeners
   * ask for different intervals the smallest one is used.
   */
  batchIntervalMs?: number
}

const notificationHub = new BatchedListenerHub<CharacteristicNotification>(
  (deliver, batchIntervalMs) =>
    MunimBluetooth.setCharacteristicNotificationListener(
      deliver,
      batchIntervalMs
    ),
  () => MunimBluetooth.removeCharacteristicNotificationListener()
)

const scanResultsHub = new BatchedListenerHub<BLEDevice>(
  (deliver, batchIntervalMs) =>
    MunimBluetooth.setScanResultsListener(deliver, batchIntervalMs),
  () => MunimBluetooth.removeScanResultsListener()
)

/**
 * Receive notifications/indications as raw bytes (ArrayBuffer), batched
 * natively. This skips the hex encoding and event-bridge round trip of
 * `characteristicValueChanged`; while at least one such listener exists and
 * nobody listens to `characteristicValueChanged` through addEventListener(),
 * that legacy event is not emitted for notifications. Read results are not
 * delivered here (readCharacteristicBytes() returns them).
 *
 * @returns A function that removes the listener.
 */
export function addCharacteristicNotificationListener(
  callback: (notifications: CharacteristicNotification[]) => void,
  options?: BatchedListenerOptions
): () => void {
  return notificationHub.add(callback, options?.batchIntervalMs ?? 0)
}

/**
 * Receive scan results in batches. Within one batch every device appears
 * once, with its latest advertisement and RSSI. While at least one such
 * listener exists, the legacy `deviceFound`/`onDeviceFound`/`scanResult`
 * events are only emitted for names that have an addEventListener()
 * subscriber.
 *
 * @returns A function that removes the listener.
 */
export function addScanResultsListener(
  callback: (devices: BLEDevice[]) => void,
  options?: BatchedListenerOptions
): () => void {
  return scanResultsHub.add(callback, options?.batchIntervalMs ?? 100)
}

/** Read a characteristic and resolve with its raw bytes. */
export function readCharacteristicBytes(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string
): Promise<ArrayBuffer> {
  return MunimBluetooth.readCharacteristicBytes(
    deviceId,
    serviceUUID,
    characteristicUUID
  )
}

/**
 * Write raw bytes to a characteristic. Accepts an ArrayBuffer, any typed
 * array/DataView, or an array of byte values.
 */
export function writeCharacteristicBytes(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string,
  value: BytesLike,
  writeType?: WriteType
): Promise<void> {
  return MunimBluetooth.writeCharacteristicBytes(
    deviceId,
    serviceUUID,
    characteristicUUID,
    toArrayBuffer(value),
    writeType ?? 'write'
  )
}

export interface WriteChunksOptions {
  /** Defaults to 'writeWithoutResponse'. */
  writeType?: WriteType
  /**
   * Largest chunk to send. Defaults to getMaximumWriteLength() for the write
   * type, which follows the negotiated MTU. Always capped at 512 bytes, the
   * largest characteristic value ATT allows.
   */
  chunkSize?: number
  /**
   * Writes kept in flight at once (default 8). Native code still hands each
   * write-without-response to the stack only when it has room, so this only
   * bounds how far JS runs ahead.
   */
  maxInFlight?: number
}

/**
 * Send a payload larger than one ATT packet as consecutive characteristic
 * writes, in order, with native flow control. Resolves when every chunk was
 * accepted; rejects with the first failure (later chunks are not sent).
 */
export async function writeCharacteristicChunks(
  deviceId: string,
  serviceUUID: string,
  characteristicUUID: string,
  value: BytesLike,
  options?: WriteChunksOptions
): Promise<void> {
  const writeType = options?.writeType ?? 'writeWithoutResponse'
  const buffer = toArrayBuffer(value)
  const chunkSize =
    options?.chunkSize ??
    (await getMaximumWriteLength(
      deviceId,
      writeType === 'write' ? 'withResponse' : 'withoutResponse'
    ))
  const ranges = chunkRanges(buffer.byteLength, writeChunkSize(chunkSize))
  await runWindowed(ranges.length, options?.maxInFlight ?? 8, (index) => {
    const [start, end] = ranges[index]!
    return MunimBluetooth.writeCharacteristicBytes(
      deviceId,
      serviceUUID,
      characteristicUUID,
      buffer.slice(start, end),
      writeType
    )
  })
}

/**
 * Peripheral role: set a local characteristic value from raw bytes and
 * optionally notify subscribers. With `notify`, resolves once the value was
 * handed to the Bluetooth stack for every subscriber, so awaiting each call
 * streams notifications as fast as the link allows without dropping any.
 */
export function updateCharacteristicValueBytes(
  serviceUUID: string,
  characteristicUUID: string,
  value: BytesLike,
  notify?: boolean
): Promise<void> {
  return MunimBluetooth.updateCharacteristicValueBytes(
    serviceUUID,
    characteristicUUID,
    toArrayBuffer(value),
    notify ?? false
  )
}

// ========== System devices ==========

/**
 * Devices the OS reports as connected, including ones other apps connected.
 * iOS needs at least one service UUID; Android ignores the filter.
 */
export function getSystemConnectedDevices(
  serviceUUIDs: string[] = []
): Promise<SystemConnectedDevice[]> {
  return MunimBluetooth.getSystemConnectedDevices(serviceUUIDs)
}

/**
 * Show the system accessory picker (Android CompanionDeviceManager, iOS 18+
 * AccessorySetupKit) and resolve with the device the user chose. The app
 * gets access to that device without a location or broad Bluetooth scan
 * permission. Rejects if the user cancels.
 */
export function showDevicePicker(
  options: DevicePickerOptions
): Promise<AssociatedDevice> {
  if (!options?.filters?.length) {
    return Promise.reject(
      new Error('showDevicePicker needs at least one filter')
    )
  }
  return MunimBluetooth.showDevicePicker(options)
}

/** Devices previously granted through showDevicePicker(). */
export function getAssociatedDevices(): Promise<AssociatedDevice[]> {
  return MunimBluetooth.getAssociatedDevices()
}

/** Revoke a device granted through showDevicePicker(). */
export function removeAssociatedDevice(associationId: string): Promise<void> {
  return MunimBluetooth.removeAssociatedDevice(associationId)
}

/** iOS 18+: show the system sheet that renames an accessory. */
export function renameAssociatedDevice(associationId: string): Promise<void> {
  return MunimBluetooth.renameAssociatedDevice(associationId)
}

/**
 * Android 12+: let the system watch for an associated device and report
 * `devicePresenceChanged`, starting the app process when needed. Requires the
 * config plugin's `androidDevicePresence` option (or the manifest entries in
 * the README).
 */
export function startObservingDevicePresence(
  associationId: string
): Promise<void> {
  return MunimBluetooth.startObservingDevicePresence(associationId)
}

/** Stop watching for an associated device. */
export function stopObservingDevicePresence(
  associationId: string
): Promise<void> {
  return MunimBluetooth.stopObservingDevicePresence(associationId)
}

// ========== Event Management ==========

/**
 * Add a device found event listener (for scanning).
 *
 * @param callback - Function to call when a device is found
 * @returns A function to remove the listener
 */
export function addDeviceFoundListener(
  callback: (device: BLEDevice) => void
): () => void {
  if (!eventEmitter) {
    console.warn(
      '[munim-bluetooth] Cannot add listener - event emitter not available'
    )
    return () => {}
  }

  const subscription = eventEmitter.addListener('deviceFound', (payload) =>
    callback(payload as unknown as BLEDevice)
  )
  listenerCounter.increment('deviceFound')
  let removed = false
  return () => {
    if (removed) return
    removed = true
    subscription.remove()
    listenerCounter.decrement('deviceFound')
  }
}

/**
 * Add an event listener.
 *
 * @param eventName - The name of the event to listen for.
 * @param callback - The callback to invoke when the event occurs.
 * @returns A function to remove the listener
 */
export function addEventListener<EventName extends BluetoothEventName>(
  eventName: EventName,
  callback: (data: BluetoothEventMap[EventName]) => void
): () => void {
  if (!eventEmitter) {
    console.warn(
      '[munim-bluetooth] Cannot add listener - event emitter not available'
    )
    return () => {}
  }

  const subscription = eventEmitter.addListener(eventName, (payload) =>
    callback(payload as unknown as BluetoothEventMap[EventName])
  )
  listenerCounter.increment(eventName)
  let removed = false
  return () => {
    if (removed) return
    removed = true
    subscription.remove()
    listenerCounter.decrement(eventName)
  }
}

/**
 * Add an event listener (legacy method).
 *
 * @param eventName - The name of the event to listen for.
 */
export function addListener(eventName: string): void {
  return MunimBluetooth.addListener(eventName)
}

/**
 * Remove event listeners.
 *
 * @param count - Number of listeners to remove.
 */
export function removeListeners(count: number): void {
  return MunimBluetooth.removeListeners(count)
}

// ========== Type Exports ==========

export type {
  AdvertisingDataTypes,
  ManufacturerDataEntry,
  BLEDevice,
  BackgroundSessionOptions,
  MultipeerSessionOptions,
  LocalNetworkPermissionState,
  MultipeerPeer,
  MultipeerDiscoveryInfoEntry,
  MultipeerEncryptionPreference,
  MultipeerPeerState,
  ScanOptions,
  GATTService,
  GATTCharacteristicPermission,
  GATTDescriptor,
  CharacteristicValue,
  DescriptorValue,
  BluetoothCapabilities,
  BluetoothPhy,
  BluetoothPhyOption,
  BondState,
  PhyStatus,
  ExtendedAdvertisingOptions,
  L2CAPChannel,
  PeripheralRequestOptions,
  PeripheralRequestStatus,
  GATTQueueDiagnostic,
  WriteLengthType,
  ConnectionPriority,
  ConnectOptions,
  ScanCallbackType,
  ScanMatchMode,
  ScanPhy,
  BondedDevice,
  BluetoothDeviceType,
  SubrateMode,
  CharacteristicNotification,
  SystemConnectedDevice,
  DevicePickerFilter,
  DevicePickerOptions,
  AssociatedDevice,
  WriteType,
  DevicePickerTimeout,
  ScanType,
  LinkTransport,
  AclTransport,
  LinkStatus,
  RangingTechnology,
  RangingRole,
  RangingUpdateRate,
  RangingEnvironment,
  RangingSight,
  RangingAvailability,
  RangingOptions,
  RangingCapabilities,
  ConnectionLatency,
  SystemConnectionEventOptions,
  PeriodicAdvertisingOptions,
  ExtendedAdvertisingUpdate,
}

// Default export for convenience
export default {
  // Peripheral
  startAdvertising,
  stopAdvertising,
  updateAdvertisingData,
  getAdvertisingData,
  setServices,
  updateCharacteristicValue,
  respondToPeripheralReadRequest,
  respondToPeripheralWriteRequest,
  respondToPeripheralExecuteWriteRequest,
  // Central
  isBluetoothEnabled,
  requestEnable,
  requestBluetoothPermission,
  getCapabilities,
  startScan,
  stopScan,
  connect,
  disconnect,
  discoverServices,
  readCharacteristic,
  readDescriptor,
  writeCharacteristic,
  writeDescriptor,
  subscribeToCharacteristic,
  unsubscribeFromCharacteristic,
  refreshGattCache,
  getGattQueueDiagnostics,
  getConnectedDevices,
  readRSSI,
  requestMTU,
  getMaximumWriteLength,
  requestConnectionPriority,
  setPreferredPhy,
  readPhy,
  getBondState,
  createBond,
  getBondedDevices,
  removeBond,
  requestSubrateMode,
  startChannelSoundingSession,
  stopChannelSoundingSession,
  getRangingCapabilities,
  startRangingSession,
  stopRangingSession,
  getLinkStatus,
  cancelBond,
  disconnectAcl,
  getAppearance,
  startSystemConnectionEvents,
  stopSystemConnectionEvents,
  getAncsAuthorization,
  getMaximumUpdateValueLength,
  setDesiredConnectionLatency,
  startExtendedAdvertising,
  stopExtendedAdvertising,
  updateExtendedAdvertising,
  setExtendedAdvertisingEnabled,
  setExtendedAdvertisingParameters,
  setPeriodicAdvertisingEnabled,
  publishL2CAPChannel,
  unpublishL2CAPChannel,
  openL2CAPChannel,
  closeL2CAPChannel,
  sendL2CAPData,
  startClassicScan,
  stopClassicScan,
  connectClassic,
  startClassicServer,
  stopClassicServer,
  disconnectClassic,
  writeClassic,
  startBackgroundSession,
  stopBackgroundSession,
  requestLocalNetworkPermission,
  startMultipeerSession,
  stopMultipeerSession,
  inviteMultipeerPeer,
  acceptMultipeerInvitation,
  rejectMultipeerInvitation,
  getMultipeerPeers,
  sendMultipeerMessage,
  // Binary fast path
  readCharacteristicBytes,
  writeCharacteristicBytes,
  writeCharacteristicChunks,
  updateCharacteristicValueBytes,
  addCharacteristicNotificationListener,
  addScanResultsListener,
  // System devices
  getSystemConnectedDevices,
  showDevicePicker,
  getAssociatedDevices,
  removeAssociatedDevice,
  renameAssociatedDevice,
  startObservingDevicePresence,
  stopObservingDevicePresence,
  bytesToHex,
  hexToBytes,
  // Events
  addDeviceFoundListener,
  addEventListener,
  addListener,
  removeListeners,
}
