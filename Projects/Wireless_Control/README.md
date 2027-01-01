# Wireless Control

> **Project type:** Multi-screen Qt 6 Quick app with a C++ **NetworkManager D-Bus** Wi-Fi backend and a small simulated Bluetooth backend.
>
> **Goal:** manage Wi-Fi and Bluetooth from a clean dashboard: toggle radios, scan nearby Wi-Fi access points with signal/security details, view paired Bluetooth devices, and read app information.

This project is part of [Projects](../README.md).

---

## Screenshot

![Wireless Control dashboard](screenshots/wireless-control.png)

*Wireless Control home dashboard with Wi-Fi and Bluetooth cards. In the running Linux app the Wi-Fi card is populated from NetworkManager; the screenshot uses generic sample names.*

## Overview

The app starts with a splash screen and transitions to a dashboard with two large cards: **Wi-Fi** and **Bluetooth**. Each card shows live state, signal/connection info, a switch and a click area that opens its detail screen. The header has an **ℹ** button that opens the About screen.

- **Wi-Fi** is real on Linux: `WifiManager` talks to NetworkManager over the system D-Bus (`org.freedesktop.NetworkManager`), reads the active connection, strength, enabled state, and scans AccessPoints.
- **Bluetooth** uses `BluetoothManager`, a small C++ backend with paired demo devices (AirPods Pro, Galaxy Buds, ITI Phone, MX Master 3S). Its Q_PROPERTY/Q_INVOKABLE API mirrors what a BlueZ backend would provide, so the QML stays unchanged if a real backend is added later.

```text
Main.qml (Window + StackView)
   │
   ▼ initialItem
Splash ──(3 s Timer, replace)──► HomeScreen
                                  │
                 ┌────────────────┼─────────────────┐
                 ▼                ▼                 ▼
          WifiScreen       BluetoothScreen      AboutScreen
          ├ Header         ├ header + switch    └ app/feature cards
          ├ Scan_Button    └ paired list
          └ network list
```

---

## Features

- **Home dashboard**
  - Wi-Fi card with connection badge, network name, signal bar, enable switch and detail navigation.
  - Bluetooth card with connection badge, device name, enable switch and detail navigation.
  - Gradient background, animated switch knobs, hover highlights and responsive centered layout.
- **Splash screen** with pulsing logo, `BusyIndicator`, fade-in animation and a 3-second timer that replaces itself with the dashboard (cannot navigate back to splash).
- **Wi-Fi screen**
  - Real NetworkManager scan results rendered in a `ListView` with SSID, BSSID, signal strength bar/percentage, 2.4/5 GHz frequency, secure/open badge and Connected highlight.
  - Auto-scan when the screen opens, rescan button with spinner, network count badge, active connection indicator.
  - Enable/disable Wi-Fi from the header switch; turning Wi-Fi off clears the list and shows an explanatory empty state.
  - Empty/error state when NetworkManager is unavailable or no networks are returned.
  - Periodic state sync every second for signal strength changes, wired to D-Bus `PropertiesChanged`.
- **Bluetooth screen**
  - Paired device list with icon, type, MAC address, connected badge and Connect/Disconnect button.
  - Header enable switch; disabling Bluetooth disconnects all devices and dims the list.
  - State is shared with the home card through the same `BluetoothManager` properties.
- **About screen** — app description, feature cards (`Repeater`) and back navigation.
- **Safe backend lifecycle:** both managers are created before the QML engine in `main.cpp`, exposed as context properties, and destroyed after the engine tears down the QML tree.

---

## Project structure

```text
Wireless_Control/
├── CMakeLists.txt
├── main.cpp                         # creates WifiManager + BluetoothManager, exposes context properties
├── Main.qml                         # Window (1080×760) + StackView
├── Splash.qml                       # splash + 3 s auto-navigation
├── resource.qrc                     # images for logo/icons
├── images/                          # wireless.png, wifi-solid.png, bluetooth.png, logo.png, egypt.png
├── HomeScreen/
│   ├── HomeScreen.qml               # dashboard: header, two cards, footer
│   ├── Wifi_Button.qml              # reusable Wi-Fi card with switch/signal bar
│   └── Bluetooth_Button.qml         # reusable Bluetooth card with switch
├── WifiScreen/
│   ├── WifiScreen.qml               # scan list + states, header switch wiring
│   ├── Header.qml                   # reusable title/subtitle/back/switch bar
│   ├── Scan_Button.qml              # scan action + scanning timer/spinner
│   ├── WifiManager.h / .cpp         # NetworkManager D-Bus backend
│   └── WifiData.h                   # WifiData struct
├── BluetoothScreen/
│   ├── BluetoothScreen.qml          # paired devices screen
│   └── BluetoothManager.h / .cpp    # simulated paired-device backend
├── AboutScreen/
│   └── AboutScreen.qml              # app info + feature grid
└── README.md
```

> The earlier unused prototype files (`Home.qml` and a duplicate root `HomeScreen.qml`) were removed so every QML file in the module is reachable from `Main.qml`.

---

## Backend details

### `WifiManager` (`WifiScreen/WifiManager.h/.cpp`)

Exposed to QML as `wifiManager`.

| Q_PROPERTY | Type | Meaning |
|---|---|---|
| `wifiEnabled` | `bool` | NetworkManager `WirelessEnabled` |
| `connectedAccessPointName` | `QString` | Active SSID or `"Not Connected"` |
| `connectedAccessPointStrength` | `int` | Active signal 0–100 (0 when disconnected) |

| Q_INVOKABLE | Returns | Purpose |
|---|---|---|
| `scan()` | `QVariantList` | Reads every AccessPoint: `ssid`, `bssid`, `strength`, `frequency`, `secure`, `active` |
| `isWifiEnabled()` | `bool` | Reads `WirelessEnabled` |
| `getConnectedAccessPointName()` | `QString` | Reads active AP `Ssid` |
| `getConnectedAccessPointStrength()` | `int` | Reads active AP `Strength` |
| `setWifiEnabled(bool)` | — | Sets `WirelessEnabled` via D-Bus Properties `Set`, then refreshes state/timer |

Implementation notes:
- Uses `QDBusConnection::systemBus()`, `GetDevices()` to find the device with `DeviceType == 2` (Wi-Fi), and `org.freedesktop.NetworkManager.Device.Wireless` / `AccessPoint` properties.
- A 1-second `QTimer` calls `syncState()`; `PropertiesChanged` from NetworkManager also triggers it. The timer stops while Wi-Fi is off and restarts when enabled.
- Guards empty/`/` active access-point paths and initialises `m_connectedAccessPointStrength = 0`, avoiding invalid D-Bus calls and uninitialised values.
- If NetworkManager or a Wi-Fi device is absent, the UI shows Wi-Fi off/disconnected and an empty scan list rather than crashing.

### `BluetoothManager` (`BluetoothScreen/BluetoothManager.h/.cpp`)

Exposed to QML as `bluetoothManager`. **This is a simulated backend** — it does not talk to BlueZ.

| Q_PROPERTY | Type | Meaning |
|---|---|---|
| `bluetoothEnabled` | `bool` | Radio on/off state (starts on) |
| `connectedDeviceName` | `QString` | Connected device name or `"Not Connected"` |
| `devices` | `QVariantList` | Paired devices: `name`, `type`, `mac`, `connected` |

| Q_INVOKABLE | Purpose |
|---|---|
| `setBluetoothEnabled(bool)` | Enables/disables; disconnecting all when off and reconnecting the first device when on |
| `toggleDevice(int index)` | Connects the selected device (disconnecting others) or disconnects it if already connected |

---

## Fixes made to complete the project

- **Scan results were discarded:** `WifiScreen` called `wifiManager.scan()` without storing the returned list. The screen now assigns `wifiList = wifiManager.scan()`, auto-scans on open and refreshes show the returned networks.
- **Scan button typo/duplicate signals:** fixed `running: flase` (invalid QML) and removed double `scanClicked()` emission; added `startScan()` with a single spinner timer.
- **Missing Bluetooth screen:** added `BluetoothScreen.qml` and wired the home Bluetooth card's click and switch to it.
- **Missing About screen:** added `AboutScreen.qml` and a header info button.
- **Bluetooth card had no switch signal:** added `switchChecked(bool)` and wired it to `BluetoothManager`; the card now reflects shared state.
- **Wi-Fi card switch wiring:** switch now carries the desired state instead of relying on negation of stale state; signal strength is clamped to 0–100%.
- **Broken navigation paths:** `Splash` now uses `Qt.resolvedUrl("HomeScreen/HomeScreen.qml")`, and home cards resolve screen URLs with `Qt.resolvedUrl(...)`.
- **CMake clean-up:** fixed malformed `QML_FILES`/`SOURCES` declarations, registered all screens, linked `QuickControls2`/`QuickLayouts`/`DBus`, added `BluetoothManager` sources, and removed dead prototype files.
- **C++ robustness:** initialised signal strength, guarded empty access-point paths, refreshed state after `setWifiEnabled()`, and fixed object lifetime ordering in `main.cpp`.

---

## Build and run

### Requirements

- Qt 6.8 or newer (`qt_standard_project_setup(REQUIRES 6.8)`)
- CMake 3.16+
- Qt modules: `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`, `Qt6::DBus`, `Qt6::Core`, `Qt6::Gui`
- A C++17 compiler
- **Linux desktop with NetworkManager running on the system D-Bus** for real Wi-Fi data (`org.freedesktop.NetworkManager`). The app still starts without it, showing disconnected/empty states.
- Bluetooth requires no system service because it uses the demo backend.

### Command line (Linux / Ninja)

```bash
cmake -S Projects/Wireless_Control -B /tmp/build-wireless \
      -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-wireless
/tmp/build-wireless/appWireless_Control
```

Or open `Projects/Wireless_Control/CMakeLists.txt` in Qt Creator and run `appWireless_Control`.

### Using the app

1. Wait through the splash screen; the dashboard opens automatically after 3 seconds.
2. Toggle the **Wi-Fi** card switch to enable/disable Wi-Fi. Click the card body to open **Wi-Fi Networks**.
3. On Wi-Fi Networks, click **🔍 Scan WiFi Networks** (or use the auto-scan already running); inspect SSID, MAC, signal, frequency and security. Use the header switch or `←` back button.
4. Toggle the **Bluetooth** card switch, then click the card to open the Bluetooth screen; use **Connect / Disconnect** on any paired device.
5. Click **ℹ** on the home header to open **About**.

### Useful checks

```bash
# NetworkManager must be present for Wi-Fi features
nmcli general status
nmcli device wifi list
```

---

## Notes and limitations

- **Bluetooth is simulated:** devices and connection states are in-memory demo data; there is no BlueZ/D-Bus integration, pairing flow or real RFCOMM/audio connection.
- **Wi-Fi connect/disconnect to a password-protected network is not implemented:** the app can scan, display details and enable/disable the radio, but does not call NetworkManager `AddAndActivateConnection` or prompt for Wi-Fi passwords.
- **Wi-Fi scanning requires NetworkManager permissions:** on some systems the session user may need polkit/NetworkManager permission to scan or toggle `WirelessEnabled`; failures are logged as warnings and leave the UI unchanged.
- **No Bluetooth or Wi-Fi state persistence** beyond NetworkManager's own settings; the simulated Bluetooth state resets on restart.
- **Fixed desktop layout:** window defaults to 1080×760 with minimum 760×580; very small screens may need further responsive breakpoints.
- **Images are embedded via `resource.qrc`** (`qrc:/images/...`); replacing icons only requires updating the qrc and resource files.

---

## Related chapters

- [12 — QML Code Organization](../../12.QML_Code_Organization/README.md) — the screen-decomposition reference project with `StackView` and region components
- [12 / 01 — Screen Decomposition](../../12.QML_Code_Organization/01.Screen_Decomposition/README.md) — splitting screens into header/body/footer and reusable components
- [09 — Qt Quick Controls](../../09.QuickControls/README.md) — `Switch`, `RoundButton`, `Button`, `BusyIndicator`, `ScrollBar`
- [10 — Navigation Between Pages](../../10.Navigation_Between_Pages/README.md) — `StackView` navigation
- [13 — QML and C++ Communication](../../13.QML_CPP_Communication/README.md) — context properties, `Q_PROPERTY`, `Q_INVOKABLE` and signals
- [Study — Understanding DBus in Linux](../../Study/session3/DBUS.md) — new study point: system bus, `QtDBus`, NetworkManager/BlueZ and how D-Bus backs the Wi-Fi backend

---

**Parent:** [Projects](../README.md)
