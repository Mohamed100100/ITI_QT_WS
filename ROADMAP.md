# Roadmap — Qt 6 Revision Repo

This is the full plan for the revision half of this repository: **26 chapters**, **228 points**, ordered as **frontend → backend → communication**.

It is built from two references:

- [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8) — all 62 lectures
- [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — all content folders

## How to read this

- Chapters are numbered `00`–`25` and map to folders at the repo root.
- Each point is one teachable topic, numbered from `0`.
- **✅ written** — the chapter folder exists and the points are covered.
- **🔜 planned** — the chapter is not written yet; no link is provided.

## Progress at a glance

| Part | Chapters | Focus | Status |
|---|---|---|---|
| A — Foundations | 00–03 | What Qt is, setup, architecture, first project | ✅ 4 / 4 |
| B — Frontend | 04–16 | QML and Qt Quick | 🔜 0 / 13 |
| C — Backend | 17–23 | C++ and Qt Core, threads, network, SQL, i18n, media, build | 🔜 0 / 7 |
| D — Communication | 24 | C++ ↔ QML bridge | 🔜 0 / 1 |
| E — Practice | 25 | Consolidation projects | 🔜 0 / 1 |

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

# Part B — Frontend (QML)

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

## 05 — QML Syntax and Data Types 🔜

0. Declarative syntax and imports
1. Objects, ids, properties
2. Basic data types
3. Value types
4. JavaScript and `var`
5. Custom types and enums
6. Property bindings
7. The `Qt` global object
8. Property change handlers
9. Grouped properties
10. Type conversion

## 06 — Visual Elements 🔜

0. Item as base container
1. Rectangle, radius, border, gradient
2. Text
3. Image
4. Image sources: working dir, qrc, absolute
5. Element hierarchy and parenting
6. Z-order, opacity, clipping
7. Shapes: PathRectangle and manual gradients
8. RectangularShadow and effects

## 07 — Events and Input 🔜

0. MouseArea basics
1. Click, press, release, double-click
2. Hover and accepted buttons
3. Drag
4. Keys and focus
5. Pointer handlers
6. Event propagation

## 08 — Positioning 🔜

0. X, Y, Z
1. Width, height, implicit sizes
2. Anchors
3. Anchor conflicts
4. Positioners: Column, Row, Grid, Flow
5. Spacing and layout direction
6. When not to use positioners

## 09 — Layouts 🔜

0. RowLayout, ColumnLayout, GridLayout
1. Fill width and fill height
2. Preferred, minimum, maximum sizes
3. Alignment and margins
4. Row, column, column span
5. Responsive resizing
6. Layouts vs anchors vs positioners

## 10 — Custom Components 🔜

0. Reusable .qml files
1. File name equals type name
2. The MButton example
3. Exposed properties
4. Exposed signals
5. Property alias
6. Default and required properties
7. QML modules in CMake

## 11 — Signals and Slots in QML 🔜

0. Built-in signals and handlers
1. Signal parameters
2. Property change signals
3. The Connections element
4. Declaring custom signals
5. Signal to method
6. Connect and disconnect
7. Qt 6 connection changes

## 12 — Qt Quick Controls 🔜

0. Controls vs plain Items
1. Label and Button
2. TextField and TextArea
3. CheckBox, Switch, RadioButton
4. Slider, RangeSlider, Dial
5. ComboBox
6. ProgressBar, BusyIndicator, ScrollBar
7. TabBar, SwipeView, PageIndicator
8. Styling controls
9. Building a custom control

## 13 — Model / View 🔜

0. Models: ListModel, arrays, C++
1. ListView, GridView, PathView
2. Delegates
3. Current index and current item
4. ListModel methods
5. ScrollBar and flickable
6. Sections, header, footer
7. Performance with large models

## 14 — Dialogs and Popups 🔜

0. Popup basics
1. Dialog and MessageDialog
2. File, Color, Font dialogs
3. Timer coordination
4. Modal popups
5. Custom popup styling

## 15 — Animation 🔜

0. Property, Number, Color animations
1. Easing curves
2. Behavior on
3. Sequential, Parallel, Pause
4. Transitions and states
5. Transform and rotation animations
6. Animations in delegates
7. Effects: neon border, ripple, progress, navbar, theme switch

## 16 — Navigation 🔜

0. StackView push, pop, replace
1. Page and its header/footer
2. Passing parameters
3. Navigating between QML files
4. Back-stack and Android back
5. SwipeView vs StackView

---

# Part C — Backend (C++)

## 17 — C++ Refresher and Project Design 🔜

0. Classes, headers, sources
1. Constructors, destructors, RAII
2. Inheritance and polymorphism
3. Const, references, smart pointers
4. Project folder structure
5. Class diagram
6. Sequence diagram
7. CMake project skeleton

## 18 — Threads 🔜

0. Why threads
1. The GUI thread
2. The event loop
3. QObject thread affinity
4. QThread and moveToThread
5. Worker object pattern
6. Connection types
7. Updating QML from threads
8. Common mistakes

## 19 — Network and REST 🔜

0. HTTP request and response
1. QNetworkAccessManager
2. GET, POST, PUT, DELETE
3. JSON parsing
4. REST API basics
5. Status codes and errors
6. Passing data to QML
7. Consuming a real API

## 20 — Storage and SQL 🔜

0. Settings for simple persistence
1. File I/O
2. SQLite and QSqlDatabase
3. QSqlQuery basics
4. Insert and select
5. Update and delete
6. Models: QSqlTableModel, QSqlQueryModel
7. Full CRUD application
8. Migrations

## 21 — Internationalization 🔜

0. i18n vs l10n
1. qsTr, tr, qsTranslate
2. CMake translation setup
3. TS files
4. Qt Linguist
5. lupdate and lrelease
6. QM loading
7. Runtime language switching
8. RTL considerations

## 22 — Multimedia 🔜

0. MediaPlayer, AudioOutput, VideoOutput
1. Local vs streamed media
2. Playlists and state
3. Radio and streaming
4. Camera and capture

## 23 — Build and Deployment 🔜

0. CMake targets
1. Debug vs Release
2. Static Qt build
3. Deployment tools
4. Resource embedding
5. QML module packaging
6. Deployment checklist

---

# Part D — Communication

## 24 — QML and C++ Communication 🔜

0. Meta-object system and moc
1. QObject and Q_OBJECT
2. QQmlApplicationEngine
3. QML context and setContextProperty
4. qmlRegisterType
5. qmlRegisterSingletonType
6. QML_ELEMENT, QML_SINGLETON, modules
7. Q_INVOKABLE and slots
8. Q_PROPERTY and notify
9. Signals from C++
10. C++ models in QML
11. Data types across the boundary
12. Architecture: where the bridge belongs
13. Best practices and pitfalls

---

# Part E — Practice

## 25 — Projects 🔜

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
| 5 | Rectangle & Gradient | 06 |
| 6 | Text | 06 |
| 7 | Label | 12 |
| 8 | Image | 06 |
| 9 | Button | 12 |
| 9.5 | Custom Buttons Showcase | 10 |
| 10 | MouseArea | 07 |
| 11 | Positioning: X, Y & Z | 08 |
| 12 | Positioning: Anchors | 08 |
| 13 | Column and Row | 08 |
| 14 | Mini Project 1 | 25 |
| 15 | Customizing BusyIndicator | 12 |
| 16 | Customizing CheckBox | 12 |
| 17 | ListView, ListModel, Delegate | 13 |
| 18 | TextField & Input | 12 |
| 19 | Registration Form (Part 1) | 25 |
| 20 | Registration Form (Part 2) | 25 |
| 21 | ContextProperty | 24 |
| 22 | qmlRegisterType | 24 |
| 23 | qmlRegisterSingletonType | 24 |
| 24 | QML_ELEMENT, QML_SINGLETON & Modules | 24 |
| 25 | Project — Login Form UI | 25 |
| 26 | Layouts — RowLayout, ColumnLayout, GridLayout | 09 |
| 27 | Shapes — Manual Gradient & PathRectangle | 06 |
| 28 | Shapes — Continued | 06 |
| 29 | Project — Upload File Form | 25 |
| 30 | ApplicationWindow | 04 |
| 31 | Build Static Qt 6+ | 23 |
| 31.5 | More Explanation on Static Qt | 23 |
| 32 | Popup and Timer | 14 |
| 33 | Todo App (Part 1) | 25 |
| 34 | ListModel methods & ScrollBar | 13 |
| 35 | Todo App (Part 2) | 25 |
| 36 | Animations (Part 1) | 15 |
| 37 | Animations (Part 2) | 15 |
| 38 | Neon Border Animation | 15 |
| 39 | RectangularShadow | 06 |
| 40 | Tab Navbar Animation | 15 |
| 41 | BorderButton Animation | 15 |
| 42 | Circular Progress Animation | 15 |
| 43 | Ripple Effect Animation | 15 |
| 44 | StackView and Page | 16 |
| 45 | SaaS Dashboard (Part 1) | 25 |
| 46 | SaaS Dashboard (Part 2) | 25 |
| 47 | SaaS Dashboard (Part 3) | 25 |
| 48 | SaaS Dashboard (Part 4) | 25 |
| 49 | Customizing ComboBox | 12 |
| 50 | Getting Started with Qt SQL | 20 |
| 51 | Qt SQL: Fetch and Insert | 20 |
| 52 | Qt SQL: Update and Delete | 20 |
| 53 | Qt SQL: CRUD Project (Part 1) | 20 + 25 |
| 54 | Qt SQL: CRUD Project (Part 2) | 20 + 25 |
| 55 | Navigate between pages | 16 |
| 56 | Qt Network — Introduction | 19 |
| 57 | Qt Network — Passing to QML | 19 |
| 58 | Animated Theme Switch | 15 |
| 59 | Modal Popups | 14 |

# Appendix B — Repo folder coverage

| Reference folder | Chapter |
|---|---|
| `00.Qt_Framework` | 00 |
| `01.Qt_History` | 00 |
| `02.Qt6_QML` | 05 |
| `03.Qt6_InstallationLinux` | 01 |
| `04.Qt6_QML_HelloWorld` | 03, 04 |
| `05.SyntaxExamples/00.Shapes` | 05, 06 |
| `05.SyntaxExamples/01.QML_BasicDataTypes` | 05 |
| `05.SyntaxExamples/02.PropertyBindings` | 05 |
| `05.SyntaxExamples/03.QtGlobalObject` | 05 |
| `05.SyntaxExamples/04.propertyChangeHandlers` | 05 |
| `06.QML_BasicElements` | 06 |
| `07.QML_CustomElements` | 10 |
| `08.Signals_Slots` | 11 |
| `09.Positioners` | 08, 09 |
| `10.QuickControls` | 12 |
| `11.Dialog` | 14 |
| `12.ModelView` | 13 |
| `13.Animation` | 15 |
| `14.Network` | 02, 19 |
| `15.Storage` | 20 |
| `16.Cpp_QML_Communication` | 24 |
| `17.Translations_Localization` | 21 |
| `18.Qt_Threads` | 18 |
| `19.Media_Radio_Player` | 22 |
| `cppProject` | 17 |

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
