## [0.12.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.11.1...v0.12.0) (2026-12-24)

### ✨ Features

* BluetoothDeviceClass names for Classic device classes ([731efb0](https://github.com/munimtechnologies/munim-bluetooth/commit/731efb0ff458484c7350672ba0307592a7a7b389))
* **plugin:** ranging permission, device presence service and company identifiers ([9c92a39](https://github.com/munimtechnologies/munim-bluetooth/commit/9c92a395205a40aba16169860b512f816c246299))
* ranging on Android, periodic advertising, device presence and link details ([e7289b1](https://github.com/munimtechnologies/munim-bluetooth/commit/e7289b1e8edb503c80d38620b6e95d8ebebbe0ac))

### 🐛 Bug Fixes

* **android:** compile the background service against compileSdk 37.2 ([2a99090](https://github.com/munimtechnologies/munim-bluetooth/commit/2a99090ed83e2919cd8550b40ecc4274903ca386))

### 📚 Documentation

* Munim Technologies star-repo image instead of Expo's ([711be25](https://github.com/munimtechnologies/munim-bluetooth/commit/711be25026fadbba7cae3d31998659a5e91acf36))
* ranging, device presence, advertising sets and link details ([4c0733e](https://github.com/munimtechnologies/munim-bluetooth/commit/4c0733e6f8af389adc0858fb8f30a91db05e4d22))

### 🛠️ Other changes

* **deps:** React Native 0.89.1 and patched dev dependencies ([672fb12](https://github.com/munimtechnologies/munim-bluetooth/commit/672fb127f47b6c4806da9786637159a2d4f33e6d))
* **example:** refresh Podfile.lock for React Native 0.89.1 ([eb71f02](https://github.com/munimtechnologies/munim-bluetooth/commit/eb71f02d87bb132d1b55ac997c4a52b17261e46a))
* **example:** self-test for the APIs that need no second device ([8102131](https://github.com/munimtechnologies/munim-bluetooth/commit/810213176d2d5c1242e0e2d14aff96746d665c60))

## [0.11.1](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.11.0...v0.11.1) (2026-11-17)

### 🛠️ Other changes

* **deps:** patch vulnerable dev dependencies (addressable) ([#54](https://github.com/munimtechnologies/munim-bluetooth/issues/54)) ([da82059](https://github.com/munimtechnologies/munim-bluetooth/commit/da820593f53b2c12fd96373e8e2cc28c39fd247a))

## [0.11.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.10.2...v0.11.0) (2026-11-16)

### ✨ Features

* ArrayBuffer data path, batched listeners and a system device picker ([3c3779c](https://github.com/munimtechnologies/munim-bluetooth/commit/3c3779c9f0278b7517a427e9d5c68633b23706ed))

### 🐛 Bug Fixes

* cap characteristic values at 512 bytes regardless of MTU ([83f3f0c](https://github.com/munimtechnologies/munim-bluetooth/commit/83f3f0c14406424a42c44c92c74267f62701c590))

### 📚 Documentation

* binary data path, batched listeners, device picker and support table ([a330256](https://github.com/munimtechnologies/munim-bluetooth/commit/a3302564af1a7d5c7f8b2509edae38ee383f4520))

### 🛠️ Other changes

* **deps:** React Native 0.88.1, Nitro 0.37.2, TypeScript 6, semantic-release 26 ([e9b8a0c](https://github.com/munimtechnologies/munim-bluetooth/commit/e9b8a0c1de531c5571a75ca89361baa51975e138))
* **example:** throughput test, device picker and batched scan results ([87554b8](https://github.com/munimtechnologies/munim-bluetooth/commit/87554b8a9761c5448f197fae711726fe1276dd27))

## [0.10.2](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.10.1...v0.10.2) (2026-10-17)

### 🐛 Bug Fixes

* declare Multipeer's UDP Bonjour service and report Local Network access ([#52](https://github.com/munimtechnologies/munim-bluetooth/issues/52)) ([fcd1c0c](https://github.com/munimtechnologies/munim-bluetooth/commit/fcd1c0c54e13f41046536131e424b6d46e5bc36e))

## [0.10.1](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.10.0...v0.10.1) (2026-10-17)

### 🐛 Bug Fixes

* accept react-native-nitro-modules 0.36.5 again ([3dd57e3](https://github.com/munimtechnologies/munim-bluetooth/commit/3dd57e3f53b23c77d9cfa5894dd4102599591f8e)), closes [margelo/nitro#1573](https://github.com/margelo/nitro/issues/1573)

## [0.10.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.9.1...v0.10.0) (2026-10-17)

### ✨ Features

* React Native 0.88 and Nitro Modules 0.37.1 ([#51](https://github.com/munimtechnologies/munim-bluetooth/issues/51)) ([78b22a9](https://github.com/munimtechnologies/munim-bluetooth/commit/78b22a9977e1f61609b86e7c199489601b82defe))

## [0.9.1](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.9.0...v0.9.1) (2026-10-08)

### 🐛 Bug Fixes

* iOS GATT promise mix-ups and crashes, Android short UUIDs, plugin scan permission ([#49](https://github.com/munimtechnologies/munim-bluetooth/issues/49)) ([943959d](https://github.com/munimtechnologies/munim-bluetooth/commit/943959d0c206f018489b08058cde1e050ed59b00))
* populate manufacturer data entries in scan results ([#50](https://github.com/munimtechnologies/munim-bluetooth/issues/50)) ([480d6d8](https://github.com/munimtechnologies/munim-bluetooth/commit/480d6d819afd3f5783833702e2d1ebc13b2d8245))

### 📚 Documentation

* move Installation up and list Expo first ([b31f5fd](https://github.com/munimtechnologies/munim-bluetooth/commit/b31f5fd2eebafa6ec15dd5dbfe068953baf49f30))

## [0.9.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.8.1...v0.9.0) (2026-10-03)

### ✨ Features

* Android 16/17 Bluetooth APIs and iOS 27 Channel Sounding ([#48](https://github.com/munimtechnologies/munim-bluetooth/issues/48)) ([b391ad5](https://github.com/munimtechnologies/munim-bluetooth/commit/b391ad5d4bf18ebbf7100c6d9893aa9a5f72d3c2))

### 🛠️ Other changes

* **example:** safe-area-context 5.10 and the hoisted hermesc path for RN 0.87 ([d67b5e4](https://github.com/munimtechnologies/munim-bluetooth/commit/d67b5e4e932c4bc6ab64372f862e048d8fc26aba))
* **example:** upgrade the example app to React Native 0.87.1 ([e9418f8](https://github.com/munimtechnologies/munim-bluetooth/commit/e9418f85c3acccfd783cd8bd59f42db26ffc87a2))

## [0.8.1](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.8.0...v0.8.1) (2026-09-19)

### 🐛 Bug Fixes

* **ios:** stop optional option objects arriving as garbage in Release builds ([04e77ec](https://github.com/munimtechnologies/munim-bluetooth/commit/04e77eca7cbeb915e5604402d25dedd7e7db8979)), closes [margelo/nitro#1319](https://github.com/margelo/nitro/issues/1319) [swiftlang/swift#84848](https://github.com/swiftlang/swift/issues/84848)

## [0.8.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.7.2...v0.8.0) (2026-09-19)

### ✨ Features

* accept connect options (timeoutMs, autoConnect) ([f68723e](https://github.com/munimtechnologies/munim-bluetooth/commit/f68723e868c589f94a2f46c5cc794ff66f8d524a))
* add getBondedDevices ([825ca23](https://github.com/munimtechnologies/munim-bluetooth/commit/825ca23b854a259095ad02dba7c13c910df9377c))
* add requestConnectionPriority ([fe7a49d](https://github.com/munimtechnologies/munim-bluetooth/commit/fe7a49d683cd078ac66df85ecdd5ab2d6443099d))
* add requestEnable and Android adapterStateChanged events ([964e84d](https://github.com/munimtechnologies/munim-bluetooth/commit/964e84d2fef0d6f24c334b8759353e04e884fc74))
* add scan filters, Android scan settings, and throttle reporting ([cf4013e](https://github.com/munimtechnologies/munim-bluetooth/commit/cf4013e8158bcb59910b736a4075d610893f95ea))
* emit servicesChanged and add refreshGattCache ([736eadb](https://github.com/munimtechnologies/munim-bluetooth/commit/736eadb19c2fd489f93c6786519411648c49588a))
* flow-control write-without-response and add getMaximumWriteLength ([c392e35](https://github.com/munimtechnologies/munim-bluetooth/commit/c392e35f79271e849b73431b14a4088e011629c3))

### 🐛 Bug Fixes

* **android:** read GATT queue diagnostics under the queue lock ([bcac2c3](https://github.com/munimtechnologies/munim-bluetooth/commit/bcac2c3defe427c3ec0e3f9b260388485839fb26))
* **android:** start the background service as connectedDevice only ([141c641](https://github.com/munimtechnologies/munim-bluetooth/commit/141c6417e61e657d08ed340fa673b2db796e5140))
* **android:** stop requiring BLE hardware in the merged manifest ([5ca4d55](https://github.com/munimtechnologies/munim-bluetooth/commit/5ca4d555b4da2175a02a97d7c4607f74d55e85c2))
* **example:** adopt the UIScene lifecycle for Xcode 27 builds ([11f1d85](https://github.com/munimtechnologies/munim-bluetooth/commit/11f1d856d989cd3350cd738d4733c0525a3537c6))
* **ios:** run CoreBluetooth on a private serial queue with lazy managers ([d7e7fd7](https://github.com/munimtechnologies/munim-bluetooth/commit/d7e7fd763fb81d576c974356e223bd7d676b018a))

### 📚 Documentation

* update the platform support matrix for the new APIs ([f5ec106](https://github.com/munimtechnologies/munim-bluetooth/commit/f5ec1062539a4654c86e6e8eaccb2ba9de6bf950))

### 🛠️ Other changes

* sync package-lock with the release ([128134f](https://github.com/munimtechnologies/munim-bluetooth/commit/128134f6e9861400da846fc356598c15071f4a9d))

## [0.7.2](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.7.1...v0.7.2) (2026-09-14)

### 🐛 Bug Fixes

* **android:** survive a refused foreground start instead of crashing ([5dd9d65](https://github.com/munimtechnologies/munim-bluetooth/commit/5dd9d650347a65f65cc3ce447b0d54561434e723))

### 🛠️ Other changes

* **deps:** patch js-yaml and joi Dependabot alerts ([1746b60](https://github.com/munimtechnologies/munim-bluetooth/commit/1746b6061178bc142bb5ae0e4033ed3c8aff0636))
* **deps:** update browserslist to 4.28.9 for GHSA-c83g-rgw3-j3cx and GHSA-73wf-gq98-2v4g ([ead8ac6](https://github.com/munimtechnologies/munim-bluetooth/commit/ead8ac6091fde472a0cb112b73b2c6d771717608))
* sync package-lock with the release ([a9dd814](https://github.com/munimtechnologies/munim-bluetooth/commit/a9dd81441702afd549265967627fe00d5e605f63))

## [0.7.1](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.7.0...v0.7.1) (2026-09-05)

### 🐛 Bug Fixes

* **android:** report link loss on established connections and guard shared state ([8be7d65](https://github.com/munimtechnologies/munim-bluetooth/commit/8be7d65a21b0e86e934957f8fcd4ded1ba311dcf))
* **ios:** run CoreBluetooth calls on the main thread and validate L2CAP PSMs ([08c8704](https://github.com/munimtechnologies/munim-bluetooth/commit/08c8704b1bbb027fe37861b6db645ab77681984d))

### 🛠️ Other changes

* drop GitHub Actions; release locally via release:local ([d2b10a7](https://github.com/munimtechnologies/munim-bluetooth/commit/d2b10a7367d94f68a2b89c03134ba4bb2a1405f9))
* drop the duplicate 0.7.0 changelog entry ([6f30e12](https://github.com/munimtechnologies/munim-bluetooth/commit/6f30e123f2247db232a6953e7e0f9cadf80e5d76))
* **release:** 0.7.0 [skip ci] ([b895955](https://github.com/munimtechnologies/munim-bluetooth/commit/b895955ee5ddde5f98c69da318ea4a3bff619e6a))
* restore GitHub Actions workflows ([6d19e23](https://github.com/munimtechnologies/munim-bluetooth/commit/6d19e23a839fa8cac6e12e294253567a52e179cb))
* upgrade Nitro to 0.36.5 and regenerate bindings ([2c4b62b](https://github.com/munimtechnologies/munim-bluetooth/commit/2c4b62bfea57cda1de078fd343afec254fa18818)), closes [margelo/nitro#1573](https://github.com/margelo/nitro/issues/1573)

## [0.7.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.6.1...v0.7.0) (2026-08-12)

### ✨ Features

* complete iOS parity - peripheral manual request mode, GATT operation queue, manufacturer data entries, bond state events, scan filters, and L2CAP write backpressure ([4ac842c](https://github.com/munimtechnologies/munim-bluetooth/commit/4ac842cfd5b91a67e5867a66df98f341d4a280a7))

## [0.6.1](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.6.0...v0.6.1) (2026-08-07)

### 🐛 Bug Fixes

* restore cross-platform BLE discovery ([add08e4](https://github.com/munimtechnologies/munim-bluetooth/commit/add08e4ce795f887a0882b8840fece5c393ed345))

### 🛠️ Other changes

* let semantic-release generate changelog ([c9cef34](https://github.com/munimtechnologies/munim-bluetooth/commit/c9cef3473d46b726d22eabe2e7eaa428a36b4b2e))

## [0.6.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.5.0...v0.6.0) (2026-08-04)

### ✨ Features

* expose Classic Bluetooth discovery metadata ([0f2c952](https://github.com/munimtechnologies/munim-bluetooth/commit/0f2c952777ffe8a89294cbc6f1c234d0dd79a045))

## [0.5.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.4.5...v0.5.0) (2026-07-13)

### ✨ Features

* add encryptionRequired option to openL2CAPChannel ([ac2cc8a](https://github.com/munimtechnologies/munim-bluetooth/commit/ac2cc8a98f56347a0dcb4f75fe208da1aef82473))

## [0.4.5](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.4.4...v0.4.5) (2026-07-11)

### 🐛 Bug Fixes

* scope Android Bluetooth permissions by operation ([1d64351](https://github.com/munimtechnologies/munim-bluetooth/commit/1d643517065e02e1d705eab428fa91363a6d86f5))

## [0.4.4](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.4.3...v0.4.4) (2026-07-04)

### 🐛 Bug Fixes

* resolve dependency vulnerabilities ([089bea6](https://github.com/munimtechnologies/munim-bluetooth/commit/089bea6224c836b4366d0631cf94fd2fe8c0cc17))

## [0.4.3](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.4.2...v0.4.3) (2026-05-22)

### 🐛 Bug Fixes

* stabilize Bluetooth device smoke test ([3463a06](https://github.com/munimtechnologies/munim-bluetooth/commit/3463a069ce18893bc509944e8fb68d05a178ccd8))

## [0.4.1](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.4.0...v0.4.1) (2026-05-16)

### 📚 Documentation

* move installation near platform matrix ([875128b](https://github.com/munimtechnologies/munim-bluetooth/commit/875128b01f19b4b78a4b269c230836ac4582ce35))

### 🛠️ Other changes

* publish Apache license metadata ([f3741b7](https://github.com/munimtechnologies/munim-bluetooth/commit/f3741b7407514982f4d8b7d2c18941b9e225104a))
* remove dependabot ([b77743f](https://github.com/munimtechnologies/munim-bluetooth/commit/b77743ff3290c35bac25b2334fa5b5249f270c14))

## [0.4.0](https://github.com/munimtechnologies/munim-bluetooth/compare/v0.3.27...v0.4.0) (2026-05-16)

### ✨ Features

* add complete device bluetooth transports ([f48cf6b](https://github.com/munimtechnologies/munim-bluetooth/commit/f48cf6bbb4a725543a45639e2202618911bf3aa4))

# Changelog

## 0.4.0

- Added iOS Apple Multipeer Connectivity discovery, invitation, peer state, and encrypted peer messaging APIs.
- Completed iOS central write/subscribe paths and iOS peripheral GATT read/write/subscribe request handling.
- Added platform capability reporting for optional BLE, Classic Bluetooth, L2CAP, and Multipeer features.
- Improved Android BLE robustness with scan failure events, advertising payload handling, service cleanup, timeouts, PHY, extended advertising, L2CAP, Classic Bluetooth, and foreground background-session support where the OS allows it.
- Added Expo config plugin support for Bluetooth background modes, local network usage, and Multipeer Bonjour services.
- Updated README support matrix, device-to-device messaging guidance, background/terminated behavior notes, and release metadata.
