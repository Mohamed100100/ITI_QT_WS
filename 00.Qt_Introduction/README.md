# 00 — Introduction to Qt 6

> **Goal:** understand what Qt is, where it came from, what it is used for, how it is organized, and where QML / Qt Quick fit in the bigger picture.

This chapter is the foundation for the rest of the revision repo. It does not try to teach QML or C++ yet — it gives you the mental model you need before writing code.

---

## Table of contents

1. [What is Qt?](#1-what-is-qt)
2. [Why use Qt?](#2-why-use-qt)
3. [A short history of Qt](#3-a-short-history-of-qt)
4. [How Qt is organized](#4-how-qt-is-organized)
5. [Qt 6: what changed](#5-qt-6-what-changed)
6. [Qt Widgets vs Qt Quick / QML](#6-qt-widgets-vs-qt-quick--qml)
7. [What can you build with Qt?](#7-what-can-you-build-with-qt)
8. [Who uses Qt?](#8-who-uses-qt)
9. [How a Qt application runs](#9-how-a-qt-application-runs)
10. [Anatomy of a modern Qt 6 project](#10-anatomy-of-a-modern-qt-6-project)
11. [Learning roadmap for this repo](#11-learning-roadmap-for-this-repo)
12. [Glossary](#12-glossary)
13. [References](#13-references)

---

## 1. What is Qt?

**Qt** (pronounced "cute") is a cross-platform application development framework built around **C++**. It provides:

- A large, portable **C++ library** — objects, containers, files, JSON, networking, SQL, threading, multimedia, and more.
- A declarative UI language called **QML** and a runtime called **Qt Quick** for building modern, animated, GPU-accelerated interfaces.
- A set of **tools** — Qt Creator, Qt Designer, Qt Linguist, Qt Assistant, and build-system integration.
- Support for **desktop, mobile, embedded Linux, and embedded devices** from the same codebase.

Qt is not one single library. It is an ecosystem of modules. You can use only `QtCore` for a console application, or combine `QtQuick`, `QtNetwork`, `QtSql`, and `QtMultimedia` for a full application.

The central idea is:

> **Write the application once in C++ and QML, then build it for many platforms.**

Qt also encourages a clean separation between the **UI layer** (QML) and the **logic layer** (C++). That separation is the main theme of this revision repo.

---

## 2. Why use Qt?

| Reason | What it means in practice |
|---|---|
| **Cross-platform** | One codebase targets Windows, Linux, macOS, Android, iOS, and embedded Linux. |
| **Performance** | C++ is used for the heavy lifting; QML is compiled and rendered on the GPU. |
| **Mature ecosystem** | Decades of development, stable APIs, LTS releases, and commercial support. |
| **UI / logic separation** | QML handles presentation; C++ handles business logic, data, and hardware. |
| **Rich modules** | Networking, SQL, multimedia, serial ports, Bluetooth, sensors, 3D, web views, charts. |
| **Powerful tooling** | Qt Creator, QML debugger, Qt Quick Designer, Qt Linguist, CMake integration. |
| **Licensing options** | Open-source (LGPLv3 / GPLv3) and commercial licenses. |
| **Long-term support** | LTS releases such as Qt 6.2, 6.5, and 6.8 are supported for years. |
| **Industry adoption** | Used in desktop software, automotive HMIs, medical devices, industrial machines, and consumer electronics. |

### Licensing in one minute

Qt is available under:

- **LGPLv3** — you can use Qt in proprietary applications if you follow the LGPL rules (dynamic linking, notices, ability to replace the Qt libraries, etc.).
- **GPLv3** — if you link statically or want to use GPL-only modules, your application may need to be GPL-compatible.
- **Commercial license** — removes LGPL/GPL obligations and provides support.

Some add-on modules are **GPL/commercial only**. Always check the license of each module you use. This is not legal advice.

---

## 3. A short history of Qt

| Year | Event |
|---|---|
| 1991 | Haavard Nord and Eirik Chambe-Eng begin work on Qt. |
| 1994 | Trolltech is founded. |
| 1995 | Qt 1.0 is released. |
| 1996 | The KDE project adopts Qt for its desktop. |
| 2001 | Qt 3 is released. |
| 2005 | Qt 4 is released. |
| 2008 | Nokia acquires Trolltech. |
| 2012 | Digia acquires Qt from Nokia; Qt 5.0 is released. |
| 2014 | The Qt Company is formed as a Digia spin-off. |
| 2020 | Qt 6.0 is released. |
| 2021 | Qt 6.2 LTS is released. |
| 2024 | Qt 6.8 LTS is released. |
| 2025+ | Qt 6.9, 6.10, and later releases continue the Qt 6 line. |

The important takeaway: Qt has been around for more than 30 years, and Qt 6 is the current major version. Most modern learning material targets Qt 6.

---

## 4. How Qt is organized

Qt is organized into **modules**, **tools**, and **platform abstractions**.

```text
┌─────────────────────────────────────────────────────────────┐
│                      Your application                       │
├──────────────────────────┬──────────────────────────────────┤
│  QML / Qt Quick          │  C++ / Qt Core                   │
│  (frontend, UI)          │  (backend, logic)                │
├──────────────────────────┴──────────────────────────────────┤
│  Qt modules: Network, SQL, Multimedia, Concurrent, Test, …  │
├─────────────────────────────────────────────────────────────┤
│  Platform abstraction: Windows, Linux, macOS, Android, iOS  │
└─────────────────────────────────────────────────────────────┘
```

### Qt Essentials

These are the core modules you will use in almost every project.

| Module | What it provides | Typical use |
|---|---|---|
| `QtCore` | `QObject`, signals/slots, containers, files, JSON, timers, threads | Every Qt application |
| `QtGui` | GUI primitives, events, fonts, images, painting, OpenGL/Vulkan integration | GUI applications |
| `QtWidgets` | Classic desktop widgets (`QPushButton`, `QTableView`, …) | Traditional desktop tools |
| `QtQml` | QML engine, contexts, type registration | QML applications |
| `QtQuick` | Scene graph, visual items, animations, input | Modern UI |
| `QtQuickControls` | Ready-made controls (`Button`, `TextField`, `Slider`, …) | Forms and app UIs |
| `QtQuickLayouts` | `RowLayout`, `ColumnLayout`, `GridLayout` | Responsive layouts |
| `QtNetwork` | HTTP, TCP/UDP, TLS, WebSockets | API clients and servers |
| `QtSql` | SQL databases, queries, models | CRUD applications |
| `QtTest` | Unit tests and GUI tests | Testing |

### Qt Add-ons

These modules are optional and are installed only when needed.

| Module | What it provides |
|---|---|
| `QtMultimedia` | Audio, video, camera |
| `QtConcurrent` | High-level threading helpers |
| `QtCharts` | Charts and graphs |
| `QtDataVisualization` | 3D data visualization |
| `Qt3D` / `QtQuick3D` | 3D rendering |
| `QtWebEngine` | Chromium-based web view |
| `QtWebSockets` | WebSocket communication |
| `QtSerialPort` | Serial device communication |
| `QtBluetooth` | Bluetooth and BLE |
| `QtPositioning` / `QtSensors` | Location and device sensors |
| `QtImageFormats` / `QtSvg` | Extra image and SVG support |
| `QtPDF` | PDF rendering |

### Tools

| Tool | Purpose |
|---|---|
| **Qt Creator** | IDE for C++, QML, CMake, debugging, and UI design |
| **Qt Designer** | Visual editor for Qt Widgets `.ui` files |
| **Qt Quick Designer** | Visual editor for QML (inside Qt Creator) |
| **Qt Linguist** | Translation editor for `.ts` files |
| **Qt Assistant** | Offline documentation browser |
| **qmake** | Older build system (still supported, but CMake is preferred) |
| **CMake + Ninja** | Modern build system used by Qt 6 |
| **Qt Maintenance Tool** | Add/remove Qt versions and components |
| **Qt Design Studio** | UI/UX design tool for QML |
| **Qt Installer Framework** | Create installers for Qt applications |
| **Squish** | Commercial GUI testing tool |

---

## 5. Qt 6: what changed

Qt 6 is a major release. The changes that matter most for learners:

| Change | Why it matters |
|---|---|
| **CMake-first build system** | Qt 6 projects use CMake (`qt_add_executable`, `qt_add_qml_module`). |
| **C++17 required** | Modern C++ features are part of the baseline. |
| **QML type registration** | `QML_ELEMENT`, `QML_SINGLETON`, and `qt_add_qml_module` replace much manual registration. |
| **QML module system** | QML files are grouped into versioned modules with a URI. |
| **RHI graphics layer** | Qt can render with Vulkan, Metal, Direct3D, or OpenGL through one abstraction. |
| **QML compiler** | `qmlsc` / `qmltc` improve QML performance and type safety. |
| **Removed deprecated APIs** | Code written for Qt 5 may need migration. |
| **Better embedded and mobile support** | Improved performance and platform integration. |
| **LTS releases** | Qt 6.2, 6.5, and 6.8 are long-term-support releases. |

For this repo we will use **modern Qt 6 style**:

- CMake, not qmake.
- `qt_add_qml_module`, not manual `qmlRegisterType` unless explaining legacy code.
- `QML_ELEMENT` / `QML_SINGLETON` for C++ types exposed to QML.
- `loadFromModule`, not hard-coded `qrc:/` paths.

---

## 6. Qt Widgets vs Qt Quick / QML

Qt offers two main UI technologies. They solve different problems.

| Aspect | Qt Widgets | Qt Quick / QML |
|---|---|---|
| **Language** | C++ | QML + JavaScript, with C++ backend |
| **Rendering** | CPU-based painting, native-style widgets | GPU-accelerated scene graph |
| **Styling** | Stylesheets, palettes, styles | Declarative styling, custom components |
| **Animations** | Manual or `QPropertyAnimation` | Built-in declarative animations |
| **Layout** | Layout classes | Anchors, positioners, Qt Quick Layouts |
| **Best for** | Complex desktop forms, tools, legacy apps | Modern, touch-friendly, animated, embedded UIs |
| **Platforms** | Desktop mainly | Desktop, mobile, embedded |
| **Learning curve** | C++ and widget APIs | QML, JavaScript, and C++ |
| **Maturity** | Very mature | Mature and actively evolving |

### When to use which?

- Use **Qt Widgets** for dense desktop applications, data-entry forms, and tools where native desktop behavior matters.
- Use **Qt Quick / QML** for modern interfaces, animations, touch screens, mobile apps, embedded HMIs, and dashboards.
- You can combine them: embed QML inside a widget app with `QQuickWidget`, or use Qt Widgets for specific desktop features.

This repo focuses on **Qt Quick / QML** for the frontend and **C++ / Qt** for the backend.

---

## 7. What can you build with Qt?

Qt is general-purpose, but it is especially strong in these areas:

- **Desktop applications** — editors, IDEs, media players, engineering tools.
- **Embedded HMIs** — automotive dashboards, medical devices, industrial control panels.
- **Mobile applications** — Android and iOS apps with QML.
- **IoT and connected devices** — dashboards, device control, sensor visualization.
- **Media applications** — audio/video players, cameras, streaming tools.
- **Data visualization** — charts, dashboards, 3D scenes.
- **Cross-platform tools** — utilities that must run on Windows, Linux, and macOS.
- **Rapid prototyping** — QML makes it fast to iterate on UI.

---

## 8. Who uses Qt?

Qt is used by many companies and open-source projects. Well-known examples include:

- **KDE Plasma** — the Linux desktop environment.
- **Autodesk Maya** — 3D animation software.
- **Telegram Desktop** — messaging client.
- **VLC media player** — uses Qt for its interface.
- **OBS Studio** — streaming and recording software.
- **VirtualBox** — virtualization software.
- **Automotive, medical, and industrial companies** — in-vehicle infotainment, device control panels, and HMIs.
- **Consumer-electronics devices** — dashboards and control interfaces.

The exact usage varies by product and version, but the pattern is clear: Qt is used wherever a polished, cross-platform UI and native performance are needed.

---

## 9. How a Qt application runs

A minimal Qt 6 / Qt Quick application looks like this:

```cpp
// main.cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("MyApp", "Main");

    return app.exec();
}
```

What happens step by step:

1. `QGuiApplication` initializes the GUI subsystem and owns the event loop.
2. `QQmlApplicationEngine` creates the QML runtime.
3. `loadFromModule("MyApp", "Main")` loads `Main.qml` from the QML module named `MyApp`.
4. The engine builds the QML object tree.
5. Property bindings are evaluated, and signals/slots are connected.
6. `app.exec()` starts the event loop: it processes input, timers, animations, and network events until the application quits.

A minimal `Main.qml`:

```qml
import QtQuick
import QtQuick.Controls

ApplicationWindow {
    width: 640
    height: 480
    visible: true
    title: "Hello Qt 6"

    Text {
        anchors.centerIn: parent
        text: "Hello, Qt 6!"
        font.pixelSize: 32
    }
}
```

---

## 10. Anatomy of a modern Qt 6 project

A typical Qt Quick project created by Qt Creator looks like this:

```text
MyApp/
├── CMakeLists.txt
├── main.cpp
├── Main.qml
└── build/              # generated, not committed
```

### `CMakeLists.txt`

```cmake
cmake_minimum_required(VERSION 3.16)

project(MyApp VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appMyApp
    main.cpp
)

qt_add_qml_module(appMyApp
    URI MyApp
    VERSION 1.0
    QML_FILES
        Main.qml
)

target_link_libraries(appMyApp
    PRIVATE Qt6::Quick
)
```

Key parts:

- `find_package(Qt6 ...)` locates the Qt installation.
- `qt_standard_project_setup()` applies Qt's recommended CMake defaults.
- `qt_add_executable()` creates the application target.
- `qt_add_qml_module()` registers the QML files under the URI `MyApp`.
- `target_link_libraries()` links the Qt modules the app uses.

> `REQUIRES 6.8` means the project needs Qt 6.8 or newer. If you installed a different Qt 6 version, change it to match (for example, `REQUIRES 6.5`).

### Why the QML module URI matters

The URI in `qt_add_qml_module` must match the import in QML and the module name passed to `loadFromModule`:

```cmake
qt_add_qml_module(appMyApp
    URI MyApp
    ...
)
```

```cpp
engine.loadFromModule("MyApp", "Main");
```

```qml
import MyApp
```

If these three do not match, you will get errors such as "QML module not found" or "Type unavailable".

---

## 11. Learning roadmap for this repo

This revision repo follows the sequence you requested:

```text
Phase 1 — Frontend
    QML + Qt Quick
        ↓
Phase 2 — Backend
    C++ + Qt (Core, SQL, Network, Threads)
        ↓
Phase 3 — Communication
    C++ ↔ QML bridge
        ↓
Phase 4 — Capstone
    A complete application using all layers
```

| Chapter | Topic |
|---|---|
| `00.Qt_Introduction` | What Qt is, history, modules, use cases, ecosystem |
| `01.Qt6_Installation` | Install Qt 6, Qt Creator, CMake/Ninja |
| `02.Frontend_Backend` | Frontend vs backend concepts only (communication details later) |
| `03.New_Project` | New Qt Quick project — `main.cpp` and `Main.qml` line by line |
| `04+` | Frontend lessons: QML syntax, Qt Quick, controls, layouts, models, animations |
| Later | Backend lessons: C++/Qt, SQL, network, threads |
| Later | Bridge lessons: context properties, `QML_ELEMENT`, singletons, signals, models |
| Final | Capstone project |

---

## 12. Glossary

| Term | Meaning |
|---|---|
| **Qt** | The cross-platform C++ framework and ecosystem. |
| **QML** | Qt Modeling Language — a declarative language for describing UIs. |
| **Qt Quick** | The runtime and visual framework that executes QML and renders the scene. |
| **QObject** | The base class for most Qt objects; provides signals, slots, properties, and the meta-object system. |
| **Signal** | A notification emitted by an object when something happens. |
| **Slot** | A function that can be connected to a signal. |
| **Meta-object system** | Qt's runtime type information system, generated by `moc`. |
| **moc** | Meta-Object Compiler — generates meta-object code from Qt macros. |
| **Q_PROPERTY** | Declares a property that QML and the meta-object system can read/write/observe. |
| **Q_INVOKABLE** | Marks a C++ method as callable from QML. |
| **QML_ELEMENT** | Registers a C++ class as a QML type using CMake. |
| **QML_SINGLETON** | Registers a C++ class as a single shared QML instance. |
| **QML module** | A named collection of QML files and C++ types with a URI. |
| **CMake** | The build system used by modern Qt projects. |
| **Ninja** | A fast build tool often used with CMake. |
| **Qt Creator** | The official Qt IDE. |
| **LTS** | Long-Term Support release. |

---

## 13. References

### Official Qt documentation

- Qt 6 documentation: <https://doc.qt.io/qt-6/>
- Qt Quick: <https://doc.qt.io/qt-6/qtquick-index.html>
- QML: <https://doc.qt.io/qt-6/qmlapplications.html>
- Qt Creator manual: <https://doc.qt.io/qtcreator/>
- CMake manual for Qt: <https://doc.qt.io/qt-6/cmake-manual.html>
- Qt licensing: <https://www.qt.io/licensing>

### References used for this revision repo

- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8)
- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML)

---

**Next chapter:** [01 — Installing Qt 6](../01.Qt6_Installation/README.md)
