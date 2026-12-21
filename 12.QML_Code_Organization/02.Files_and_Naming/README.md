# 02 — Files, Folders and Naming

> **Goal:** organize QML files into predictable folders, name them so the type name and role are obvious, and register nested files correctly in CMake.

**The one-sentence version:**

> A QML file name is its type name, so use PascalCase, give every file a unique base name, keep screens in `screens/` and shared pieces in `components/`, and list every file (including nested paths) in `QML_FILES`.

This topic is part of [chapter 12 — QML Code Organization and Design Structure](../README.md).

---

## Table of contents

1. [What it is](#1-what-it-is)
2. [Key properties and API](#2-key-properties-and-api)
3. [Signals, methods and handlers](#3-signals-methods-and-handlers)
4. [How the example is built](#4-how-the-example-is-built)
5. [Example in this folder](#5-example-in-this-folder)
6. [Line by line](#6-line-by-line)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)
9. [Quick Q&A](#9-quick-qa)

---

## 1. What it is

Once a project has more than a handful of QML files, the question shifts from *"how do I write this component?"* to *"where does this file go and what should it be called?"*. QML answers part of that question for you: **the file name is the type name used in QML code**. `HomeScreen.qml` becomes the type `HomeScreen`. That makes naming a public API decision, not a cosmetic one.

### A conventional folder layout

```text
example/
├── Main.qml                 ← app shell: Window + StackView, only file that navigates
├── screens/
│   ├── HomeScreen.qml       ← one file per screen (page the user navigates to)
│   └── SettingsScreen.qml
└── components/
    ├── AppHeader.qml        ← reusable pieces used by more than one screen
    ├── InfoCard.qml
    └── PrimaryButton.qml
```

Small examples in earlier chapters put every QML file next to `Main.qml`. That is fine for two or three files. As soon as you have multiple screens, separate **screens** (pages) from **components** (reusable pieces):

| Folder | Contains | Rule of thumb |
|---|---|---|
| root (`example/`) | `Main.qml` and app-shell files | `Main.qml` is the entry point loaded by `main.cpp` |
| `screens/` | One file per navigable page, named `<Name>Screen.qml` | A screen may import `components/`; it never imports another screen |
| `components/` | Reusable UI pieces shared by screens | Components never import screens or `Main.qml` |
| (optional) `dialogs/`, `models/`, `assets/` | Other clearly named groups | Create a folder only when there are several related files |

### When a screen has many parts: folders at every level

For a small screen, one file per screen in `screens/` is enough. When a screen grows, it can become its own folder, and each region inside it can become a folder too — recursively, according to complexity. The one rule that never changes: **each folder has one combining QML file that collects the files inside it, and its parent uses only that entry file**:

```text
screens/
└── dashboard/                          ← screen folder
    ├── DashboardScreen.qml             ← ONE composer used by Main.qml / StackView
    ├── header/
    │   ├── Header.qml                  ← ONE composer used by DashboardScreen.qml
    │   ├── HeaderTitle.qml
    │   ├── HeaderSearch.qml
    │   └── HeaderActions.qml
    ├── body/
    │   ├── DashboardBody.qml           ← ONE composer used by DashboardScreen.qml
    │   ├── SummaryCards/
    │   │   ├── SummaryCards.qml        ← ONE composer used by DashboardBody.qml
    │   │   └── SummaryCard.qml
    │   └── RecentList.qml
    └── bottomBar/
        ├── BottomBar.qml               ← ONE composer used by DashboardScreen.qml
        └── StatusText.qml
```

- **Parent sees one type per folder:** `DashboardScreen.qml` instantiates `Header`, `DashboardBody`, `BottomBar`; it does not need to know how many files are inside each folder.
- **Imports for preview follow the tree:** the screen imports its region folders (`import "header"`, `import "body"`, `import "bottomBar"`) and each region composer imports the folders it uses (`import "."` or a relative sub-folder); in the CMake module all listed types resolve by base name.
- **Every nested file at every depth goes in `QML_FILES`** with its relative path (e.g. `screens/dashboard/header/HeaderTitle.qml`), and all base names must remain unique across the module.
- **No extra folder layers if the region is simple:** this chapter's `example/` keeps `screens/HomeScreen.qml` flat because one file is enough; promote a file to a folder only when it has several parts of its own.

### Naming rules that come from QML itself

| Thing | Convention | Example | Why |
|---|---|---|---|
| QML file / type | **PascalCase**, starts uppercase | `HomeScreen.qml`, `InfoCard.qml` | The file name becomes a QML type; type names start uppercase and are used as `InfoCard { ... }` |
| QML file uniqueness | **Base names must be globally unique** in a QML module | one `AppHeader.qml` only | The generated module `qmldir` registers files by base name — `AppHeader 1.0 components/AppHeader.qml` — so two `AppHeader.qml` files in different folders collide |
| Screen files | suffix `Screen` | `HomeScreen.qml`, `SettingsScreen.qml` | Role is obvious in the tree and in `CMakeLists.txt`; avoids clashing with a component of the same concept |
| `id` | **camelCase**, descriptive | `root`, `headerRow`, `statusLabel` | Ids are local scope identifiers; `root` is the conventional id for a component's root item |
| Properties | camelCase noun/adjective | `title`, `statusText`, `refreshCount`, `isBusy` | Matches Qt/QML style and JS property naming |
| Signals | camelCase, **past tense / event** | `openSettings()`, `back()`, `refreshClicked()` | A signal reports something that happened or an action requested |
| Handlers | `on` + capitalized signal name | `onOpenSettings`, `onBack`, `onClicked` | Automatic in QML |
| Functions | camelCase **verb** | `reset()`, `formatPrice()` | Commands do things |
| Boolean properties | `is`/`has` or a clear adjective | `isScanning`, `active`, `canDecrement` | Reads naturally in bindings: `enabled: !isScanning` |

### Imports: directory vs module

In this example the files live in sub-folders:

- `Main.qml` uses `import "screens"` to see `HomeScreen` and `SettingsScreen`.
- `screens/HomeScreen.qml` and `screens/SettingsScreen.qml` use `import "../components"` to see `AppHeader`, `InfoCard`, `PrimaryButton`.
- Relative imports are **directory imports**: QML looks for `.qml` files in that folder (and its `qmldir` if any). They make source-tree previews with `qml Main.qml` work.

In the CMake build, `qt_add_qml_module(... QML_FILES Main.qml screens/HomeScreen.qml ... )` registers every listed file in the module's generated `qmldir` **by its base name**:

```text
module FilesAndNamingExample
Main 1.0 Main.qml
HomeScreen 1.0 screens/HomeScreen.qml
SettingsScreen 1.0 screens/SettingsScreen.qml
AppHeader 1.0 components/AppHeader.qml
InfoCard 1.0 components/InfoCard.qml
PrimaryButton 1.0 components/PrimaryButton.qml
```

Because all types are in the same QML module as `Main.qml`, they are visible without extra imports in the built app — but the relative imports are harmless there and keep `qml Main.qml` previews working. The critical CMake point: **every nested file must be listed in `QML_FILES`** (with its relative path). A missing entry is invisible as long as you preview from source, then fails at runtime in the built app with `Type ... is not a type`.

### The naming checklist

1. Could someone guess what `InfoCard.qml` is from its name alone? If not, rename.
2. Is the base name unique across the whole project? Check for collisions like `Header.qml` in two folders.
3. Does a screen file end in `Screen`? Does a shared component live in `components/`?
4. Does every file in a sub-folder appear in `QML_FILES` in `CMakeLists.txt`?
5. Is `Main.qml` still the only file that knows about navigation and the app shell?

---

## 2. Key properties and API

### Files, types and folders in this example

| File | QML type | Folder role | Public API |
|---|---|---|---|
| `Main.qml` | `Main` | App shell | — (window + `StackView`) |
| `screens/HomeScreen.qml` | `HomeScreen` | Screen | `signal openSettings()` |
| `screens/SettingsScreen.qml` | `SettingsScreen` | Screen | `signal back()` |
| `components/AppHeader.qml` | `AppHeader` | Shared component | `property string title`, `property string subtitle` |
| `components/InfoCard.qml` | `InfoCard` | Shared component | `property string title/body`, `property color accent` |
| `components/PrimaryButton.qml` | `PrimaryButton` | Shared component | inherits `Button` API (`text`, `enabled`, `clicked`, ...) |

### CMake registration and imports

| Mechanism | Where | Effect |
|---|---|---|
| `QML_FILES` list | `CMakeLists.txt` | Embeds and registers every file (including `screens/...` and `components/...`) in the module `FilesAndNamingExample` |
| `URI FilesAndNamingExample` | `CMakeLists.txt` | Must match `engine.loadFromModule("FilesAndNamingExample", "Main")` |
| `import "screens"` | `Main.qml` | Directory import so `qml Main.qml` finds the screen types |
| `import "../components"` | `screens/*.qml` | Directory import so screens find shared components during preview |
| generated `qmldir` | build output | Registers each file by its **base name**; hence base names must be unique |

### Naming conventions applied

| Kind | Rule | Example in this example |
|---|---|---|
| Files | PascalCase, role suffix for screens | `HomeScreen.qml`, `SettingsScreen.qml`, `InfoCard.qml` |
| Ids | camelCase | `root`, `stack`, `settingsComponent` |
| Public signals | camelCase verb/event | `openSettings()`, `back()` |
| Properties | camelCase | `title`, `subtitle`, `body`, `accent` |
| Signal handlers | `on...` | `onOpenSettings`, `onBack` |

---

## 3. Signals, methods and handlers

Navigation is deliberately kept out of the screens: screens emit signals, and `Main.qml` (the shell) performs the `StackView` transition.

```qml
// screens/HomeScreen.qml
signal openSettings()
PrimaryButton {
    text: "Open Settings →"
    onClicked: root.openSettings()
}

// Main.qml
StackView {
    id: stack
    initialItem: HomeScreen {
        onOpenSettings: stack.push(settingsComponent)
    }
}
Component {
    id: settingsComponent
    SettingsScreen { onBack: stack.pop() }
}
```

**Why not call `stack.push(...)` directly from the screen?** Because `HomeScreen` would then depend on `Main.qml`'s `StackView` id, which is out of its scope (`pragma ComponentBehavior: Bound` would be needed for components to even reference it) and impossible to reuse in another shell. The screen only declares *navigation intent*; the shell owns *how navigation happens* (push/pop, tabs, replace, guarded routes — chapter 10).

`Main.qml` uses `pragma ComponentBehavior: Bound` because the inline `Component` below it references the outer `stack` id. With bound behavior, nested components (like the `Component { SettingsScreen { onBack: stack.pop() } }`) are allowed to access ids from the enclosing file.

---

## 4. How the example is built

### Project structure

```text
02.Files_and_Naming/
├── README.md
└── example/
    ├── CMakeLists.txt
    ├── main.cpp
    ├── Main.qml                    # Window + StackView (app shell)
    ├── screens/
    │   ├── HomeScreen.qml          # screen 1: info cards + Open Settings
    │   └── SettingsScreen.qml      # screen 2: info cards + Back
    └── components/
        ├── AppHeader.qml           # shared header
        ├── InfoCard.qml            # shared info card (content-sized)
        └── PrimaryButton.qml       # shared styled Button
```

### Navigation diagram

```text
Window (Main.qml)
└── StackView (id: stack)
    ├── initialItem: HomeScreen        --openSettings()--> stack.push(settingsComponent)
    └── [pushed]     SettingsScreen    --back()----------> stack.pop()
```

### Why this structure demonstrates the conventions

- `screens/` vs `components/`: the two screens are pages; the three components are shared by both screens.
- Base names are unique: there is only one `AppHeader.qml`, one `InfoCard.qml`, one `PrimaryButton.qml`.
- Both screens are named `<Name>Screen.qml` so the role is visible.
- `Main.qml` contains zero visual layout of its own — only the `Window` and the `StackView` shell.
- `CMakeLists.txt` lists the nested paths explicitly, which is what embeds them in the built executable.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : files, folders and naming.
// Goal  : show a small, conventional source layout:
//
//   example/
//   ├── Main.qml                     ← window + StackView (app shell)
//   ├── screens/
//   │   ├── HomeScreen.qml           ← one folder per screen, file = screen name
//   │   └── SettingsScreen.qml
//   └── components/
//       ├── AppHeader.qml            ← shared pieces used by more than one screen
//       ├── InfoCard.qml
//       └── PrimaryButton.qml
//
// Main.qml is the only file that knows about navigation (the StackView).
// Screens ask for navigation through signals; they never push/pop directly.
// ============================================================================

// Bound component behavior: lets the inline Component below reference the
// Main.qml ids (stack) cleanly (Qt 6 best practice, keeps qmllint quiet).
pragma ComponentBehavior: Bound

// QtQuick: Window.
import QtQuick

// QtQuick.Controls: StackView.
import QtQuick.Controls

// Directory import of screens/: makes HomeScreen and SettingsScreen visible
// when previewing with `qml Main.qml`. In the CMake build the files are also
// registered in the QML module, so the types resolve there too.
import "screens"

// Root OS window.
Window {
    id: root

    width: 920
    height: 620
    minimumWidth: 620
    minimumHeight: 480
    visible: true
    title: qsTr("12.02 — Files, Folders and Naming")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Navigation shell
    // ------------------------------------------------------------------------
    StackView {
        id: stack
        anchors.fill: parent

        // Initial screen: Home. It reports navigation intent via a signal.
        initialItem: HomeScreen {
            onOpenSettings: stack.push(settingsComponent)
        }
    }

    // The Settings screen is a Component so it is created only when pushed.
    Component {
        id: settingsComponent

        SettingsScreen {
            onBack: stack.pop()
        }
    }
}
```

### `screens/HomeScreen.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / screens/HomeScreen.qml
// ----------------------------------------------------------------------------
// A SCREEN file lives in screens/ and is named after the screen.
//
// It composes shared components from ../components/ (imported below) and
// exposes a signal for navigation intent. It does NOT know about StackView.
// ============================================================================

// QtQuick: Rectangle, Item, anchors.
import QtQuick

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Relative directory import: find AppHeader, InfoCard, PrimaryButton.
// In the CMake module the types are also registered globally; the directory
// import keeps `qml Main.qml` previews working from the source tree.
import "../components"

// Root rectangle of the Home screen.
Rectangle {
    id: root

    color: "#12141c"

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal openSettings()

    // ------------------------------------------------------------------------
    // Layout: header + body + action
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Shared header component (components/AppHeader.qml).
        AppHeader {
            Layout.fillWidth: true
            title: "Home"
            subtitle: "screens/HomeScreen.qml — built from components/"
        }

        // Body
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 24
            spacing: 16

            InfoCard {
                Layout.fillWidth: true
                title: "One folder per screen"
                body: "screens/ holds the screens. Each screen file is named <Name>Screen.qml so its role is obvious in the project tree and in CMakeLists.txt."
                accent: "#7aa2f7"
            }

            InfoCard {
                Layout.fillWidth: true
                title: "components/ for pieces shared by screens"
                body: "AppHeader, InfoCard and PrimaryButton live in components/ because more than one screen uses them. A piece used by only one screen can start next to that screen and move to components/ when it is reused."
                accent: "#5fd39a"
            }

            InfoCard {
                Layout.fillWidth: true
                title: "File name = QML type name"
                body: "Every QML file in the module is registered by its base name. Names must be unique across folders (there cannot be two AppHeader.qml files), and they should be PascalCase."
                accent: "#e79ac4"
            }

            // Spacer pushes the action button to the bottom-right.
            Item { Layout.fillHeight: true }

            PrimaryButton {
                Layout.alignment: Qt.AlignRight
                text: "Open Settings →"
                onClicked: root.openSettings()
            }
        }
    }
}
```

### `screens/SettingsScreen.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / screens/SettingsScreen.qml
// ----------------------------------------------------------------------------
// A second screen in the same screens/ folder. It reuses the same shared
// components (AppHeader, InfoCard, PrimaryButton) but has its own content and
// its own navigation signal (back).
// ============================================================================

// QtQuick: Rectangle, Item, anchors.
import QtQuick

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Shared components from ../components/.
import "../components"

// Root rectangle of the Settings screen.
Rectangle {
    id: root

    color: "#12141c"

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal back()

    // ------------------------------------------------------------------------
    // Layout
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AppHeader {
            Layout.fillWidth: true
            title: "Settings"
            subtitle: "screens/SettingsScreen.qml — same shared components"
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 24
            spacing: 16

            InfoCard {
                Layout.fillWidth: true
                title: "Why screens/ and components/ are separate"
                body: "A screen is a page the user navigates to; a component is a reusable piece. Keeping them in separate folders makes ownership clear and prevents a screen from turning into a folder of unrelated widgets."
                accent: "#7aa2f7"
            }

            InfoCard {
                Layout.fillWidth: true
                title: "List every file in QML_FILES"
                body: "CMake can only embed files that are listed in qt_add_qml_module(... QML_FILES ...). Forgetting a nested file (like components/InfoCard.qml) makes it available in `qml Main.qml` previews but missing from the compiled app."
                accent: "#e79ac4"
            }

            Item { Layout.fillHeight: true }

            // Back button on the left this time (same shared component).
            PrimaryButton {
                Layout.alignment: Qt.AlignLeft
                text: "← Back to Home"
                onClicked: root.back()
            }
        }
    }
}
```

### `components/AppHeader.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / components/AppHeader.qml
// ----------------------------------------------------------------------------
// Shared header used by every screen in the example.
// Public API: title, subtitle.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    implicitHeight: 76
    color: "#171a24"

    property string title: "Screen title"
    property string subtitle: "Screen subtitle"

    // Bottom divider line.
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: "#2f3547"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 24
        anchors.rightMargin: 24
        spacing: 14

        // Accent bar
        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 38
            radius: 4
            color: "#7aa2f7"
        }

        // Title + subtitle column
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 21
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                Layout.fillWidth: true
                text: root.subtitle
                color: "#9aa5ce"
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }
    }
}
```

### `components/InfoCard.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / components/InfoCard.qml
// ----------------------------------------------------------------------------
// Shared information card used by both screens.
// Public API: title, body, accent (all with defaults).
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    // Public API
    property string title: "Card title"
    property string body: "Card body"
    property color accent: "#7aa2f7"

    radius: 14
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    // Natural height comes from the content plus margins.
    implicitHeight: contentColumn.implicitHeight + 36

    // ------------------------------------------------------------------------
    // Content
    // ------------------------------------------------------------------------
    ColumnLayout {
        id: contentColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 18
        spacing: 6

        // Title row: accent dot + title
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: root.accent
            }

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
            }
        }

        // Body text
        Label {
            Layout.fillWidth: true
            text: root.body
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
```

### `components/PrimaryButton.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / components/PrimaryButton.qml
// ----------------------------------------------------------------------------
// Shared styled button used by both screens.
//
// The root is a Qt Quick Controls Button, so it already exposes the Button
// API (text, enabled, clicked, ...) — we only customize its look.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

Button {
    id: root

    // Fixed comfortable height; width comes from the text (Button computes it).
    implicitHeight: 44

    // ------------------------------------------------------------------------
    // Custom content item: white centered text
    // ------------------------------------------------------------------------
    contentItem: Label {
        text: root.text
        color: "white"
        font.pixelSize: 14
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // ------------------------------------------------------------------------
    // Custom background: rounded blue rectangle with hover/pressed states
    // ------------------------------------------------------------------------
    background: Rectangle {
        radius: 10
        color: root.down ? "#1d4ed8" : root.hovered ? "#3b82f6" : "#2563eb"
        border.color: "#60a5fa"
        border.width: 1
    }
}
```

---

## 6. Line by line

### `Main.qml`

- **`pragma ComponentBehavior: Bound`** — required so the inline `Component` below may reference the outer `stack` id cleanly (Qt 6 best practice; also keeps `qmllint` quiet).
- **`import "screens"`** — directory import for `HomeScreen` and `SettingsScreen` during `qml Main.qml` previews.
- **`Window`** — sets size, minimum size, dark background, title.
- **`StackView { id: stack; anchors.fill: parent; initialItem: HomeScreen { ... } }`** — the navigation shell. Its initial item is `HomeScreen`; `onOpenSettings` pushes the lazy `settingsComponent`.
- **`Component { id: settingsComponent; SettingsScreen { onBack: stack.pop() } }`** — the Settings screen is created only when first pushed, and its `back` signal pops the stack.

### `screens/HomeScreen.qml`

- **`import "../components"`** — resolves the shared components from the sibling `components/` folder in source previews.
- **`Rectangle { id: root; color: "#12141c" }`** — screen background.
- **`signal openSettings()`** — public navigation intent. The screen never touches the `StackView`.
- **`ColumnLayout { anchors.fill: parent; spacing: 0 }`** — header on top, body filling, action button at the bottom.
- **`AppHeader { title: "Home"; subtitle: "screens/HomeScreen.qml — built from components/" }`** — reuses the shared header with its own text.
- **Three `InfoCard`s** — explain the folder layout, the components folder, and the "file name = type name" rule; each uses a different `accent` color. The card's `implicitHeight` is computed from its content (`implicitHeight: contentColumn.implicitHeight + 36`).
- **`Item { Layout.fillHeight: true }`** — pushes the button to the bottom of the body.
- **`PrimaryButton { text: "Open Settings →"; onClicked: root.openSettings() }`** — aligned right with `Layout.alignment: Qt.AlignRight`, emits the screen's navigation signal.

### `screens/SettingsScreen.qml`

Same structure with two differences: it declares `signal back()` and its `PrimaryButton` is aligned left with the text `"← Back to Home"`. It also reuses `AppHeader` and `InfoCard`, demonstrating that the shared components are truly screen-agnostic.

### `components/AppHeader.qml`

- **`Rectangle { implicitHeight: 76 }`** — fixed-height header bar; `implicitHeight` lets the parent `ColumnLayout` size it without hard-coding.
- **`property string title: "Screen title"` / `property string subtitle: "Screen subtitle"`** — public text API with defaults.
- **`RowLayout`** — accent bar + a `ColumnLayout` with the two elided labels. All styling is private.

### `components/InfoCard.qml`

- **Public properties** `title`, `body`, `accent` with defaults.
- **`implicitHeight: contentColumn.implicitHeight + 36`** — content-sized card: the height follows the wrapped text plus top/bottom padding (the inner `ColumnLayout` is vertically centered with `anchors.margins: 18`, so 18 × 2 = 36).
- **Inner `ColumnLayout`** — title row (accent dot + bold title) and wrapped body label.

### `components/PrimaryButton.qml`

- **Root is `Button`** — so the component inherits the full `Button` API (`text`, `enabled`, `pressed`, `hovered`, `clicked`, ...) and only customizes `contentItem` and `background`.
- **`implicitHeight: 44`** — comfortable fixed height; width comes from the text via `Button`'s implicit width.
- **`contentItem: Label { text: root.text; ... }`** — white centered bold text.
- **`background: Rectangle { color: root.down ? "#1d4ed8" : root.hovered ? "#3b82f6" : "#2563eb" }`** — rounded blue background with pressed/hover states.

---

## 7. Common mistakes

- ❌ **Lowercase or snake_case file names.** `homeScreen.qml` or `home_screen.qml` cannot be used as a QML type name; file names must be PascalCase `.qml` files.
- ❌ **Duplicate base names in different folders.** `screens/Header.qml` and `components/Header.qml` both register the type `Header` in the module — name collisions cause one to shadow or break the other. Prefix or rename (`ScreenHeader`, `AppHeader`).
- ❌ **Forgetting nested files in `CMakeLists.txt`.** Listing only `Main.qml` works in `qml Main.qml` preview but fails in the built app with `Type HomeScreen is not a type`. List every path: `screens/HomeScreen.qml`, `components/InfoCard.qml`, ...
- ❌ **Screens importing screens.** `HomeScreen` importing `SettingsScreen` couples pages; let the shell (`Main.qml`) coordinate navigation.
- ❌ **Screens calling `stack.push()` directly.** The screen would depend on the shell's id; emit a navigation signal instead.
- ❌ **Mixing app-shell logic into `Main.qml`.** Keep `Main.qml` as the shell; put the visual layout of a page in its screen file.
- ❌ **Creating a folder per file.** `screens/` and `components/` are meaningful groups; a folder containing one unrelated file adds navigation cost without clarity.
- ❌ **Creating nested region folders without one combining QML file per folder.** Each folder should have one entry QML that collects its children (`header/Header.qml`, `body/DashboardBody.qml`), so its parent only instantiates one type per region; otherwise the parent has to know every internal part.
- ❌ **Using the same base name at different depths** (e.g. `header/Header.qml` and `body/Header.qml`). The module registers all files by base name globally, so names must stay unique even in nested folders.
- ❌ **Mismatch between `URI` and `loadFromModule`.** `URI FilesAndNamingExample` in CMake must match `engine.loadFromModule("FilesAndNamingExample", "Main")` in `main.cpp`.
- ❌ **Naming a screen `Home.qml` and a component `HomeScreen.qml` inconsistently.** Pick the `<Name>Screen.qml` convention for pages so roles are obvious at a glance in the tree and CMake list.

---

## 8. Exercise

1. **Add a third screen** `screens/AboutScreen.qml` (header + one `InfoCard` + Back button), list it in `QML_FILES`, and add a button on `HomeScreen` that navigates to it through a new `openAbout()` signal handled in `Main.qml`.
2. **Create a screen-specific component** `screens/HomeStats.qml` for a piece used only by `HomeScreen`, then explain why it might move to `components/` if `SettingsScreen` starts using it too.
3. **Intentionally trigger the duplicate-name problem:** copy `components/InfoCard.qml` to `screens/InfoCard.qml` temporarily, build, and read the warning/error. Then remove the copy and explain why unique base names matter.
4. **Remove one entry** (`components/InfoCard.qml`) from `QML_FILES`, build and run: observe the runtime error, then restore it.
5. **Rename `InfoCard.qml` to `InfoCardBox.qml`** and update every usage. Note that the file name and the QML type name always change together.
6. **Try a nested screen folder:** move `screens/HomeScreen.qml` into `screens/home/HomeScreen.qml` and create `screens/home/header/Header.qml` (combining `HeaderTitle.qml` and `HeaderActions.qml`) so `HomeScreen.qml` uses `Header { }`. Add the nested paths to `QML_FILES`, add the needed relative imports for `qml Main.qml` preview, and confirm the app still runs. Then remove the folder again — deciding when a folder is worth it is part of the design.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Why is the file name the type name?** | QML treats each `.qml` file as a component type; the base name (without `.qml`) is how you instantiate it (`InfoCard { ... }`). |
| **Do I need unique file names if I use directory imports?** | Directory imports can tolerate same names in different directories, but the CMake QML module registers types by base name. In a module, duplicate base names collide — so keep base names unique project-wide. |
| **Where does a component used by only one screen go?** | It can start next to that screen (or inside the screen's folder). Move it to `components/` when a second screen needs it. |
| **Why keep `import "../components"` if the module already exposes the types?** | It makes `qml Main.qml` previews from the source tree work, where no generated module `qmldir` exists. It is harmless in the CMake build. |
| **Why does `Main.qml` need `pragma ComponentBehavior: Bound`?** | The inline `Component` accesses the outer `stack` id; bound behavior gives nested components access to the enclosing file's ids in Qt 6. |
| **Can `screens/` files be nested deeper, e.g. `screens/home/HomeScreen.qml`?** | Yes — list the full relative path in `QML_FILES` and the base name must still be unique. Keep nesting shallow while the project is small. |
| **What about `main.cpp` and `CMakeLists.txt`?** | They stay at the `example/` root, next to `Main.qml`, so Qt Creator and the standard Qt CMake templates find them without extra configuration. |
| **Should I name a component `MyButton.qml` or `PrimaryButton.qml`?** | Name it after its role in the app (`PrimaryButton`), not after yourself or its generic base type. The name is what callers see. |
| **Can a screen have its own folder with subfolders?** | Yes: `screens/dashboard/DashboardScreen.qml` can sit beside `header/`, `body/`, `bottomBar/` folders, each holding one combining QML file and its parts; the screen composes only the combining types (`Header`, `DashboardBody`, `BottomBar`). Add all nested files to `QML_FILES` and keep base names unique across the module. |

---

**Previous:** [01 — Screen Decomposition](../01.Screen_Decomposition/README.md)  
**Next:** [03 — Component API](../03.Component_API/README.md)
