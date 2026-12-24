<!-- Banner Image -->

<p align="center">
  <a href="https://github.com/munimtechnologies/munim-bluetooth">
    <img alt="Munim Technologies Bluetooth" height="128" src="./.github/resources/banner.png?v=3">
    <h1 align="center">munim-bluetooth</h1>
  </a>
</p>

<p align="center">
   <a aria-label="Package version" href="https://www.npmjs.com/package/munim-bluetooth" target="_blank">
    <img alt="Package version" src="https://img.shields.io/npm/v/munim-bluetooth.svg?style=flat-square&label=Version&labelColor=000000&color=0066CC" />
  </a>
  <a aria-label="Package is free to use" href="https://github.com/munimtechnologies/munim-bluetooth/blob/main/LICENSE" target="_blank">
    <img alt="License: Apache-2.0" src="https://img.shields.io/badge/License-Apache%202.0-success.svg?style=flat-square&color=33CC12" target="_blank" />
  </a>
  <a aria-label="package downloads" href="https://www.npmtrends.com/munim-bluetooth" target="_blank">
    <img alt="Downloads" src="https://img.shields.io/npm/dm/munim-bluetooth.svg?style=flat-square&labelColor=gray&color=33CC12&label=Downloads" />
  </a>
  <a aria-label="total package downloads" href="https://www.npmjs.com/package/munim-bluetooth" target="_blank">
    <img alt="Total Downloads" src="https://img.shields.io/npm/dt/munim-bluetooth.svg?style=flat-square&labelColor=gray&color=0066CC&label=Total%20Downloads" />
  </a>
</p>

<p align="center">
  <a aria-label="try with expo" href="https://docs.expo.dev/"><b>Works with Expo</b></a>
&ensp;•&ensp;
  <a aria-label="documentation" href="https://github.com/munimtechnologies/munim-bluetooth#readme">Read the Documentation</a>
&ensp;•&ensp;
  <a aria-label="report issues" href="https://github.com/munimtechnologies/munim-bluetooth/issues">Report Issues</a>
</p>

<h6 align="center">Follow Munim Technologies</h6>
<p align="center">
  <a aria-label="Follow Munim Technologies on GitHub" href="https://github.com/munimtechnologies" target="_blank">
    <img alt="Munim Technologies on GitHub" src="https://img.shields.io/badge/GitHub-222222?style=for-the-badge&logo=github&logoColor=white" target="_blank" />
  </a>&nbsp;
  <a aria-label="Follow Munim Technologies on LinkedIn" href="https://linkedin.com/in/sheehanmunim" target="_blank">
    <img alt="Munim Technologies on LinkedIn" src="https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white" target="_blank" />
  </a>&nbsp;
  <a aria-label="Visit Munim Technologies Website" href="https://munimtech.com" target="_blank">
    <img alt="Munim Technologies Website" src="https://img.shields.io/badge/Website-0066CC?style=for-the-badge&logo=globe&logoColor=white" target="_blank" />
  </a>
</p>

## Introduction

**munim-bluetooth** is a comprehensive React Native Bluetooth library for BLE central/peripheral work, Android-only Classic Bluetooth APIs, LE L2CAP channels where the OS exposes them, and Apple Multipeer Connectivity for iOS/iPadOS peer messaging. It lets your React Native app advertise services, scan, connect, read, write, subscribe, exchange nearby peer messages, and check platform capabilities before using optional APIs.

**Fully compatible with Expo!** Works seamlessly with both Expo managed and bare workflows.

**Built with React Native's Nitro modules architecture** for high performance and reliability.

**Note**: Bluetooth is heavily platform-gated. This library exposes the features that iOS and Android make available to third-party apps, and it reports unsupported OS-level capabilities through `getCapabilities()` or explicit unsupported errors instead of silently pretending they work.

## Table of contents

- [📚 Documentation](#-documentation)
- [🚀 Features](#-features)
- [Platform Support Matrix](#platform-support-matrix)
- [High-throughput data](#high-throughput-data)
- [System device picker](#system-device-picker)
- [Ranging](#ranging)
- [📦 Installation](#-installation)
- [Device-to-Device Messaging](#device-to-device-messaging)
- [Background and Terminated Behavior](#background-and-terminated-behavior)
- [⚡ Quick Start](#-quick-start)
- [🔧 API Reference](#-api-reference)
- [📖 Usage Examples](#-usage-examples)
- [🔍 Troubleshooting](#-troubleshooting)
- [👏 Contributing](#-contributing)
- [📄 License](#-license)

## 📚 Documentation

<p>Learn about building BLE apps <a aria-label="documentation" href="https://github.com/munimtechnologies/munim-bluetooth#readme">in our documentation!</a></p>

- [Getting Started](#-installation)
- [API Reference](#-api-reference)
- [Usage Examples](#-usage-examples)
- [Troubleshooting](#-troubleshooting)

## 🚀 Features

### Peripheral Mode

- 🔵 **BLE Peripheral Mode**: Transform your React Native app into a BLE peripheral device
- 📡 **Service Advertising**: Advertise custom GATT services with multiple characteristics
- 🔄 **Real-time Communication**: Support for read, write, and notify operations
- ✅ **Platform-Aware BLE Advertising**: Use service UUIDs and local names cross-platform, plus Android advertising payload data where the OS allows it
- 🔧 **Dynamic Updates**: Update advertising data while advertising is active

### Central Mode

- 🔍 **Device Scanning**: Scan for BLE devices with filtering options
- 🔗 **Device Connection**: Connect and disconnect from BLE devices
- 📊 **GATT Operations**: Discover services, read/write characteristics
- 🔔 **Notifications**: Subscribe to characteristic notifications/indications
- 📶 **RSSI Monitoring**: Read signal strength for connected devices

### Additional Features

- 📱 **Cross-platform**: Works on both iOS and Android
- 🧭 **Capability Reporting**: `getCapabilities()` reports platform and hardware support before you call optional APIs
- 🕸️ **Apple Multipeer Transport**: iOS/iPadOS devices can discover, invite, and message nearby peers with Apple's Multipeer Connectivity
- 🧵 **LE L2CAP Channels**: Stream payloads over LE Credit Based Channels on supported iOS and Android versions
- 🔌 **Android Classic Bluetooth**: Android RFCOMM client/server messaging for SPP-style devices
- 🎯 **TypeScript Support**: Full TypeScript definitions included
- ⚡ **High Performance**: Built with React Native's Nitro modules architecture; binary (`ArrayBuffer`) read/write/notification paths, natively batched scan results and notifications, and flow-controlled writes and notifications
- 📏 **Distance Ranging**: Bluetooth Channel Sounding on iOS 27+ and Android 16+, plus RSSI ranging on Android 16+, behind one API
- 🪪 **System Device Picker**: `showDevicePicker()` uses Android CompanionDeviceManager and iOS 18+ AccessorySetupKit, so users can pick an accessory without granting location or broad Bluetooth scan access
- 🚀 **Expo Compatible**: Works seamlessly with Expo managed and bare workflows
- 🔐 **Permission Handling**: Built-in permission request helpers

## Platform Support Matrix

| Capability | iOS | Android | Notes |
| --- | --- | --- | --- |
| Peripheral advertising | ✅ | ✅ | iOS only allows CoreBluetooth-supported advertising keys such as local name and service UUIDs. Android splits primary advertising data and scan response data to stay within BLE size limits. |
| Peripheral GATT services | ✅ | ✅ | Read and write requests are handled natively on both platforms. Characteristics can require encrypted access; authenticated-MITM permissions are Android-only because CoreBluetooth has no matching public option. |
| Peripheral notify/indicate subscriptions | ✅ | ✅ | Subscribe/unsubscribe events are emitted when centrals change CCC state. |
| Central scan | ✅ | ✅ | Service UUID, name, and manufacturer filters on both platforms (iOS applies name/manufacturer in-process); Android also takes address filters and `ScanSettings`. Android scan failures, including its 5-starts-per-30-seconds throttle, emit `scanFailed`. |
| Central connect/disconnect | ✅ | ✅ | `connect()` times out after 15 seconds by default (`timeoutMs` configurable); `autoConnect` maps to Android background connect and iOS 17+ auto-reconnect. Android 17 QPR2+ (API 37.2) can wait for an RSSI or path-loss threshold. |
| Central service discovery | ✅ | ✅ | Emits `servicesDiscovered` in addition to resolving the Promise. Native timeout rejects if callbacks do not arrive. |
| Central characteristic read | ✅ | ✅ | Resolves with hex-encoded values. Native timeout rejects if callbacks do not arrive. |
| Central characteristic write | ✅ | ✅ | Supports `write` and `writeWithoutResponse`. With-response writes have native timeout protection; write-without-response is flow controlled, and `getMaximumWriteLength()` reports the payload limit. |
| Central descriptor read/write | ✅ | ✅ | Uses `readDescriptor()` and `writeDescriptor()` with hex-encoded values. Native timeout rejects if callbacks do not arrive. |
| Central notify/indicate subscription | ✅ | ✅ | Values emit through `characteristicValueChanged` (hex), or as `ArrayBuffer`s in native batches through `addCharacteristicNotificationListener()`. |
| Binary data path | ✅ | ✅ | `readCharacteristicBytes()`, `writeCharacteristicBytes()`, `writeCharacteristicChunks()`, `updateCharacteristicValueBytes()` take and return `ArrayBuffer`s instead of hex strings. |
| Batched scan results | ✅ | ✅ | `addScanResultsListener()` delivers one array per interval with one entry per device. |
| Peripheral notification pacing | ✅ | ✅ | `updateCharacteristicValue(…, notify)` resolves when the stack took the value (iOS `peripheralManagerIsReady`, Android `onNotificationSent`), so awaiting it streams without drops. |
| System device picker | ✅ | ✅ | `showDevicePicker()`: iOS 18+ AccessorySetupKit (declare `NSAccessorySetupKitSupports`), Android 8+ CompanionDeviceManager. |
| System-connected devices | ✅ | ✅ | `getSystemConnectedDevices()`: iOS `retrieveConnectedPeripherals(withServices:)` (service UUIDs required); Android `BluetoothManager.getConnectedDevices(GATT)` (no service filter). |
| Connection alerts / ANCS | ✅ | ➖ | iOS `connect()` options `notifyOnConnection`, `notifyOnDisconnection`, `notifyOnNotification`, `requiresANCS`, `enableTransportBridging`, plus `getAncsAuthorization()` and `ancsAuthorizationChanged`; Android ignores the options. |
| Connections made by other apps | ✅ | ✅ | `startSystemConnectionEvents()` and `systemConnectionChanged`: iOS `registerForConnectionEvents` (service UUIDs or device ids required), Android ACL broadcasts. |
| Device presence (wakes the app) | ❌ | ✅ | Android 12+: `startObservingDevicePresence()` for devices associated through `showDevicePicker()`; opt-in manifest service. |
| Rename an associated device | ✅ | ❌ | iOS 18+ `renameAssociatedDevice()` shows the AccessorySetupKit sheet. |
| Peripheral: value length / latency per central | ✅ | ➖ | `getMaximumUpdateValueLength()` on both; `setDesiredConnectionLatency()` is iOS-only. |
| RSSI read | ✅ | ✅ | Resolves with dBm. |
| ATT MTU request | ➖ | ✅ | Android negotiates the requested MTU. iOS negotiates the MTU itself; `requestMTU()` resolves with the MTU in effect. |
| Connection priority | ➖ | ✅ | Android `requestConnectionPriority()`; iOS resolves `false`. |
| GATT cache refresh / Service Changed | ✅ | ✅ | Both emit `servicesChanged` (Android 12+). `refreshGattCache()` is Android-only; iOS resolves `false`. |
| Enable Bluetooth prompt | ❌ | ✅ | Android `requestEnable()` shows the system dialog; iOS resolves with the current state. |
| BLE PHY read/preference | ❌ | ✅ | Android 8+ supports `readPhy()` and `setPreferredPhy()` when hardware allows it. |
| Pairing/bond state | ❌ | ✅ | Android supports bond state, lists bonded devices (`getBondedDevices()`), and starts/removes bonds. iOS handles pairing automatically and does not expose bond management through CoreBluetooth. |
| Extended advertising | ❌ | ✅ | Android 8+ supports `startExtendedAdvertising()` on hardware with LE extended advertising, and changing the data, parameters and state of a running set. iOS does not expose BLE extended advertising. |
| Periodic advertising | ❌ | ✅ | Android 8+ can send a periodic train (`periodic` option) when `supportsPeriodicAdvertising`. Receiving one is not possible: Android's `PeriodicAdvertisingManager` is not a public API. |
| BLE L2CAP channel streams | ✅ | ✅ | iOS uses CoreBluetooth LE Credit Based Channels. Android requires Android 10+ for LE CoC sockets. Published and outbound channels require encryption by default. |
| Classic Bluetooth RFCOMM | ❌ | ✅ | Android supports discovery, SPP-style RFCOMM client connections, server/listener sockets, disconnect, write, and receive events. iOS apps cannot use public Classic Bluetooth RFCOMM APIs. |
| Connection subrating | ❌ | ✅ | Android 16 QPR2+ (API 36.1): `requestSubrateMode()` plus `subrateChanged` events. iOS picks connection parameters itself. |
| Connection parameters | ❌ | ✅ | Android 17 QPR2+ (API 37.2): `connectionParametersChanged` reports interval, latency and supervision timeout, in both roles. |
| Link security details | ❌ | ✅ | `getLinkStatus()` on Android 16 QPR2+ (API 36.1). `cancelBond()` on Android 17+, `disconnectAcl()` and `getAppearance()` on Android 17 QPR2+ (API 37.2). |
| Bond / encryption events | ❌ | ✅ | `bondStateChanged` for every device (with `bondLossReason` on API 36.1+), `bondKeyMissing` and `encryptionChanged` on Android 16+. |
| Bluetooth Channel Sounding (distance) | ✅ | ✅ | On hardware reporting `supportsChannelSounding`, foreground only. iOS 27+ (N1-chip iPhone, app built with Xcode 27); Android 16+ through `android.ranging`. The other device needs Bluetooth 6 Channel Sounding. |
| RSSI ranging (distance estimate) | ❌ | ✅ | Android 16+ (API 36): `startRangingSession(id, { technology: 'rssi' })`. |
| Apple Multipeer Connectivity | ✅ | ❌ | iOS/iPadOS devices can discover peers, approve incoming invitations explicitly, manually invite selected peers, and exchange encrypted messages. Android cannot join Apple's Multipeer sessions; use BLE/GATT for iOS-to-Android. |

Call `getCapabilities()` at runtime when you need optional behavior. Platform support can still vary by OS version, hardware, permissions, and app background state.

## High-throughput data

The hex-string APIs stay available, but data-heavy apps should use the
binary path: values cross the bridge as `ArrayBuffer`s, notifications and scan
results are collected natively and delivered in batches, and every write and
notification is flow controlled so nothing is dropped when the radio is busy.

```ts
import {
  addCharacteristicNotificationListener,
  addScanResultsListener,
  readCharacteristicBytes,
  updateCharacteristicValueBytes,
  writeCharacteristicBytes,
  writeCharacteristicChunks,
} from 'munim-bluetooth'

// Notifications as ArrayBuffers, at most one JS call per 16 ms.
const removeNotifications = addCharacteristicNotificationListener(
  (notifications) => {
    for (const { deviceId, characteristicUUID, value } of notifications) {
      const bytes = new Uint8Array(value)
      // ...
    }
  },
  { batchIntervalMs: 16 }
)

// Scan results: one array per 250 ms, one entry per device (latest RSSI).
const removeScan = addScanResultsListener((devices) => render(devices), {
  batchIntervalMs: 250,
})

const firmware: Uint8Array = await loadFirmware()
// Split into MTU-sized write-without-response chunks, sent in order with
// native flow control and up to 8 writes in flight.
await writeCharacteristicChunks(deviceId, SERVICE, DATA_CHAR, firmware)

await writeCharacteristicBytes(deviceId, SERVICE, CONTROL_CHAR, new Uint8Array([1]))
const version = new Uint8Array(
  await readCharacteristicBytes(deviceId, SERVICE, VERSION_CHAR)
)

// Peripheral role: awaiting each update paces the sender to the link.
for (const frame of frames) {
  await updateCharacteristicValueBytes(SERVICE, STREAM_CHAR, frame, true)
}
```

While a batched listener is active, the matching legacy events
(`characteristicValueChanged` for notifications, `deviceFound`/`onDeviceFound`/`scanResult`)
are only built and sent for event names that have an `addEventListener()`
subscriber, so the two paths do not both pay the cost. `bytesToHex()` and
`hexToBytes()` convert between the two representations.

## System device picker

`showDevicePicker()` shows the operating system's accessory picker. The user
chooses a device and the app gets access to it without the location or
nearby-devices scan permission. It returns an `id` you can pass to
`connect()`.

```ts
const device = await showDevicePicker({
  filters: [{ serviceUUID: '180D', namePrefix: 'Polar' }],
  displayName: 'Heart rate strap', // iOS picker label
})
await connect(device.id)
const granted = await getAssociatedDevices()
await renameAssociatedDevice(device.associationId) // iOS 18+, system sheet
await removeAssociatedDevice(device.associationId)
```

- **Android 8+**: `CompanionDeviceManager.associate()`. Filters may use
  `serviceUUID`, `namePrefix`, and `manufacturerId`/`manufacturerData`/
  `manufacturerDataMask`. `singleDevice: true` asks to confirm the first match.
- **iOS 18+**: AccessorySetupKit. Every filter needs a `serviceUUID` or a
  `manufacturerId`, and the app must declare `NSAccessorySetupKitSupports`
  (`Bluetooth`) and list what the filters use in
  `NSAccessorySetupBluetoothServices`,
  `NSAccessorySetupBluetoothCompanyIdentifiers` (two-byte hex strings such as
  `004C`) and `NSAccessorySetupBluetoothNames` (the Expo plugin's
  `accessorySetup` option does all of it). A filter that uses something
  undeclared rejects. `nearbyOnly`, `allowRename`, `finishSetupInApp` and, on
  iOS 26+, `discoveryTimeout` (`'short' | 'medium' | 'long' | 'unbounded'`,
  the last on iOS 26.1+) adjust the picker. Once the picker or
  `getAssociatedDevices()` was used, `associatedDevicesChanged` reports
  accessories being added, removed or changed, also from Settings. Declaring AccessorySetupKit changes how
  iOS authorizes CoreBluetooth for the app (see Apple's AccessorySetupKit
  documentation), so only declare it if the picker is how your app finds its
  accessory. Without the keys `getCapabilities().supportsDevicePicker` is
  false and the call rejects.

### Device presence (Android 12+)

Android can watch for a device the user picked and start your app's process
when it comes into range or connects:

```ts
addEventListener('devicePresenceChanged', ({ associationId, event }) => {
  // 'appeared' | 'disappeared' | 'connected' | 'disconnected' | 'associationRemoved'
})
await startObservingDevicePresence(device.associationId)
```

The system calls a service that your app has to declare. With the Expo plugin
set `"androidDevicePresence": true`; otherwise add this to
`AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.REQUEST_OBSERVE_COMPANION_DEVICE_PRESENCE" />

<application>
  <service
    android:name="com.munimbluetooth.MunimCompanionDeviceService"
    android:exported="true"
    android:permission="android.permission.BIND_COMPANION_DEVICE_SERVICE">
    <intent-filter>
      <action android:name="android.companion.CompanionDeviceService" />
    </intent-filter>
  </service>
</application>
```

It is not declared by default because an app may already have its own
`CompanionDeviceService`. `getCapabilities().supportsDevicePresence` tells
whether it is in place. The system starts the process, not your UI: events that
arrive before JavaScript runs are kept (the last 64) and delivered to the first
`devicePresenceChanged` listener. `disconnected`, `connected` and
`associationRemoved` need Android 16+.

## Ranging

Measure the distance to a connected device:

```ts
import {
  addEventListener,
  getRangingCapabilities,
  requestBluetoothPermission,
  startRangingSession,
  stopRangingSession,
} from 'munim-bluetooth'

await requestBluetoothPermission(['connect', 'ranging'])
const { channelSounding, rssi } = await getRangingCapabilities()

const remove = addEventListener('rangingResults', ({ distance, confidence }) => {
  if (distance != null) console.log(`${distance.toFixed(2)} m`, confidence)
})
await startRangingSession(deviceId, {
  technology: channelSounding === 'available' ? 'channelSounding' : 'rssi',
})
// ...
await stopRangingSession(deviceId) // rangingStopped follows
```

- **Channel Sounding** (`technology: 'channelSounding'`, the default) needs
  Bluetooth 6 Channel Sounding hardware on both sides: iOS 27+ on an N1-chip
  iPhone, or Android 16+ (API 36) with
  `getCapabilities().supportsChannelSounding`. Connect to the device first; Channel
  Sounding runs on an encrypted link, so on Android bond with it too.
- **RSSI** (`technology: 'rssi'`) is Android 16+ only and much less precise.
  iOS rejects it; use `readRSSI()` there.
- **Android permission**: `android.permission.RANGING`. Declare it (Expo plugin:
  add `"ranging"` to `androidBluetoothPermissions`) and request it with
  `requestBluetoothPermission(['ranging'])`.
- **Foreground only** on both platforms. Android closes the session with reason
  `systemPolicy` when the app goes to the background.
- One session per device. Only the initiator receives results; on Android the
  other phone can take part with `role: 'responder'`.

Android options (ignored on iOS):

| Option | Values |
| --- | --- |
| `updateRate` | `'normal'` (Channel Sounding 200 ms, RSSI 1 s), `'frequent'` (100 ms, 500 ms), `'infrequent'` (5 s, 3 s) |
| `securityLevel` | `1` (default) or `4`; see `channelSoundingSecurityLevels` in `getRangingCapabilities()` |
| `environment` | `'unknown'`, `'indoor'`, `'outdoor'` |
| `sight` | `'unknown'`, `'lineOfSight'`, `'nonLineOfSight'` |
| `measurementLimit` | End after this many measurements (1...65535) |

`getRangingCapabilities()` returns `'available'`, `'unsupported'`,
`'disabledByUser'`, `'disabledByRegulation'` or `'disabledByPolicy'` for
`channelSounding` and `rssi`.

## 📦 Installation

### React Native CLI

```bash
npm install munim-bluetooth react-native-nitro-modules
# or
yarn add munim-bluetooth react-native-nitro-modules
```

### Expo

```bash
npx expo install munim-bluetooth react-native-nitro-modules
```

> **Note**: This library requires Expo SDK 50+ and works with both managed and bare workflows. To support Nitro modules, you need React Native version v0.78.0 or higher.
>
> **Important**: This package requires a native development build in Expo. It does not work in Expo Go. After installing, run `npx expo run:ios`, `npx expo run:android`, or create a development build with EAS.

### iOS Setup

For iOS, the library is automatically linked. However, you need to add the following to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>This app uses Bluetooth for BLE communication</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>This app uses Bluetooth to create a peripheral device</string>
<key>NSLocalNetworkUsageDescription</key>
<string>This app uses the local network to discover and communicate with nearby peer devices</string>
<key>NSBonjourServices</key>
<array>
  <string>_munim-mesh._tcp</string>
  <string>_munim-mesh._udp</string>
  <string>_munimbluetooth._tcp</string>
</array>
```

**For Expo projects**, add these permissions to your `app.json`:

```json
{
  "expo": {
    "ios": {
      "infoPlist": {
        "NSBluetoothAlwaysUsageDescription": "This app uses Bluetooth for BLE communication",
        "NSBluetoothPeripheralUsageDescription": "This app uses Bluetooth to create a peripheral device",
        "NSLocalNetworkUsageDescription": "This app uses the local network to discover and communicate with nearby peer devices",
        "NSBonjourServices": ["_munim-mesh._tcp", "_munim-mesh._udp", "_munimbluetooth._tcp"]
      }
    }
  }
}
```

`_munim-mesh._udp` is required as well as `_munim-mesh._tcp`: Multipeer Connectivity browses both, and iOS's Local Network privacy blocks any service type missing from the list. `_munimbluetooth._tcp` is the private service `requestLocalNetworkPermission()` uses. With the included Expo config plugin, all three are declared automatically (both entries for each service type). For custom service types:

```json
{
  "expo": {
    "plugins": [
      [
        "munim-bluetooth",
        {
          "multipeerServiceTypes": ["anonmesh", "munim-mesh"],
          "localNetworkUsageDescription": "This app discovers nearby private wallet peers."
        }
      ]
    ]
  }
}
```

### Android Setup

The library does not merge optional Bluetooth permissions into your app. Declare only the capabilities your app uses.

For a central app that scans and connects, add:

```xml
<uses-permission android:name="android.permission.BLUETOOTH" android:maxSdkVersion="30" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" android:maxSdkVersion="30" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" android:maxSdkVersion="30" />
<uses-permission
  android:name="android.permission.BLUETOOTH_SCAN"
  android:usesPermissionFlags="neverForLocation" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
```

An app that connects to a known device without scanning can omit `BLUETOOTH_ADMIN`, `ACCESS_FINE_LOCATION`, and `BLUETOOTH_SCAN`. Add `BLUETOOTH_ADVERTISE` only when using peripheral advertising or background sessions that advertise.

The example above asserts that scan results are never used to derive physical location. This avoids a location permission on Android 12+ and is required for scan-result delivery on devices that enforce that distinction. Android may filter some beacon formats under this mode. If your app derives location from Bluetooth scans or needs every beacon format, remove `neverForLocation`, remove `android:maxSdkVersion="30"` from `ACCESS_FINE_LOCATION`, and request location permission at runtime.

**For Expo projects**, select capabilities through the included config plugin. Central mode is the default:

```json
{
  "expo": {
    "plugins": [
      [
        "munim-bluetooth",
        {
          "androidBluetoothPermissions": ["scan", "connect"]
        }
      ]
    ]
  }
}
```

Use `["connect"]` for connection-only apps, add `"advertise"` for peripheral/background advertising, and add `"ranging"` for [ranging](#ranging) on Android 16+. Set `androidBluetoothPermissions` to `false` to manage every Android permission outside the plugin.

To use `showDevicePicker()` on iOS, add the `accessorySetup` option. It declares `NSAccessorySetupKitSupports` (`Bluetooth`) and the AccessorySetupKit service UUIDs (and optional advertised names) in `Info.plist`:

```json
["munim-bluetooth", {
  "accessorySetup": {
    "bluetoothServices": ["0000180D-0000-1000-8000-00805F9B34FB"],
    "bluetoothNames": ["Polar"],
    "bluetoothCompanyIdentifiers": [107]
  }
}]
```

At least one of `bluetoothServices` and `bluetoothCompanyIdentifiers` is required.

On Android the plugin (and the library manifest) declares the optional `android.software.companion_device_setup` feature used by the picker.

**Build defaults.** The Android library compiles against `compileSdk` 37 (Android 17) with `minSdk` 24, matching React Native 0.89 (AGP 9.2, Kotlin 2.2; `targetSdk` 37). An app's `rootProject.ext` values (`compileSdkVersion`, `minSdkVersion`, `targetSdkVersion`, `ndkVersion`) override them. Android 16/17 APIs are only called behind runtime version checks, so the library still runs on Android 7.0+ devices.

## Device-to-Device Messaging

For phone-to-phone apps, treat advertising as discovery and GATT as the reliable message channel:

- A peripheral advertises one or more service UUIDs, defines writable/readable/notifiable characteristics with `setServices()`, and listens for `peripheralReadRequest`, `peripheralWriteRequest`, `peripheralSubscribed`, and `peripheralUnsubscribed`.
- A central scans for that service, connects, discovers services, reads or writes the characteristic, and subscribes for notifications through `characteristicValueChanged`.
- Multiple nearby centrals can connect, write, and subscribe at the same time. Track peers by `deviceId` on the central side and `centralId` on the peripheral side.

Advertising payload caveat: Android can advertise manufacturer data, service data, TX power, appearance, and related fields subject to BLE payload size and hardware limits. iOS public CoreBluetooth peripheral advertising only exposes local name and service UUIDs, so arbitrary relay bytes should go in a GATT characteristic for iOS-to-iOS and iOS-to-Android communication. If you need a tiny discovery hint on iOS, encode it into your advertised service UUID choice or local name with the normal privacy and size tradeoffs.

### Apple Multipeer Connectivity

For iOS-to-iOS or iPadOS-to-iOS communication, `startMultipeerSession()` exposes Apple's Multipeer Connectivity as a higher-level peer transport. It advertises and browses using a Bonjour service type and sends hex-encoded payloads to one peer or all connected peers. For security, discovery does not invite or accept unknown peers by default. The app must manually invite a selected discovered peer or accept/reject each incoming invitation.

```typescript
import {
  acceptMultipeerInvitation,
  addEventListener,
  inviteMultipeerPeer,
  rejectMultipeerInvitation,
  requestLocalNetworkPermission,
  sendMultipeerMessage,
  startMultipeerSession,
  stopMultipeerSession,
} from 'munim-bluetooth'

// Multipeer needs Local Network access. If it is denied, discovery finds no
// peers and reports no error, so check first (this shows the prompt once).
const access = await requestLocalNetworkPermission()
if (access !== 'granted') {
  showHint('Allow Local Network access in Settings > Privacy & Security > Local Network')
}

startMultipeerSession({
  serviceType: 'munim-mesh',
  displayName: 'Sheehan iPhone',
  discoveryInfo: [{ key: 'role', value: 'wallet-peer' }],
  encryptionPreference: 'required',
})

addEventListener('multipeerPeerFound', (peer) => {
  if (isExpectedPeer(peer)) {
    inviteMultipeerPeer(peer.id)
  }
})

addEventListener('multipeerInvitationReceived', (invitation) => {
  if (isExpectedPeerId(invitation.peerId)) {
    acceptMultipeerInvitation(invitation.invitationId)
  } else {
    rejectMultipeerInvitation(invitation.invitationId)
  }
})

addEventListener('multipeerPeerStateChanged', async (peer) => {
  if (peer.state === 'connected') {
    await sendMultipeerMessage('68656c6c6f', [peer.id], true)
  }
})

addEventListener('multipeerMessageReceived', ({ displayName, value }) => {
  console.log('message from', displayName, value)
})

// Later:
stopMultipeerSession()
```

Multipeer service types must be 1-15 lowercase letters/numbers/hyphens, and the matching Bonjour entries must be declared in iOS `Info.plist` as both `_<serviceType>._tcp` and `_<serviceType>._udp` (for example `_munim-mesh._tcp` and `_munim-mesh._udp`). The Expo config plugin adds both for `munim-mesh` by default and accepts a `multipeerServiceTypes` option for custom service types.

If two devices never find each other, check Local Network access first: with it denied (Settings > Privacy & Security > Local Network), iOS hides peers without any error. iOS asks only once per app, the first time it advertises or browses. `requestLocalNetworkPermission()` reports the state, so apps can tell users what to change.

Incoming invitations use opaque, runtime-only IDs. At most 32 are retained; they expire after the configured invitation timeout (capped at 60 seconds) and are rejected automatically. Setting `autoInvite` or `autoAcceptInvitations` to `true` is an explicit broad trust decision and should only be used when discovery itself is authenticated.

To prevent unbounded native memory growth while JavaScript is not observing events, iOS retains at most 256 queued events and approximately 1 MiB. Discovery/RSSI/latest-value events are coalesced first, and high-rate data events are dropped before lifecycle events when pressure remains.

## Background and Terminated Behavior

`startBackgroundSession()` starts a best-effort BLE session for apps that need nearby communication after the user leaves the app.

| State | iOS | Android |
| --- | --- | --- |
| App in background or suspended | Supported when `UIBackgroundModes` includes `bluetooth-central` and/or `bluetooth-peripheral`. The Expo config plugin adds both by default. | Supported through a foreground service with `connectedDevice` service type and a user-visible notification. |
| App terminated by the system | Best-effort CoreBluetooth state restoration is enabled when background modes are present. The package uses restoration identifiers and emits `backgroundSessionRestored` when CoreBluetooth restores central/peripheral state. On iOS 26 and later, Apple's Bluetooth relaunch rules require AccessorySetupKit eligibility for background relaunch, so arbitrary phone-to-phone BLE mesh apps should not depend on terminated-state relaunch. | The foreground service persists its session config and uses `START_STICKY`; if the process is recreated, it restores scan, advertising, and a native GATT characteristic store from the services configured with `setServices()`. |
| User force-quits / force-stops the app | Not supported by iOS for ongoing app-owned BLE work. The user has explicitly stopped the app. | Not supported after Android force stop. The OS prevents the app from running again until the user opens it or another allowed user/system action starts it. |

The Android background service is declared with `foregroundServiceType="connectedDevice"` only and starts with that type, which Android 14+ gates on the BLE runtime permissions the session already requires. The library does not declare `FOREGROUND_SERVICE_LOCATION` or a `location` service type. If your app needs location while backgrounded for its own reasons, declare that yourself (the location permission, `FOREGROUND_SERVICE_LOCATION`, and your own foreground service); do not widen this library's service type, because Android 14+ throws a `SecurityException` at `startForeground` when a declared type's permission is missing.

Background sessions are for keeping discovery and small GATT messages alive. They do not make JavaScript execute indefinitely. If the process is alive, normal JS events such as `peripheralWriteRequest` and `characteristicValueChanged` continue. After a system restart, iOS may relaunch the app only when Apple's current CoreBluetooth restoration rules allow it; Android restores native scan/advertise/GATT state in the foreground service, and app-specific business logic should reconcile state when the app opens again.

```typescript
import {
  requestBluetoothPermission,
  setServices,
  startBackgroundSession,
  stopBackgroundSession,
} from 'munim-bluetooth'

const hasBackgroundPermissions = await requestBluetoothPermission([
  'scan',
  'connect',
  'advertise',
])
if (!hasBackgroundPermissions) {
  throw new Error('Background Bluetooth permission was not granted')
}

setServices([
  {
    uuid: SERVICE_UUID,
    characteristics: [
      {
        uuid: CHARACTERISTIC_UUID,
        properties: ['read', 'write', 'writeWithoutResponse', 'notify'],
        permissions: ['readEncrypted', 'writeEncrypted'],
        value: '70696e67',
      },
    ],
  },
])

startBackgroundSession({
  serviceUUIDs: [SERVICE_UUID],
  localName: 'MunimPeer',
  scanMode: 'lowPower',
  androidNotificationTitle: 'Nearby mode',
  androidNotificationText: 'Keeping Bluetooth available nearby',
})

// Later:
stopBackgroundSession()
```

## ⚡ Quick Start

### Basic Usage - Peripheral Mode

```typescript
import {
  requestBluetoothPermission,
  startAdvertising,
  stopAdvertising,
  setServices,
} from 'munim-bluetooth'

const canAdvertise = await requestBluetoothPermission(['advertise'])
if (!canAdvertise) {
  throw new Error('Bluetooth advertising permission was not granted')
}

// Start advertising with basic options
startAdvertising({
  serviceUUIDs: ['180D', '180F'],
  localName: 'My Device',
})

// Set GATT services
setServices([
  {
    uuid: '180D',
    characteristics: [
      {
        uuid: '2A37',
        properties: ['read', 'write', 'writeWithoutResponse', 'notify'],
        value: '48656c6c6f20576f726c64',
      },
    ],
  },
])

// Stop advertising
stopAdvertising()
```

### Basic Usage - Central Mode

```typescript
import {
  addDeviceFoundListener,
  isBluetoothEnabled,
  requestBluetoothPermission,
  startScan,
  stopScan,
  connect,
  discoverServices,
  readCharacteristic,
  subscribeToCharacteristic,
} from 'munim-bluetooth'

const hasPermission = await requestBluetoothPermission(['scan', 'connect'])
if (!hasPermission) {
  throw new Error('Bluetooth permission was not granted')
}

const enabled = await isBluetoothEnabled()
if (!enabled) {
  throw new Error('Bluetooth is turned off')
}

const removeDeviceFoundListener = addDeviceFoundListener((device) => {
  console.log('Found device:', device.id, device.name)
})

startScan({
  serviceUUIDs: ['180D'],
  allowDuplicates: false,
  scanMode: 'balanced',
})

// Later, after choosing a discovered device ID:
await connect('device-id-here')
const services = await discoverServices('device-id-here')
const value = await readCharacteristic('device-id-here', '180D', '2A37')
subscribeToCharacteristic('device-id-here', '180D', '2A37')

// Cleanup when finished scanning
stopScan()
removeDeviceFoundListener()
```

### Peripheral Write and Subscribe Events

```typescript
import {
  addEventListener,
  setServices,
  startAdvertising,
  updateCharacteristicValue,
} from 'munim-bluetooth'

const SERVICE_UUID = '71f271d0-8f4c-4c4d-8a2d-6f3a9497b41d'
const CHARACTERISTIC_UUID = '4ad4a6d2-3f4a-477c-9832-5e0d8f7654d8'

setServices([
  {
    uuid: SERVICE_UUID,
    characteristics: [
      {
        uuid: CHARACTERISTIC_UUID,
        properties: ['read', 'write', 'writeWithoutResponse', 'notify'],
        value: '70696e67',
      },
    ],
  },
])

addEventListener('peripheralWriteRequest', ({ centralId, value }) => {
  console.log('Peer wrote', centralId, value)
  updateCharacteristicValue(SERVICE_UUID, CHARACTERISTIC_UUID, value, true)
})

addEventListener('peripheralSubscribed', ({ centralId }) => {
  console.log('Peer subscribed', centralId)
  updateCharacteristicValue(SERVICE_UUID, CHARACTERISTIC_UUID, '706f6e67', true)
})

startAdvertising({
  serviceUUIDs: [SERVICE_UUID],
  localName: 'MunimPeer',
})
```

### Advanced Usage with Android Advertising Data Types

```typescript
import {
  startAdvertising,
  updateAdvertisingData,
  getAdvertisingData,
  type AdvertisingDataTypes,
} from 'munim-bluetooth'

// Android advertising data configuration. iOS peripheral advertising only
// broadcasts service UUIDs/local name through public CoreBluetooth APIs.
const advertisingData: AdvertisingDataTypes = {
  // 0x01 - Flags (LE General Discoverable Mode, BR/EDR Not Supported)
  flags: 0x06,

  // 0x02-0x07 - Service UUIDs
  completeServiceUUIDs16: ['180D', '180F'],
  incompleteServiceUUIDs128: ['0000180D-0000-1000-8000-00805F9B34FB'],

  // 0x08-0x09 - Local Name
  completeLocalName: 'My Smart Device',
  shortenedLocalName: 'SmartDev',

  // 0x0A - Tx Power Level
  txPowerLevel: -12,

  // 0x14-0x15 - Service Solicitation
  serviceSolicitationUUIDs16: ['180D'],
  serviceSolicitationUUIDs128: ['0000180D-0000-1000-8000-00805F9B34FB'],

  // 0x16, 0x20, 0x21 - Service Data
  serviceData16: [
    { uuid: '180D', data: '0102030405' },
    { uuid: '180F', data: '060708090A' },
  ],
  serviceData32: [
    { uuid: '0000180D-0000-1000-8000-00805F9B34FB', data: '0B0C0D0E0F' },
  ],

  // 0x19 - Appearance (partial support)
  appearance: 0x03c0, // Generic Watch

  // 0x1F - Service Solicitation (32-bit)
  serviceSolicitationUUIDs32: ['0000180D'],

  // 0xFF - Manufacturer Specific Data
  manufacturerData: '4C000215FDA50693A4E24FB1AFCFC6EB0764782500010001C5',
}

// Start advertising with Android payload data and cross-platform service UUIDs.
startAdvertising({
  serviceUUIDs: ['180D', '180F'],
  advertisingData: advertisingData,
})

// Update advertising data dynamically
updateAdvertisingData({
  flags: 0x04,
  completeLocalName: 'Updated Device Name',
  txPowerLevel: -8,
})

// Get current advertising data
const currentData = await getAdvertisingData()
console.log('Current advertising data:', currentData)
```

## 🔧 API Reference

### Peripheral Functions

#### `startAdvertising(options)`

Starts BLE advertising with the specified options.

**Parameters:**

- `options` (object):
  - `serviceUUIDs` (string[]): Array of service UUIDs to advertise
  - `localName?` (string): Device name (legacy support)
  - `manufacturerData?` (string): Manufacturer data in hex format (legacy Android advertising support)
  - `advertisingData?` (AdvertisingDataTypes): Platform-aware advertising data. Android can advertise payload fields; iOS advertises local name and service UUIDs.

BLE legacy advertisements have a small payload. When advertising 128-bit
service UUIDs on iOS, keep `localName` short or omit it so the service UUID stays
discoverable by Android service-filtered scans. For maximum interoperability,
scan without a native filter and validate the discovered service UUID or local
name in application code.

#### `updateAdvertisingData(advertisingData)`

Updates the advertising data while advertising is active.

**Parameters:**

- `advertisingData` (AdvertisingDataTypes): New advertising data

#### `getAdvertisingData()`

Returns a Promise that resolves to the current advertising data.

**Returns:** Promise<AdvertisingDataTypes>

#### `stopAdvertising()`

Stops BLE advertising.

#### `setServices(services)`

Sets GATT services and characteristics.

**Parameters:**

- `services` (array): Array of service objects. Each characteristic has `properties` and may set `permissions` to one read choice and/or one write choice:
  - Plaintext: `read`, `write`
  - Link encryption required: `readEncrypted`, `writeEncrypted`
  - Authenticated MITM protection: `readEncryptedMitm`, `writeEncryptedMitm` (Android only; iOS rejects these because CoreBluetooth has no equivalent public permission)

When `permissions` is omitted, existing behavior is preserved: read/write properties receive plaintext permissions. When it is supplied, permissions must match the characteristic properties exactly; conflicting, unknown, or mismatched choices are rejected instead of falling back to plaintext. Android background GATT restoration preserves the configured permission choices.

#### `updateCharacteristicValue(serviceUUID, characteristicUUID, value, notify)`

Updates a local peripheral characteristic value. When `notify` is `true`, the new hex-encoded value is pushed to subscribed centrals using notify/indicate where the characteristic supports it.

### Central Functions

#### `isBluetoothEnabled()`

Checks if Bluetooth is enabled on the device. On iOS the answer waits (up to 10 seconds) for CoreBluetooth to report its first real state instead of returning `false` while the state is still unknown.

**Returns:** Promise<boolean>

#### `requestEnable()`

Asks the user to turn Bluetooth on. Android shows the system `ACTION_REQUEST_ENABLE` dialog and resolves `true` if the user accepts (`true` immediately if Bluetooth is already on). It needs a foreground Activity and, on Android 12+, the `connect` permission. iOS apps cannot switch Bluetooth on, so iOS resolves with whether it is currently on.

**Returns:** Promise<boolean>

#### `requestBluetoothPermission(permissions?)`

Requests only the selected Android capabilities, or the Bluetooth permission on iOS. Supported capabilities are `scan`, `connect`, `advertise`, and `ranging` (Android 16+; nothing to ask for on older releases). The default is `['scan', 'connect']`; advertising is never requested implicitly.

On iOS, importing the package no longer shows the Bluetooth permission prompt: CoreBluetooth managers are created on first use. `requestBluetoothPermission()` shows the prompt when the user has not decided yet and resolves once they answer (up to 60 seconds); it resolves `false` immediately when access was denied or restricted. Any other central or peripheral call (`isBluetoothEnabled()`, `startScan()`, `startAdvertising()`, ...) also creates the manager and can show the prompt, so call `requestBluetoothPermission()` first to control when that happens. Until permission is granted, synchronous calls such as `startScan()` throw a "permission has not been granted yet" error.

```typescript
await requestBluetoothPermission(['connect'])
await requestBluetoothPermission(['advertise'])
```

**Returns:** Promise<boolean>

#### `getCapabilities()`

Returns the platform/device Bluetooth feature set.

Besides the long-standing flags, it reports:

- `supportsChannelSounding`: the hardware supports Channel Sounding. iOS 27+ `CBCentralManager.supports(.channelSounding)` (hardware and region; `false` in apps built with Xcode older than 27), Android 16+ `PackageManager.FEATURE_BLUETOOTH_LE_CHANNEL_SOUNDING`.
- `supportsRssiRanging`: Android 16+ (API 36) with a ranging service. Always `false` on iOS.
- `supportsExtendedScan`: the hardware receives extended advertisements (iOS `CBCentralManager.supports(.extendedScanAndConnect)`, Android 8+ `isLeExtendedAdvertisingSupported()`).
- `supportsPeriodicAdvertising`: Android 8+ `isLePeriodicAdvertisingSupported()`. Always `false` on iOS.
- `supportsDevicePresence`: Android 12+ with the [presence service](#device-presence-android-12) declared. Always `false` on iOS.
- `supportsLeHighDataThroughputPhy`: Android 17+ (API 37) `BluetoothAdapter.isLeHighDataThroughputPhySupported()`. Always `false` on iOS.
- `supportsConnectionSubrating`: Android 16 QPR2+ (API 36.1), where `requestSubrateMode()` exists. Always `false` on iOS.

**Returns:** Promise<BluetoothCapabilities>

#### `startBackgroundSession(options)`

Starts a best-effort background BLE session. Android starts a foreground service that restores scan, advertising, and configured GATT services after normal process recreation. iOS keeps CoreBluetooth managers configured with state restoration identifiers when Bluetooth background modes are present; terminated-state relaunch is still subject to Apple's CoreBluetooth relaunch rules, including the iOS 26 AccessorySetupKit restriction.

**Parameters:**

- `serviceUUIDs` (string[]): Service UUIDs to advertise and scan for.
- `localName?` (string): Local name to advertise where supported.
- `allowDuplicates?` (boolean): Whether scan callbacks may repeat the same device.
- `scanMode?` ('lowPower' | 'balanced' | 'lowLatency'): Android scan mode preference.
- `androidNotificationChannelId?`, `androidNotificationChannelName?`, `androidNotificationTitle?`, `androidNotificationText?`: Android foreground service notification options.

#### `stopBackgroundSession()`

Stops the active background BLE session and clears persisted Android service restore state.

#### `requestLocalNetworkPermission(timeoutMs?)`

iOS: shows (on first use) or re-checks the Local Network privacy prompt that Multipeer Connectivity needs, by publishing and browsing the private `_munimbluetooth._tcp` Bonjour service (declare it in `NSBonjourServices`; the config plugin does).

**Parameters:**

- `timeoutMs?` (number): How long to wait for an answer, 1000 to 120000. Defaults to `30000`.

**Returns:** `Promise<'granted' | 'denied' | 'notDetermined' | 'unavailable'>`. `notDetermined` means the user did not answer within `timeoutMs`. Android resolves `'granted'`: Multipeer is Apple-only and BLE does not use the local network.

#### `startMultipeerSession(options)`

Starts Apple Multipeer Connectivity discovery and messaging on iOS/iPadOS.

**Parameters:**

- `serviceType` (string): Bonjour service type, 1-15 lowercase letters/numbers/hyphens.
- `displayName?` (string): Name shown to nearby peers.
- `discoveryInfo?` (`{ key: string; value: string }[]`): Small discovery metadata.
- `autoInvite?` (boolean): Automatically invite every discovered peer. Defaults to `false`; prefer `inviteMultipeerPeer(peerId)` after app-level approval.
- `autoAcceptInvitations?` (boolean): Automatically accept every incoming invitation. Defaults to `false`; prefer the invitation event and explicit response APIs.
- `inviteTimeout?` (number): Invitation timeout in seconds. Defaults to `30`.
- `encryptionPreference?` (`'none' | 'optional' | 'required'`): Defaults to `required`.

#### `stopMultipeerSession()`

Stops the local Multipeer advertiser, browser, and session.

#### `inviteMultipeerPeer(peerId)`

Invites a discovered Multipeer peer when `autoInvite` is disabled or you want manual control.

#### `acceptMultipeerInvitation(invitationId)`, `rejectMultipeerInvitation(invitationId)`

Responds once to a pending `multipeerInvitationReceived` event. IDs are opaque, bounded, and expire automatically; unknown, reused, or expired IDs are rejected.

#### `getMultipeerPeers()`

Returns discovered and connected Multipeer peers for the active runtime session.

#### `sendMultipeerMessage(value, peerIds?, reliable?)`

Sends a hex-encoded payload to connected Multipeer peers. Omit `peerIds` to broadcast to every connected peer. `reliable` defaults to `true`.

#### `startScan(options?)`

Starts scanning for BLE devices.

**Parameters:**

- `options?` (object):
  - `serviceUUIDs?` (string[]): Filter by service UUIDs
  - `allowDuplicates?` (boolean): Allow duplicate scan results
  - `scanMode?` ('lowPower' | 'balanced' | 'lowLatency'): Scan mode
  - `rssiThreshold?` (number): Drop results weaker than this RSSI (dBm). Filtered in-process everywhere; Android 16 QPR2+ (API 36.1) also hands it to the controller (`ScanSettings.Builder.setRssiThreshold`, clamped to -127...20) so weak advertisements never wake the app
  - `namePrefix?` (string): Only report names starting with this prefix, filtered in-process
  - `deviceName?` (string): Only report this exact advertised/local name. Android `ScanFilter.setDeviceName`; iOS filters in-process.
  - `deviceAddress?` (string): Android only. Only report this MAC address (`ScanFilter.setDeviceAddress`). Ignored on iOS, which has no MAC addresses.
  - `manufacturerId?` (number): Only report devices advertising manufacturer data for this company identifier. Android `ScanFilter.setManufacturerData`; iOS filters in-process.
  - `manufacturerData?` (hex string): Prefix the manufacturer payload (after the company identifier) must match. Requires `manufacturerId`.
  - `manufacturerDataMask?` (hex string): Same length as `manufacturerData`; 1 bits must match, 0 bits are ignored.
  - Android `ScanSettings` (ignored on iOS):
    - `reportDelayMs?` (number): Batch results and deliver them every N ms. Needs offloaded batch scanning; unsupported hardware reports `scanFailed`.
    - `callbackType?` (`'allMatches' | 'firstMatch' | 'matchLost'`): `firstMatch`/`matchLost` need at least one filter and hardware filter support. `matchLost` results arrive as a `deviceLost` event.
    - `matchMode?` (`'aggressive' | 'sticky'`)
    - `legacy?` (boolean, Android 8+): Defaults to `true`. Set `false` to also receive extended advertisements.
    - `phy?` (`'le1m' | 'leCoded' | 'allSupported'`, Android 8+): Only applies when `legacy` is `false`.
    - `scanType?` (`'active' | 'passive'`, Android 16 QPR2+ / API 36.1): `passive` does not ask for scan responses, which saves power.

On Android 8+, scan results also carry `primaryPhy`, `secondaryPhy`, `advertisingSid` and `periodicAdvertisingIntervalMs` when the advertisement has them, and `advertisingData.appearance` when the device advertises one.

Android filters are combined the way the platform does it: service UUIDs are alternatives (one `ScanFilter` each), and the name/address/manufacturer criteria apply to every one of them.

Android allows an app only 5 scan starts per 30 seconds and silently ignores further starts. The library counts its own starts; a 6th start inside the window is not attempted and emits `scanFailed` with `errorCode: 6` and `retryAfterMs` instead of leaving the app waiting for results that never come.

On Android, an unfiltered scan can be more reliable for iOS peripherals whose
128-bit service UUID was moved out of the primary legacy advertisement because
of payload limits. Filter the emitted devices in application code when needed.

#### `stopScan()`

Stops scanning for BLE devices.

#### `connect(deviceId, options?)`

Connects to a BLE device.

**Parameters:**

- `deviceId` (string): The unique identifier of the device
- `options?` (object):
  - `timeoutMs?` (number): Cancel the attempt and reject after this many milliseconds. Defaults to 15000, or no timeout when `autoConnect` is true. `0` waits indefinitely.
  - `autoConnect?` (boolean): Android passes `autoConnect = true` to `connectGatt`, a background connection that completes whenever the device is next in range (slower, but it does not give up). iOS 17+ sets `CBConnectPeripheralOptionEnableAutoReconnect`, so the system reconnects after a link loss: `deviceDisconnected` then carries `isReconnecting: true`, `connectionStateChanged` reports `connecting`, and `deviceConnected` fires again when the link is back. Ignored on older iOS.
  - `notifyOnConnection?`, `notifyOnDisconnection?`, `notifyOnNotification?` (boolean, iOS): show a system alert for that event while the app is suspended (`CBConnectPeripheralOptionNotifyOn…Key`).
  - `requiresANCS?` (boolean, iOS 13+): require Apple Notification Center Service authorization for the link, for accessories that read the phone's notifications.
  - `enableTransportBridging?` (boolean, iOS 13+): bridge a Classic connection of a dual-mode accessory to LE.
  - `startDelayMs?` (number, iOS): wait before connecting. Rounded up to whole seconds.
  - `rssiThresholdDbm?` (number, Android 17 QPR2+ / API 37.2): with `autoConnect`, only connect once the signal is stronger than this (-127...20). The controller may ignore it. Ignored on older releases.
  - `pathlossThresholdDb?` (number, Android 17 QPR2+ / API 37.2): with `autoConnect`, only connect once the path loss is below this (0...100). Takes priority over `rssiThresholdDbm`.
  - `automaticMtu?` (boolean, Android 17+): `false` skips the MTU exchange the system does after connecting.
  - `opportunistic?` (boolean, Android 17+): use the link without keeping it open.

**Returns:** Promise<void>. Rejects when the timeout elapses first.

On Android 17+ (API 37) the connection uses `connectGatt(BluetoothGattConnectionSettings, Executor, callback)` (the `Context` overloads are deprecated there) with the LE transport and the same `autoConnect` choice; older releases keep `connectGatt(context, autoConnect, callback, TRANSPORT_LE)`.

#### `disconnect(deviceId)`

Disconnects from a BLE device.

**Parameters:**

- `deviceId` (string): The unique identifier of the device

#### `discoverServices(deviceId)`

Discovers GATT services for a connected device.

**Parameters:**

- `deviceId` (string): The unique identifier of the connected device

**Returns:** Promise<GATTService[]>. The promise rejects if native service discovery does not complete within 15 seconds.

#### `readCharacteristic(deviceId, serviceUUID, characteristicUUID)`

Reads a characteristic value from a connected device.

**Parameters:**

- `deviceId` (string): The unique identifier of the connected device
- `serviceUUID` (string): The UUID of the service
- `characteristicUUID` (string): The UUID of the characteristic

**Returns:** Promise<CharacteristicValue>. The promise rejects if the native read callback does not arrive within 15 seconds.

#### `readDescriptor(deviceId, serviceUUID, characteristicUUID, descriptorUUID)`

Reads a descriptor value from a connected device.

**Returns:** Promise<DescriptorValue>. The promise rejects if descriptor discovery/read callbacks do not arrive within 15 seconds.

#### `writeCharacteristic(deviceId, serviceUUID, characteristicUUID, value, writeType?)`

Writes a value to a characteristic on a connected device.

**Parameters:**

- `deviceId` (string): The unique identifier of the connected device
- `serviceUUID` (string): The UUID of the service
- `characteristicUUID` (string): The UUID of the characteristic
- `value` (string): The value to write (hex string)
- `writeType?` ('write' | 'writeWithoutResponse'): Write type

**Returns:** Promise<void>. With-response writes reject if the native write callback does not arrive within 15 seconds.

Write-without-response is flow controlled, so a burst of writes is not silently dropped:

- **iOS** queues each value and hands it to CoreBluetooth only while `canSendWriteWithoutResponse` is true, draining the rest from `peripheralIsReady(toSendWriteWithoutResponse:)`. The promise resolves once CoreBluetooth has accepted the value. Values longer than `getMaximumWriteLength(deviceId, 'withoutResponse')` are rejected; the queue holds at most 1024 pending values per device.
- **Android** sends one write at a time through the per-device GATT queue and waits for the stack's `onCharacteristicWrite` before the next. If the stack still reports busy (`ERROR_GATT_WRITE_REQUEST_BUSY` on Android 13+, or `false` from `writeCharacteristic` before that), the write is retried with a short backoff (up to 20 attempts) before the promise rejects.

#### `writeDescriptor(deviceId, serviceUUID, characteristicUUID, descriptorUUID, value)`

Writes a descriptor value to a connected device.

**Returns:** Promise<void>. The promise rejects if descriptor discovery/write callbacks do not arrive within 15 seconds.

#### `subscribeToCharacteristic(deviceId, serviceUUID, characteristicUUID)`

Subscribes to notifications/indications from a characteristic.

**Parameters:**

- `deviceId` (string): The unique identifier of the connected device
- `serviceUUID` (string): The UUID of the service
- `characteristicUUID` (string): The UUID of the characteristic

#### `unsubscribeFromCharacteristic(deviceId, serviceUUID, characteristicUUID)`

Unsubscribes from notifications/indications from a characteristic.

**Parameters:**

- `deviceId` (string): The unique identifier of the connected device
- `serviceUUID` (string): The UUID of the service
- `characteristicUUID` (string): The UUID of the characteristic

### Events

Use `addEventListener(eventName, callback)` for BLE status and data events.

| Event | Payload |
| --- | --- |
| `deviceFound` | Discovered BLE device payload: `{ id, name?, localName?, rssi?, serviceUUIDs?, serviceData?, manufacturerData?, manufacturerDataEntries?, txPowerLevel?, isConnectable?, advertisingData? }`. |
| `onDeviceFound`, `scanResult` | Legacy aliases for `deviceFound`. |
| `scanFailed` | `{ errorCode, message, retryAfterMs? }` on Android scan callback failure, or when a start would exceed Android's 5-starts-per-30-seconds limit (`errorCode: 6`). |
| `deviceLost` | Android `callbackType: 'matchLost'`: `{ id, rssi? }` when a matching device stops advertising. |
| `advertisingStarted` | Empty payload when advertising starts. |
| `advertisingStartFailed` | Android: `{ errorCode, message }`; iOS: `{ error }`. |
| `classicDeviceFound` | Android Classic discovery result: `{ id, name, bondState, rssi?, bluetoothClass?, serviceUUIDs? }`. |
| `classicScanFailed`, `classicScanFinished` | Android Classic discovery status events. |
| `classicConnected`, `classicDisconnected` | Android Classic RFCOMM connection status: `{ deviceId }`. |
| `classicConnectionReceived` | Android Classic RFCOMM inbound connection: `{ deviceId }`. |
| `classicServerStarted`, `classicServerStopped` | Android Classic RFCOMM listener status. |
| `classicDataReceived` | Android Classic RFCOMM data: `{ deviceId, value }`. |
| `adapterStateChanged` | `{ state, authorization }` when the Bluetooth adapter changes state. `state` is `poweredOn`, `poweredOff`, `resetting`, `unauthorized`, `unsupported`, or `unknown`; Android also reports `turningOn`/`turningOff`. Android's `authorization` is `allowedAlways` when `BLUETOOTH_CONNECT` is granted, otherwise `unknown`. |
| `deviceConnected` | `{ deviceId }` |
| `deviceDisconnected` | `{ deviceId }` |
| `servicesDiscovered` | `{ deviceId, services }` |
| `servicesChanged` | `{ deviceId, invalidatedServices? }` when the remote GATT database changes (iOS `didModifyServices`, Android 12+ `onServiceChanged`). Cached characteristics are dropped and the next `discoverServices()` re-reads the database; iOS lists the invalidated service UUIDs and fails queued write-without-response values that targeted them. |
| `characteristicValueChanged` | `{ deviceId, serviceUUID, characteristicUUID, value }` |
| `l2capChannelPublished`, `l2capChannelUnpublished` | Local LE L2CAP channel lifecycle status. |
| `l2capChannelOpened`, `l2capChannelClosed` | LE L2CAP stream lifecycle status. |
| `l2capChannelPublishFailed`, `l2capChannelOpenFailed` | LE L2CAP failure status. |
| `l2capDataReceived` | LE L2CAP stream data: `{ channelId, psm, deviceId, value }`. |
| `rssiUpdated` | `{ deviceId, rssi }` |
| `bondStateChanged` | Android: `{ deviceId, bondState, previousBondState?, bondLossReason? }` for every device. `bondLossReason` (`unknown`, `bredrAuthFailure`, `bredrIncomingPairing`, `leEncryptFailure`, `leIncomingPairing`) is reported on Android 16 QPR2+ when a bond was lost. |
| `bondKeyMissing` | Android 16+: `{ deviceId }` when the peer lost its bond keys (`ACTION_KEY_MISSING`). Android 16 keeps the bond and disconnects; Android 17 first re-pairs on its own and only reports this if that fails. |
| `encryptionChanged` | Android 16+: `{ deviceId, status, enabled, algorithm?, keySize?, transport? }` from `ACTION_ENCRYPTION_CHANGE`. |
| `subrateChanged` | Android 16 QPR2+: `{ deviceId, mode, status }` from `onSubrateChange`; `mode` is `off`, `low`, `balanced`, `high`, `systemUpdate`, `notUpdated`, or `unknown`. |
| `channelSoundingResults` | iOS 27+, Android 16+: `{ deviceId, distance?, error?, errorCode? }`, `distance` in metres. |
| `channelSoundingCompleted` | iOS 27+, Android 16+: `{ deviceId, error?, errorCode? }` when a Channel Sounding session ends. |
| `rangingStarted` | `{ deviceId, technology }` when a ranging session starts measuring. |
| `rangingResults` | `{ deviceId, technology, distance?, confidence?, standardDeviation?, rssi?, delaySpread?, remoteTxPower?, error?, errorCode? }`, distances in metres. iOS only fills `distance` or `error`; `standardDeviation` needs API 36.1, `delaySpread` and `remoteTxPower` API 37. |
| `rangingStopped` | `{ deviceId, technology, reason, error?, errorCode? }`. `reason` is `stopped`, `remoteRequest`, `unsupported`, `systemPolicy`, `noPeersFound` or `unknown`. |
| `connectionParametersChanged` | Android 17 QPR2+: `{ deviceId, role, intervalMs, latency, supervisionTimeoutMs, status }` from `onConnectionUpdated`. `role` is this phone's role, `central` or `peripheral`. |
| `appearanceChanged` | Android 17 QPR2+: `{ deviceId, appearance }` for bonded devices. |
| `deviceNameChanged` | `{ deviceId, name }` when a remote device reports a new name (iOS: connected peripherals). |
| `systemConnectionChanged` | After `startSystemConnectionEvents()`: `{ deviceId, name?, connected, transport? }`. |
| `ancsAuthorizationChanged` | iOS: `{ deviceId, authorized }`. |
| `extendedAdvertisingStateChanged` | Android 8+: `{ advertisingId, enabled, status }` when a set is paused, resumed or ends by itself. |
| `devicePresenceChanged` | Android 12+, after `startObservingDevicePresence()`: `{ associationId, deviceId?, event }`. |
| `associatedDevicesChanged` | iOS 18+: `{ change, id, name?, associationId }`; `change` is `added`, `removed` or `changed`. |
| `peripheralReadRequest` | `{ centralId, serviceUUID, characteristicUUID, value }` |
| `peripheralWriteRequest` | `{ centralId, serviceUUID, characteristicUUID, value }` |
| `peripheralSubscribed` | `{ centralId, serviceUUID, characteristicUUID }` |
| `peripheralUnsubscribed` | `{ centralId, serviceUUID, characteristicUUID }` |
| `backgroundSessionStarted` | `{ platform, serviceUUIDs?, localName? }` |
| `backgroundSessionStopped` | `{ platform }` |
| `backgroundSessionRestored` | `{ platform, role?, isScanning?, isAdvertising?, serviceUUIDs?, deviceIds? }` |
| `backgroundSessionStartFailed` | `{ platform, error }` |
| `multipeerStarted`, `multipeerStopped`, `multipeerStartFailed` | Apple Multipeer lifecycle status. |
| `multipeerPeerFound`, `multipeerPeerLost`, `multipeerPeerStateChanged` | Apple Multipeer peer discovery and connection state. |
| `multipeerInvitationReceived` | Pending Apple Multipeer invitation: `{ invitationId, peerId, displayName, expiresAt }`. Explicitly accept or reject it before expiry. |
| `multipeerMessageReceived` | Apple Multipeer data: `{ peerId, displayName, value }`. |

#### Manufacturer specific data in scan results

`manufacturerDataEntries` reports every manufacturer specific data (AD type
0xFF) entry in the advertisement, keyed by the 16-bit Bluetooth SIG company
identifier, with that identifier removed from the payload:

```ts
addEventListener('deviceFound', (device) => {
  // [{ companyId: 2488, data: '0104fbdf957b' }]
  console.log(device.manufacturerDataEntries)
})
```

On iOS, CoreBluetooth exposes a single manufacturer data value rather than the
raw advertisement, so `manufacturerDataEntries` holds at most one entry.
Depending on the iOS version, further manufacturer specific data records are
either dropped or appended to that value, and manufacturer data in the scan
response may also be appended. Advertise a single manufacturer specific data
record if iOS scanners need to read it reliably.

The older `manufacturerData` string is kept for backwards compatibility but is
deprecated: iOS reports the raw blob with the company identifier still prefixed,
while Android reports only the first entry with the identifier stripped.

#### `readCharacteristicBytes(deviceId, serviceUUID, characteristicUUID)`

Like `readCharacteristic()`, but resolves with an `ArrayBuffer`.

#### `writeCharacteristicBytes(deviceId, serviceUUID, characteristicUUID, value, writeType?)`

Like `writeCharacteristic()`, but takes an `ArrayBuffer`, typed array, `DataView`, or `number[]`. The bytes are copied before the call returns.

#### `writeCharacteristicChunks(deviceId, serviceUUID, characteristicUUID, value, options?)`

Writes a payload of any size as consecutive characteristic writes of `getMaximumWriteLength()` bytes (or `options.chunkSize`), never more than 512 bytes each (the ATT limit on a characteristic value, which applies even when MTU − 3 is larger, e.g. 514 at MTU 517), in order. `options.writeType` defaults to `writeWithoutResponse`; `options.maxInFlight` (default 8) bounds how many writes JS queues ahead of the native flow control. Rejects with the first failed chunk.

#### `updateCharacteristicValueBytes(serviceUUID, characteristicUUID, value, notify?)`

Peripheral role: like `updateCharacteristicValue()` with raw bytes. With `notify`, resolves once the value was handed to the stack for every subscribed central; rejects when more than 1024 (iOS) / 256 per central (Android) values are already waiting.

#### `addCharacteristicNotificationListener(callback, options?)`

Receives `{ deviceId, serviceUUID, characteristicUUID, value: ArrayBuffer }[]` for notifications and indications. `options.batchIntervalMs` (default 0 = deliver immediately) collects values natively first. Returns a remove function.

#### `addScanResultsListener(callback, options?)`

Receives `BLEDevice[]` batches while scanning; each device appears once per batch with its latest advertisement. `options.batchIntervalMs` defaults to 100. Returns a remove function.

#### `showDevicePicker(options)`, `getAssociatedDevices()`, `removeAssociatedDevice(associationId)`, `renameAssociatedDevice(associationId)`

See [System device picker](#system-device-picker).

#### `startObservingDevicePresence(associationId)`, `stopObservingDevicePresence(associationId)`

Android 12+. See [Device presence](#device-presence-android-12). iOS rejects with an unsupported error; `connect()` with `autoConnect` is the way to be woken there.

#### `startSystemConnectionEvents(options?)`, `stopSystemConnectionEvents()`

Emits `systemConnectionChanged` whenever a device connects to or disconnects from the phone, through any app. `deviceIds` limits it to known devices. iOS needs `serviceUUIDs` or `deviceIds`; Android cannot filter by service and ignores `serviceUUIDs`.

#### `getSystemConnectedDevices(serviceUUIDs?)`

Devices the OS reports as connected, including ones connected by other apps: `{ id, name? }[]`. iOS requires at least one service UUID; Android ignores the filter.

#### `getConnectedDevices()`

Gets list of currently connected devices.

**Returns:** Promise<string[]>

#### `readRSSI(deviceId)`

Reads RSSI (signal strength) for a connected device.

**Parameters:**

- `deviceId` (string): The unique identifier of the connected device

**Returns:** Promise<number>

#### `requestMTU(deviceId, mtu)`

Requests an ATT MTU on Android and resolves with the negotiated value. CoreBluetooth negotiates the MTU itself, so iOS ignores `mtu` and resolves with the MTU in effect (`maximumWriteValueLength(.withoutResponse) + 3`).

**Returns:** Promise<number>

#### `getMaximumWriteLength(deviceId, type)`

Returns the largest value, in bytes, that one characteristic write can carry on this connection. Use it to chunk write-without-response payloads. The result never exceeds 512 bytes, the largest characteristic value ATT allows, even when the MTU is larger (MTU 517 gives 512, not 514). Writes and `updateCharacteristicValue()` values above 512 bytes reject on both platforms.

- `type`: `'withResponse' | 'withoutResponse'`
- iOS: CoreBluetooth's `maximumWriteValueLength(for:)`.
- Android: `'withoutResponse'` is the last negotiated MTU minus 3 (23 − 3 = 20 until an MTU exchange has been reported, so call `requestMTU()` first); `'withResponse'` is 512, the maximum attribute length that a long write can carry.

**Returns:** Promise<number>

#### `requestConnectionPriority(deviceId, priority)`

Requests a connection interval profile: `'high'` (short interval, more throughput and lower latency), `'balanced'` (the default), or `'lowPower'`. Android calls `BluetoothGatt.requestConnectionPriority()` and resolves with whether the request was accepted; the controller still negotiates the final parameters. iOS resolves `false` and changes nothing, because CoreBluetooth manages connection parameters itself.

**Returns:** Promise<boolean>

#### `setPreferredPhy(deviceId, txPhy, rxPhy, phyOption?)`

Sets preferred BLE PHY on Android 8+ when hardware supports it. iOS rejects with an unsupported error.

**Returns:** Promise<void>

#### `readPhy(deviceId)`

Reads the current BLE PHY on Android 8+ when hardware supports it. iOS rejects with an unsupported error.

**Returns:** Promise<PhyStatus>

#### `refreshGattCache(deviceId)`

Clears the OS GATT attribute cache for a connected device so the next `discoverServices()` re-reads the remote database. Useful after a peripheral firmware update when the stack keeps serving stale handles.

- Android: calls the hidden `BluetoothGatt.refresh()` through the GATT queue and resolves with its result (`false` when the platform refuses it).
- iOS: resolves `false`. CoreBluetooth has no public cache API and applies Service Changed indications itself (listen for `servicesChanged`).

**Returns:** Promise<boolean>

#### `getMaximumUpdateValueLength(centralId)`

Peripheral role: the longest value, in bytes, one notification to this central can carry. iOS reads `CBCentral.maximumUpdateValueLength` and needs the central to be subscribed; Android derives it from the negotiated MTU and needs it to be connected.

**Returns:** Promise<number>

#### `setDesiredConnectionLatency(centralId, latency)`

Peripheral role, iOS: asks for a `'low' | 'medium' | 'high'` connection latency with a subscribed central. The system may choose another value. Android rejects with an unsupported error.

#### `getAncsAuthorization(deviceId)`

iOS 13+: whether the user lets a connected accessory read notifications. Changes arrive as `ancsAuthorizationChanged`. Android rejects with an unsupported error.

**Returns:** Promise<boolean>

#### `getLinkStatus(deviceId, transport?)`

Android 16 QPR2+ (API 36.1): `{ connected, encrypted, encryptionAlgorithm?, keySize?, bonded, pairingAlgorithm?, keyMissingCount }` for the `'le'` (default) or `'bredr'` link. `pairingAlgorithm` and a per-transport `bonded` need Android 17+ (API 37). iOS and older Android reject with an unsupported error.

**Returns:** Promise<LinkStatus>

#### `getAppearance(deviceId)`

Android 17 QPR2+ (API 37.2): the GAP appearance value the system cached for the device, or 0 when unknown. `appearanceChanged` reports changes for bonded devices. Rejects elsewhere.

**Returns:** Promise<number>

#### `disconnectAcl(deviceId, transport?)`

Android 17 QPR2+ (API 37.2): drops the physical link (`'auto'`, `'le'` or `'bredr'`), including connections of other apps. Android only allows it for devices your app is associated with through `showDevicePicker()`. Resolves once the request was accepted; use `startSystemConnectionEvents()` to see the link go down. Rejects elsewhere.

#### `getBondState(deviceId)`

Returns Android bond state. iOS resolves to `unsupported`.

**Returns:** Promise<BondState>

#### `createBond(deviceId)`

Starts Android pairing/bonding. iOS rejects with an unsupported error.

**Returns:** Promise<BondState>

#### `cancelBond(deviceId)`

Android 17+ (API 37): cancels the bonding `createBond()` started. Rejects elsewhere.

#### `getBondedDevices()`

Lists devices bonded (paired) with the phone: `{ id, name?, type }[]`, where `type` is `'classic' | 'le' | 'dual' | 'unknown'` and `id` is the MAC address usable with `connect()`/`connectClassic()`. Android only; needs the `connect` permission on Android 12+. iOS keeps pairings private and resolves `[]`.

**Returns:** Promise<BondedDevice[]>

#### `removeBond(deviceId)`

Removes an Android bond. On Android 16+ a device associated through `showDevicePicker()` goes through the public `CompanionDeviceManager.removeBond`; otherwise it depends on whether the OS exposes the operation. iOS rejects with an unsupported error.

**Returns:** Promise<BondState>

#### `requestSubrateMode(deviceId, mode)`

Asks for an LE connection subrate mode: `'off' | 'low' | 'balanced' | 'high'` (`BluetoothGatt.SUBRATE_MODE_*`). Android 16 QPR2+ (API 36.1) only. Resolves once the stack accepted the request and rejects with the reason otherwise (for example the device is not bonded, or the controller has no subrating). The resulting mode arrives as a `subrateChanged` event, which also fires when the stack or peer changes the mode on its own. iOS and older Android reject as unsupported; check `getCapabilities().supportsConnectionSubrating` first.

**Returns:** Promise<void>

#### `startChannelSoundingSession(deviceId, options?)`, `stopChannelSoundingSession(deviceId)`

Bluetooth Channel Sounding (distance ranging) with a connected peripheral, iOS 27+ or Android 16+. The same as [`startRangingSession(deviceId)`](#ranging) with the default options:

```ts
const { supportsChannelSounding } = await getCapabilities()
if (supportsChannelSounding) {
  const stop = addEventListener('channelSoundingResults', ({ distance, error }) => {
    if (distance != null) console.log(`${distance.toFixed(2)} m`)
  })
  await startChannelSoundingSession(deviceId) // as the initiator
  // ...
  await stopChannelSoundingSession(deviceId) // channelSoundingCompleted follows
}
```

- Needs a Bluetooth 6 Channel Sounding accessory and an N1-chip iPhone or an Android phone with Channel Sounding, and works in the foreground only. Android also needs the `RANGING` permission.
- `startChannelSoundingSession` rejects when the device/region does not support Channel Sounding, when the peripheral is not connected (iOS), without the permission (Android), on iOS < 27 and Android < 16, and in iOS apps built with Xcode older than 27.
- Each procedure emits `channelSoundingResults` (`distance` in metres, or `error`); the end of the session emits `channelSoundingCompleted`.

**Returns:** Promise<void>

#### `getRangingCapabilities()`, `startRangingSession(deviceId, options?)`, `stopRangingSession(deviceId)`

See [Ranging](#ranging).

#### `startExtendedAdvertising(options)`

Starts an Android BLE extended advertising set on Android 8+ hardware that supports LE extended advertising. iOS rejects with an unsupported error.

`txPowerLevel` (dBm) is clamped to what the OS accepts: -127...1 dBm, or -127...20 dBm on Android 17+ (API 37). `maxTxPower: true` asks for the strongest level the controller offers (`TX_POWER_MAX_AVAILABLE` on Android 17+, `TX_POWER_MAX` before).

**Returns:** Promise<string>

`durationMs` and `maxEvents` end the set on their own (`extendedAdvertisingStateChanged` reports it), `scanResponseData` fills the scan response of a `scannable` set, and `discoverable` (Android 14+) controls the discoverable flag.

`periodic` adds a periodic advertising train, for example for a sensor that broadcasts to many receivers:

```ts
const id = await startExtendedAdvertising({
  connectable: false, // the default with `periodic`
  serviceUUIDs: ['180D'],
  periodic: {
    intervalMs: 200,
    data: { manufacturerDataEntries: [{ companyId: 0xffff, data: '01' }] },
  },
})
await updateExtendedAdvertising(id, {
  periodicData: { manufacturerDataEntries: [{ companyId: 0xffff, data: '02' }] },
})
```

It needs `getCapabilities().supportsPeriodicAdvertising` and a set that is not connectable, scannable, legacy or anonymous.

#### Changing a running advertising set

All of these are Android 8+, resolve once the controller confirmed the change, and reject with its error otherwise.

- `updateExtendedAdvertising(advertisingId, { advertisingData?, scanResponseData?, periodicData? })` replaces the payloads given without restarting the set.
- `setExtendedAdvertisingEnabled(advertisingId, enabled, { durationMs?, maxEvents? }?)` pauses or resumes it.
- `setExtendedAdvertisingParameters(advertisingId, options)` changes PHY, interval, TX power and the other parameters. Pause the set first.
- `setPeriodicAdvertisingEnabled(advertisingId, enabled)` stops or restarts the periodic train.

#### `stopExtendedAdvertising(advertisingId)`

Stops an Android BLE extended advertising set.

#### `publishL2CAPChannel()`, `openL2CAPChannel()`, `sendL2CAPData()`

Opens BLE L2CAP channel streams. iOS uses CoreBluetooth LE Credit Based Channels. Android requires Android 10+. Publishing and outbound opening require encryption by default; pass `false` explicitly only for a deliberately insecure channel. Native servers admit at most 16 inbound channels globally and 4 per peer, closing excess channels immediately.

#### `startClassicScan()`, `connectClassic()`, `startClassicServer()`, `writeClassic()`

`classicDeviceFound` reports `bluetoothClass.deviceClass`; the exported `BluetoothDeviceClass` names its values, for example `BluetoothDeviceClass.AUDIO_VIDEO_HEARING_AID`.

Android Classic Bluetooth RFCOMM discovery, client connection, server listener, write, disconnect, and receive events. iOS rejects with explicit unsupported errors because public iOS APIs do not expose arbitrary Classic RFCOMM.

`classicDeviceFound` includes Android classification metadata when the remote device reports it:

```typescript
addEventListener('classicDeviceFound', (device) => {
  console.log(device.bluetoothClass?.deviceClass)
  console.log(device.bluetoothClass?.majorDeviceClass)
  console.log(device.bluetoothClass?.serviceClasses)
  console.log(device.serviceUUIDs)
})
```

`deviceClass` and `majorDeviceClass` are raw Android Bluetooth class values. `serviceClasses` contains matching `BluetoothClass.Service` bit flags. `serviceUUIDs` contains Android's cached SDP UUIDs and may be absent for unpaired or newly discovered devices. These values are classification hints; devices do not always advertise accurate class or service information.

### Types

#### `AdvertisingDataTypes`

Platform-aware interface for BLE advertising data types. Android can advertise these payload fields when hardware and payload size allow it. iOS can scan many of these fields from other peripherals, but iOS peripheral advertising is limited to local name and service UUIDs.

```typescript
interface AdvertisingDataTypes {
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
  serviceData16?: Array<{
    uuid: string
    data: string
  }>
  serviceData32?: Array<{
    uuid: string
    data: string
  }>
  serviceData128?: Array<{
    uuid: string
    data: string
  }>

  // 0x19 - Appearance
  appearance?: number

  // 0x1F - Service Solicitation (32-bit)
  serviceSolicitationUUIDs32?: string[]

  // 0xFF - Manufacturer Specific Data
  manufacturerData?: string
}
```

## Supported BLE Advertising Data Types

| Hex              | Type Name                     | Description                     | Advertise Support | Example                                           |
| ---------------- | ----------------------------- | ------------------------------- | ----------------- | ------------------------------------------------- |
| 0x01             | Flags                         | Basic device capabilities       | Android           | `flags: 0x06`                                     |
| 0x02-0x07        | Service UUIDs                 | Service UUIDs offered           | iOS + Android     | `completeServiceUUIDs16: ['180D']`                |
| 0x08-0x09        | Local Name                    | Device name                     | iOS + Android     | `completeLocalName: 'My Device'`                  |
| 0x0A             | Tx Power Level                | Transmit power in dBm           | Android           | `txPowerLevel: -12`                               |
| 0x14-0x15        | Service Solicitation          | Services being sought           | Android           | `serviceSolicitationUUIDs16: ['180D']`            |
| 0x16, 0x20, 0x21 | Service Data                  | Data associated with services   | Android           | `serviceData16: [{uuid: '180D', data: '010203'}]` |
| 0x19             | Appearance                    | Appearance category             | Android           | `appearance: 0x03C0`                              |
| 0x1F             | Service Solicitation (32-bit) | 32-bit services being solicited | Android           | `serviceSolicitationUUIDs32: ['0000180D']`        |
| 0xFF             | Manufacturer Specific Data    | Vendor-defined data             | Android           | `manufacturerData: '4748494A4B4C4D4E'`            |

**Note**: This library focuses on reliable phone-to-phone BLE behavior exposed by public iOS and Android APIs. Bluetooth Mesh, LE Audio broadcast/isoc streams, and arbitrary iOS advertising payloads are not exposed by the mobile OS APIs this package can use.

## 📖 Usage Examples

### Health Device Example

```typescript
import { startAdvertising, setServices } from 'munim-bluetooth'

// Health device advertising. The payload fields inside advertisingData are
// advertised on Android; iOS uses serviceUUIDs/localName for advertising.
startAdvertising({
  serviceUUIDs: ['180D', '180F'], // Heart Rate, Battery Service
  advertisingData: {
    flags: 0x06, // LE General Discoverable Mode, BR/EDR Not Supported
    completeLocalName: 'Health Monitor',
    appearance: 0x03c0, // Generic Watch
    txPowerLevel: -8,
    manufacturerData: '0102030405', // Custom health data
    serviceData16: [
      { uuid: '180D', data: '6400' }, // Heart rate: 100 bpm
      { uuid: '180F', data: '64' }, // Battery: 100%
    ],
  },
})

// Set up GATT services
setServices([
  {
    uuid: '180D', // Heart Rate Service
    characteristics: [
      {
        uuid: '2A37', // Heart Rate Measurement
        properties: ['read', 'notify'],
        value: '6400', // 100 bpm
      },
    ],
  },
  {
    uuid: '180F', // Battery Service
    characteristics: [
      {
        uuid: '2A19', // Battery Level
        properties: ['read', 'notify'],
        value: '64', // 100%
      },
    ],
  },
])
```

### Smart Home Device Example

```typescript
import { startAdvertising, updateAdvertisingData } from 'munim-bluetooth'

// Smart home device. The payload fields inside advertisingData are advertised
// on Android; for iOS peers, put live state in GATT characteristics.
startAdvertising({
  serviceUUIDs: ['1812', '180F'], // HID, Battery Service
  advertisingData: {
    flags: 0x04, // LE General Discoverable Mode
    completeLocalName: 'Smart Light Bulb',
    appearance: 0x03c1, // Generic Light Fixture
    manufacturerData: '0102030405', // Custom light data
    serviceData16: [
      { uuid: '1812', data: '01' }, // HID: Keyboard
      { uuid: '180F', data: '64' }, // Battery: 100%
    ],
  },
})

// Update advertising data when light state changes
updateAdvertisingData({
  manufacturerData: '0102030406', // Updated light data
  serviceData16: [
    { uuid: '1812', data: '02' }, // HID: Mouse
    { uuid: '180F', data: '50' }, // Battery: 80%
  ],
})
```

### Basic Peripheral Setup

```js
import React, { useEffect } from 'react'
import { Text } from 'react-native'
import {
  startAdvertising,
  stopAdvertising,
  setServices,
} from 'munim-bluetooth'

const MyPeripheral = () => {
  useEffect(() => {
    // Configure services
    setServices([
      {
        uuid: '1800', // Generic Access Service
        characteristics: [
          {
            uuid: '2a00', // Device Name
            properties: ['read'],
            value: 'MyDevice',
          },
          {
            uuid: '2a01', // Appearance
            properties: ['read'],
            value: '0x03C0', // Generic Computer
          },
        ],
      },
      {
        uuid: '1801', // Generic Attribute Service
        characteristics: [
          {
            uuid: '2a05', // Service Changed
            properties: ['indicate'],
          },
        ],
      },
    ])

    // Start advertising
    startAdvertising({
      serviceUUIDs: ['1800', '1801'],
      localName: 'MyReactNativePeripheral',
    })

    // Cleanup on unmount
    return () => {
      stopAdvertising()
    }
  }, [])

  return <Text>Peripheral is running...</Text>
}
```

### Device Scanner Example

```js
import React, { useState, useEffect } from 'react'
import { Text, View } from 'react-native'
import {
  addDeviceFoundListener,
  addEventListener,
  disconnect,
  isBluetoothEnabled,
  requestBluetoothPermission,
  startScan,
  stopScan,
  connect,
  discoverServices,
  readCharacteristic,
  subscribeToCharacteristic,
} from 'munim-bluetooth'

const DeviceScanner = () => {
  const [devices, setDevices] = useState([])
  const [connectedDevice, setConnectedDevice] = useState(null)

  useEffect(() => {
    let removeDeviceFoundListener = () => {}
    let removeCharacteristicListener = () => {}

    const start = async () => {
      const hasPermission = await requestBluetoothPermission()
      if (!hasPermission) {
        return
      }

      const enabled = await isBluetoothEnabled()
      if (!enabled) {
        return
      }

      removeDeviceFoundListener = addDeviceFoundListener((device) => {
        setDevices((currentDevices) => {
          const alreadyExists = currentDevices.some(
            (currentDevice) => currentDevice.id === device.id
          )

          if (alreadyExists) {
            return currentDevices
          }

          return [...currentDevices, device]
        })
      })

      removeCharacteristicListener = addEventListener(
        'characteristicValueChanged',
        (event) => {
          console.log('Characteristic changed:', event)
        }
      )

      startScan({
        serviceUUIDs: ['180D'], // Filter by Heart Rate service
        allowDuplicates: false,
        scanMode: 'balanced',
      })
    }

    void start()

    // Cleanup
    return () => {
      stopScan()
      removeDeviceFoundListener()
      removeCharacteristicListener()

      if (connectedDevice) {
        disconnect(connectedDevice)
      }
    }
  }, [connectedDevice])

  const handleConnect = async (deviceId) => {
    await connect(deviceId)
    setConnectedDevice(deviceId)

    // Discover services
    const services = await discoverServices(deviceId)
    console.log('Services:', services)

    // Read a characteristic
    const value = await readCharacteristic(deviceId, '180D', '2A37')
    console.log('Heart Rate:', value)

    // Subscribe to notifications
    subscribeToCharacteristic(deviceId, '180D', '2A37')
  }

  return (
    <View>
      <Text>Found {devices.length} devices</Text>
      {/* Render device list */}
    </View>
  )
}
```

## 🔍 Troubleshooting

### Common Issues

1. **Permission Denied**: Ensure you have the necessary Bluetooth permissions in your app
2. **Advertising Not Starting**: Check that Bluetooth is enabled on the device
3. **Services Not Visible**: Verify that your service UUIDs are properly formatted
4. **Scanning Not Working**: On Android 6.0+, ensure location permissions are granted
5. **Connection Fails**: Verify the device is in range and advertising

### Xcode 27

- Apps built with Xcode 27 must adopt the UIScene lifecycle or they crash at launch on iOS 27 (Apple TN3187). Bare React Native apps need a `SceneDelegate`; see `example/ios/MunimBluetoothExample/AppDelegate.swift`. Expo SDK 57 apps set `expo-build-properties` → `ios.enableSceneSupport: true`.
- `react-native-nitro-modules` 0.36/0.37 built with Xcode 27 crashes at launch on iOS 17 and older (dyld: missing `std::exception_ptr::__from_native_exception_pointer`, margelo/nitro#1652). Until a fixed Nitro release ships, patch `NitroModules/ios/utils/RuntimeError.hpp` so `makeException` throws and catches the error and returns `std::current_exception()` instead of calling `std::make_exception_ptr` (upstream fix PR margelo/nitro#1666), for example with `patch-package`.
- iOS 27 APIs (Channel Sounding) only compile in with Xcode 27 / Swift 6.4; Xcode 26 builds still work and report them as unsupported.

### Expo-Specific Issues

1. **Development Build Required**: This library requires a development build in Expo. Use `npx expo run:ios`, `npx expo run:android`, or an EAS development build. Expo Go is not supported.
2. **Permissions Not Working**: Make sure you've added the permissions to your `app.json` as shown in the setup section
3. **Build Errors**: Ensure you're using Expo SDK 50+ and have the latest Expo CLI
4. **Nitro Modules**: Make sure you have `react-native-nitro-modules` installed and configured

### Debug Mode

Enable debug logging by setting the following environment variable:

```bash
export REACT_NATIVE_BLUETOOTH_DEBUG=1
```

## 👏 Contributing

We welcome contributions! Please see our [Contributing Guide](CONTRIBUTING.md) for details on how to submit pull requests, report issues, and contribute to the project.

## 📄 License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.

---

<a href="https://github.com/munimtechnologies/munim-bluetooth">
  <img alt="Enjoying Munim Technologies? Star the repo on GitHub" src="./.github/resources/star-repo.svg" width="50%">
</a>
