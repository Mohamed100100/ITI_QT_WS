# ITI_QT_WS

Qt 6 learning workspace: revision notes, practice sessions, and projects.

## Qt 6 revision

| Chapter | Topic |
|---|---|
| [00.Qt_Introduction](00.Qt_Introduction/README.md) | What Qt is, its history, modules, use cases, and ecosystem |
| [01.Qt6_Installation](01.Qt6_Installation/README.md) | Installing Qt 6, Qt Creator, and CMake/Ninja |
| [02.Frontend_Backend](02.Frontend_Backend/README.md) | Frontend (QML/Qt Quick) vs backend (C++/Qt) — concepts only; communication details come later |
| [03.New_Project](03.New_Project/README.md) | Creating a new Qt Quick project — `main.cpp` and `Main.qml` explained line by line |
| [04.Qml_Build_Pipeline_and_Runtime](04.Qml_Build_Pipeline_and_Runtime/README.md) | Build pipeline & runtime — how sources become one executable, and what the QML Engine + V4 do at runtime |
| [05.QML_Basic_Elements](05.QML_Basic_Elements/README.md) | QML basic elements — Window, Rectangle, Text, data types, property bindings, MouseArea, Qt global object, change handlers, Item, Image, grouped properties |
| [06.QML_More_Elements](06.QML_More_Elements/README.md) | QML more elements — two groups: dialogs (`ColorDialog`, `Messagedialog` with `QtQuick.Dialogs` / `QuickDialogs2`) and transforms & animations (`rotation`/`scale`/`transform`, `NumberAnimation`/`RotationAnimation`/`PropertyAnimation`, `Behavior`, `ColorAnimation`) |
| [07.QML_CustomElements](07.QML_CustomElements/README.md) | QML custom elements — writing reusable components like `MButton`: file name = type name, public properties, property aliases, custom signals, implicit sizing, `QML_FILES` |
| [08.Positioners_Layouts_ModelView](08.Positioners_Layouts_ModelView/README.md) | Positioners vs layouts vs Model/View — `Row`/`Column`/`Grid`/`Flow`, `RowLayout`/`ColumnLayout`/`GridLayout`, `ListView`/`GridView`/`TableView`/`Repeater`, and when to use each |
| [09.QuickControls](09.QuickControls/README.md) | Qt Quick Controls — `Button`, `BusyIndicator`, `CheckBox`, `ComboBox`, `Dial`, `SwipeView`/`PageIndicator`, `ProgressBar`, `RangeSlider`, `Flickable`/`ScrollBar`, `Slider`, `Switch`, `TabBar`/`StackView`/`Page` |
| [10.Navigation_Between_Pages](10.Navigation_Between_Pages/README.md) | Navigation between pages — `StackView` push/pop, `SwipeView`, `TabBar` + `StackLayout`, `Loader`, separate `Window`s, and a route-based navigation controller |
| [11.Resizing_and_Responsive_Layouts](11.Resizing_and_Responsive_Layouts/README.md) | Resizing and responsive layouts — window constraints, anchors, layouts (`Layout.fill*`, preferred/max/stretch), fixed vs flexible sizing, breakpoints, reusable auto-sizing components |
| [12.QML_Code_Organization](12.QML_Code_Organization/README.md) | QML code organization and design structure — screen inventory and per-screen structure (Audio Player case study), screen decomposition (header/body/bottom bar), files/folders/naming, component API, data flow and composition, theme singleton, refactoring shared components |
| [13.QML_CPP_Communication](13.QML_CPP_Communication/README.md) | QML ↔ C++ communication — signals and slots (QML handlers, `Connections`, custom signals, C++ `QObject::connect`), context properties and `Q_INVOKABLE`, `Q_PROPERTY` + bindings, `QML_ELEMENT` / `QML_SINGLETON` modules, Task Manager app |
| [14.Network](14.Network/README.md) | Network and REST — frontend/backend/API bridge, JSON objects and arrays, HTTP requests/responses and methods, REST basics, status codes, pure-QML `XMLHttpRequest` + `JSON.parse()` + `ListModel`/`ListView` consuming `dummyjson.com/users`, and C++ `QNetworkAccessManager` alternative |

## Study notes

Supplementary session notes are indexed in [Study](Study/README.md):

- [Understanding DBus in Linux](Study/session3/DBUS.md) — **new point:** D-Bus, system/session buses and `QtDBus`; directly supports the [Wireless Control](Projects/Wireless_Control/README.md) app's NetworkManager backend.
- [HTTP, API and QML integration](Study/session4/HTTP_API.md) — supports the [Network and REST](14.Network/README.md) part.
- [Qt QML ListModel and view types](Study/session4/ListModel_Views.md) — supports [Model/View](08.Positioners_Layouts_ModelView/README.md).

## Roadmap

The full plan — 27 chapters, 220 points — is in [ROADMAP.md](ROADMAP.md).

| Part | Chapters | Focus |
|---|---|---|
| A — Foundations | 00–03 | What Qt is, setup, architecture, first project ✅ |
| B — Frontend and Communication | 04–19 | QML, Qt Quick, network and the QML↔C++ bridge |
| C — Backend | 20–25 | C++ and Qt Core, threads, SQL, i18n, media, build |
| D — Practice | 26 | Consolidation projects |

## Projects

- [Projects](Projects/README.md) — complete Qt Quick applications: [To-Do List](Projects/To_Do_List/README.md), [Calculator](Projects/Calculator/README.md), [Gallery App](Projects/Gallery_APP/README.md), [Media Player](Projects/Media_Player/README.md), [Weather App](Projects/Weather_App/README.md), and [Wireless Control](Projects/Wireless_Control/README.md)

## References

- [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8)
- [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML)
