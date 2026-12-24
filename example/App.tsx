import React, { useCallback, useEffect, useRef, useState } from 'react';
import {
  Button,
  Dimensions,
  Platform,
  ScrollView,
  StyleSheet,
  Text,
  View,
} from 'react-native';
import * as MunimBluetooth from 'munim-bluetooth';
import type {
  BLEDevice,
  BluetoothCapabilities,
  GATTService,
  MultipeerPeer,
} from 'munim-bluetooth';
import { runSelfTest } from './SelfTest';

const TEST_SERVICE_UUID = '71f271d0-8f4c-4c4d-8a2d-6f3a9497b41d';
const TEST_CHARACTERISTIC_UUID = '4ad4a6d2-3f4a-477c-9832-5e0d8f7654d8';
const TEST_DESCRIPTOR_UUID = '00002901-0000-1000-8000-00805f9b34fb';
// Read-only characteristic where each device publishes the results of its own
// platform API checks, so the central can log the peer's results too (the
// iPad has no other unattended way to report them).
const TEST_REPORT_CHARACTERISTIC_UUID = '4ad4a6d2-3f4a-477c-9832-5e0d8f7654d9';
// Throughput test: the central writes "go:<count>:<size>" to the sink
// characteristic; the peripheral answers with <count> notifications of
// <size> bytes on the stream characteristic (bytes 0-3 = sequence number).
// The central also pushes a payload into the sink with
// writeCharacteristicChunks() to time the write direction.
const TEST_STREAM_CHARACTERISTIC_UUID = '4ad4a6d2-3f4a-477c-9832-5e0d8f7654da';
const TEST_SINK_CHARACTERISTIC_UUID = '4ad4a6d2-3f4a-477c-9832-5e0d8f7654db';
const THROUGHPUT_NOTIFICATIONS = 500;
const THROUGHPUT_WRITE_BYTES = 32 * 1024;
const THROUGHPUT_IDLE_MS = 5000;
const NOTIFY_VALUE = '6e6f74696679';
const NOTIFY_TIMEOUT_MS = 8000;
const UNKNOWN_DEVICE_ID =
  Platform.OS === 'ios'
    ? '00000000-0000-0000-0000-000000000000'
    : '00:11:22:33:44:55';
// Keep the test name short enough to coexist with a 128-bit service UUID in a
// legacy BLE advertisement. Longer iOS names can move fields out of the packet
// that Android uses for native service-filter matching.
const TEST_LOCAL_NAME = Platform.OS === 'ios' ? 'MBT-ios' : 'MBT-and';
const TEST_PEER_NAMES = [
  'MBT-ios',
  'MBT-and',
  // Preserve discovery across OS-level name caches from older example builds.
  'MunimBT-ios',
  'MunimBT-android',
];
const INITIAL_VALUE = '70696e67';
const UPDATED_VALUE = '706f6e67';
const MULTIPEER_SERVICE_TYPE = 'munim-mesh';
const MULTIPEER_MESSAGE_VALUE = '6d756e696d2d6d6573682d70696e67';
const IOS_TABLET_SHORT_SIDE = 700;
const SCREEN_SIZE = Dimensions.get('screen');
const IS_IOS_TABLET =
  Platform.OS === 'ios' &&
  Math.min(SCREEN_SIZE.width, SCREEN_SIZE.height) >= IOS_TABLET_SHORT_SIDE;
const SHOULD_AUTO_CONNECT_TO_PEER =
  Platform.OS === 'android' || (Platform.OS === 'ios' && !IS_IOS_TABLET);
const SHOULD_SCAN_FOR_PEERS = SHOULD_AUTO_CONNECT_TO_PEER;
const MAX_AUTO_PEERS = 4;
const DEVICE_ROLE =
  Platform.OS === 'ios'
    ? IS_IOS_TABLET
      ? 'ios-pad-peripheral'
      : 'ios-phone-central'
    : 'android-central';

type LogKind = 'info' | 'success' | 'warning' | 'error';

type LogEntry = {
  id: number;
  message: string;
  kind: LogKind;
};

function formatError(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}

function textToHex(text: string): string {
  return Array.from(text)
    .map((char) => char.charCodeAt(0).toString(16).padStart(2, '0'))
    .join('');
}

function hexToText(hex: string): string {
  return (hex.match(/.{2}/g) ?? [])
    .map((byte) => String.fromCharCode(parseInt(byte, 16)))
    .join('');
}

async function rejectionOf(run: () => Promise<unknown>): Promise<string | null> {
  try {
    await run();
    return null;
  } catch (error) {
    return formatError(error);
  }
}

type ApiChecks = Record<string, string | number | boolean>;

/**
 * Exercises the Android 16/17 and iOS 27 additions that must degrade
 * gracefully on hardware/OS releases without them. Values are kept short so
 * the JSON fits in one GATT read.
 */
async function runLocalApiChecks(): Promise<ApiChecks> {
  const checks: ApiChecks = { os: `${Platform.OS}${Platform.Version}` };
  const caps = await MunimBluetooth.getCapabilities();
  checks.cs = caps.supportsChannelSounding;
  checks.hdt = caps.supportsLeHighDataThroughputPhy;
  checks.sub = caps.supportsConnectionSubrating;
  checks.csStart =
    (await rejectionOf(() =>
      MunimBluetooth.startChannelSoundingSession(UNKNOWN_DEVICE_ID)
    ))?.slice(0, 60) ?? 'resolved';
  checks.csStop =
    (await rejectionOf(() =>
      MunimBluetooth.stopChannelSoundingSession(UNKNOWN_DEVICE_ID)
    ))?.slice(0, 40) ?? 'resolved';
  checks.subReq =
    (await rejectionOf(() =>
      MunimBluetooth.requestSubrateMode(UNKNOWN_DEVICE_ID, 'balanced')
    ))?.slice(0, 50) ?? 'resolved';
  if (Platform.OS === 'android') {
    if (caps.supportsExtendedAdvertising) {
      try {
        const id = await MunimBluetooth.startExtendedAdvertising({
          connectable: false,
          maxTxPower: true,
          localName: 'MBT-ext',
        });
        MunimBluetooth.stopExtendedAdvertising(id);
        checks.extMaxTx = 'ok';
      } catch (error) {
        checks.extMaxTx = formatError(error).slice(0, 40);
      }
    } else {
      checks.extMaxTx = 'unsupported';
    }
  }
  return checks;
}

function hasTestService(device: BLEDevice): boolean {
  const services = [
    ...(device.serviceUUIDs ?? []),
    ...(device.advertisingData?.completeServiceUUIDs128 ?? []),
    ...(device.advertisingData?.incompleteServiceUUIDs128 ?? []),
  ];

  return services.some(
    (uuid) => uuid.toLowerCase() === TEST_SERVICE_UUID.toLowerCase()
  );
}

function hasTestPeerName(device: BLEDevice): boolean {
  const advertisedName = device.localName ?? device.name;
  return advertisedName != null && TEST_PEER_NAMES.includes(advertisedName);
}

function isTestPeer(device: BLEDevice): boolean {
  return hasTestService(device) || hasTestPeerName(device);
}

function buildTestService(): GATTService {
  return {
    uuid: TEST_SERVICE_UUID,
    characteristics: [
      {
        uuid: TEST_CHARACTERISTIC_UUID,
        properties: ['read', 'write', 'writeWithoutResponse', 'notify'],
        value: INITIAL_VALUE,
        descriptors: [
          {
            uuid: TEST_DESCRIPTOR_UUID,
            value: '4d756e696d20424c4520736d6f6b65',
            permissions: ['read'],
          },
        ],
      },
      {
        uuid: TEST_REPORT_CHARACTERISTIC_UUID,
        properties: ['read'],
        value: textToHex('{}'),
      },
      {
        uuid: TEST_STREAM_CHARACTERISTIC_UUID,
        properties: ['notify'],
      },
      {
        uuid: TEST_SINK_CHARACTERISTIC_UUID,
        properties: ['write', 'writeWithoutResponse'],
      },
    ],
  };
}

function sameUuid(a: string, b: string): boolean {
  return a.toLowerCase() === b.toLowerCase();
}

type ThroughputMode = 'binary' | 'hex';

/** Peripheral side: stream `count` notifications of `size` bytes. */
async function streamNotifications(count: number, size: number): Promise<number> {
  const started = Date.now();
  const payload = new Uint8Array(size);
  const view = new DataView(payload.buffer);
  for (let i = 0; i < count; i++) {
    view.setUint32(0, i);
    payload.fill(i & 0xff, 4);
    // Resolves once the stack took the value, so this paces to the link
    // without dropping notifications.
    await MunimBluetooth.updateCharacteristicValueBytes(
      TEST_SERVICE_UUID,
      TEST_STREAM_CHARACTERISTIC_UUID,
      payload,
      true
    );
  }
  return Date.now() - started;
}

function App(): React.JSX.Element {
  const [isBluetoothEnabled, setIsBluetoothEnabled] = useState(false);
  const [status, setStatus] = useState('Preparing Bluetooth diagnostics...');
  const [capabilities, setCapabilities] = useState<BluetoothCapabilities>();
  const [devices, setDevices] = useState<BLEDevice[]>([]);
  const [logs, setLogs] = useState<LogEntry[]>([]);
  const [isBackgroundSessionActive, setIsBackgroundSessionActive] =
    useState(false);
  const [isMultipeerActive, setIsMultipeerActive] = useState(false);
  const [multipeerPeers, setMultipeerPeers] = useState<MultipeerPeer[]>([]);
  const [scanBatchStats, setScanBatchStats] = useState({ batches: 0, devices: 0 });
  const nextLogId = useRef(1);
  const didAutoRun = useRef(false);
  const connectedDeviceIds = useRef<Set<string>>(new Set());
  const connectingDeviceIds = useRef<Set<string>>(new Set());
  const failedDeviceIds = useRef<Set<string>>(new Set());
  const multipeerPingedPeerIds = useRef<Set<string>>(new Set());

  const addLog = useCallback((message: string, kind: LogKind = 'info') => {
    console.log(`[MunimBluetoothExample] ${message}`);
    setLogs((previous) =>
      [
        { id: nextLogId.current++, message, kind },
        ...previous,
      ].slice(0, 80)
    );
  }, []);

  const checkBluetoothStatus = useCallback(async () => {
    const enabled = await MunimBluetooth.isBluetoothEnabled();
    setIsBluetoothEnabled(enabled);
    setStatus(enabled ? 'Bluetooth is enabled' : 'Bluetooth is disabled');
    addLog(`Bluetooth enabled: ${enabled ? 'yes' : 'no'}`, enabled ? 'success' : 'warning');
    return enabled;
  }, [addLog]);

  const configurePeripheral = useCallback(async () => {
    try {
      MunimBluetooth.stopAdvertising();
    } catch {
      // The smoke test is allowed to start from a clean app launch or a prior run.
    }

    MunimBluetooth.setServices([buildTestService()]);
    MunimBluetooth.startAdvertising({
      serviceUUIDs: [TEST_SERVICE_UUID],
      localName: TEST_LOCAL_NAME,
      advertisingData: {
        completeLocalName: TEST_LOCAL_NAME,
        completeServiceUUIDs128: [TEST_SERVICE_UUID],
      },
    });
    addLog(`Peripheral advertising ${TEST_LOCAL_NAME}`, 'success');

    try {
      const checks = await runLocalApiChecks();
      const json = JSON.stringify(checks);
      addLog(`Local API checks: ${json}`, 'success');
      await MunimBluetooth.updateCharacteristicValue(
        TEST_SERVICE_UUID,
        TEST_REPORT_CHARACTERISTIC_UUID,
        textToHex(json),
        false
      );
    } catch (error) {
      addLog(`Local API checks failed: ${formatError(error)}`, 'error');
    }
  }, [addLog]);

  const startScanning = useCallback(() => {
    if (!SHOULD_SCAN_FOR_PEERS) {
      setStatus(`${DEVICE_ROLE} advertising for peer centrals`);
      addLog('Peer scanning disabled for this smoke-test role');
      return;
    }

    try {
      MunimBluetooth.stopScan();
    } catch {
      // Safe cleanup for repeated manual runs.
    }

    MunimBluetooth.startScan({
      // iOS can move 128-bit UUIDs out of the primary legacy advertisement
      // when the payload is full. Scan broadly on Android, then use
      // isTestPeer() to validate the UUID or short local name in JavaScript.
      ...(Platform.OS === 'android'
        ? {}
        : { serviceUUIDs: [TEST_SERVICE_UUID] }),
      allowDuplicates: false,
      scanMode: 'lowLatency',
      // Controller-side on Android 16 QPR2+, in-process everywhere.
      rssiThreshold: -100,
    });
    setStatus('Advertising and scanning for peer device');
    addLog(
      Platform.OS === 'android'
        ? 'BLE scan started; peer filter applied in JavaScript'
        : 'BLE scan started with service filter',
      'success'
    );
  }, [addLog]);

  const upsertMultipeerPeer = useCallback((peer: MultipeerPeer) => {
    setMultipeerPeers((previous) =>
      [peer, ...previous.filter((item) => item.id !== peer.id)].slice(0, 12)
    );
  }, []);

  const sendMultipeerPing = useCallback(
    async (peerIds?: string[]) => {
      if (Platform.OS !== 'ios') {
        addLog('Apple Multipeer is iOS/iPadOS only; Android remains on BLE/GATT', 'warning');
        return;
      }

      try {
        await MunimBluetooth.sendMultipeerMessage(
          MULTIPEER_MESSAGE_VALUE,
          peerIds,
          true
        );
        addLog(
          peerIds?.length
            ? `Sent Multipeer ping to ${peerIds.length} peer(s)`
            : 'Broadcast Multipeer ping',
          'success'
        );
      } catch (error) {
        addLog(`Multipeer send failed: ${formatError(error)}`, 'warning');
      }
    },
    [addLog]
  );

  const startMultipeerTransport = useCallback(() => {
    if (Platform.OS !== 'ios') {
      addLog('Apple Multipeer is iOS/iPadOS only; Android uses BLE/GATT', 'warning');
      return;
    }

    try {
      MunimBluetooth.stopMultipeerSession();
    } catch {
      // Safe cleanup before restarting the local peer browser/advertiser.
    }

    // With Local Network access denied, Multipeer finds no peers and reports
    // no error, so check it (this also shows the prompt on first launch).
    MunimBluetooth.requestLocalNetworkPermission(15000)
      .then((state) => {
        if (state === 'granted') {
          addLog('Local Network access granted', 'success');
        } else {
          addLog(
            `Local Network access ${state}: Multipeer cannot find peers. Allow it in Settings > Privacy & Security > Local Network.`,
            'warning'
          );
        }
      })
      .catch((error) =>
        addLog(`Local Network check failed: ${formatError(error)}`, 'warning')
      );

    try {
      MunimBluetooth.startMultipeerSession({
        serviceType: MULTIPEER_SERVICE_TYPE,
        displayName: TEST_LOCAL_NAME,
        discoveryInfo: [
          { key: 'role', value: DEVICE_ROLE },
          { key: 'transport', value: 'munim-bluetooth' },
        ],
        autoInvite: true,
        autoAcceptInvitations: true,
        inviteTimeout: 30,
        encryptionPreference: 'required',
      });
      setIsMultipeerActive(true);
      addLog('Apple Multipeer session requested', 'success');
    } catch (error) {
      setIsMultipeerActive(false);
      addLog(`Multipeer start failed: ${formatError(error)}`, 'error');
    }
  }, [addLog]);

  const runPeerGattSmoke = useCallback(
    async (device: BLEDevice) => {
      if (
        connectedDeviceIds.current.has(device.id) ||
        connectingDeviceIds.current.has(device.id) ||
        failedDeviceIds.current.has(device.id)
      ) {
        return;
      }

      connectingDeviceIds.current.add(device.id);
      setStatus(`Connecting to ${device.localName ?? device.name ?? device.id}`);
      addLog(`Connecting to ${device.localName ?? device.name ?? device.id}`);

      try {
        await MunimBluetooth.connect(device.id);
        connectingDeviceIds.current.delete(device.id);
        connectedDeviceIds.current.add(device.id);
        addLog(
          `Connected to peer peripheral (${connectedDeviceIds.current.size} active)`,
          'success'
        );

        const services = await MunimBluetooth.discoverServices(device.id);
        const hasService = services.some(
          (service) =>
            service.uuid.toLowerCase() === TEST_SERVICE_UUID.toLowerCase()
        );
        addLog(
          `Discovered ${services.length} service${services.length === 1 ? '' : 's'}`,
          hasService ? 'success' : 'warning'
        );

        const readValue = await MunimBluetooth.readCharacteristic(
          device.id,
          TEST_SERVICE_UUID,
          TEST_CHARACTERISTIC_UUID
        );
        addLog(`Read characteristic value ${readValue.value}`, 'success');

        await MunimBluetooth.writeCharacteristic(
          device.id,
          TEST_SERVICE_UUID,
          TEST_CHARACTERISTIC_UUID,
          UPDATED_VALUE,
          'write'
        );
        addLog('Wrote characteristic value', 'success');

        await MunimBluetooth.subscribeToCharacteristic(
          device.id,
          TEST_SERVICE_UUID,
          TEST_CHARACTERISTIC_UUID
        );
        addLog('Subscribed to characteristic notifications', 'success');

        // The peer's automatic mode notifies subscribers of every write, so a
        // write must come back as a notification.
        const notified = new Promise<string>((resolve, reject) => {
          const timer = setTimeout(() => {
            remove();
            reject(new Error('No notification within timeout'));
          }, NOTIFY_TIMEOUT_MS);
          const remove = MunimBluetooth.addEventListener(
            'characteristicValueChanged',
            (event) => {
              if (
                event.deviceId === device.id &&
                event.characteristicUUID.toLowerCase() ===
                  TEST_CHARACTERISTIC_UUID.toLowerCase() &&
                event.value.toLowerCase() === NOTIFY_VALUE
              ) {
                clearTimeout(timer);
                remove();
                resolve(event.value);
              }
            }
          );
        });
        await MunimBluetooth.writeCharacteristic(
          device.id,
          TEST_SERVICE_UUID,
          TEST_CHARACTERISTIC_UUID,
          NOTIFY_VALUE,
          'write'
        );
        addLog(`Notification received ${await notified}`, 'success');

        const rssi = await MunimBluetooth.readRSSI(device.id);
        addLog(`RSSI ${Math.round(rssi)} dBm`, 'success');

        if (Platform.OS === 'android') {
          try {
            const mtu = await MunimBluetooth.requestMTU(device.id, 247);
            addLog(`MTU negotiated to ${mtu}`, 'success');
          } catch (error) {
            addLog(`MTU request skipped: ${formatError(error)}`, 'warning');
          }
        }

        const connected = await MunimBluetooth.getConnectedDevices();
        addLog(`Connected devices reported by native layer: ${connected.length}`, 'success');

        const bondState = await MunimBluetooth.getBondState(device.id);
        addLog(`Bond state ${bondState}`, 'success');

        const subrate = await rejectionOf(() =>
          MunimBluetooth.requestSubrateMode(device.id, 'balanced')
        );
        addLog(
          `Subrate request on live link: ${subrate ?? 'accepted'}`,
          'success'
        );
        const channelSounding = await rejectionOf(() =>
          MunimBluetooth.startChannelSoundingSession(device.id)
        );
        addLog(
          `Channel Sounding on live link: ${channelSounding ?? 'started'}`,
          'success'
        );
        if (channelSounding == null) {
          await MunimBluetooth.stopChannelSoundingSession(device.id);
        }

        const report = await MunimBluetooth.readCharacteristic(
          device.id,
          TEST_SERVICE_UUID,
          TEST_REPORT_CHARACTERISTIC_UUID
        );
        addLog(`Peer API report: ${hexToText(report.value)}`, 'success');
        addLog('SMOKE PASS: GATT round trip and API checks complete', 'success');
        setStatus(`${connectedDeviceIds.current.size} peer BLE GATT smoke test(s) passed`);
      } catch (error) {
        try {
          MunimBluetooth.disconnect(device.id);
        } catch {
          // The connection may already be gone after a native timeout.
        }
        connectingDeviceIds.current.delete(device.id);
        connectedDeviceIds.current.delete(device.id);
        failedDeviceIds.current.add(device.id);
        setStatus('Peer BLE GATT smoke failed');
        addLog(`SMOKE FAIL: ${formatError(error)}`, 'error');
        startScanning();
      }
    },
    [addLog, startScanning]
  );

  const runDiagnostics = useCallback(async () => {
    setLogs([]);
    setDevices([]);
    setMultipeerPeers([]);
    connectedDeviceIds.current.clear();
    connectingDeviceIds.current.clear();
    failedDeviceIds.current.clear();
    multipeerPingedPeerIds.current.clear();
    setStatus('Running BLE diagnostics...');

    try {
      const permissionGranted = await MunimBluetooth.requestBluetoothPermission([
        'scan',
        'connect',
        'advertise',
        'ranging',
      ]);
      addLog(
        `Permission ${permissionGranted ? 'granted' : 'not granted yet'}`,
        permissionGranted ? 'success' : 'warning'
      );

      const enabled = await checkBluetoothStatus();
      const platformCapabilities = await MunimBluetooth.getCapabilities();
      setCapabilities(platformCapabilities);
      addLog(
        `Capabilities central=${platformCapabilities.supportsBleCentral} peripheral=${platformCapabilities.supportsBlePeripheral}`,
        'info'
      );

      const selfTest = await runSelfTest();
      selfTest.checks
        .filter((check) => !check.ok)
        .forEach((check) =>
          addLog(`Self-test: ${check.name}: ${check.detail}`, 'error')
        );
      addLog(
        `Self-test ${selfTest.passed}/${selfTest.checks.length} passed`,
        selfTest.failed === 0 ? 'success' : 'error'
      );

      if (!enabled) {
        return;
      }

      startMultipeerTransport();
      await configurePeripheral();
      startScanning();
    } catch (error) {
      setStatus('Diagnostics failed to start');
      addLog(formatError(error), 'error');
    }
  }, [
    addLog,
    checkBluetoothStatus,
    configurePeripheral,
    startMultipeerTransport,
    startScanning,
  ]);

  const runNativePathsSmoke = useCallback(async () => {
    // Exercises the L2CAP publish path and (on Android) Classic RFCOMM server +
    // scan, which the main smoke test does not touch.
    try {
      addLog('L2CAP: publishing encrypted channel…', 'info');
      const channel = await MunimBluetooth.publishL2CAPChannel(true);
      addLog(`L2CAP: channel published on PSM ${channel.psm}`, 'success');
      // Broadcast the PSM to subscribed peers over the test characteristic so
      // a central can open the channel and stream data back ("psm:<n>").
      const psmPayload = Array.from(`psm:${channel.psm}`)
        .map((c) => c.charCodeAt(0).toString(16).padStart(2, '0'))
        .join('');
      MunimBluetooth.updateCharacteristicValue(
        TEST_SERVICE_UUID,
        TEST_CHARACTERISTIC_UUID,
        psmPayload,
        true,
      );
      addLog(`L2CAP: PSM ${channel.psm} broadcast to subscribers`, 'info');
    } catch (error) {
      addLog(`L2CAP publish failed: ${formatError(error)}`, 'warning');
    }

    if (Platform.OS === 'android') {
      try {
        addLog('Classic: starting RFCOMM server…', 'info');
        await MunimBluetooth.startClassicServer(
          TEST_SERVICE_UUID,
          'MunimClassic',
        );
        addLog('Classic: RFCOMM server listening', 'success');
        addLog('Classic: starting discovery scan…', 'info');
        await MunimBluetooth.startClassicScan();
        addLog('Classic: discovery started', 'success');
        setTimeout(() => {
          MunimBluetooth.stopClassicScan();
          MunimBluetooth.stopClassicServer(TEST_SERVICE_UUID);
          addLog('Classic: scan + server stopped', 'info');
        }, 6000);
      } catch (error) {
        addLog(`Classic path failed: ${formatError(error)}`, 'warning');
      }
    }
  }, [addLog]);

  const firstConnectedPeer = useCallback((): string | undefined => {
    return Array.from(connectedDeviceIds.current)[0];
  }, []);

  /** Central side: one notification-throughput run in the given mode. */
  const runThroughput = useCallback(
    async (mode: ThroughputMode) => {
      const deviceId = firstConnectedPeer();
      if (!deviceId) {
        addLog('Throughput: run the smoke test first so a peer is connected', 'warning');
        return;
      }
      try {
        // Android negotiates; iOS reports the MTU it already uses.
        const mtu = await MunimBluetooth.requestMTU(deviceId, 247);
        if (Platform.OS === 'android') {
          await MunimBluetooth.requestConnectionPriority(deviceId, 'high');
        }
        // iOS peripherals cap a notification at 182 bytes (185-byte MTU).
        const size = Math.max(20, Math.min(mtu - 3, 182));
        await MunimBluetooth.subscribeToCharacteristic(
          deviceId,
          TEST_SERVICE_UUID,
          TEST_STREAM_CHARACTERISTIC_UUID
        );

        let received = 0;
        let bytes = 0;
        let firstAt = 0;
        let lastAt = Date.now();
        let maxSequence = -1;
        let calls = 0;
        const onValue = (value: Uint8Array) => {
          if (value.length !== size) return;
          const now = Date.now();
          if (received === 0) firstAt = now;
          lastAt = now;
          received++;
          bytes += value.length;
          const view = new DataView(value.buffer, value.byteOffset, value.byteLength);
          maxSequence = Math.max(maxSequence, view.getUint32(0));
        };
        const remove =
          mode === 'binary'
            ? MunimBluetooth.addCharacteristicNotificationListener(
                (notifications) => {
                  calls++;
                  for (const n of notifications) {
                    if (
                      n.deviceId === deviceId &&
                      sameUuid(n.characteristicUUID, TEST_STREAM_CHARACTERISTIC_UUID)
                    ) {
                      onValue(new Uint8Array(n.value));
                    }
                  }
                },
                { batchIntervalMs: 16 }
              )
            : MunimBluetooth.addEventListener('characteristicValueChanged', (event) => {
                calls++;
                if (
                  event.deviceId === deviceId &&
                  sameUuid(event.characteristicUUID, TEST_STREAM_CHARACTERISTIC_UUID)
                ) {
                  onValue(MunimBluetooth.hexToBytes(event.value));
                }
              });

        addLog(`Throughput (${mode}): asking peer for ${THROUGHPUT_NOTIFICATIONS} x ${size} B`);
        try {
          await MunimBluetooth.writeCharacteristic(
            deviceId,
            TEST_SERVICE_UUID,
            TEST_SINK_CHARACTERISTIC_UUID,
            textToHex(`go:${THROUGHPUT_NOTIFICATIONS}:${size}`),
            'write'
          );
          lastAt = Date.now();
          // Done when everything arrived or the stream went quiet.
          while (
            received < THROUGHPUT_NOTIFICATIONS &&
            Date.now() - lastAt < THROUGHPUT_IDLE_MS
          ) {
            await new Promise<void>((resolve) => setTimeout(resolve, 50));
          }
        } finally {
          remove();
        }
        await MunimBluetooth.unsubscribeFromCharacteristic(
          deviceId,
          TEST_SERVICE_UUID,
          TEST_STREAM_CHARACTERISTIC_UUID
        );
        const seconds = Math.max(lastAt - firstAt, 1) / 1000;
        const lost = maxSequence + 1 - received;
        addLog(
          `THROUGHPUT ${mode}: ${received}/${THROUGHPUT_NOTIFICATIONS} notifications, ` +
            `${(bytes / 1024 / seconds).toFixed(1)} KB/s, lost ${lost}, ` +
            `${calls} JS callbacks, mtu ${mtu}`,
          received === THROUGHPUT_NOTIFICATIONS && lost === 0 ? 'success' : 'warning'
        );

        // Write direction: chunked write-without-response into the sink.
        const payload = new Uint8Array(THROUGHPUT_WRITE_BYTES).map((_, i) => i & 0xff);
        const writeStarted = Date.now();
        await MunimBluetooth.writeCharacteristicChunks(
          deviceId,
          TEST_SERVICE_UUID,
          TEST_SINK_CHARACTERISTIC_UUID,
          payload
        );
        const writeSeconds = Math.max(Date.now() - writeStarted, 1) / 1000;
        addLog(
          `THROUGHPUT write: ${THROUGHPUT_WRITE_BYTES} B in ${(writeSeconds * 1000).toFixed(0)} ms ` +
            `(${(THROUGHPUT_WRITE_BYTES / 1024 / writeSeconds).toFixed(1)} KB/s)`,
          'success'
        );
      } catch (error) {
        addLog(`Throughput ${mode} failed: ${formatError(error)}`, 'error');
      }
    },
    [addLog, firstConnectedPeer]
  );

  const pickDevice = useCallback(async () => {
    try {
      const device = await MunimBluetooth.showDevicePicker({
        filters: [{ serviceUUID: TEST_SERVICE_UUID }],
        displayName: 'Munim test peer',
      });
      addLog(
        `Picker chose ${device.name ?? 'unnamed'} id=${device.id} association=${device.associationId}`,
        'success'
      );
      if (device.id) {
        await MunimBluetooth.connect(device.id);
        const services = await MunimBluetooth.discoverServices(device.id);
        addLog(`Picker device connected, ${services.length} services`, 'success');
        MunimBluetooth.disconnect(device.id);
      }
      const associations = await MunimBluetooth.getAssociatedDevices();
      addLog(
        `Associations: ${associations.map((a) => `${a.name ?? '?'}(${a.associationId})`).join(', ') || 'none'}`,
        'success'
      );
    } catch (error) {
      addLog(`Device picker: ${formatError(error)}`, 'warning');
    }
  }, [addLog]);

  const forgetAssociations = useCallback(async () => {
    try {
      const associations = await MunimBluetooth.getAssociatedDevices();
      for (const association of associations) {
        await MunimBluetooth.removeAssociatedDevice(association.associationId);
      }
      addLog(`Removed ${associations.length} association(s)`, 'success');
    } catch (error) {
      addLog(`Remove associations failed: ${formatError(error)}`, 'warning');
    }
  }, [addLog]);

  const listSystemConnected = useCallback(async () => {
    try {
      const devices = await MunimBluetooth.getSystemConnectedDevices([TEST_SERVICE_UUID]);
      addLog(
        `System-connected: ${devices.map((d) => d.name ?? d.id).join(', ') || 'none'}`,
        'success'
      );
    } catch (error) {
      addLog(`System-connected failed: ${formatError(error)}`, 'warning');
    }
  }, [addLog]);

  const stopEverything = useCallback(() => {
    try {
      MunimBluetooth.stopScan();
      MunimBluetooth.stopAdvertising();
      MunimBluetooth.stopBackgroundSession();
      MunimBluetooth.stopMultipeerSession();
      const deviceIds = new Set([
        ...Array.from(connectedDeviceIds.current),
        ...Array.from(connectingDeviceIds.current),
      ]);
      deviceIds.forEach((deviceId) => MunimBluetooth.disconnect(deviceId));
    } catch (error) {
      addLog(formatError(error), 'warning');
    } finally {
      connectedDeviceIds.current.clear();
      connectingDeviceIds.current.clear();
      failedDeviceIds.current.clear();
      multipeerPingedPeerIds.current.clear();
      setIsBackgroundSessionActive(false);
      setIsMultipeerActive(false);
      setMultipeerPeers([]);
      setStatus('Bluetooth smoke test stopped');
      addLog('Stopped scan, advertising, connection, and Multipeer');
    }
  }, [addLog]);

  const startBackgroundMode = useCallback(async () => {
    try {
      const permissionGranted = await MunimBluetooth.requestBluetoothPermission([
        'scan',
        'connect',
        'advertise',
      ]);
      if (!permissionGranted) {
        addLog('Background session needs Bluetooth permission', 'warning');
        return;
      }

      await configurePeripheral();
      MunimBluetooth.startBackgroundSession({
        serviceUUIDs: [TEST_SERVICE_UUID],
        localName: TEST_LOCAL_NAME,
        allowDuplicates: false,
        scanMode: 'lowPower',
        androidNotificationTitle: 'Munim Bluetooth nearby mode',
        androidNotificationText: 'Keeping BLE discovery and GATT available',
      });
      setIsBackgroundSessionActive(true);
      setStatus('Background BLE session active');
      addLog('Background BLE session requested', 'success');
    } catch (error) {
      addLog(`Background session failed: ${formatError(error)}`, 'error');
    }
  }, [addLog, configurePeripheral]);

  const stopBackgroundMode = useCallback(() => {
    MunimBluetooth.stopBackgroundSession();
    setIsBackgroundSessionActive(false);
    setStatus('Background BLE session stopped');
    addLog('Background BLE session stopped');
  }, [addLog]);

  useEffect(() => {
    const removeListeners = [
      MunimBluetooth.addEventListener('scanResult', (device) => {
        const label = device.localName ?? device.name ?? device.id;
        addLog(`Scan result: ${label} (${device.rssi ?? 'n/a'} dBm)`);
        setDevices((previous) =>
          [device, ...previous.filter((item) => item.id !== device.id)].slice(
            0,
            20
          )
        );

        if (
          SHOULD_AUTO_CONNECT_TO_PEER &&
          isTestPeer(device) &&
          connectedDeviceIds.current.size + connectingDeviceIds.current.size <
            MAX_AUTO_PEERS
        ) {
          runPeerGattSmoke(device);
        }
      }),
      MunimBluetooth.addEventListener('advertisingStarted', () => {
        addLog('Advertising callback received', 'success');
      }),
      MunimBluetooth.addEventListener('advertisingStartFailed', (event) => {
        addLog(
          `Advertising failed: ${event.message ?? event.error ?? event.errorCode ?? 'unknown'}`,
          'error'
        );
      }),
      MunimBluetooth.addEventListener('deviceConnected', (event) => {
        addLog(`Device connected: ${event.deviceId}`, 'success');
      }),
      MunimBluetooth.addEventListener('deviceDisconnected', (event) => {
        addLog(`Device disconnected: ${event.deviceId}`, 'warning');
      }),
      MunimBluetooth.addEventListener('characteristicValueChanged', (event) => {
        addLog(
          `Characteristic update ${event.characteristicUUID}: ${event.value}`,
          'success'
        );
        // Peer broadcast an L2CAP PSM ("psm:<n>") — open the channel and
        // stream a payload through it to exercise real L2CAP data transfer.
        const decoded = (event.value.match(/.{2}/g) ?? [])
          .map((byte) => String.fromCharCode(parseInt(byte, 16)))
          .join('');
        const psmMatch = decoded.match(/^psm:(\d+)$/);
        if (psmMatch && event.deviceId) {
          const psm = Number(psmMatch[1]);
          addLog(`L2CAP: peer PSM ${psm} received, opening channel…`, 'info');
          MunimBluetooth.openL2CAPChannel(event.deviceId, psm, true)
            .then((channel) => {
              addLog(`L2CAP: channel ${channel.id} open, streaming…`, 'success');
              // "munim-l2cap-stream" in hex
              return MunimBluetooth.sendL2CAPData(
                channel.id,
                '6d756e696d2d6c326361702d73747265616d'
              );
            })
            .then(() => addLog('L2CAP: payload sent', 'success'))
            .catch((error) =>
              addLog(`L2CAP stream failed: ${formatError(error)}`, 'warning')
            );
        }
      }),
      MunimBluetooth.addEventListener('l2capChannelOpened', (event) => {
        addLog(
          `L2CAP: channel opened ${event.channelId} (psm ${event.psm})`,
          'success'
        );
      }),
      MunimBluetooth.addEventListener('l2capDataReceived', (event) => {
        addLog(
          `L2CAP: data received on ${event.channelId}: ${event.value}`,
          'success'
        );
      }),
      MunimBluetooth.addEventListener('peripheralReadRequest', (event) => {
        addLog(`Peer read ${event.characteristicUUID}`, 'success');
      }),
      MunimBluetooth.addEventListener('peripheralWriteRequest', (event) => {
        if (sameUuid(event.characteristicUUID, TEST_SINK_CHARACTERISTIC_UUID)) {
          const command = hexToText(event.value).match(/^go:(\d+):(\d+)$/);
          if (command) {
            const count = Number(command[1]);
            const size = Number(command[2]);
            addLog(`Throughput: streaming ${count} x ${size} B`);
            streamNotifications(count, size)
              .then((ms) =>
                addLog(
                  `Throughput: sent ${count} notifications in ${ms} ms (${((count * size) / 1024 / Math.max(ms / 1000, 0.001)).toFixed(1)} KB/s)`,
                  'success'
                )
              )
              .catch((error) =>
                addLog(`Throughput stream failed: ${formatError(error)}`, 'error')
              );
          }
          // Sink writes (the write-throughput payload) are not logged.
          return;
        }
        addLog(`Peer wrote ${event.characteristicUUID}: ${event.value}`, 'success');
      }),
      MunimBluetooth.addScanResultsListener(
        (batch) =>
          setScanBatchStats((previous) => ({
            batches: previous.batches + 1,
            devices: previous.devices + batch.length,
          })),
        { batchIntervalMs: 250 }
      ),
      MunimBluetooth.addEventListener('peripheralSubscribed', (event) => {
        addLog(`Peer subscribed ${event.characteristicUUID}`, 'success');
      }),
      MunimBluetooth.addEventListener('bondStateChanged', (event) => {
        addLog(
          `Bond ${event.deviceId}: ${event.previousBondState ?? '?'} -> ${event.bondState}${event.bondLossReason ? ` (lost: ${event.bondLossReason})` : ''}`
        );
      }),
      MunimBluetooth.addEventListener('bondKeyMissing', (event) => {
        addLog(`Bond keys missing on ${event.deviceId}`, 'warning');
      }),
      MunimBluetooth.addEventListener('encryptionChanged', (event) => {
        addLog(
          `Encryption ${event.deviceId}: ${event.enabled ? 'on' : 'off'} ${event.algorithm ?? ''} ${event.keySize ?? ''}`
        );
      }),
      MunimBluetooth.addEventListener('subrateChanged', (event) => {
        addLog(`Subrate ${event.deviceId}: ${event.mode} (status ${event.status})`);
      }),
      MunimBluetooth.addEventListener('channelSoundingResults', (event) => {
        addLog(
          `Channel Sounding ${event.deviceId}: ${event.distance ?? event.error} m`
        );
      }),
      MunimBluetooth.addEventListener('channelSoundingCompleted', (event) => {
        addLog(`Channel Sounding done ${event.deviceId} ${event.error ?? ''}`);
      }),
      MunimBluetooth.addEventListener('rangingResults', (event) => {
        addLog(
          `Ranging ${event.technology} ${event.deviceId}: ${event.distance ?? event.error} m ${event.confidence ?? ''}`
        );
      }),
      MunimBluetooth.addEventListener('rangingStopped', (event) => {
        addLog(`Ranging stopped ${event.deviceId}: ${event.reason}`);
      }),
      MunimBluetooth.addEventListener('connectionParametersChanged', (event) => {
        addLog(
          `Connection ${event.role} ${event.deviceId}: ${event.intervalMs} ms, latency ${event.latency}, timeout ${event.supervisionTimeoutMs} ms`
        );
      }),
      MunimBluetooth.addEventListener('devicePresenceChanged', (event) => {
        addLog(`Presence ${event.deviceId ?? event.associationId}: ${event.event}`);
      }),
      MunimBluetooth.addEventListener('scanFailed', (event) => {
        addLog(`Scan failed: ${event.message}`, 'error');
      }),
      MunimBluetooth.addEventListener('backgroundSessionStarted', (event) => {
        setIsBackgroundSessionActive(true);
        addLog(`Background session started on ${event.platform}`, 'success');
      }),
      MunimBluetooth.addEventListener('backgroundSessionStopped', (event) => {
        setIsBackgroundSessionActive(false);
        addLog(`Background session stopped on ${event.platform}`, 'warning');
      }),
      MunimBluetooth.addEventListener('backgroundSessionRestored', (event) => {
        setIsBackgroundSessionActive(true);
        addLog(
          `Background session restored (${event.role ?? 'unknown role'})`,
          'success'
        );
      }),
      MunimBluetooth.addEventListener('backgroundSessionStartFailed', (event) => {
        setIsBackgroundSessionActive(false);
        addLog(`Background session failed: ${event.error}`, 'error');
      }),
      MunimBluetooth.addEventListener('multipeerStarted', (event) => {
        setIsMultipeerActive(true);
        addLog(
          `Multipeer started as ${event.displayName} (${event.serviceType})`,
          'success'
        );
      }),
      MunimBluetooth.addEventListener('multipeerStopped', () => {
        setIsMultipeerActive(false);
        setMultipeerPeers([]);
        multipeerPingedPeerIds.current.clear();
        addLog('Multipeer stopped', 'warning');
      }),
      MunimBluetooth.addEventListener('multipeerStartFailed', (event) => {
        setIsMultipeerActive(false);
        addLog(`Multipeer failed: ${event.error}`, 'error');
      }),
      MunimBluetooth.addEventListener('multipeerPeerFound', (peer) => {
        upsertMultipeerPeer(peer);
        addLog(`Multipeer found ${peer.displayName}`);
      }),
      MunimBluetooth.addEventListener('multipeerPeerLost', (event) => {
        setMultipeerPeers((previous) =>
          previous.filter((peer) => peer.id !== event.peerId)
        );
        multipeerPingedPeerIds.current.delete(event.peerId);
        addLog(`Multipeer lost ${event.peerId}`, 'warning');
      }),
      MunimBluetooth.addEventListener('multipeerPeerStateChanged', (peer) => {
        upsertMultipeerPeer(peer);
        addLog(`Multipeer ${peer.displayName} ${peer.state}`, 'success');

        if (
          peer.state === 'connected' &&
          !multipeerPingedPeerIds.current.has(peer.id)
        ) {
          multipeerPingedPeerIds.current.add(peer.id);
          sendMultipeerPing([peer.id]);
        }
      }),
      MunimBluetooth.addEventListener('multipeerMessageReceived', (event) => {
        addLog(
          `Multipeer message from ${event.displayName}: ${event.value}`,
          'success'
        );
      }),
    ];

    return () => {
      removeListeners.forEach((remove) => remove());
    };
  }, [addLog, runPeerGattSmoke, sendMultipeerPing, upsertMultipeerPeer]);

  useEffect(() => {
    if (didAutoRun.current) {
      return;
    }

    didAutoRun.current = true;
    runDiagnostics();
  }, [runDiagnostics]);

  return (
    <ScrollView style={styles.container} contentContainerStyle={styles.content}>
      <Text style={styles.title}>Munim Bluetooth</Text>

      <View style={styles.statusBox}>
        <Text style={styles.statusText}>{status}</Text>
        <Text style={styles.statusMeta}>
          {isBluetoothEnabled ? 'Enabled' : 'Disabled'} · {Platform.OS}
        </Text>
      </View>

      <View style={styles.buttonRow}>
        <View style={styles.button}>
          <Button title="Run Smoke" onPress={runDiagnostics} color="#007AFF" />
        </View>
        <View style={styles.button}>
          <Button title="Stop" onPress={stopEverything} color="#FF3B30" />
        </View>
        <View style={styles.button}>
          <Button
            title={isBackgroundSessionActive ? 'Stop BG' : 'Start BG'}
            onPress={
              isBackgroundSessionActive
                ? stopBackgroundMode
                : startBackgroundMode
            }
            color="#5856D6"
          />
        </View>
      </View>

      <View style={styles.buttonRow}>
        <View style={styles.button}>
          <Button
            title={isMultipeerActive ? 'Restart Mesh' : 'Start Mesh'}
            onPress={startMultipeerTransport}
            color="#0A84FF"
          />
        </View>
        <View style={styles.button}>
          <Button
            title="Ping Mesh"
            onPress={() => sendMultipeerPing()}
            color="#30D158"
          />
        </View>
      </View>

      <View style={styles.buttonRow}>
        <View style={styles.button}>
          <Button
            title="L2CAP + Classic"
            onPress={runNativePathsSmoke}
            color="#FF9F0A"
          />
        </View>
      </View>

      <View style={styles.buttonRow}>
        <View style={styles.button}>
          <Button
            title="Throughput (binary)"
            onPress={() => runThroughput('binary')}
            color="#AF52DE"
          />
        </View>
        <View style={styles.button}>
          <Button
            title="Throughput (hex)"
            onPress={() => runThroughput('hex')}
            color="#8E8E93"
          />
        </View>
      </View>

      <View style={styles.buttonRow}>
        <View style={styles.button}>
          <Button title="Pick Device" onPress={pickDevice} color="#32ADE6" />
        </View>
        <View style={styles.button}>
          <Button
            title="Forget Picked"
            onPress={forgetAssociations}
            color="#FF453A"
          />
        </View>
        <View style={styles.button}>
          <Button
            title="System Conn."
            onPress={listSystemConnected}
            color="#64D2FF"
          />
        </View>
      </View>

      {capabilities ? (
        <View style={styles.section}>
          <Text style={styles.sectionTitle}>Capabilities</Text>
          <Text style={styles.monoText}>
            central={String(capabilities.supportsBleCentral)} peripheral=
            {String(capabilities.supportsBlePeripheral)} descriptors=
            {String(capabilities.supportsDescriptors)} l2cap=
            {String(capabilities.supportsL2cap)} classic=
            {String(capabilities.supportsClassicBluetooth)} multipeer=
            {String(capabilities.supportsMultipeerConnectivity)} picker=
            {String(capabilities.supportsDevicePicker)}
          </Text>
          <Text style={styles.monoText}>
            batched scan: {scanBatchStats.devices} results in{' '}
            {scanBatchStats.batches} batches
          </Text>
        </View>
      ) : null}

      <View style={styles.section}>
        <Text style={styles.sectionTitle}>Devices</Text>
        {devices.length === 0 ? (
          <Text style={styles.emptyText}>No peer devices found yet.</Text>
        ) : (
          devices.map((device) => (
            <View key={device.id} style={styles.deviceRow}>
              <View style={styles.deviceText}>
                <Text style={styles.deviceName}>
                  {device.localName ?? device.name ?? 'Unnamed device'}
                </Text>
                <Text style={styles.deviceId}>{device.id}</Text>
              </View>
              <Button
                title="Test"
                onPress={() => runPeerGattSmoke(device)}
                color="#34C759"
              />
            </View>
          ))
        )}
      </View>

      <View style={styles.section}>
        <Text style={styles.sectionTitle}>Multipeer</Text>
        {multipeerPeers.length === 0 ? (
          <Text style={styles.emptyText}>No Apple Multipeer peers found yet.</Text>
        ) : (
          multipeerPeers.map((peer) => (
            <View key={peer.id} style={styles.deviceRow}>
              <View style={styles.deviceText}>
                <Text style={styles.deviceName}>{peer.displayName}</Text>
                <Text style={styles.deviceId}>
                  {peer.state} · {peer.id}
                </Text>
              </View>
              <Button
                title="Ping"
                onPress={() => sendMultipeerPing([peer.id])}
                color="#34C759"
              />
            </View>
          ))
        )}
      </View>

      <View style={styles.section}>
        <Text style={styles.sectionTitle}>Log</Text>
        {logs.map((entry) => (
          <Text key={entry.id} style={[styles.logText, styles[entry.kind]]}>
            {entry.message}
          </Text>
        ))}
      </View>
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  content: {
    padding: 20,
    paddingTop: 40,
  },
  title: {
    fontSize: 28,
    fontWeight: 'bold',
    color: '#000',
    marginBottom: 24,
    textAlign: 'center',
  },
  statusBox: {
    backgroundColor: '#fff',
    padding: 16,
    borderRadius: 8,
    marginBottom: 16,
    borderLeftWidth: 4,
    borderLeftColor: '#007AFF',
  },
  statusText: {
    fontSize: 16,
    color: '#111',
    textAlign: 'center',
  },
  statusMeta: {
    marginTop: 6,
    color: '#666',
    fontSize: 13,
    textAlign: 'center',
  },
  buttonRow: {
    flexDirection: 'row',
    gap: 12,
    marginBottom: 18,
  },
  button: {
    flex: 1,
    borderRadius: 8,
    overflow: 'hidden',
  },
  section: {
    backgroundColor: '#fff',
    borderRadius: 8,
    padding: 14,
    marginBottom: 14,
  },
  sectionTitle: {
    fontSize: 15,
    fontWeight: '700',
    color: '#111',
    marginBottom: 10,
  },
  monoText: {
    color: '#333',
    fontFamily: Platform.select({ ios: 'Menlo', android: 'monospace' }),
    fontSize: 12,
    lineHeight: 18,
  },
  emptyText: {
    color: '#666',
    fontSize: 14,
  },
  deviceRow: {
    alignItems: 'center',
    borderTopColor: '#e7e7e7',
    borderTopWidth: StyleSheet.hairlineWidth,
    flexDirection: 'row',
    gap: 12,
    paddingVertical: 10,
  },
  deviceText: {
    flex: 1,
  },
  deviceName: {
    color: '#111',
    fontSize: 14,
    fontWeight: '700',
  },
  deviceId: {
    color: '#666',
    fontSize: 11,
    marginTop: 2,
  },
  logText: {
    borderTopColor: '#ececec',
    borderTopWidth: StyleSheet.hairlineWidth,
    color: '#333',
    fontSize: 12,
    lineHeight: 18,
    paddingVertical: 6,
  },
  info: {
    color: '#333',
  },
  success: {
    color: '#137333',
  },
  warning: {
    color: '#9a6700',
  },
  error: {
    color: '#b3261e',
  },
});

export default App;
