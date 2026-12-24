import { BluetoothDeviceClass } from '../src/deviceClass'

describe('BluetoothDeviceClass', () => {
  it('names the hearing aid class Android 17 QPR2 added', () => {
    expect(BluetoothDeviceClass.AUDIO_VIDEO_HEARING_AID).toBe(1100)
  })

  it('holds distinct values with a major class and no service or format bits', () => {
    const values = Object.values(BluetoothDeviceClass)
    expect(new Set(values).size).toBe(values.length)
    values.forEach((value) => {
      expect(value & 0x1f00).toBeGreaterThan(0)
      expect(value & ~0x1ffc).toBe(0)
    })
  })
})
