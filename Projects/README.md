# Projects

Hands-on Qt 6 applications built with **Qt Quick (QML)** and, where needed, **C++**. These projects combine the ideas from the chapters into complete, runnable desktop apps.

| Project | Folder | What it demonstrates | Stack |
|---|---|---|---|
| **To-Do List** | [`To_Do_List/`](To_Do_List/README.md) | `ListModel` + `ListView` with delegates, `TextField` input, checkbox completion, filters, delete and clear-completed actions | Qt Quick, Qt Quick Controls, Qt Quick Layouts |
| **Calculator** | [`Calculator/`](Calculator/README.md) | QML keypad and display, custom `MButton` component, C++ backend exposed with `setContextProperty`, `QJSEngine` expression evaluation | Qt Quick, Qt Quick Controls, Qt Quick Layouts, C++ |
| **Gallery App** | [`Gallery_APP/`](Gallery_APP/README.md) | Multi-screen `StackView` navigation, animated splash screen, real-time Home dashboard, horizontal `ListView` gallery, detail `Popup`, auto-scroll timer and Qt Multimedia audio | Qt Quick, Qt Quick Controls, Qt Quick Layouts, Qt Multimedia |
| **Media Player** | [`Media_Player/`](Media_Player/README.md) | Three-screen `StackView` app (Splash / Home / Info), seven-component Audio Player screen, `MediaPlayer` + `AudioOutput` playback, `FileDialog`, radio stream dialog, seek bar, volume, metadata and playlist navigation | Qt Quick, Qt Quick Controls, Qt Quick Layouts, Qt Quick Dialogs, Qt Multimedia |
| **Weather App** | [`Weather_App/`](Weather_App/README.md) | Live REST API via pure-QML `XMLHttpRequest`, two-step geocoding + forecast requests, `JSON.parse()`, loading/error/retry states and a 5-day `ListModel` forecast | Qt Quick, Qt Quick Controls, Qt Quick Layouts |
| **Wireless Control** | [`Wireless_Control/`](Wireless_Control/README.md) | App-shell `StackView` with composed screen/region files (`Splash`, `HomeScreen`, `WifiScreen`, `BluetoothScreen`, `AboutScreen`, `Header`, `Scan_Button`, `Wifi_Button`, `Bluetooth_Button`), a C++ `WifiManager` backend using Qt DBus and a simulated `BluetoothManager` backend | Qt Quick, Qt Quick Controls, Qt DBus, C++ |

## Project READMEs

- [To-Do List](To_Do_List/README.md)
- [Calculator — Gemy Calculator](Calculator/README.md)
- [Gallery App](Gallery_APP/README.md)
- [Media Player](Media_Player/README.md)
- [Weather App](Weather_App/README.md)
- [Wireless Control](Wireless_Control/README.md)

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
| To-Do List | `Projects/To_Do_List` | `appToDoList` |
| Calculator | `Projects/Calculator` | `appCalculator` |
| Gallery App | `Projects/Gallery_APP` | `appGallery_APP` |
| Media Player | `Projects/Media_Player` | `appMediaPlayer` |
| Weather App | `Projects/Weather_App` | `appWeatherApp` |
| Wireless Control | `Projects/Wireless_Control` | `appWireless_Control` |

See each project's README for requirements, structure and implementation details.
