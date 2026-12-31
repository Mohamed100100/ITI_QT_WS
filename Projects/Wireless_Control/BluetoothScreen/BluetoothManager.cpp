#include "BluetoothManager.h"

#include <QVariantMap>

BluetoothManager::BluetoothManager(QObject *parent)
    : QObject(parent)
{
    m_devices = {
        { "AirPods Pro", "Headphones", "A4:83:E7:2B:1C:90", true },
        { "Galaxy Buds", "Earbuds", "9C:2A:70:41:DF:12", false },
        { "ITI Phone", "Phone", "3E:5B:1F:88:AA:63", false },
        { "MX Master 3S", "Mouse", "D1:7C:4E:22:19:B7", false }
    };

    refreshConnectedName();
}

QVariantList BluetoothManager::devices() const
{
    QVariantList result;
    result.reserve(m_devices.size());

    for (const Device &device : m_devices) {
        QVariantMap item;
        item["name"] = device.name;
        item["type"] = device.type;
        item["mac"] = device.mac;
        item["connected"] = device.connected;
        result.append(item);
    }

    return result;
}

void BluetoothManager::setBluetoothEnabled(bool enabled)
{
    if (m_bluetoothEnabled == enabled)
        return;

    m_bluetoothEnabled = enabled;

    if (!enabled) {
        disconnectAll();
    } else if (!m_devices.isEmpty()) {
        // Reconnect the first paired device when Bluetooth is turned back on.
        m_devices[0].connected = true;
    }

    refreshConnectedName();
    emit bluetoothEnabledChanged();
    emit devicesChanged();
}

void BluetoothManager::toggleDevice(int index)
{
    if (!m_bluetoothEnabled || index < 0 || index >= m_devices.size())
        return;

    const bool wasConnected = m_devices[index].connected;

    disconnectAll();

    if (!wasConnected)
        m_devices[index].connected = true;

    refreshConnectedName();
    emit devicesChanged();
}

void BluetoothManager::disconnectAll()
{
    for (Device &device : m_devices)
        device.connected = false;
}

void BluetoothManager::refreshConnectedName()
{
    QString name = "Not Connected";

    if (m_bluetoothEnabled) {
        for (const Device &device : m_devices) {
            if (device.connected) {
                name = device.name;
                break;
            }
        }
    }

    if (m_connectedDeviceName != name) {
        m_connectedDeviceName = name;
        emit connectedDeviceNameChanged();
    }
}
