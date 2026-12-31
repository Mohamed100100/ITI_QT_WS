#pragma once

// ═══════════════════════════════════════════════════════════════════════════
// INCLUDES - All necessary Qt headers for D-Bus, signals/slots, and timers
// ═══════════════════════════════════════════════════════════════════════════

#include <QObject>
#include <QVariant>
#include <QVariantList>
#include <QTimer>


// ═══════════════════════════════════════════════════════════════════════════
// WIFIMANAGER CLASS
// Manages WiFi connectivity through NetworkManager D-Bus interface
// ═══════════════════════════════════════════════════════════════════════════

class WifiManager : public QObject
{
    // ─────────────────────────────────────────────────────────────────────
    // QT META OBJECT (enables signals, slots, properties)
    // ─────────────────────────────────────────────────────────────────────
    Q_OBJECT


    // ═════════════════════════════════════════════════════════════════════
    // PUBLIC SECTION
    // ═════════════════════════════════════════════════════════════════════

public:

    // ─────────────────────────────────────────────────────────────────────
    // CONSTRUCTOR & DESTRUCTOR
    // ─────────────────────────────────────────────────────────────────────

    /// Constructor: Initializes WiFi manager and connects D-Bus signals
    /// @param parent: Qt parent object for memory management
    explicit WifiManager(QObject *parent = nullptr);

    /// Destructor (commented out but available)
    ~WifiManager();


    // ─────────────────────────────────────────────────────────────────────
    // INVOKABLE METHODS (callable from QML)
    // ─────────────────────────────────────────────────────────────────────

    /// Scans for available WiFi networks
    /// @return QVariantList containing WiFi network information
    Q_INVOKABLE QVariantList scan();

    /// Checks if WiFi is currently enabled/disabled
    /// @return true if WiFi enabled, false if disabled
    Q_INVOKABLE bool isWifiEnabled();

    /// Gets the name (SSID) of currently connected WiFi network
    /// @return QString with network name, empty if not connected
    Q_INVOKABLE QString getConnectedAccessPointName();

    /// Gets the signal strength of currently connected WiFi network
    /// @return int signal strength (0-100), -1 if not connected
    Q_INVOKABLE int getConnectedAccessPointStrength();

    /// Enables or disables WiFi radio
    /// @param enabled: true to enable WiFi, false to disable
    Q_INVOKABLE void setWifiEnabled(bool enabled);


    // ─────────────────────────────────────────────────────────────────────
    // QT PROPERTIES (exposed to QML binding)
    // ─────────────────────────────────────────────────────────────────────

    /// Property: WiFi enabled state (read-only from QML)
    /// Notifies when WiFi is turned on/off
    Q_PROPERTY(bool wifiEnabled READ wifiEnabled NOTIFY wifiEnabledChanged)

    /// Property: Connected WiFi network name
    /// Notifies when connected network changes
    Q_PROPERTY(QString connectedAccessPointName
                   READ connectedAccessPointName
                       NOTIFY connectedAccessPointNameChanged)

    /// Property: Signal strength of connected network (0-100%)
    /// Notifies when signal strength changes
    Q_PROPERTY(int connectedAccessPointStrength
                   READ connectedAccessPointStrength
                       NOTIFY connectedAccessPointStrengthChanged)


    // ─────────────────────────────────────────────────────────────────────
    // PROPERTY GETTERS (READ methods for Q_PROPERTY)
    // ─────────────────────────────────────────────────────────────────────

    /// Get WiFi enabled state
    /// @return bool: current WiFi state
    bool wifiEnabled() const;

    /// Get connected network name
    /// @return QString: name of connected network or "Not Connected"
    QString connectedAccessPointName() const;

    /// Get connected network signal strength
    /// @return int: signal strength 0-100, or initial value if not connected
    int connectedAccessPointStrength() const;


    // ═════════════════════════════════════════════════════════════════════
    // PUBLIC SLOTS SECTION
    // ═════════════════════════════════════════════════════════════════════

public slots:

    /// Synchronizes internal state with actual D-Bus NetworkManager state
    /// Called periodically by timer and when D-Bus signals are received
    void syncState();


    // ═════════════════════════════════════════════════════════════════════
    // SIGNALS SECTION (emitted to notify QML/other components)
    // ═════════════════════════════════════════════════════════════════════

signals:

    /// Signal emitted when WiFi enabled/disabled state changes
    void wifiEnabledChanged();

    /// Signal emitted when connected network name changes
    void connectedAccessPointNameChanged();

    /// Signal emitted when signal strength of connected network changes
    void connectedAccessPointStrengthChanged();


    // ═════════════════════════════════════════════════════════════════════
    // PRIVATE SECTION
    // ═════════════════════════════════════════════════════════════════════

private:

    // ─────────────────────────────────────────────────────────────────────
    // PRIVATE HELPER METHODS (D-Bus communication)
    // ─────────────────────────────────────────────────────────────────────

    /// Reads a property from a D-Bus object
    /// @param service: D-Bus service name (e.g. "org.freedesktop.NetworkManager")
    /// @param path: D-Bus object path (e.g. "/org/freedesktop/NetworkManager")
    /// @param interface: D-Bus interface name
    /// @param property: property name to read
    /// @return QVariant containing the property value
    QVariant getDbusProperty(
        const QString &service,
        const QString &path,
        const QString &interface,
        const QString &property);

    /// Finds and returns the D-Bus path of the WiFi device
    /// Searches through all network devices for type == 2 (WiFi)
    /// @return QString: path to WiFi device, empty string if not found
    QString getWifiDevicePath();


    // ─────────────────────────────────────────────────────────────────────
    // PRIVATE MEMBER VARIABLES (internal state)
    // ─────────────────────────────────────────────────────────────────────

    /// D-Bus path to the WiFi device (e.g. /Devices/2)
    QString wifiDevicePath;

    /// D-Bus path to currently active access point
    QString activeApPath;

    /// Current WiFi enabled/disabled state
    bool m_wifiEnabled = false;

    /// Name of currently connected WiFi network
    QString m_connectedAccessPointName = "Not Connected";

    /// Signal strength of currently connected network (0-100)
    int m_connectedAccessPointStrength = 0;

    /// Timer that periodically updates WiFi state
    /// Runs every 1-2 seconds to detect changes in signal strength
    QTimer *timer;
};
