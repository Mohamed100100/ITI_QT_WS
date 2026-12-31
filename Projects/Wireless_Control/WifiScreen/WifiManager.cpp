// ═══════════════════════════════════════════════════════════════════════════
// INCLUDES - All D-Bus, Qt, and local headers
// ═══════════════════════════════════════════════════════════════════════════

#include <QDBusConnection>      // Connect to D-Bus system bus
#include <QDBusInterface>       // Create D-Bus method calls
#include <QDBusObjectPath>      // Handle D-Bus object paths
#include <QDBusReply>           // Read D-Bus replies
#include <QDBusMetaType>        // D-Bus type conversion
#include <QVariantMap>          // Map for storing network data
#include <QDebug>               // Debug output
#include <QTimer>               // Periodic update timer

#include "WifiManager.h"


// ═══════════════════════════════════════════════════════════════════════════
// CONSTRUCTOR
// ═══════════════════════════════════════════════════════════════════════════

WifiManager::WifiManager(QObject *parent)
    : QObject(parent)
{
    // Get the WiFi device path from NetworkManager
    wifiDevicePath = getWifiDevicePath();

    // Create timer for periodic state updates
    timer = new QTimer(this);

    // Connect timer to syncState() slot
    // This ensures we check for WiFi status changes every 1-2 seconds
    connect(timer, &QTimer::timeout, this, &WifiManager::syncState);

    // Initial sync of WiFi state
    syncState();

    // ─────────────────────────────────────────────────────────────────────
    // CONNECT TO D-BUS SIGNALS
    // Listen for NetworkManager property changes
    // ─────────────────────────────────────────────────────────────────────

    QDBusConnection::systemBus().connect(
        "org.freedesktop.NetworkManager",           // Service name
        "/org/freedesktop/NetworkManager",          // Object path
        "org.freedesktop.DBus.Properties",          // Interface
        "PropertiesChanged",                        // Signal name
        this,
        SLOT(syncState())                           // Slot to call
        );

    // Start the timer: updates state every 1 second
    // 🔥 THIS TIMER FIXES THE STRENGTH UPDATE ISSUE
    timer->start(1000);  // 1000 milliseconds = 1 second
}

// Destructor (commented out)
// When WifiManager is destroyed, timer is automatically deleted
// because it's a child of WifiManager
WifiManager::~WifiManager(){
    timer->stop();
}


// ═══════════════════════════════════════════════════════════════════════════
// HELPER METHOD: Read D-Bus Property
// ═══════════════════════════════════════════════════════════════════════════

QVariant WifiManager::getDbusProperty(
    const QString &service,
    const QString &path,
    const QString &interface,
    const QString &property)
{
    // Create a D-Bus interface to Properties service
    QDBusInterface props(
        service,                                    // Target service
        path,                                       // Object path
        "org.freedesktop.DBus.Properties",          // Properties interface
        QDBusConnection::systemBus());              // System bus

    // Call the "Get" method on Properties interface
    // Parameters: interface name, property name
    QDBusReply<QVariant> reply =
        props.call("Get", interface, property);

    // Check if the call succeeded
    if (!reply.isValid()) {
        qWarning() << "Property read failed:"
                   << property
                   << reply.error().message();
        return {};  // Return empty variant on error
    }

    // Return the property value
    return reply.value();
}


// ═══════════════════════════════════════════════════════════════════════════
// HELPER METHOD: Find WiFi Device
// ═══════════════════════════════════════════════════════════════════════════

QString WifiManager::getWifiDevicePath()
{
    const QString service = "org.freedesktop.NetworkManager";

    // Create interface to main NetworkManager object
    QDBusInterface nm(
        service,
        "/org/freedesktop/NetworkManager",
        "org.freedesktop.NetworkManager",
        QDBusConnection::systemBus());

    // Check if interface is valid
    if (!nm.isValid()) {
        qWarning() << "NetworkManager not valid";
        return "";
    }

    // Call GetDevices() to get all network devices
    auto devicesReply = nm.call("GetDevices");

    // Check if call succeeded
    if (devicesReply.type() == QDBusMessage::ErrorMessage) {
        qWarning() << "GetDevices failed";
        return "";
    }

    // Convert D-Bus reply to C++ list of object paths
    QList<QDBusObjectPath> devices =
        qdbus_cast<QList<QDBusObjectPath>>(
            devicesReply.arguments().at(0));

    QString wifiDevicePath;

    // Loop through all devices to find WiFi device (type == 2)
    for (const auto &dev : devices) {

        // Get the DeviceType property
        // 1 = Ethernet, 2 = WiFi, 5 = VPN, etc.
        QVariant type =
            getDbusProperty(
                service,
                dev.path(),
                "org.freedesktop.NetworkManager.Device",
                "DeviceType");

        qDebug() << "Device:"
                 << dev.path()
                 << "Type:"
                 << type;

        // If this device is WiFi (type == 2), save it and stop looking
        if (type.toUInt() == 2) {
            wifiDevicePath = dev.path();
            break;
        }
    }

    // Warn if no WiFi device found
    if (wifiDevicePath.isEmpty()) {
        qWarning() << "No WiFi device found";
        return "";
    }

    qDebug() << "WiFi Device =" << wifiDevicePath;

    return wifiDevicePath;
}


// ═══════════════════════════════════════════════════════════════════════════
// PUBLIC METHOD: Scan for Available WiFi Networks
// ═══════════════════════════════════════════════════════════════════════════

QVariantList WifiManager::scan()
{
    qDebug() << "==============================";
    qDebug() << "WiFi Scan Started";
    qDebug() << "==============================";

    QVariantList result;

    const QString service = "org.freedesktop.NetworkManager";

    // Check if WiFi device is available
    if (wifiDevicePath.isEmpty()) {
        qWarning() << "No WiFi device available for scanning";
        return result;  // Return empty list
    }

    // Get the currently active access point
    QVariant activeApVar =
        getDbusProperty(
            service,
            wifiDevicePath,
            "org.freedesktop.NetworkManager.Device.Wireless",
            "ActiveAccessPoint");

    QDBusObjectPath activeAp =
        qvariant_cast<QDBusObjectPath>(activeApVar);

    // Get all visible access points
    QVariant apsVar =
        getDbusProperty(
            service,
            wifiDevicePath,
            "org.freedesktop.NetworkManager.Device.Wireless",
            "AccessPoints");

    QList<QDBusObjectPath> aps =
        qdbus_cast<QList<QDBusObjectPath>>(apsVar);

    qDebug() << "Access Points =" << aps.size();

    // ─────────────────────────────────────────────────────────────────────
    // LOOP THROUGH EACH ACCESS POINT AND READ ITS PROPERTIES
    // ─────────────────────────────────────────────────────────────────────

    for (const auto &ap : aps) {

        // Property 1: SSID (Network Name)
        // Returns as byte array, must convert to UTF-8 string
        QByteArray ssidBytes =
            getDbusProperty(
                service,
                ap.path(),
                "org.freedesktop.NetworkManager.AccessPoint",
                "Ssid")
                .toByteArray();

        QString ssid =
            QString::fromUtf8(ssidBytes);

        // Property 2: HwAddress (MAC Address)
        QString bssid =
            getDbusProperty(
                service,
                ap.path(),
                "org.freedesktop.NetworkManager.AccessPoint",
                "HwAddress")
                .toString();

        // Property 3: Strength (Signal Strength 0-100)
        int strength =
            getDbusProperty(
                service,
                ap.path(),
                "org.freedesktop.NetworkManager.AccessPoint",
                "Strength")
                .toUInt();

        // Property 4: Frequency (MHz)
        // 2412 = 2.4 GHz, 5180 = 5 GHz, etc.
        int frequency =
            getDbusProperty(
                service,
                ap.path(),
                "org.freedesktop.NetworkManager.AccessPoint",
                "Frequency")
                .toUInt();

        // Property 5: WpaFlags (WPA Security)
        // 0 = no WPA, non-zero = WPA enabled
        uint wpa =
            getDbusProperty(
                service,
                ap.path(),
                "org.freedesktop.NetworkManager.AccessPoint",
                "WpaFlags")
                .toUInt();

        // Property 6: RsnFlags (WPA2/WPA3 Security)
        // 0 = no WPA2/3, non-zero = WPA2/3 enabled
        uint rsn =
            getDbusProperty(
                service,
                ap.path(),
                "org.freedesktop.NetworkManager.AccessPoint",
                "RsnFlags")
                .toUInt();

        // Determine if network is secured
        // Secure if either WPA or WPA2/3 is enabled
        bool secure =
            (wpa != 0 || rsn != 0);

        // Check if this is the currently active network
        bool active =
            (ap.path() == activeAp.path());

        // Create a map with all network information
        QVariantMap wifi;
        wifi["ssid"] = ssid;
        wifi["bssid"] = bssid;
        wifi["strength"] = strength;
        wifi["frequency"] = frequency;
        wifi["secure"] = secure;
        wifi["active"] = active;

        // Add to result list
        result.append(wifi);

        qDebug() << "SSID =" << ssid;
    }

    qDebug() << "Networks Found =" << result.size();

    return result;
}


// ═══════════════════════════════════════════════════════════════════════════
// PUBLIC METHOD: Check if WiFi is Enabled
// ═══════════════════════════════════════════════════════════════════════════

bool WifiManager::isWifiEnabled()
{
    // Create interface to NetworkManager main object
    QDBusInterface nm(
        "org.freedesktop.NetworkManager",
        "/org/freedesktop/NetworkManager",
        "org.freedesktop.NetworkManager",
        QDBusConnection::systemBus());

    // Check if interface is valid
    if (!nm.isValid()) {
        qWarning() << "NetworkManager not valid";
        return false;
    }

    // Read the WirelessEnabled property
    // true = WiFi is ON, false = WiFi is OFF
    QVariant value = nm.property("WirelessEnabled");

    // Check if property read was successful
    if (!value.isValid()) {
        qWarning() << "Failed to read WirelessEnabled";
        return false;
    }

    qDebug() << "The wifi status : " << value.toBool();
    return value.toBool();
}


// ═══════════════════════════════════════════════════════════════════════════
// PUBLIC METHOD: Get Connected Network Name (SSID)
// ═══════════════════════════════════════════════════════════════════════════

QString WifiManager::getConnectedAccessPointName()
{
    const QString service = "org.freedesktop.NetworkManager";

    // Check if WiFi device is available
    if (wifiDevicePath.isEmpty()) {
        qWarning() << "No WiFi device available";
        return "";
    }

    // Get the active access point
    QVariant apVar = getDbusProperty(
        service,
        wifiDevicePath,
        "org.freedesktop.NetworkManager.Device.Wireless",
        "ActiveAccessPoint");

    QDBusObjectPath ap =
        qvariant_cast<QDBusObjectPath>(apVar);

    // No active access point -> not connected.
    if (ap.path().isEmpty() || ap.path() == "/")
        return "";

    // Get the SSID of the active access point
    QByteArray ssidBytes =
        getDbusProperty(
            service,
            ap.path(),
            "org.freedesktop.NetworkManager.AccessPoint",
            "Ssid")
            .toByteArray();

    // Convert bytes to UTF-8 string
    QString ssid =
        QString::fromUtf8(ssidBytes);

    return ssid;
}


// ═══════════════════════════════════════════════════════════════════════════
// PUBLIC METHOD: Get Connected Network Signal Strength
// ═══════════════════════════════════════════════════════════════════════════

int WifiManager::getConnectedAccessPointStrength()
{
    const QString service = "org.freedesktop.NetworkManager";

    // Check if WiFi device is available
    if (wifiDevicePath.isEmpty()) {
        return 0;
    }

    // Get the active access point
    QVariant apVar = getDbusProperty(
        service,
        wifiDevicePath,
        "org.freedesktop.NetworkManager.Device.Wireless",
        "ActiveAccessPoint");

    QDBusObjectPath ap =
        qvariant_cast<QDBusObjectPath>(apVar);

    if (ap.path().isEmpty() || ap.path() == "/")
        return 0;

    // Get the signal strength (0-100)
    int strength =
        getDbusProperty(
            service,
            ap.path(),
            "org.freedesktop.NetworkManager.AccessPoint",
            "Strength")
            .toUInt();

    return strength;
}


// ═══════════════════════════════════════════════════════════════════════════
// PUBLIC METHOD: Enable/Disable WiFi
// ═══════════════════════════════════════════════════════════════════════════

void WifiManager::setWifiEnabled(bool enabled)
{
    // Create D-Bus Properties interface
    QDBusInterface props(
        "org.freedesktop.NetworkManager",
        "/org/freedesktop/NetworkManager",
        "org.freedesktop.DBus.Properties",
        QDBusConnection::systemBus());

    // Check if interface is valid
    if (!props.isValid()) {
        qWarning() << "DBus Properties interface not valid";
        return;
    }

    // Call the Set method to change WirelessEnabled property
    // Parameters: interface, property name, new value
    QDBusMessage reply = props.call(
        "Set",
        "org.freedesktop.NetworkManager",
        "WirelessEnabled",
        QVariant::fromValue(QDBusVariant(enabled))
        );

    // Check if the call succeeded
    if (reply.type() == QDBusMessage::ErrorMessage) {
        qWarning() << "Failed to change WiFi state:"
                   << reply.errorMessage();
    } else {
        qDebug() << "WiFi enabled state set to:" << enabled;
        if (m_wifiEnabled != enabled) {
            m_wifiEnabled = enabled;
            emit wifiEnabledChanged();
        }
        syncState();
    }
}


// ═══════════════════════════════════════════════════════════════════════════
// PROPERTY GETTERS
// ═══════════════════════════════════════════════════════════════════════════

/// Returns current WiFi enabled state
bool WifiManager::wifiEnabled() const
{
    return m_wifiEnabled;
}

/// Returns current connected network name
QString WifiManager::connectedAccessPointName() const
{
    return m_connectedAccessPointName;
}

/// Returns current connected network signal strength
int WifiManager::connectedAccessPointStrength() const
{
    return m_connectedAccessPointStrength;
}


// ═══════════════════════════════════════════════════════════════════════════
// SLOT: Synchronize Internal State with D-Bus
// ═══════════════════════════════════════════════════════════════════════════

void WifiManager::syncState()
{
    // ─────────────────────────────────────────────────────────────────────
    // UPDATE CONNECTED NETWORK NAME
    // ─────────────────────────────────────────────────────────────────────

    QString ssid = getConnectedAccessPointName();

    // If no network connected, show "Not Connected"
    if (ssid == "") {
        m_connectedAccessPointName = "Not Connected";
    } else {
        // Only update if name actually changed (avoid unnecessary emissions)
        if (m_connectedAccessPointName != ssid) {
            m_connectedAccessPointName = ssid;
        }
    }

    // ─────────────────────────────────────────────────────────────────────
    // UPDATE WIFI ENABLED STATE
    // ─────────────────────────────────────────────────────────────────────

    m_wifiEnabled = isWifiEnabled();

    // ─────────────────────────────────────────────────────────────────────
    // UPDATE SIGNAL STRENGTH
    // ─────────────────────────────────────────────────────────────────────

    m_connectedAccessPointStrength = getConnectedAccessPointStrength();

    // Debug output
    qDebug() << "Syncing state: WiFi Enabled =" << m_wifiEnabled
             << ", Connected AP =" << m_connectedAccessPointName
             << ", Strength =" << m_connectedAccessPointStrength;

    // ─────────────────────────────────────────────────────────────────────
    // EMIT SIGNALS TO NOTIFY QML
    // ─────────────────────────────────────────────────────────────────────

    emit connectedAccessPointStrengthChanged();
    emit connectedAccessPointNameChanged();
    emit wifiEnabledChanged();

    // ─────────────────────────────────────────────────────────────────────
    // MANAGE TIMER BASED ON WIFI STATE
    // When WiFi is OFF: stop the timer (no need to update)
    // When WiFi is ON: start timer (monitor signal strength changes)
    // ─────────────────────────────────────────────────────────────────────

    if (!m_wifiEnabled) {
        // WiFi is disabled, stop the timer
        if (timer->isActive()) {
            timer->stop();
            qDebug() << "Timer stopped: WiFi is disabled";
        }
    } else {
        // WiFi is enabled, keep timer running
        if (!timer->isActive()) {
            timer->start(1000);  // Update every 1 seconds
            qDebug() << "Timer started: WiFi is enabled";
        }
        qDebug() << "Timer is active:" << timer->isActive();
    }
}
