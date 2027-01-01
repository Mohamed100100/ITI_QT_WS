# 15 — D-Bus and System Services

> **Goal:** understand how Linux applications talk to system services over D-Bus — what the message buses are, how services/objects/interfaces/methods are addressed, how to call them from Qt with `QtDBus`, and how the [Wireless Control](../Projects/Wireless_Control/README.md) app uses NetworkManager over the system bus.

This is chapter **15**, right after [14 — Network and REST](../14.Network/README.md). It adds the **system-bus IPC** side of networking: instead of talking to a remote server over HTTP, a Qt app talks to local Linux services such as NetworkManager and BlueZ over D-Bus. It is the theory behind the real Wi-Fi backend in [Projects/Wireless_Control](../Projects/Wireless_Control/README.md).

**The one-sentence version:**

> D-Bus is Linux's structured IPC message bus: apps connect to the system bus (hardware/system services like NetworkManager and BlueZ) or the session bus (per-user services like notifications), then call methods and receive signals through services, object paths and interfaces — in Qt via the `QtDBus` module.

## Table of contents

1. [Introduction](#1-introduction)
2. [What is D-Bus?](#2-what-is-dbus)
3. [System bus vs session bus](#3-system-bus-vs-session-bus)
4. [System services](#4-system-services)
5. [Examples of bus usage](#5-examples-of-bus-usage)
6. [Why D-Bus is used](#6-why-dbus-is-used)
7. [Using D-Bus in Qt](#7-using-dbus-in-qt)
8. [Practical examples](#8-practical-examples)
9. [Wireless Control case study](#9-wireless-control-case-study)
10. [Common questions and answers](#10-common-questions-and-answers)
11. [Summary](#11-summary)
12. [References](#12-references)

---

## 1. Introduction

DBus (Desktop Bus) is an **inter-process communication (IPC) system** in Linux that lets applications and services **talk to each other**. It is widely used in modern Linux desktops and embedded systems for safe, structured communication.

It is different from the HTTP/REST communication in [chapter 14](../14.Network/README.md):

| | HTTP / REST | D-Bus |
|---|---|---|
| Who talks | Client app ↔ remote server | Local app ↔ local system/user service |
| Transport | TCP/TLS over a network | Unix sockets managed by the D-Bus daemon |
| Typical use | Web APIs, JSON data | Wi-Fi control, Bluetooth, notifications, power |
| Qt module | `XMLHttpRequest` (QML) or `Qt6::Network` (C++) | `Qt6::DBus` (`QtDBus`) |

---

## 2. What is D-Bus?

D-Bus is a **message bus system**:

- It provides a way for applications to send messages to each other.
- It lets applications **call functions of other applications** or **receive signals/events**.
- It organizes communication using **services, objects, interfaces, and methods**.

### Key D-Bus concepts

| Concept | Meaning | Example |
|---|---|---|
| **Service** | The program providing the functionality (a well-known bus name) | `org.freedesktop.NetworkManager`, `org.bluez` |
| **Object path** | A specific object exposed by that service | `/org/freedesktop/NetworkManager` |
| **Interface** | A named group of methods/properties/signals | `org.freedesktop.NetworkManager` |
| **Method** | A function you can call on the interface | `ActivateConnection`, `GetDevices` |
| **Signal** | An event broadcast by the service | `PropertiesChanged` |

A method call is addressed by all four pieces together: which **bus**, which **service**, which **object path**, and which **interface**.

---

## 3. System bus vs session bus

D-Bus has **two main buses**:

| Feature | System bus | Session bus |
|---|---|---|
| Scope | Whole system | One user session |
| Users | All users | One user |
| Permissions | Restricted / secure | Usually open to that user |
| Hardware access | Yes | No |
| Typical services | NetworkManager, BlueZ, UPower | Notifications, media players, desktop apps |
| Qt connection | `QDBusConnection::systemBus()` | `QDBusConnection::sessionBus()` |

### 3.1 System bus

- Used for **system-wide services**.
- Runs **once for the whole machine** and is shared by all users.
- Used to access **hardware or system resources**.

Examples:

| Service | Function |
|---|---|
| `org.freedesktop.NetworkManager` | Wi-Fi, Ethernet, VPN |
| `org.bluez` | Bluetooth devices and adapters |
| `org.freedesktop.UPower` | Battery and power information |
| `org.freedesktop.UDisks2` | Disk and USB management |
| `org.freedesktop.login1` | User login and session management |

```cpp
QDBusConnection systemBus = QDBusConnection::systemBus();
```

### 3.2 Session bus

- Used for **user-level applications**.
- Created **once per logged-in user**.
- Lets applications communicate within the same desktop session without root permissions.

Examples:

| Service | Function |
|---|---|
| `org.freedesktop.Notifications` | Desktop notifications |
| `org.mpris.MediaPlayer2` | Control media players |
| `org.gnome.Shell.Screenshot` | Request a screenshot |

```cpp
QDBusConnection sessionBus = QDBusConnection::sessionBus();
```

---

## 4. System services

System services are **background programs** that manage hardware or system resources:

- **NetworkManager** — manages network interfaces (Wi-Fi, Ethernet, VPN).
- **BlueZ** — manages Bluetooth adapters and devices.
- **UPower** — manages battery and power state.
- **UDisks2** — manages storage devices and mounts.

**Key point:** applications do not modify the hardware directly; they **request changes from the service over the system bus**.

```text
Qt app ──request──► D-Bus system bus ──► NetworkManager ──► Wi-Fi hardware
```

---

## 5. Examples of bus usage

### System bus

1. **Wi-Fi GUI** — request a list of networks, scan, enable/disable Wi-Fi via NetworkManager.
2. **Bluetooth manager** — connect or disconnect devices via BlueZ.
3. **Battery monitor** — read battery status via UPower.
4. **Disk manager** — mount or unmount drives via UDisks2.

Flow example (Wi-Fi):

```text
Qt App → System Bus → NetworkManager → Wi-Fi hardware
```

### Session bus

1. **Desktop notification GUI** — show messages via `org.freedesktop.Notifications`.
2. **Media controller GUI** — control VLC/Spotify via MPRIS.
3. **Clipboard manager** — monitor copied text from apps.
4. **Screenshot tool** — ask GNOME Shell to capture the screen.

Flow example (notifications):

```text
Qt App → Session Bus → Notification Service → Popup on desktop
```

---

## 6. Why D-Bus is used

- **Centralized control** — only one service manages a specific hardware or functionality.
- **Security** — D-Bus can enforce permissions (for example NetworkManager polkit rules).
- **Safety** — multiple apps can request actions without conflicting directly.
- **Simplicity** — apps do not need low-level hardware knowledge.

**Analogy:**

- **System bus** → traffic police controlling all cars (hardware).
- **Session bus** → communication inside a classroom (user apps).

---

## 7. Using D-Bus in Qt

Qt provides the **`QtDBus`** module (`Qt6::DBus` in CMake) to interact with D-Bus.

### Connect to a bus

```cpp
QDBusConnection bus = QDBusConnection::systemBus(); // or sessionBus()
```

### Create an interface to a service

```cpp
QDBusInterface iface(
    "org.freedesktop.NetworkManager",              // service
    "/org/freedesktop/NetworkManager",             // object path
    "org.freedesktop.NetworkManager",              // interface
    bus
);
```

### Call a method

```cpp
QDBusMessage reply = iface.call(
    "ActivateConnection", connectionPath, devicePath, "/");
```

Check for errors after a call:

```cpp
if (!iface.isValid())
    qWarning() << "D-Bus interface is not available:" << iface.lastError().message();

QDBusReply<QList<QDBusObjectPath>> reply = iface.call("GetDevices");
if (!reply.isValid())
    qWarning() << "D-Bus call failed:" << reply.error().message();
```

Add the module in CMake when a C++ target uses it:

```cmake
find_package(Qt6 REQUIRED COMPONENTS DBus)
target_link_libraries(appWireless_Control PRIVATE Qt6::DBus)
```

> **Tip:** services can also expose **properties** (`QDBusInterface::property(...)`) and emit **signals** (connect with `QDBusConnection::connect(...)`). For example, NetworkManager emits `PropertiesChanged` and `StateChanged` signals.

---

## 8. Practical examples

### 8.1 Wi-Fi GUI (system bus)

- Uses **NetworkManager** on the **system bus**.
- The Qt app requests the list of access points, reads the active connection, enables/disables Wi-Fi, or asks NetworkManager to connect.
- NetworkManager validates permissions and applies the change; the app never touches the wireless hardware directly.

### 8.2 Desktop notification (session bus)

- Uses `org.freedesktop.Notifications` on the **session bus**.
- The Qt app sends a message; the desktop notification service displays the popup.

---

## 9. Wireless Control case study

[Projects/Wireless_Control](../Projects/Wireless_Control/README.md) applies this chapter directly:

- **Wi-Fi is real:** `WifiManager` connects to `org.freedesktop.NetworkManager` on the **system bus** with `QtDBus`. It reads the Wi-Fi radio state, active connection and signal strength, and scans `AccessPoint` objects for nearby networks with SSID, security and signal strength.
- **Toggling Wi-Fi** sets NetworkManager's `WirelessEnabled` property. On some systems this may require polkit/NetworkManager permission.
- **Not implemented:** connecting to a password-protected network (`AddAndActivateConnection` / password prompt). See the project README for the exact scope and limitations.
- **Bluetooth is currently simulated:** `BluetoothManager` mirrors the `Q_PROPERTY` / `Q_INVOKABLE` API that a real BlueZ D-Bus backend would provide, so the QML does not need to change when BlueZ integration is added later.

```text
WifiScreen.qml
    │ reads wifiManager properties / calls invokable methods
    ▼
WifiManager (C++ / QtDBus)
    │ system bus call
    ▼
org.freedesktop.NetworkManager
    │
    ▼
Wi-Fi hardware
```

This is also the real-world example used in [12 — QML Code Organization](../12.QML_Code_Organization/README.md) and [13 — QML and C++ Communication](../13.QML_CPP_Communication/README.md).

---

## 10. Common questions and answers

### Q1: What is D-Bus and what is it used for?

**Answer:** D-Bus is an IPC system in Linux. It lets applications communicate safely and in a structured way, either with system services (system bus) or with other applications (session bus).

### Q2: What is the difference between the system bus and the session bus?

| Feature | System bus | Session bus |
|---|---|---|
| Scope | Whole system | Single user session |
| Access | Hardware / system services | Desktop applications |
| Users | All users | One user |

### Q3: What are system services?

**Answer:** Background programs controlling hardware or system resources, such as NetworkManager, BlueZ and UPower.

### Q4: How does NetworkManager work?

**Answer:**

- It is a separate process (a daemon).
- It controls all network interfaces.
- Other applications request changes through the **system bus** (D-Bus).
- Only one process manages the network, so multiple apps cannot conflict, and permissions/security are enforced centrally.

### Q5: Can I change Wi-Fi using system calls directly?

**Answer:** You can, but it is not recommended: you may conflict with NetworkManager, make multi-app coordination harder, and bypass permission handling. Using D-Bus via NetworkManager is the safe, standard way.

### Q6: Can you give examples of session-bus applications?

**Answer:**

1. **Desktop notifications** → `org.freedesktop.Notifications`.
2. **Media player controller** → `org.mpris.MediaPlayer2`.
3. **Clipboard manager** → reads/writes clipboard contents.
4. **Screenshot tool** → `org.gnome.Shell.Screenshot`.

### Q7: Why does one process manage Wi-Fi instead of multiple apps doing it?

**Answer:**

- Prevents conflicts when multiple apps change Wi-Fi simultaneously.
- Provides centralized, secure, controlled hardware access.
- Makes application code simpler and safer.

---

## 11. Summary

- **D-Bus** is the communication system for Linux apps and system services.
- **System bus** talks to system services and hardware — NetworkManager, BlueZ, UPower.
- **Session bus** connects user-session applications — notifications, media players.
- **NetworkManager** is the central controller for Wi-Fi; all requests go through it via D-Bus.
- **Qt's `QtDBus` module** (`Qt6::DBus`) makes D-Bus calls from C++ straightforward with `QDBusConnection` and `QDBusInterface`.
- The [Wireless Control](../Projects/Wireless_Control/README.md) app's Wi-Fi backend is a working example of this pattern.

---

## 12. References

- Qt documentation:
  - [Qt D-Bus](https://doc.qt.io/qt-6/qtdbus-index.html)
  - [QDBusConnection](https://doc.qt.io/qt-6/qdbusconnection.html)
  - [QDBusInterface](https://doc.qt.io/qt-6/qdbusinterface.html)
  - [QDBusMessage](https://doc.qt.io/qt-6/qdbusmessage.html)
- D-Bus specification: [dbus.freedesktop.org/doc/dbus-specification.html](https://dbus.freedesktop.org/doc/dbus-specification.html)
- NetworkManager D-Bus API: [networkmanager.dev/docs/api/latest/](https://networkmanager.dev/docs/api/latest/)
- Related chapters: [12 — QML Code Organization](../12.QML_Code_Organization/README.md) · [13 — QML and C++ Communication](../13.QML_CPP_Communication/README.md) · [14 — Network and REST](../14.Network/README.md)
- Related project: [Wireless Control](../Projects/Wireless_Control/README.md)

---

**Previous chapter:** [14 — Network and REST](../14.Network/README.md)  
**Next chapter:** [16 — Forms and Input Controls (planned)](../ROADMAP.md)
