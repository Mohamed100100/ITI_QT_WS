# Roadmap — Qt 6 Revision Repo

This is the full plan for the revision half of this repository: **28 chapters**, **227 points**, ordered as **foundations → frontend → QML↔C++ communication → backend → practice**.

It is built from two references:

- [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8) — all 62 lectures
- [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — all content folders

## How to read this

- Chapters are numbered `00`–`27` and map to folders at the repo root.
- Each point is one teachable topic, numbered from `0`.
- **✅ written** — the chapter folder exists and the points are covered.
- **🔜 planned** — the chapter is not written yet; no link is provided.

## Progress at a glance

| Part | Chapters | Focus | Status |
|---|---|---|---|
| A — Foundations | 00–03 | What Qt is, setup, architecture, first project | ✅ 4 / 4 |
| B — Frontend and Communication | 04–20 | QML, Qt Quick, network, D-Bus and the QML↔C++ bridge | ✅ 11 / 17 |
| C — Backend | 21–26 | C++ and Qt Core, threads, SQL, i18n, media, build | 🔜 0 / 6 |
| D — Practice | 27 | Consolidation projects | 🔜 0 / 1 |

---

# Part A — Foundations

## 00 — Introduction to Qt ✅

[Open the chapter →](00.Qt_Introduction/README.md)

0. What a framework is
1. Definition of Qt
2. Libraries, tools, APIs
3. Cross-platform, performance, extensibility
4. Qt Essentials vs Add-ons
5. Essential modules
6. Qt Core in detail
7. QML vs Qt Widgets
8. Qt tools
9. History of Qt
10. Licensing
11. Qt 6 changes
12. Use cases and industries
13. How a Qt app runs

## 01 — Installation ✅

[Open the chapter →](01.Qt6_Installation/README.md)

0. System requirements
1. Choosing a Qt version
2. Online installer walkthrough
3. Components to select
4. Platform notes
5. Verifying the installation
6. Qt Creator tour
7. Troubleshooting and checklist

## 02 — Frontend and Backend ✅

[Open the chapter →](02.Frontend_Backend/README.md)

0. The big picture
1. What the frontend is
2. What is used in the frontend
3. Frontend responsibilities
4. What the backend is
5. What is used in the backend
6. Backend responsibilities
7. Frontend vs backend at a glance
8. Communication preview

## 03 — New Project ✅

[Open the chapter →](03.New_Project/README.md)

0. Wizard steps
1. Generated file list
2. `CMakeLists.txt` line by line
3. `main.cpp` line by line
4. Startup sequence
5. `Main.qml` line by line
6. How the three files connect
7. Build and run
8. First errors and fixes

---

# Part B — Frontend and Communication

## 04 — Window 🔜

0. Prerequisite: object tree and imports
1. What a Window is
2. Window vs ApplicationWindow vs Item
3. Minimal Window
4. The four essential properties
5. Appearance
6. Size limits
7. Position and centering
8. Window visibility states
9. Window flags
10. Modality
11. Signals and lifecycle
12. Multiple windows
13. ApplicationWindow extras
14. Common mistakes
15. Exercises

## 05 — QML Basic Elements ✅

[Open the chapter →](05.QML_Basic_Elements/README.md)

0. Window
1. Rectangle
2. Text
3. Data types
4. Property bindings
5. MouseArea
6. Qt global object
7. Property change handlers
8. Item as container
9. Image (3 ways to load an image)
10. Grouped properties

## 06 — QML More Elements ✅

[Open the chapter →](06.QML_More_Elements/README.md)

Dialogs:
0. `ColorDialog` — colour picker, `selectedColor`, `open()`, `onAccepted` / `onRejected`
1. `Messagedialog` — title/text/informative text, standard button flags, `onAccepted` / `onRejected`, `onButtonClicked(button, role)`

Transforms and animations:
2. Transforms — `rotation`, `scale`, `transformOrigin`, and the `transform` list (`Rotation`, `Scale`, `Translate`)
3. Animation — `NumberAnimation`, `RotationAnimation`, `PropertyAnimation`, `running`, `loops: Animation.Infinite`, `easing`
4. `Behavior` — implicit animation on property changes (`Behavior on x / y / color / scale`)
5. `ColorAnimation` — animating a colour property explicitly and chaining from the current colour

## 07 — QML Custom Elements ✅

[Open the chapter →](07.QML_CustomElements/README.md)

0. What a custom element is (a `.qml` file = a type)
1. File name = type name, scope and naming rules
2. The `MButton` example: root `Item` + `Rectangle` + `Text` + `MouseArea`
3. Public API: custom properties and `property alias`
4. Custom signals and `on<Signal>` handlers
5. Implicit sizing (`implicitWidth` / `implicitHeight`) and reuse
6. CMake `QML_FILES` and QML module registration

## 08 — Positioners, Layouts and Model/View ✅

[Open the chapter →](08.Positioners_Layouts_ModelView/README.md)

0. Positioners: `Row`, `Column`, `Grid`, `Flow` (arrange fixed-size children)
1. Layouts: `RowLayout`, `ColumnLayout`, `GridLayout` (`Layout.*` resizing)
2. Model/View: `ListView`, `GridView`, `TableView`, `Repeater`
3. Models, roles, delegates, scrolling and recycling
4. The difference and when to use each approach

## 09 — Qt Quick Controls ✅

[Open the chapter →](09.QuickControls/README.md)

0. `Button` — push button, variants, checkable, `RoundButton`
1. `BusyIndicator` — spinner for unknown-duration work
2. `CheckBox` — independent, exclusive (`ButtonGroup`), tristate
3. `ComboBox` — array / `ListModel` models, custom delegate, editable mode
4. `Dial` / knob — rotary value control, `wrap`, custom styling
5. `SwipeView` + `PageIndicator` — swipeable pages and dots
6. `ProgressBar` — determinate and indeterminate progress
7. `RangeSlider` — two-handle min/max range selector
8. `Flickable` + `ScrollBar` — scrolling content larger than the viewport
9. `Slider` — single-value slider, horizontal/vertical, `live`
10. `Switch` — sliding on/off toggle
11. `TabBar` + `StackView` + `Page` — tabs and push/pop page navigation

## 10 — Navigation Between Pages ✅

[Open the chapter →](10.Navigation_Between_Pages/README.md)

0. `StackView` — push, pop, replace and history
1. `SwipeView` — swipeable pages and `PageIndicator`
2. `TabBar` + `StackLayout` — persistent tabs that keep state
3. `Loader` — lazy page loading, swapping and unloading
4. Multiple `Window`s — declarative, dynamic and modal windows
5. Navigation controller — route names, guards and history

## 11 — Resizing and Responsive Layouts ✅

[Open the chapter →](11.Resizing_and_Responsive_Layouts/README.md)

0. `Window` resizing — initial size, min/max constraints, visibility
1. Anchors and parent sizing — fill, opposite edges, `centerIn`
2. Layouts — `Layout.fillWidth`/`fillHeight`, preferred, stretch factors
3. Fixed vs flexible sizing — fixed panels, capped content, eliding/wrapping text
4. Responsive breakpoints — compact/medium/wide, grid columns, `Flow`
5. Reusable auto-sizing components — `implicitWidth`/`implicitHeight`, flexible cards

## 12 — QML Code Organization ✅

[Open the chapter →](12.QML_Code_Organization/README.md)

0. Screen decomposition — full view → header/body/bottom bar → screen, app shell
1. Files, folders and naming — `screens/` vs `components/`, PascalCase, unique base names, `QML_FILES`
2. Component API — `id: root`, defaults, aliases, `readonly` derived values, signals, functions
3. Data flow and composition — state in the screen, props down, signals up, independent siblings
4. Theme and style system — `Theme.qml` singleton, semantic tokens, `QT_QML_SINGLETON_TYPE`
5. Refactoring and shared components — extracting repeated UI, when to split, reuse
6. Multi-screen app structure — screen inventory (splash, home, info, ...), overlays vs screens, per-screen structure, Audio Player screenshot split into components, `StackView` shell

## 13 — QML and C++ Communication ✅

[Open the chapter →](13.QML_CPP_Communication/README.md)

0. Signals and slots — QML built-in/custom signals, `Connections`, C++ `QObject::connect`
1. Context properties and `Q_INVOKABLE` — `setContextProperty`, invokable methods, public slots, C++ signals to QML
2. `Q_PROPERTY` and bindings — `READ`/`WRITE`/`NOTIFY`, guarded setters, computed properties
3. QML types and singletons — `QML_ELEMENT`, `QML_SINGLETON`, QML modules, `qt_add_qml_module`
4. Task Manager app — end-to-end `Q_PROPERTY` + `Q_INVOKABLE` + signals + `QVariantList` model

## 14 — Network and REST ✅

[Open the chapter →](14.Network/README.md)

0. Frontend, backend and the API bridge
1. `XMLHttpRequest` lifecycle — `open`, `send`, `readyState`, `onreadystatechange`
2. HTTP request and response — GET/POST/PUT/DELETE, headers, body, status codes
3. JSON parsing — objects vs arrays, `JSON.parse` / `JSON.stringify`
4. REST API basics — resources, endpoints, communication flow
5. Errors and loading states — status codes, network failure, JSON errors
6. Passing data to QML — `ListModel.append`, `ListView` delegate
7. Consuming a real API — `https://dummyjson.com/users` pure-QML app (+ C++ `QNetworkAccessManager` alternative)

## 15 — D-Bus and System Services ✅

[Open the chapter →](15.DBus/README.md)

0. What D-Bus is — IPC message bus, services, object paths, interfaces, methods
1. System bus vs session bus
2. System services — NetworkManager, BlueZ, UPower, UDisks2
3. Examples of bus usage — Wi-Fi GUI, Bluetooth manager, notifications
4. Why D-Bus is used — central control, security, safety, simplicity
5. Using D-Bus in Qt — `QDBusConnection`, `QDBusInterface`, method calls
6. Practical examples — Wi-Fi via NetworkManager, desktop notifications
7. Wireless Control case study — `WifiManager` over NetworkManager system bus; Bluetooth backend simulated/BlueZ path

## 16 — Forms and Input Controls 🔜

0. Controls vs plain Items
1. `TextField` and `TextArea`
2. Input validation and input masks
3. `RadioButton` and exclusive groups
4. `Label` with rich text and eliding
5. Form layouts with layouts and validation
6. Customizing controls and styles

## 17 — Model / View 🔜

0. Models: ListModel, arrays, C++
1. ListView, GridView, PathView
2. Delegates
3. Current index and current item
4. ListModel methods
5. ScrollBar and flickable
6. Sections, header, footer
7. Performance with large models

## 18 — Dialogs and Popups 🔜

0. Popup basics
1. Dialog and MessageDialog
2. File, Color, Font dialogs
3. Timer coordination
4. Modal popups
5. Custom popup styling

## 19 — Animation 🔜

0. Property, Number, Color animations
1. Easing curves
2. Behavior on
3. Sequential, Parallel, Pause
4. Transitions and states
5. Transform and rotation animations
6. Animations in delegates
7. Effects: neon border, ripple, progress, navbar, theme switch

## 20 — Positioning, Anchors and Implicit Sizing 🔜

0. X, Y, Z
1. Width, height, implicit sizes
2. Anchors
3. Anchor conflicts
4. Spacing and layout direction
5. Implicit sizing for reusable components

---

# Part C — Backend (C++)

## 21 — C++ Refresher and Project Design 🔜

0. Classes, headers, sources
1. Constructors, destructors, RAII
2. Inheritance and polymorphism
3. Const, references, smart pointers
4. Project folder structure
5. Class diagram
6. Sequence diagram
7. CMake project skeleton

## 22 — Threads 🔜

0. Why threads
1. The GUI thread
2. The event loop
3. QObject thread affinity
4. QThread and moveToThread
5. Worker object pattern
6. Connection types
7. Updating QML from threads
8. Common mistakes

## 23 — Storage and SQL 🔜

0. Settings for simple persistence
1. File I/O
2. SQLite and QSqlDatabase
3. QSqlQuery basics
4. Insert and select
5. Update and delete
6. Models: QSqlTableModel, QSqlQueryModel
7. Full CRUD application
8. Migrations

## 24 — Internationalization 🔜

0. i18n vs l10n
1. qsTr, tr, qsTranslate
2. CMake translation setup
3. TS files
4. Qt Linguist
5. lupdate and lrelease
6. QM loading
7. Runtime language switching
8. RTL considerations

## 25 — Multimedia 🔜

0. MediaPlayer, AudioOutput, VideoOutput
1. Local vs streamed media
2. Playlists and state
3. Radio and streaming
4. Camera and capture

## 26 — Build and Deployment 🔜

0. CMake targets
1. Debug vs Release
2. Static Qt build
3. Deployment tools
4. Resource embedding
5. QML module packaging
6. Deployment checklist

---

# Part D — Practice

## 27 — Projects 🔜

0. Mini Project 1
1. Registration form
2. Login form UI
3. Upload file form
4. Todo app
5. SaaS dashboard
6. SQL CRUD project
7. Your own frontend + backend + bridge

---

# Appendix A — Playlist coverage (62 / 62)

Every lecture from the playlist is assigned to a chapter.

| # | Lecture | Chapter |
|---|---|---|
| 1 | Course Structure & Outline | 00 |
| 2 | Installing Qt Creator | 01 |
| 3 | Creating a project | 03 |
| 4A | Window Component (Part 1) | 04 |
| 4B | Window Component (Part 2) | 04 |
| 5 | Rectangle & Gradient | 07 |
| 6 | Text | 07 |
| 7 | Label | 09 |
| 8 | Image | 07 |
| 9 | Button | 09 |
| 9.5 | Custom Buttons Showcase | 07 |
| 10 | MouseArea | 08 |
| 11 | Positioning: X, Y & Z | 05, 08 |
| 12 | Positioning: Anchors | 11 |
| 13 | Column and Row | 08, 11 |
| 14 | Mini Project 1 | 27 |
| 15 | Customizing BusyIndicator | 09 |
| 16 | Customizing CheckBox | 09 |
| 17 | ListView, ListModel, Delegate | 17 |
| 18 | TextField & Input | 16 |
| 19 | Registration Form (Part 1) | 27 |
| 20 | Registration Form (Part 2) | 27 |
| 21 | ContextProperty | 13 |
| 22 | qmlRegisterType | 13 |
| 23 | qmlRegisterSingletonType | 13 |
| 24 | QML_ELEMENT, QML_SINGLETON & Modules | 13 |
| 25 | Project — Login Form UI | 27 |
| 26 | Layouts — RowLayout, ColumnLayout, GridLayout | 08, 11 |
| 27 | Shapes — Manual Gradient & PathRectangle | 07 |
| 28 | Shapes — Continued | 07 |
| 29 | Project — Upload File Form | 27 |
| 30 | ApplicationWindow | 04 |
| 31 | Build Static Qt 6+ | 26 |
| 31.5 | More Explanation on Static Qt | 26 |
| 32 | Popup and Timer | 18 |
| 33 | Todo App (Part 1) | 27 |
| 34 | ListModel methods & ScrollBar | 17 |
| 35 | Todo App (Part 2) | 27 |
| 36 | Animations (Part 1) | 19 |
| 37 | Animations (Part 2) | 19 |
| 38 | Neon Border Animation | 19 |
| 39 | RectangularShadow | 07 |
| 40 | Tab Navbar Animation | 19 |
| 41 | BorderButton Animation | 19 |
| 42 | Circular Progress Animation | 19 |
| 43 | Ripple Effect Animation | 19 |
| 44 | StackView and Page | 10 |
| 45 | SaaS Dashboard (Part 1) | 27 |
| 46 | SaaS Dashboard (Part 2) | 27 |
| 47 | SaaS Dashboard (Part 3) | 27 |
| 48 | SaaS Dashboard (Part 4) | 27 |
| 49 | Customizing ComboBox | 09 |
| 50 | Getting Started with Qt SQL | 23 |
| 51 | Qt SQL: Fetch and Insert | 23 |
| 52 | Qt SQL: Update and Delete | 23 |
| 53 | Qt SQL: CRUD Project (Part 1) | 23 + 27 |
| 54 | Qt SQL: CRUD Project (Part 2) | 23 + 27 |
| 55 | Navigate between pages | 10 |
| 56 | Qt Network — Introduction | 14 |
| 57 | Qt Network — Passing to QML | 14 |
| 58 | Animated Theme Switch | 19 |
| 59 | Modal Popups | 18 |

# Appendix B — Repo folder coverage

| Reference folder | Chapter |
|---|---|
| `00.Qt_Framework` | 00 |
| `01.Qt_History` | 00 |
| `02.Qt6_QML` | 05 |
| `03.Qt6_InstallationLinux` | 01 |
| `04.Qt6_QML_HelloWorld` | 03, 04 |
| `05.SyntaxExamples/00.Shapes` | 05, 07 |
| `05.SyntaxExamples/01.QML_BasicDataTypes` | 05 |
| `05.SyntaxExamples/02.PropertyBindings` | 05 |
| `05.SyntaxExamples/03.QtGlobalObject` | 05 |
| `05.SyntaxExamples/04.propertyChangeHandlers` | 05 |
| `06.QML_BasicElements` | 07 |
| `07.QML_CustomElements` | 07 |
| `08.Signals_Slots` | 13 |
| `09.Positioners` | 08, 11 |
| `10.QuickControls` | 09 |
| `11.Dialog` | 18 |
| `12.ModelView` | 08, 17 |
| `13.Animation` | 19 |
| `14.Network` | 02, 14 |
| `15.Storage` | 23 |
| `16.Cpp_QML_Communication` | 13 |
| `17.Translations_Localization` | 24 |
| `18.Qt_Threads` | 22 |
| `19.Media_Radio_Player` | 25 |
| `cppProject` | 21 |

# Appendix C — Not covered by either reference

These need separate sources (Qt documentation or dedicated material):

- Qt Widgets in practice
- Unit testing with Qt Test
- QML performance and profiling
- Accessibility
- Qt Design Studio
- Git and CMake fundamentals
- Installer packaging (Qt Installer Framework)
- Security: network and SQL injection

---

# Standalone topics (outside the 28 chapters)

Written explainers that cut across chapters rather than belonging to one:

| Index | Topic | Covers | Related chapters |
|---|---|---|---|
| 04 | [04.Qml_Build_Pipeline_and_Runtime](04.Qml_Build_Pipeline_and_Runtime/README.md) | Build-time tools (moc, qmlcachegen/qmlsc, qmltc, rcc, compiler, linker) and what the QML Engine + V4 VM do at runtime — with diagrams | 03, 13, 26 |
