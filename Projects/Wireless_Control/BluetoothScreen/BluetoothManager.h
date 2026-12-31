#pragma once

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QList>

// Simulated Bluetooth backend for the Wireless Control demo.
//
// A real Linux implementation would talk to BlueZ over D-Bus; this class keeps
// the same Q_PROPERTY / Q_INVOKABLE API surface so QML does not need to change
// if a real backend is added later.
class BluetoothManager : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool bluetoothEnabled
                   READ bluetoothEnabled
                       NOTIFY bluetoothEnabledChanged)

    Q_PROPERTY(QString connectedDeviceName
                   READ connectedDeviceName
                       NOTIFY connectedDeviceNameChanged)

    Q_PROPERTY(QVariantList devices
                   READ devices
                       NOTIFY devicesChanged)

public:
    explicit BluetoothManager(QObject *parent = nullptr);

    bool bluetoothEnabled() const { return m_bluetoothEnabled; }
    QString connectedDeviceName() const { return m_connectedDeviceName; }
    QVariantList devices() const;

    Q_INVOKABLE void setBluetoothEnabled(bool enabled);
    Q_INVOKABLE void toggleDevice(int index);

signals:
    void bluetoothEnabledChanged();
    void connectedDeviceNameChanged();
    void devicesChanged();

private:
    struct Device {
        QString name;
        QString type;
        QString mac;
        bool connected = false;
    };

    void refreshConnectedName();
    void disconnectAll();

    bool m_bluetoothEnabled = true;
    QString m_connectedDeviceName = "Not Connected";
    QList<Device> m_devices;
};
