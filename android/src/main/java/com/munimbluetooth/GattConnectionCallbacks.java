package com.munimbluetooth;

import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothGatt;
import android.bluetooth.BluetoothGattCallback;
import android.bluetooth.BluetoothGattServerCallback;

import androidx.annotation.Keep;

/**
 * Callback bases that receive onConnectionUpdated, public since Android 17
 * QPR2 (API 37.2).
 *
 * <p>This is Java on purpose. The method must compile whether or not the
 * compileSdk declares it, and Kotlin rejects both an {@code override} without
 * a parent and a hidden parent method. Java only needs {@code @Override} left
 * out. {@code @Keep} stops R8 from removing or renaming a method it cannot see
 * a caller for.
 */
final class GattConnectionCallbacks {
  private GattConnectionCallbacks() {}

  @Keep
  abstract static class Client extends BluetoothGattCallback {
    @Keep
    public void onConnectionUpdated(
        BluetoothGatt gatt, int interval, int latency, int supervisionTimeout, int status) {
      onConnectionParameters(interval, latency, supervisionTimeout, status);
    }

    protected abstract void onConnectionParameters(
        int interval, int latency, int supervisionTimeout, int status);
  }

  @Keep
  abstract static class Server extends BluetoothGattServerCallback {
    @Keep
    public void onConnectionUpdated(
        BluetoothDevice device, int interval, int latency, int supervisionTimeout, int status) {
      onConnectionParameters(device, interval, latency, supervisionTimeout, status);
    }

    protected abstract void onConnectionParameters(
        BluetoothDevice device, int interval, int latency, int supervisionTimeout, int status);
  }
}
