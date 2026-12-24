import { NativeModules, Platform } from 'react-native';
import * as MunimBluetooth from 'munim-bluetooth';

/**
 * Checks that need no second device: every API answers, and the ones this
 * platform or OS release lacks reject instead of crashing. On iOS the result
 * is also written to Documents/munim-bluetooth-selftest.json, so it can be
 * read back with `xcrun devicectl device copy from`.
 */
export interface SelfTestCheck {
  name: string;
  ok: boolean;
  detail: string;
}

export interface SelfTestReport {
  platform: string;
  passed: number;
  failed: number;
  capabilities: MunimBluetooth.BluetoothCapabilities;
  checks: SelfTestCheck[];
}

const UNKNOWN_DEVICE_ID =
  Platform.OS === 'ios'
    ? '00000000-0000-0000-0000-000000000001'
    : '00:11:22:33:44:55';
const HEART_RATE_SERVICE = '180D';

const reportWriter: { writeResult(json: string): Promise<string> } | undefined =
  NativeModules.MunimSelfTest;

function message(error: unknown): string {
  return error instanceof Error ? error.message : String(error);
}

export async function runSelfTest(): Promise<SelfTestReport> {
  const checks: SelfTestCheck[] = [];
  const record = (name: string, ok: boolean, detail: string) => {
    checks.push({ name, ok, detail: detail.slice(0, 160) });
  };
  const resolves = async (name: string, call: () => Promise<unknown>) => {
    try {
      record(name, true, JSON.stringify(await call()) ?? 'resolved');
    } catch (error) {
      record(name, false, message(error));
    }
  };
  const rejects = async (name: string, call: () => Promise<unknown>) => {
    try {
      record(name, false, `resolved: ${JSON.stringify(await call())}`);
    } catch (error) {
      record(name, true, message(error));
    }
  };

  const capabilities = await MunimBluetooth.getCapabilities();
  const flags = [
    'supportsChannelSounding',
    'supportsRssiRanging',
    'supportsExtendedScan',
    'supportsPeriodicAdvertising',
    'supportsDevicePresence',
  ] as const;
  record(
    'capability flags',
    flags.every((flag) => typeof capabilities[flag] === 'boolean'),
    flags.map((flag) => `${flag}=${capabilities[flag]}`).join(' ')
  );

  // Ranging
  await resolves('getRangingCapabilities', async () => {
    const ranging = await MunimBluetooth.getRangingCapabilities();
    if (!capabilities.supportsChannelSounding && ranging.channelSounding === 'available') {
      throw new Error('Channel Sounding available without the hardware flag');
    }
    return ranging;
  });
  await rejects('startRangingSession, unknown device', () =>
    MunimBluetooth.startRangingSession('not-a-device')
  );
  await rejects('startRangingSession, rssi, unknown device', () =>
    MunimBluetooth.startRangingSession('not-a-device', { technology: 'rssi' })
  );
  await rejects('stopRangingSession, no session', () =>
    MunimBluetooth.stopRangingSession(UNKNOWN_DEVICE_ID)
  );

  // Link details and peripheral-role calls
  await rejects('disconnectAcl, not associated', () =>
    MunimBluetooth.disconnectAcl(UNKNOWN_DEVICE_ID)
  );
  await rejects('cancelBond, nothing in progress', () =>
    MunimBluetooth.cancelBond(UNKNOWN_DEVICE_ID)
  );
  await rejects('getAncsAuthorization, not connected', () =>
    MunimBluetooth.getAncsAuthorization(UNKNOWN_DEVICE_ID)
  );
  await rejects('getMaximumUpdateValueLength, unknown central', () =>
    MunimBluetooth.getMaximumUpdateValueLength(UNKNOWN_DEVICE_ID)
  );
  await rejects('setDesiredConnectionLatency, unknown central', () =>
    MunimBluetooth.setDesiredConnectionLatency(UNKNOWN_DEVICE_ID, 'low')
  );
  if (Platform.OS === 'ios') {
    await rejects('getLinkStatus on iOS', () =>
      MunimBluetooth.getLinkStatus(UNKNOWN_DEVICE_ID)
    );
    await rejects('getAppearance on iOS', () =>
      MunimBluetooth.getAppearance(UNKNOWN_DEVICE_ID)
    );
    await rejects('startSystemConnectionEvents without a filter on iOS', () =>
      MunimBluetooth.startSystemConnectionEvents()
    );
  }
  await resolves('startSystemConnectionEvents', async () => {
    await MunimBluetooth.startSystemConnectionEvents({
      serviceUUIDs: [HEART_RATE_SERVICE],
    });
    MunimBluetooth.stopSystemConnectionEvents();
  });

  // Associated devices
  await rejects('renameAssociatedDevice, unknown', () =>
    MunimBluetooth.renameAssociatedDevice('unknown')
  );
  await rejects('startObservingDevicePresence, unknown', () =>
    MunimBluetooth.startObservingDevicePresence('unknown')
  );
  await resolves('getAssociatedDevices', () =>
    MunimBluetooth.getAssociatedDevices()
  );

  // Advertising sets
  await rejects('updateExtendedAdvertising, unknown set', () =>
    MunimBluetooth.updateExtendedAdvertising('unknown', {})
  );
  await rejects('setPeriodicAdvertisingEnabled, unknown set', () =>
    MunimBluetooth.setPeriodicAdvertisingEnabled('unknown', true)
  );
  const periodic = () =>
    MunimBluetooth.startExtendedAdvertising({
      serviceUUIDs: [HEART_RATE_SERVICE],
      periodic: {
        intervalMs: 200,
        data: { manufacturerDataEntries: [{ companyId: 0xffff, data: '01' }] },
      },
    });
  if (capabilities.supportsPeriodicAdvertising) {
    await resolves('periodic advertising: start, update, pause, resume', async () => {
      const id = await periodic();
      try {
        await MunimBluetooth.updateExtendedAdvertising(id, {
          advertisingData: { completeServiceUUIDs16: ['180F'] },
          periodicData: {
            manufacturerDataEntries: [{ companyId: 0xffff, data: '02' }],
          },
        });
        await MunimBluetooth.setPeriodicAdvertisingEnabled(id, false);
        await MunimBluetooth.setExtendedAdvertisingEnabled(id, false);
        await MunimBluetooth.setExtendedAdvertisingParameters(id, {
          connectable: false,
          interval: 400,
        });
        await MunimBluetooth.setExtendedAdvertisingEnabled(id, true);
        await MunimBluetooth.setPeriodicAdvertisingEnabled(id, true);
      } finally {
        MunimBluetooth.stopExtendedAdvertising(id);
      }
    });
  } else {
    await rejects('periodic advertising without support', periodic);
  }

  record(
    'BluetoothDeviceClass',
    MunimBluetooth.BluetoothDeviceClass.AUDIO_VIDEO_HEARING_AID === 1100,
    'hearing aid class'
  );

  const passed = checks.filter((check) => check.ok).length;
  const report: SelfTestReport = {
    platform: `${Platform.OS} ${Platform.Version}`,
    passed,
    failed: checks.length - passed,
    capabilities,
    checks,
  };
  await reportWriter?.writeResult(JSON.stringify(report, null, 2));
  return report;
}
