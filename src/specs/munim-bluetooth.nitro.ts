import { type HybridObject } from 'react-native-nitro-modules'

// Service Data Entry
export interface ServiceDataEntry {
  uuid: string
  data: string
}

export interface ManufacturerDataEntry {
  /** Bluetooth SIG company identifier (0...65535). */
  companyId: number
  /** Manufacturer payload only; the company identifier is carried separately. */
  data: string
}

// BLE advertising data types. Android can advertise all supported fields when
// payload size and hardware allow it; iOS advertising is limited by
// CoreBluetooth to local name and service UUIDs.
export interface AdvertisingDataTypes {
  // 0x01 - Flags
  flags?: number

  // 0x02-0x07 - Service UUIDs
  incompleteServiceUUIDs16?: string[]
  completeServiceUUIDs16?: string[]
  incompleteServiceUUIDs32?: string[]
  completeServiceUUIDs32?: string[]
  incompleteServiceUUIDs128?: string[]
  completeServiceUUIDs128?: string[]

  // 0x08-0x09 - Local Name
  shortenedLocalName?: string
  completeLocalName?: string

  // 0x0A - Tx Power Level
  txPowerLevel?: number

  // 0x14-0x15 - Service Solicitation
  serviceSolicitationUUIDs16?: string[]
  serviceSolicitationUUIDs128?: string[]

  // 0x16, 0x20, 0x21 - Service Data
  serviceData16?: ServiceDataEntry[]
  serviceData32?: ServiceDataEntry[]
  serviceData128?: ServiceDataEntry[]

  // 0x19 - Appearance (partial support)
  appearance?: number

  // 0x1F - Service Solicitation (32-bit)
  serviceSolicitationUUIDs32?: string[]

  // 0xFF - Manufacturer Specific Data
  /** Legacy payload. Uses manufacturerCompanyId, or 0 when omitted. */
  manufacturerData?: string
  /** Company identifier paired with legacy manufacturerData. */
  manufacturerCompanyId?: number
  /** Preferred representation; supports multiple company data sections. */
  manufacturerDataEntries?: ManufacturerDataEntry[]
}

// BLE Device information
export interface BLEDevice {
  id: string
  name?: string
  localName?: string
  rssi?: number
  advertisingData?: AdvertisingDataTypes
  serviceUUIDs?: string[]
  serviceData?: ServiceDataEntry[]
  /**
   * @deprecated Inconsistent across platforms. Use `manufacturerDataEntries`.
   */
  manufacturerData?: string
  manufacturerCompanyId?: number
  manufacturerDataEntries?: ManufacturerDataEntry[]
  txPowerLevel?: number
  isConnectable?: boolean
  /** Android 8+: PHY the primary advertisement was received on. */
  primaryPhy?: BluetoothPhy
  /** Android 8+: PHY of the auxiliary packet; absent for legacy advertising. */
  secondaryPhy?: BluetoothPhy
  /** Android 8+: advertising set id (0...15), when the advertiser sends one. */
  advertisingSid?: number
  /**
   * Android 8+: interval in milliseconds of the periodic advertising train the
   * device announces. Absent when it does not advertise periodically.
   */
  periodicAdvertisingIntervalMs?: number
}

// Scan mode type
export type ScanMode = 'lowPower' | 'balanced' | 'lowLatency'

/** Android ScanSettings callback type. */
export type ScanCallbackType = 'allMatches' | 'firstMatch' | 'matchLost'

/** Android ScanSettings match mode. */
export type ScanMatchMode = 'aggressive' | 'sticky'

/**
 * Android 16 QPR2+ (API 36.1) ScanSettings scan type. `active` asks for scan
 * responses; `passive` only listens, which saves power.
 */
export type ScanType = 'active' | 'passive'

/** Android ScanSettings PHY (only used when `legacy` is false). */
export type ScanPhy = 'le1m' | 'leCoded' | 'allSupported'

// Scan options
export interface ScanOptions {
  serviceUUIDs?: string[]
  allowDuplicates?: boolean
  scanMode?: ScanMode
  /**
   * Drop scan results weaker than this RSSI (dBm). Android 16 QPR2+ (API
   * 36.1) also passes it to the controller via
   * ScanSettings.Builder.setRssiThreshold so weak advertisements are dropped
   * before they reach the app; every platform still filters in-process.
   */
  rssiThreshold?: number
  /** Only report devices whose advertised/local name starts with this prefix. */
  namePrefix?: string
  /**
   * Only report devices whose advertised/local name equals this exactly.
   * Android: ScanFilter.setDeviceName. iOS: filtered in-process.
   */
  deviceName?: string
  /** Android only: only report this MAC address (ScanFilter.setDeviceAddress). */
  deviceAddress?: string
  /**
   * Only report devices advertising manufacturer data for this Bluetooth SIG
   * company identifier. Android: ScanFilter.setManufacturerData. iOS:
   * filtered in-process.
   */
  manufacturerId?: number
  /**
   * Hex prefix the manufacturer payload (after the company identifier) must
   * match. Requires manufacturerId.
   */
  manufacturerData?: string
  /**
   * Hex bit mask for manufacturerData, same length: 1 bits must match,
   * 0 bits are ignored.
   */
  manufacturerDataMask?: string
  /** Android: batch results and deliver them every N ms (0 = immediately). */
  reportDelayMs?: number
  /** Android: ScanSettings callback type. Defaults to 'allMatches'. */
  callbackType?: ScanCallbackType
  /** Android: ScanSettings match mode. Defaults to 'aggressive'. */
  matchMode?: ScanMatchMode
  /**
   * Android 8+: report only legacy advertisements (default true). Set false
   * to also receive extended advertisements.
   */
  legacy?: boolean
  /** Android 8+: PHY to scan on when legacy is false. */
  phy?: ScanPhy
  /**
   * Android 16 QPR2+ (API 36.1): active or passive scanning
   * (ScanSettings.Builder.setScanType). Ignored elsewhere.
   */
  scanType?: ScanType
}

export interface GATTDescriptor {
  uuid: string
  value?: string
  permissions?: string[]
}

export type GATTCharacteristicPermission =
  | 'read'
  | 'write'
  | 'readEncrypted'
  | 'writeEncrypted'
  | 'readEncryptedMitm'
  | 'writeEncryptedMitm'

// GATT Characteristic
export interface GATTCharacteristic {
  uuid: string
  properties: string[]
  /**
   * Access requirements for read/write properties. When omitted, readable and
   * writable properties retain their existing plaintext behavior.
   *
   * Android supports encrypted and authenticated-MITM permissions. CoreBluetooth
   * supports encrypted permissions but has no public authenticated-MITM option,
   * so iOS rejects authenticated-MITM permissions instead of weakening them.
   */
  permissions?: GATTCharacteristicPermission[]
  value?: string
  descriptors?: GATTDescriptor[]
}

// GATT Service
export interface GATTService {
  uuid: string
  characteristics: GATTCharacteristic[]
  includedServices?: string[]
}

export type PeripheralRequestMode = 'automatic' | 'manual'

export interface PeripheralRequestOptions {
  /**
   * `automatic` preserves the legacy static-value behavior. `manual` waits for
   * an explicit JS response and falls back to an ATT error on timeout.
   */
  mode?: PeripheralRequestMode
  /** Response timeout in milliseconds. Clamped natively to 100...30000. */
  timeoutMs?: number
}

export type PeripheralRequestStatus =
  | 'success'
  | 'invalidOffset'
  | 'readNotPermitted'
  | 'writeNotPermitted'
  | 'requestNotSupported'
  | 'unlikelyError'

export interface GATTQueueDiagnostic {
  deviceId: string
  activeOperation?: string
  activeTarget?: string
  queuedOperations: number
  activeDurationMs?: number
}

// Characteristic value
export interface CharacteristicValue {
  value: string
  serviceUUID: string
  characteristicUUID: string
}

export interface DescriptorValue {
  value: string
  serviceUUID: string
  characteristicUUID: string
  descriptorUUID: string
}

export interface ConnectOptions {
  /**
   * Reject (and cancel the attempt) if the link is not up within this many
   * milliseconds. Defaults to 15000, or no timeout when autoConnect is true.
   * Pass 0 to wait indefinitely.
   */
  timeoutMs?: number
  /**
   * Android: connectGatt(autoConnect = true), a background connection that
   * completes whenever the device comes into range. iOS 17+: enables
   * CBConnectPeripheralOptionEnableAutoReconnect so the system reconnects
   * after a link loss. Defaults to false.
   */
  autoConnect?: boolean
  /**
   * iOS: show a system alert when the peripheral connects while the app is
   * suspended (CBConnectPeripheralOptionNotifyOnConnectionKey). Ignored on
   * Android.
   */
  notifyOnConnection?: boolean
  /**
   * iOS: show a system alert when the peripheral disconnects while the app is
   * suspended (CBConnectPeripheralOptionNotifyOnDisconnectionKey). Ignored on
   * Android.
   */
  notifyOnDisconnection?: boolean
  /**
   * iOS: show a system alert for every notification received while the app
   * is suspended (CBConnectPeripheralOptionNotifyOnNotificationKey). Ignored
   * on Android.
   */
  notifyOnNotification?: boolean
  /**
   * iOS 13+: ask the system to require Apple Notification Center Service
   * (ANCS) authorization for this connection
   * (CBConnectPeripheralOptionRequiresANCS), so the accessory can read the
   * phone's notifications. Ignored on Android.
   */
  requiresANCS?: boolean
  /**
   * iOS 13+: bridge a Classic (BR/EDR) connection of a dual-mode accessory
   * to LE (CBConnectPeripheralOptionEnableTransportBridgingKey). Ignored on
   * Android.
   */
  enableTransportBridging?: boolean
  /**
   * iOS: wait this long before starting the connection
   * (CBConnectPeripheralOptionStartDelayKey, whole seconds). Ignored on
   * Android.
   */
  startDelayMs?: number
  /**
   * Android 17 QPR2+ (API 37.2), with autoConnect: only connect once the
   * signal is stronger than this many dBm (-127...20). A preference the
   * controller may ignore; pathlossThresholdDb wins when both are set.
   */
  rssiThresholdDbm?: number
  /**
   * Android 17 QPR2+ (API 37.2), with autoConnect: only connect once the path
   * loss is below this many dB (0...100). A preference the controller may
   * ignore.
   */
  pathlossThresholdDb?: number
  /**
   * Android 17+ (API 37): negotiate the largest MTU right after connecting
   * (the system default). Pass false to keep the MTU until requestMTU().
   */
  automaticMtu?: boolean
  /**
   * Android 17+ (API 37): use an existing link without holding it open; the
   * connection ends when no other GATT client needs it. Defaults to false.
   */
  opportunistic?: boolean
}

/**
 * One notification or indication value, delivered as raw bytes by
 * addCharacteristicNotificationListener().
 */
export interface CharacteristicNotification {
  deviceId: string
  serviceUUID: string
  characteristicUUID: string
  value: ArrayBuffer
}

/** A device the operating system reports as connected (by any app). */
export interface SystemConnectedDevice {
  /** Usable as a deviceId for connect(). */
  id: string
  name?: string
}

/** One accessory filter for showDevicePicker(). */
export interface DevicePickerFilter {
  /**
   * Advertised service UUID. On iOS every filter needs this or a
   * manufacturerId, and it must be listed in
   * NSAccessorySetupBluetoothServices.
   */
  serviceUUID?: string
  /**
   * Android: the advertised name must start with this. iOS: the advertised
   * name must contain it (ASDiscoveryDescriptor.bluetoothNameSubstring).
   */
  namePrefix?: string
  /**
   * Bluetooth SIG company identifier of manufacturer data. On iOS it must be
   * listed in NSAccessorySetupBluetoothCompanyIdentifiers.
   */
  manufacturerId?: number
  /** Hex manufacturer payload to match. Requires manufacturerId. */
  manufacturerData?: string
  /** Hex bit mask for manufacturerData, same length. */
  manufacturerDataMask?: string
}

/**
 * How long the iOS 26+ accessory picker keeps looking before it gives up.
 * `unbounded` needs iOS 26.1.
 */
export type DevicePickerTimeout = 'short' | 'medium' | 'long' | 'unbounded'

export interface DevicePickerOptions {
  /** At least one filter. Android ORs them; iOS shows one picker item each. */
  filters: DevicePickerFilter[]
  /** iOS: name shown on the picker items. Defaults to "Accessory". */
  displayName?: string
  /**
   * Android: ask the user to confirm the first matching device instead of
   * showing a list (AssociationRequest.Builder.setSingleDevice). Ignored on
   * iOS.
   */
  singleDevice?: boolean
  /** iOS 26+: how long the picker searches. Ignored on Android. */
  discoveryTimeout?: DevicePickerTimeout
  /**
   * iOS: only offer accessories right next to the phone
   * (ASDiscoveryDescriptor.Range.immediate). Ignored on Android.
   */
  nearbyOnly?: boolean
  /** iOS: let the user rename the accessory during setup. Ignored on Android. */
  allowRename?: boolean
  /**
   * iOS: tell the user to finish setting up in the app afterwards. Ignored on
   * Android.
   */
  finishSetupInApp?: boolean
}

/**
 * A device the user granted to this app through the system device picker
 * (Android CompanionDeviceManager, iOS AccessorySetupKit).
 */
export interface AssociatedDevice {
  /**
   * Usable as a deviceId for connect(): the MAC address on Android, the
   * CoreBluetooth peripheral identifier on iOS. Empty when the platform did
   * not report one.
   */
  id: string
  name?: string
  /** Pass to removeAssociatedDevice(). */
  associationId: string
}

// Write type for characteristic writes
export type WriteType = 'write' | 'writeWithoutResponse'

/** Which write procedure getMaximumWriteLength() should report for. */
export type WriteLengthType = 'withResponse' | 'withoutResponse'

export type BluetoothPhy = 'le1m' | 'le2m' | 'leCoded'

export type BluetoothPhyOption = 'none' | 's2' | 's8'

export interface PhyStatus {
  txPhy: BluetoothPhy
  rxPhy: BluetoothPhy
}

export type ConnectionPriority = 'balanced' | 'high' | 'lowPower'

export type BondState = 'none' | 'bonding' | 'bonded' | 'unsupported'

/**
 * LE connection subrating modes (Android 16 QPR2+ / API 36.1,
 * BluetoothGatt.SUBRATE_MODE_*). `off` disables subrating; `low`, `balanced`
 * and `high` trade latency for power.
 */
export type SubrateMode = 'off' | 'low' | 'balanced' | 'high'

/** Android BluetoothDevice.getType(). */
export type BluetoothDeviceType = 'classic' | 'le' | 'dual' | 'unknown'

export interface BondedDevice {
  /** MAC address; usable as a deviceId for connect()/connectClassic(). */
  id: string
  name?: string
  type: BluetoothDeviceType
}

/** Physical transport of a dual-mode link. */
export type LinkTransport = 'le' | 'bredr'

/** Transport for disconnectAcl(); `auto` drops every link to the device. */
export type AclTransport = 'auto' | 'le' | 'bredr'

/** Security state of the link to one device, from getLinkStatus(). */
export interface LinkStatus {
  /** Any app or the system has an open connection on this transport. */
  connected: boolean
  encrypted: boolean
  /** `e0`, `aes` or `unknown`; absent while the link is not encrypted. */
  encryptionAlgorithm?: string
  /** Encryption key size in bytes. */
  keySize?: number
  /** Bonded on this transport. Before Android 17 (API 37): on any transport. */
  bonded: boolean
  /**
   * Android 17+ (API 37): how the bond was made: `bredrLegacy`, `bredrSsp`,
   * `leLegacy`, `secureConnections` or `unknown`.
   */
  pairingAlgorithm?: string
  /** `bondKeyMissing` reports since the last successful encrypted connection. */
  keyMissingCount: number
}

/** Which measurement a ranging session uses. */
export type RangingTechnology = 'channelSounding' | 'rssi'

/**
 * Role of this device in a ranging session. Only the initiator receives
 * results.
 */
export type RangingRole = 'initiator' | 'responder'

/** How often results arrive; see the README for the intervals. */
export type RangingUpdateRate = 'normal' | 'infrequent' | 'frequent'

export type RangingEnvironment = 'unknown' | 'indoor' | 'outdoor'

export type RangingSight = 'unknown' | 'lineOfSight' | 'nonLineOfSight'

/** Why a ranging technology can or cannot be used right now. */
export type RangingAvailability =
  | 'available'
  | 'unsupported'
  | 'disabledByUser'
  | 'disabledByRegulation'
  | 'disabledByPolicy'

export interface RangingOptions {
  /** Defaults to 'channelSounding'. iOS has no 'rssi' sessions. */
  technology?: RangingTechnology
  /** Defaults to 'initiator', the only role on iOS. */
  role?: RangingRole
  /** Android only. Defaults to 'normal'. */
  updateRate?: RangingUpdateRate
  /**
   * Android Channel Sounding security level, 1 (default) or 4. Check
   * getRangingCapabilities().channelSoundingSecurityLevels.
   */
  securityLevel?: number
  /** Android Channel Sounding hint about the surroundings. */
  environment?: RangingEnvironment
  /** Android Channel Sounding hint about obstacles. */
  sight?: RangingSight
  /** Android: end the session after this many measurements (1...65535). */
  measurementLimit?: number
}

export interface RangingCapabilities {
  channelSounding: RangingAvailability
  rssi: RangingAvailability
  /** Android: Channel Sounding security levels the hardware supports. */
  channelSoundingSecurityLevels: number[]
}

/** Peripheral role: connection latency to ask a central for. */
export type ConnectionLatency = 'low' | 'medium' | 'high'

export interface SystemConnectionEventOptions {
  /**
   * iOS: report peripherals exposing any of these services. iOS needs
   * serviceUUIDs or deviceIds. Android cannot filter by service and ignores
   * this.
   */
  serviceUUIDs?: string[]
  /** Only report these devices. */
  deviceIds?: string[]
}

export interface BluetoothCapabilities {
  platform: string
  supportsBleCentral: boolean
  supportsBlePeripheral: boolean
  supportsDescriptors: boolean
  supportsIncludedServices: boolean
  supportsMtu: boolean
  supportsPhy: boolean
  supportsBonding: boolean
  supportsExtendedAdvertising: boolean
  supportsL2cap: boolean
  supportsClassicBluetooth: boolean
  supportsBackgroundBle: boolean
  supportsMultipeerConnectivity: boolean
  /**
   * The hardware supports Bluetooth Channel Sounding. iOS 27+:
   * CBCentralManager.supports(.channelSounding) (N1-chip iPhone, region).
   * Android 16+: PackageManager.FEATURE_BLUETOOTH_LE_CHANNEL_SOUNDING. Use
   * getRangingCapabilities() to learn whether it is currently enabled.
   */
  supportsChannelSounding: boolean
  /** Android 16+ (API 36): RSSI ranging sessions through RangingManager. */
  supportsRssiRanging: boolean
  /**
   * The hardware can receive extended advertisements. iOS:
   * CBCentralManager.supports(.extendedScanAndConnect). Android 8+:
   * BluetoothAdapter.isLeExtendedAdvertisingSupported.
   */
  supportsExtendedScan: boolean
  /** Android 8+: the controller can send periodic advertising. */
  supportsPeriodicAdvertising: boolean
  /**
   * Android 12+ with companion device setup: startObservingDevicePresence()
   * is available. Always false on iOS.
   */
  supportsDevicePresence: boolean
  /**
   * Android 17+ (API 37): BluetoothAdapter.isLeHighDataThroughputPhySupported()
   * reports FEATURE_SUPPORTED. Always false on iOS and older Android.
   */
  supportsLeHighDataThroughputPhy: boolean
  /**
   * Android 16 QPR2+ (API 36.1): requestSubrateMode() is available. Whether
   * the controller and the peer accept a subrate request is only known per
   * connection. Always false on iOS.
   */
  supportsConnectionSubrating: boolean
  /**
   * showDevicePicker() is available: Android 8+ (CompanionDeviceManager) or
   * iOS 18+ (AccessorySetupKit) with NSAccessorySetupKitSupports declared.
   */
  supportsDevicePicker: boolean
}

// Advertising options for startAdvertising
export interface AdvertisingOptions {
  serviceUUIDs: string[]
  localName?: string
  manufacturerData?: string
  manufacturerCompanyId?: number
  manufacturerDataEntries?: ManufacturerDataEntry[]
  advertisingData?: AdvertisingDataTypes
}

export interface ExtendedAdvertisingOptions {
  serviceUUIDs?: string[]
  localName?: string
  manufacturerData?: string
  manufacturerCompanyId?: number
  manufacturerDataEntries?: ManufacturerDataEntry[]
  advertisingData?: AdvertisingDataTypes
  connectable?: boolean
  scannable?: boolean
  legacyMode?: boolean
  anonymous?: boolean
  includeTxPower?: boolean
  interval?: number
  /**
   * Requested TX power in dBm. Android accepts -127...1 dBm, or -127...20 dBm
   * on Android 17+ (API 37); values above the limit are clamped.
   */
  txPowerLevel?: number
  /**
   * Advertise at the strongest power the controller offers. Android 17+
   * (API 37) uses TX_POWER_MAX_AVAILABLE (up to 20 dBm); older releases use
   * TX_POWER_MAX (1 dBm). Overrides txPowerLevel when true.
   */
  maxTxPower?: boolean
  primaryPhy?: BluetoothPhy
  secondaryPhy?: BluetoothPhy
  /** Android 14+: set the LE General Discoverable flag. Defaults to true. */
  discoverable?: boolean
  /** Data for the scan response. Needs scannable: true. */
  scanResponseData?: AdvertisingDataTypes
  /**
   * Stop on its own after this many milliseconds (10 ms steps, at most
   * 655350). 0 or omitted advertises until stopped.
   */
  durationMs?: number
  /** Stop after this many extended advertising events (0...255, 0 = no limit). */
  maxEvents?: number
  /**
   * Also send a periodic advertising train. Needs a non-connectable,
   * non-scannable, non-legacy, non-anonymous set and
   * supportsPeriodicAdvertising.
   */
  periodic?: PeriodicAdvertisingOptions
}

export interface PeriodicAdvertisingOptions {
  /** 100...81918.75 ms in 1.25 ms steps. Defaults to 100. */
  intervalMs?: number
  includeTxPower?: boolean
  data?: AdvertisingDataTypes
}

/** New payloads for a running advertising set; omitted ones stay as they are. */
export interface ExtendedAdvertisingUpdate {
  advertisingData?: AdvertisingDataTypes
  scanResponseData?: AdvertisingDataTypes
  /** Only for sets started with `periodic`. */
  periodicData?: AdvertisingDataTypes
}

export interface BackgroundSessionOptions {
  serviceUUIDs: string[]
  localName?: string
  allowDuplicates?: boolean
  scanMode?: ScanMode
  androidNotificationChannelId?: string
  androidNotificationChannelName?: string
  androidNotificationTitle?: string
  androidNotificationText?: string
}

export type MultipeerEncryptionPreference = 'none' | 'optional' | 'required'

export type MultipeerPeerState = 'notConnected' | 'connecting' | 'connected'

export interface MultipeerDiscoveryInfoEntry {
  key: string
  value: string
}

/**
 * iOS Local Network privacy state, which Apple Multipeer Connectivity needs.
 * `notDetermined`: the user has not answered the prompt within the timeout.
 * `unavailable`: the probe could not run.
 */
export type LocalNetworkPermissionState =
  | 'granted'
  | 'denied'
  | 'notDetermined'
  | 'unavailable'

export interface MultipeerSessionOptions {
  /**
   * Bonjour service type, 1-15 chars: lowercase letters, numbers, hyphen.
   * Example: "anonmesh" or "munim-chat".
   */
  serviceType: string
  displayName?: string
  discoveryInfo?: MultipeerDiscoveryInfoEntry[]
  /**
   * Defaults to false. Prefer inviting a selected peer explicitly.
   */
  autoInvite?: boolean
  /**
   * Defaults to false. Setting this to true explicitly accepts all incoming
   * invitations; otherwise use acceptMultipeerInvitation/rejectMultipeerInvitation.
   */
  autoAcceptInvitations?: boolean
  inviteTimeout?: number
  encryptionPreference?: MultipeerEncryptionPreference
}

export interface MultipeerPeer {
  id: string
  displayName: string
  state: MultipeerPeerState
  discoveryInfo?: MultipeerDiscoveryInfoEntry[]
}

export interface L2CAPChannel {
  id: string
  psm: number
  deviceId?: string
}

export interface MunimBluetooth
  extends HybridObject<{ ios: 'swift'; android: 'kotlin' }> {
  // ========== Peripheral Features ==========

  /**
   * Start advertising as a Bluetooth peripheral with platform-aware advertising data.
   *
   * @param options - An object with serviceUUIDs (string[]) and advertising data types.
   *                  iOS only advertises local name and service UUIDs.
   *                  This must be a plain JS object (no Maps/Sets/functions).
   */
  startAdvertising(options: AdvertisingOptions): void

  /**
   * Update advertising data while advertising is active.
   *
   * @param advertisingData - The new advertising data to use.
   */
  updateAdvertisingData(advertisingData: AdvertisingDataTypes): void

  /**
   * Get current advertising data.
   *
   * @returns Promise resolving to current advertising data.
   */
  getAdvertisingData(): Promise<AdvertisingDataTypes>

  /**
   * Stop BLE advertising.
   */
  stopAdvertising(): void

  /**
   * Set GATT services and characteristics for the Bluetooth peripheral.
   *
   * @param services - An array of service objects, each with a uuid and an array of characteristics.
   *                  This must be serializable to a plain JS array (no Maps/Sets/functions).
   */
  setServices(services: GATTService[], requestOptions: PeripheralRequestOptions): void

  /**
   * Update a local peripheral characteristic value and optionally notify/indicate
   * subscribed centrals.
   *
   * @param serviceUUID - The UUID of the local GATT service.
   * @param characteristicUUID - The UUID of the local characteristic.
   * @param value - Hex-encoded value.
   * @param notify - When true, push the value to subscribed centrals.
   */
  updateCharacteristicValue(
    serviceUUID: string,
    characteristicUUID: string,
    value: string,
    notify?: boolean
  ): Promise<void>

  /**
   * Complete a pending manual peripheral read request. `useStoredValue`
   * answers with the characteristic's stored value and ignores `value`.
   */
  respondToPeripheralReadRequest(
    requestId: string,
    value: string,
    useStoredValue: boolean,
    status: PeripheralRequestStatus
  ): Promise<void>

  /** Accept or reject a pending manual peripheral write request. */
  respondToPeripheralWriteRequest(
    requestId: string,
    accept: boolean,
    status: PeripheralRequestStatus
  ): Promise<void>

  /** Commit or cancel an Android prepared-write transaction. */
  respondToPeripheralExecuteWriteRequest(
    requestId: string,
    accept: boolean
  ): Promise<void>

  // ========== Central/Manager Features ==========

  /**
   * Check if Bluetooth is enabled on the device.
   *
   * @returns Promise resolving to true if Bluetooth is enabled, false otherwise.
   */
  isBluetoothEnabled(): Promise<boolean>

  /**
   * Ask the user to turn Bluetooth on. Android shows the system
   * ACTION_REQUEST_ENABLE dialog (needs a foreground Activity and, on
   * Android 12+, BLUETOOTH_CONNECT) and resolves true when the user accepts.
   * iOS apps cannot enable Bluetooth; iOS resolves with whether it is on.
   */
  requestEnable(): Promise<boolean>

  /**
   * Request selected Bluetooth permissions (Android) or check authorization status (iOS).
   *
   * @param permissions - Android capabilities to request.
   * @returns Promise resolving to true if permissions are granted, false otherwise.
   */
  requestBluetoothPermission(permissions?: string[]): Promise<boolean>

  /**
   * Return the Bluetooth features this platform can support through public APIs.
   */
  getCapabilities(): Promise<BluetoothCapabilities>

  /**
   * Start scanning for BLE devices.
   *
   * @param options - Optional scan configuration including service UUIDs to filter by.
   */
  startScan(options: ScanOptions): void

  /**
   * Stop scanning for BLE devices.
   */
  stopScan(): void

  /**
   * Connect to a BLE device.
   *
   * @param deviceId - The unique identifier of the device to connect to.
   * @param options - Optional timeout and auto-connect behaviour.
   * @returns Promise resolving when connection is established or rejected.
   */
  connect(deviceId: string, options: ConnectOptions): Promise<void>

  /**
   * Disconnect from a BLE device.
   *
   * @param deviceId - The unique identifier of the device to disconnect from.
   */
  disconnect(deviceId: string): void

  /**
   * Discover GATT services for a connected device.
   *
   * @param deviceId - The unique identifier of the connected device.
   * @returns Promise resolving to array of discovered services.
   */
  discoverServices(deviceId: string): Promise<GATTService[]>

  /**
   * Read a characteristic value from a connected device.
   *
   * @param deviceId - The unique identifier of the connected device.
   * @param serviceUUID - The UUID of the service containing the characteristic.
   * @param characteristicUUID - The UUID of the characteristic to read.
   * @returns Promise resolving to the characteristic value.
   */
  readCharacteristic(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string
  ): Promise<CharacteristicValue>

  /**
   * Read a descriptor value from a connected BLE device.
   */
  readDescriptor(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string,
    descriptorUUID: string
  ): Promise<DescriptorValue>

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
  writeCharacteristic(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string,
    value: string,
    writeType: WriteType
  ): Promise<void>

  /**
   * Write a descriptor value on a connected BLE device.
   */
  writeDescriptor(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string,
    descriptorUUID: string,
    value: string
  ): Promise<void>

  /**
   * Subscribe to notifications/indications from a characteristic.
   *
   * @param deviceId - The unique identifier of the connected device.
   * @param serviceUUID - The UUID of the service containing the characteristic.
   * @param characteristicUUID - The UUID of the characteristic to subscribe to.
   */
  subscribeToCharacteristic(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string
  ): Promise<void>

  /**
   * Unsubscribe from notifications/indications from a characteristic.
   *
   * @param deviceId - The unique identifier of the connected device.
   * @param serviceUUID - The UUID of the service containing the characteristic.
   * @param characteristicUUID - The UUID of the characteristic to unsubscribe from.
   */
  unsubscribeFromCharacteristic(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string
  ): Promise<void>

  /**
   * Clear the OS GATT attribute cache for a connected device so the next
   * discoverServices() re-reads the remote database. Android uses the hidden
   * BluetoothGatt.refresh() and resolves with its result; iOS has no such API
   * (CoreBluetooth tracks Service Changed itself) and resolves false.
   */
  refreshGattCache(deviceId: string): Promise<boolean>

  /** Snapshot serialized per-device GATT queues for diagnostics. */
  getGattQueueDiagnostics(): Promise<GATTQueueDiagnostic[]>

  /**
   * Get list of currently connected devices.
   *
   * @returns Promise resolving to array of connected device IDs.
   */
  getConnectedDevices(): Promise<string[]>

  /**
   * Read RSSI (signal strength) for a connected device.
   *
  * @param deviceId - The unique identifier of the connected device.
  * @returns Promise resolving to RSSI value in dBm.
  */
  readRSSI(deviceId: string): Promise<number>

  /**
   * Request a BLE ATT MTU. Android negotiates the requested value. iOS
   * negotiates the MTU itself, so it ignores the requested value and resolves
   * with the MTU in effect (maximum write-without-response length + 3).
   */
  requestMTU(deviceId: string, mtu: number): Promise<number>

  /**
   * Largest value, in bytes, that a single characteristic write of the given
   * type can carry on this connection. Write-without-response values larger
   * than this are rejected; write-with-response values up to 512 bytes use a
   * long (prepared) write.
   */
  getMaximumWriteLength(
    deviceId: string,
    type: WriteLengthType
  ): Promise<number>

  /**
   * Ask for a connection interval profile. Android forwards this to
   * BluetoothGatt.requestConnectionPriority() and resolves with whether the
   * request was accepted. iOS picks connection parameters itself; it resolves
   * false without changing anything.
   */
  requestConnectionPriority(
    deviceId: string,
    priority: ConnectionPriority
  ): Promise<boolean>

  /**
   * Set preferred BLE PHY where supported.
   */
  setPreferredPhy(
    deviceId: string,
    txPhy: BluetoothPhy,
    rxPhy: BluetoothPhy,
    phyOption: BluetoothPhyOption
  ): Promise<void>

  /**
   * Read current BLE PHY where supported.
   */
  readPhy(deviceId: string): Promise<PhyStatus>

  /**
   * Return the current bond/pairing state for a device.
   */
  getBondState(deviceId: string): Promise<BondState>

  /**
   * Start platform pairing/bonding for a device.
   */
  createBond(deviceId: string): Promise<BondState>

  /**
   * List devices bonded (paired) with this phone. Android only; needs
   * BLUETOOTH_CONNECT on Android 12+. iOS exposes no bond list and resolves
   * an empty array.
   */
  getBondedDevices(): Promise<BondedDevice[]>

  /**
   * Remove an Android bond. Unsupported on iOS public APIs.
   */
  removeBond(deviceId: string): Promise<BondState>

  /**
   * Start BLE extended advertising where supported.
   */
  startExtendedAdvertising(options: ExtendedAdvertisingOptions): Promise<string>

  /**
   * Stop a BLE extended advertising set.
   */
  stopExtendedAdvertising(advertisingId: string): void

  /**
   * Replace payloads of a running advertising set without restarting it.
   * Resolves once the controller took every payload given. Android 8+.
   */
  updateExtendedAdvertising(
    advertisingId: string,
    update: ExtendedAdvertisingUpdate
  ): Promise<void>

  /**
   * Pause or resume an advertising set, keeping its data and its random
   * address. Android 8+.
   */
  setExtendedAdvertisingEnabled(
    advertisingId: string,
    enabled: boolean,
    durationMs: number,
    maxEvents: number
  ): Promise<void>

  /**
   * Change PHY, interval, TX power and the other parameters of a set. The set
   * must be paused with setExtendedAdvertisingEnabled(id, false) first. Data
   * fields of the options are ignored. Android 8+.
   */
  setExtendedAdvertisingParameters(
    advertisingId: string,
    options: ExtendedAdvertisingOptions
  ): Promise<void>

  /** Start or stop the periodic train of a set started with `periodic`. */
  setPeriodicAdvertisingEnabled(
    advertisingId: string,
    enabled: boolean
  ): Promise<void>

  /**
   * Publish a local L2CAP channel where supported. Encryption is required by
   * default; pass false explicitly to publish an insecure channel.
   */
  publishL2CAPChannel(encryptionRequired?: boolean): Promise<L2CAPChannel>

  /**
   * Stop a local L2CAP channel.
   */
  unpublishL2CAPChannel(psm: number): void

  /**
   * Open an outbound L2CAP channel to a BLE device.
   */
  openL2CAPChannel(deviceId: string, psm: number, encryptionRequired?: boolean): Promise<L2CAPChannel>

  /**
   * Close an L2CAP channel.
   */
  closeL2CAPChannel(channelId: string): void

  /**
   * Send hex data over an open L2CAP channel.
   */
  sendL2CAPData(channelId: string, value: string): Promise<void>

  /**
   * Start Classic Bluetooth discovery. Android only.
   */
  startClassicScan(): void

  /**
   * Stop Classic Bluetooth discovery. Android only.
   */
  stopClassicScan(): void

  /**
   * Connect to a Classic Bluetooth RFCOMM service. Android only.
   */
  connectClassic(deviceId: string, serviceUUID?: string): Promise<void>

  /**
   * Listen for incoming Classic Bluetooth RFCOMM connections. Android only.
   */
  startClassicServer(serviceUUID?: string, serviceName?: string): Promise<void>

  /**
   * Stop a Classic Bluetooth RFCOMM listener. Android only.
   */
  stopClassicServer(serviceUUID?: string): void

  /**
   * Disconnect a Classic Bluetooth device. Android only.
   */
  disconnectClassic(deviceId: string): void

  /**
   * Write hex data to a Classic Bluetooth RFCOMM connection. Android only.
   */
  writeClassic(deviceId: string, value: string): Promise<void>

  /**
   * Start a best-effort background BLE session.
   *
   * Android uses a foreground service so BLE can continue after the app leaves
   * the foreground, and restores scan/advertising/configured GATT services
   * after normal service process recreation. iOS relies on Bluetooth background
   * modes and CoreBluetooth state restoration, with terminated-state relaunch
   * still limited by Apple's current relaunch rules. User force-quit/force-stop
   * is controlled by the OS and cannot be bypassed.
   */
  startBackgroundSession(options: BackgroundSessionOptions): void

  /**
   * Stop the active background BLE session.
   */
  stopBackgroundSession(): void

  /**
   * iOS: trigger (or re-check) the Local Network privacy prompt that Apple
   * Multipeer Connectivity needs, by publishing and browsing a private Bonjour
   * service ("_munimbluetooth._tcp", which must be in NSBonjourServices; the
   * config plugin adds it). Resolves 'granted', 'denied', or 'notDetermined'
   * if the user has not answered within `timeoutMs` (default 30000, 1000 to
   * 120000). With access denied, Multipeer finds no peers and reports no
   * error, so call this before startMultipeerSession() to tell the user.
   * Android: resolves 'granted' (Multipeer is Apple-only and BLE does not use
   * the local network).
   */
  requestLocalNetworkPermission(
    timeoutMs?: number
  ): Promise<LocalNetworkPermissionState>

  /**
   * Start Apple Multipeer Connectivity discovery/session transport.
   *
   * iOS/iPadOS/macOS/tvOS only. Android cannot join Apple's Multipeer
   * Connectivity sessions and rejects the related promises.
   */
  startMultipeerSession(options: MultipeerSessionOptions): void

  /**
   * Stop the active Apple Multipeer Connectivity session.
   */
  stopMultipeerSession(): void

  /**
   * Invite a discovered Multipeer peer by runtime peer id.
   */
  inviteMultipeerPeer(peerId: string): void

  /**
   * Accept a pending incoming Multipeer invitation by its opaque runtime id.
   */
  acceptMultipeerInvitation(invitationId: string): void

  /**
   * Reject a pending incoming Multipeer invitation by its opaque runtime id.
   */
  rejectMultipeerInvitation(invitationId: string): void

  /**
   * Return discovered/connected Multipeer peers for this runtime session.
   */
  getMultipeerPeers(): Promise<MultipeerPeer[]>

  /**
   * Send hex data to connected Multipeer peers. Omit peerIds to broadcast to
   * all connected peers.
   */
  sendMultipeerMessage(
    value: string,
    peerIds?: string[],
    reliable?: boolean
  ): Promise<void>

  /**
   * Ask for an LE connection subrate mode. Android 16 QPR2+ (API 36.1) only:
   * resolves once the stack accepted the request, rejects with the reason
   * otherwise (for example when the device is not bonded or the controller
   * lacks subrating). The negotiated mode arrives as a `subrateChanged`
   * event. iOS and older Android reject as unsupported.
   */
  requestSubrateMode(deviceId: string, mode: SubrateMode): Promise<void>

  /**
   * Start a Bluetooth Channel Sounding (distance ranging) session as the
   * initiator, with a connected peripheral. iOS 27+ or Android 16+ (API 36)
   * on hardware that reports `supportsChannelSounding`; foreground only.
   * Results arrive as `channelSoundingResults` events, the end of the session
   * as `channelSoundingCompleted`. Rejects as unsupported elsewhere. Same as
   * startRangingSession() with the default options.
   */
  startChannelSoundingSession(deviceId: string): Promise<void>

  /**
   * Cancel the active Channel Sounding session with a peripheral.
   */
  stopChannelSoundingSession(deviceId: string): Promise<void>

  /**
   * Whether each ranging technology can be used right now. Android 16+
   * RangingManager capabilities; iOS 27+ reports Channel Sounding only.
   */
  getRangingCapabilities(): Promise<RangingCapabilities>

  /**
   * Measure the distance to a device. Android 16+ (API 36):
   * android.ranging.RangingManager with Channel Sounding or RSSI, needs the
   * RANGING permission. iOS 27+: Channel Sounding. Resolves once the session
   * is open; `rangingResults` and `rangingStopped` events follow.
   */
  startRangingSession(deviceId: string, options: RangingOptions): Promise<void>

  /** End the ranging session with a device. */
  stopRangingSession(deviceId: string): Promise<void>

  // ========== Link details ==========

  /**
   * Encryption and bond details of the link to a device. Android 16 QPR2+
   * (API 36.1); rejects as unsupported elsewhere.
   */
  getLinkStatus(deviceId: string, transport: LinkTransport): Promise<LinkStatus>

  /**
   * Cancel a bonding attempt started with createBond(). Android 17+ (API 37).
   */
  cancelBond(deviceId: string): Promise<void>

  /**
   * Drop the physical link to a device, including connections of other apps.
   * Android 17 QPR2+ (API 37.2), only for devices associated through
   * showDevicePicker(). Resolves once the request was accepted; the drop
   * itself arrives as `systemConnectionChanged` when
   * startSystemConnectionEvents() is on.
   */
  disconnectAcl(deviceId: string, transport: AclTransport): Promise<void>

  /**
   * GAP appearance value the system cached for a device, 0 when unknown.
   * Android 17 QPR2+ (API 37.2); rejects as unsupported elsewhere.
   */
  getAppearance(deviceId: string): Promise<number>

  /**
   * Report devices connecting to or disconnecting from the phone through any
   * app, as `systemConnectionChanged` events. iOS:
   * registerForConnectionEvents(options:). Android: ACL broadcasts.
   */
  startSystemConnectionEvents(
    options: SystemConnectionEventOptions
  ): Promise<void>

  /** Stop `systemConnectionChanged` events. */
  stopSystemConnectionEvents(): void

  /**
   * iOS 13+: whether the user lets this accessory read notifications (ANCS).
   * Rejects as unsupported on Android.
   */
  getAncsAuthorization(deviceId: string): Promise<boolean>

  /**
   * Peripheral role: longest value one notification to this central can
   * carry. iOS: CBCentral.maximumUpdateValueLength (the central must be
   * subscribed). Android: negotiated MTU minus 3.
   */
  getMaximumUpdateValueLength(centralId: string): Promise<number>

  /**
   * Peripheral role, iOS: ask for a connection latency with a subscribed
   * central (CBPeripheralManager.setDesiredConnectionLatency). Rejects as
   * unsupported on Android.
   */
  setDesiredConnectionLatency(
    centralId: string,
    latency: ConnectionLatency
  ): Promise<void>

  // ========== Binary fast path ==========

  /**
   * Read a characteristic and resolve with its raw bytes (no hex encoding).
   */
  readCharacteristicBytes(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string
  ): Promise<ArrayBuffer>

  /**
   * Write raw bytes to a characteristic. Same queueing and flow control as
   * writeCharacteristic(); the buffer is copied before this returns.
   */
  writeCharacteristicBytes(
    deviceId: string,
    serviceUUID: string,
    characteristicUUID: string,
    value: ArrayBuffer,
    writeType: WriteType
  ): Promise<void>

  /**
   * Peripheral role: set a local characteristic value from raw bytes and
   * optionally notify subscribers. With `notify`, the promise resolves once
   * the value was handed to the Bluetooth stack for every subscribed
   * central, so awaiting it paces the sender to the link.
   */
  updateCharacteristicValueBytes(
    serviceUUID: string,
    characteristicUUID: string,
    value: ArrayBuffer,
    notify: boolean
  ): Promise<void>

  /**
   * Deliver notifications/indications as raw bytes to one native listener.
   * Values are collected natively for `batchIntervalMs` (0 = deliver each
   * one immediately) and handed over in one call. Replaces any previous
   * listener.
   */
  setCharacteristicNotificationListener(
    listener: (notifications: CharacteristicNotification[]) => void,
    batchIntervalMs: number
  ): void

  /** Remove the native notification listener. */
  removeCharacteristicNotificationListener(): void

  /**
   * Deliver scan results in batches to one native listener. Within a batch a
   * device appears once, with its latest advertisement. Replaces any
   * previous listener.
   */
  setScanResultsListener(
    listener: (devices: BLEDevice[]) => void,
    batchIntervalMs: number
  ): void

  /** Remove the native scan results listener. */
  removeScanResultsListener(): void

  /**
   * Internal: how many JS listeners the event wrapper holds for a high-rate
   * event, so native code can skip building payloads nobody receives while
   * the batched listeners are in use.
   */
  setEventListenerCount(eventName: string, count: number): void

  // ========== System devices ==========

  /**
   * Devices the OS reports as connected, including ones connected by other
   * apps. iOS: retrieveConnectedPeripherals(withServices:) (serviceUUIDs is
   * required and must not be empty). Android: BluetoothManager
   * getConnectedDevices(GATT); Android cannot filter by service without
   * connecting, so serviceUUIDs is ignored.
   */
  getSystemConnectedDevices(
    serviceUUIDs: string[]
  ): Promise<SystemConnectedDevice[]>

  /**
   * Show the system accessory picker and resolve with the device the user
   * chose. Android 8+: CompanionDeviceManager.associate() (no location or
   * scan permission needed). iOS 18+: AccessorySetupKit
   * (ASAccessorySession.showPicker); the app must declare
   * NSAccessorySetupKitSupports and NSAccessorySetupBluetoothServices (the
   * config plugin's `accessorySetup` option). Rejects when the user cancels.
   */
  showDevicePicker(options: DevicePickerOptions): Promise<AssociatedDevice>

  /** Devices previously granted through showDevicePicker(). */
  getAssociatedDevices(): Promise<AssociatedDevice[]>

  /** Revoke a device granted through showDevicePicker(). */
  removeAssociatedDevice(associationId: string): Promise<void>

  /**
   * iOS 18+: show the system sheet that renames an accessory. Rejects as
   * unsupported on Android.
   */
  renameAssociatedDevice(associationId: string): Promise<void>

  /**
   * Android 12+: let the system watch for an associated device and report
   * `devicePresenceChanged`, waking the app when it is not running. Needs the
   * REQUEST_OBSERVE_COMPANION_DEVICE_PRESENCE permission.
   */
  startObservingDevicePresence(associationId: string): Promise<void>

  /** Stop watching for an associated device. */
  stopObservingDevicePresence(associationId: string): Promise<void>

  // ========== Event Management ==========

  /**
   * Add an event listener.
   *
   * @param eventName - The name of the event to listen for.
   */
  addListener(eventName: string): void

  /**
   * Remove event listeners.
   *
   * @param count - Number of listeners to remove.
   */
  removeListeners(count: number): void
}
