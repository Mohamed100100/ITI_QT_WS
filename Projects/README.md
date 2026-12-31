# Projects

Hands-on Qt 6 applications built with **Qt Quick (QML)** and, where needed, **C++**. These projects combine the ideas from the chapters into complete, runnable desktop apps.

| Project | Folder | What it demonstrates | Stack |
|---|---|---|---|
| **Calculator** | [`Calculator/`](Calculator/README.md) | QML keypad and display, custom `MButton` component, C++ backend exposed with `setContextProperty`, `QJSEngine` expression evaluation | Qt Quick, Qt Quick Controls, Qt Quick Layouts, C++ |
| **Gallery App** | [`Gallery_APP/`](Gallery_APP/README.md) | Multi-screen `StackView` navigation, animated splash screen, real-time Home dashboard, horizontal `ListView` gallery, detail `Popup`, auto-scroll timer and Qt Multimedia audio | Qt Quick, Qt Quick Controls, Qt Quick Layouts, Qt Multimedia |
| **Wireless Control** | `Wireless_Control/` | App-shell `StackView` with composed screen/region files (`Splash`, `HomeScreen`, `WifiScreen`, `Header`, `Scan_Button`, `Wifi_Button`, `Bluetooth_Button`), plus a C++ `WifiManager` backend using Qt DBus | Qt Quick, Qt Quick Controls, Qt DBus, C++ |

## Project READMEs

- [Calculator — Gemy Calculator](Calculator/README.md)
- [Gallery App](Gallery_APP/README.md)

> `Wireless_Control` is used as the real-world screen-decomposition example in [chapter 12 — QML Code Organization](../12.QML_Code_Organization/README.md).

## Building a project

Each project is a standalone CMake project. Build one at a time, for example:

```bash
cmake -S Projects/Calculator -B /tmp/build-calculator \
      -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-calculator
/tmp/build-calculator/appCalculator
```

Replace the source folder, build folder, and executable name for the other projects:

| Project | Source folder | Executable |
|---|---|---|
| Calculator | `Projects/Calculator` | `appCalculator` |
| Gallery App | `Projects/Gallery_APP` | `appGallery_APP` |
| Wireless Control | `Projects/Wireless_Control` | `appWireless_Control` |

See each project's README for requirements, structure and implementation details.
