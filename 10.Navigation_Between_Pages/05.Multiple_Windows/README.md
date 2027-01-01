# 05 — Multiple Windows

> **Goal:** open extra OS windows — declarative, dynamic and modal — and share data between them.

**The one-sentence version:**

> A `Window` is an independent top-level OS window; declare one and `show()`/`close()` it, create new ones from a `Component` with `createObject()`, or make it modal with `modality`, while sharing state through properties because all windows live in the same QML engine.

This topic is part of [chapter 10 — Navigation Between Pages](../README.md).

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

A `Window` (Qt Quick) is a **top-level OS window**, not a visual `Item`. It has its own title bar, size, screen position and lifecycle. You can open more than one of them:

1. **Declarative child window** — declared once in QML with `visible: false`, then `show()`/`close()` on demand. Its content is created at startup and **keeps its state** between openings because `close()` only hides it.
2. **Dynamic window** — a `Component { Window { … } }` instantiated at runtime with `Component.createObject(parent, { …initial properties… })`. Each click creates a brand-new independent window. For a dynamic window to appear, either set `visible: true` on the template (used in the example) or call `win.show()` after creation.
3. **Modal window** — a `Window` with `modality: Qt.ApplicationModal` (blocks all windows of the app) or `Qt.WindowModal` (blocks only its parent/transient parent). Typically combined with `flags: Qt.Dialog` and `transientParent: root`.

```qml
Window {
    id: root
    width: 800; height: 600
    visible: true

    Window {
        id: inspector
        width: 400; height: 300
        visible: false
        transientParent: root
        Text { text: "Inspector" }
    }

    Button { text: "Open inspector"; onClicked: inspector.show() }
}
```

**When to use separate windows:** inspectors, tool palettes, floating help windows, independent editors, multi-monitor dashboards, and blocking confirmations/dialogs.

**When NOT to use them:** for normal page-to-page navigation inside one app. Users expect pages to replace each other in the main window. Use [`StackView`](../01.StackView/README.md), tabs, `SwipeView`, or a `Loader` instead.

### How windows share data

Because all windows are created by the same QML engine, properties and bindings work across them:

```qml
// main window
property string inspectorNote: "(nothing yet)"

// inspector window
onClicked: root.inspectorNote = noteField.text

// main window label
text: "Received: " + root.inspectorNote   // updates automatically
```

Bindings also work the other way (main → inspector) and can drive `visible`, text, models, etc. For larger apps, share a controller/model object rather than reaching into the main window's properties.

### `Window` vs `ApplicationWindow`

`Window` is the plain top-level window (`import QtQuick`). `ApplicationWindow` (`import QtQuick.Controls`) is a `Window` with convenience slots: `header`, `footer`, `menuBar`, `statusBar`, and `palette`. Use `ApplicationWindow` when you want a toolbar/menu bar; use `Window` for lightweight tool windows or dialogs.

### Window lifecycle

- `show()` makes the window visible, `hide()` hides it, `close()` asks the window to close.
- The `closing` signal fires before close; set `close.accepted = false` to veto (e.g. unsaved changes).
- Closing a declarative `Window` **hides** it — the QML object stays alive, so a `TextField` keeps its text.
- To free a window's memory, call `destroy()` (or let its parent be destroyed). If child windows must close with the main window, close them explicitly in the main window's `onClosing`.
- In a typical desktop app, closing the **last visible window** ends the application (Qt's default `quitOnLastWindowClosed`). So keep the main window open while tool windows are used.

---

## 2. Key properties and API

### `Window`

| Property / method | Type | What it does |
|---|---|---|
| `visible` | `bool` | Whether the window is shown (`false` by default) |
| `width` / `height` | `int` | Window size in pixels |
| `minimumWidth` / `minimumHeight` | `int` | Minimum size the user can resize to (0 = no limit) |
| `maximumWidth` / `maximumHeight` | `int` | Maximum size (`Number.POSITIVE_INFINITY` = no limit) |
| `title` | `string` | Window title (shown in the title bar / task switcher) |
| `color` | `color` | Background color of the window's content area |
| `x` / `y` | `int` | Position on the screen |
| `transientParent` | `Window` | Parent window: keeps this window stacked above it (and centers relative modality on it) |
| `modality` | `enum` | `Qt.NonModal` (default), `Qt.WindowModal` (block parent), `Qt.ApplicationModal` (block all app windows) |
| `flags` | `Qt::WindowFlags` | Window type and hints, e.g. `Qt.Dialog`, `Qt.FramelessWindowHint`, `Qt.WindowStaysOnTopHint`, button hints |
| `opacity` | `real` | Whole-window opacity (0.0–1.0) |
| `visibility` | `enum` | `Window.Windowed`, `Window.Minimized`, `Window.Maximized`, `Window.FullScreen`, `Window.AutomaticVisibility` |
| `show()` / `hide()` / `close()` | method | Show, hide, or request close |
| `raise()` / `lower()` | method | Bring to front / send to back in the window stack |
| `requestActivate()` | method | Ask the window manager to focus this window |

### `Component.createObject(parent, properties)`

| Aspect | Notes |
|---|---|
| Creates | A new instance of the `Component` (here, a `Window`) |
| `parent` | The owner/parent object (here `root`); the object is destroyed with the parent |
| `properties` | Initial property values, e.g. `{ windowNumber: 3 }` — applied **before** bindings are evaluated |
| Return value | The created object, or `null` on failure (check it) |
| Showing | `visible: true` in the template shows it immediately; otherwise call `win.show()` |

### Dialog helpers

Qt Quick Dialogs (`import QtQuick.Dialogs`) provides ready-made `MessageDialog`, `FileDialog`, `FolderDialog`, `ColorDialog`, and `FontDialog` for common modal dialogs. Use a custom `Window` with `modality` when you need a bespoke dialog layout; use the built-in dialogs when a standard one fits. ([18 — Dialogs and Popups](../../ROADMAP.md) will cover dialogs in depth.)

---

## 3. Signals, methods and handlers

| Signal / handler | When it fires |
|---|---|
| `closing(CloseEvent close)` → `onClosing` | The window is about to close. Set `close.accepted = false` to prevent it |
| `visibleChanged()` → `onVisibleChanged` | `visible` changed |
| `activeChanged()` → `onActiveChanged` | The window gained or lost keyboard focus |
| `visibilityChanged()` → `onVisibilityChanged` | Minimized / maximized / full-screen / windowed state changed |
| `widthChanged()` / `heightChanged()` | Window was resized (user drag or code) |
| `screenChanged()` | The window moved to another screen |

`Component` also emits `creationFailed()` if `createObject()` fails; check the returned value for `null` and report an error (the example sets `root.status` accordingly).

---

## 4. How the example is built

The example is one main window demonstrating all three kinds of secondary windows at once:

```text
root Window
├── ColumnLayout (anchors.fill, margins: 24)
│   ├── Label (title) + Label (explanation)
│   ├── RowLayout (two cards side by side)
│   │   ├── Card 1 — Declarative child window
│   │   │   ├── Button "Open Inspector"  → inspectorWindow.show(); raise()
│   │   │   ├── Button "Close Inspector" → enabled: inspectorWindow.visible
│   │   │   └── Label "Main window received: " + root.inspectorNote
│   │   └── Card 2 — Dynamic windows
│   │       ├── Button "Open dynamic window"  → root.openDynamicWindow()
│   │       ├── Button "Close all dynamic"    → root.closeAllDynamicWindows()
│   │       └── Label "Open: n · created so far: m"
│   ├── Card 3 — Modal dialog window
│   │   ├── Button "Open modal window" → modalWindow.show()
│   │   └── Label "Modal is open/closed"
│   └── Status bar Rectangle → root.status
├── inspectorWindow (Window, visible: false, transientParent: root)
│     TextField noteField + "Send to main window" (sets root.inspectorNote) + "Close"
├── Component dynamicWindowComponent { Window (visible: true, windowNumber) ... }
└── modalWindow (Window, visible: false, modality: Qt.ApplicationModal, flags: Qt.Dialog)
      "Cancel" / "Confirm" buttons close it and update root.status
```

**Declarative inspector.** `inspectorWindow` is declared once under the main window. `Open Inspector` calls `show()` and `raise()`. The `TextField` text survives closing/reopening because closing only hides the window object. "Send to main window" writes `root.inspectorNote`; the main label bound to it updates immediately, showing cross-window binding.

**Dynamic windows.** `openDynamicWindow()` increments `root.dynamicTotalCreated`, calls

```qml
const win = dynamicWindowComponent.createObject(root, { windowNumber: root.dynamicTotalCreated })
```

guards against `null`, stores the window in `root.dynamicWindows` (so the app can track and close them), and updates the status line. The template `dynamicWindowComponent` is a `Component` wrapping a `Window` with `visible: true`, so every `createObject()` opens a new independent window titled `"Dynamic tool #n"`. When the user closes it, `onClosing` calls `root.forgetDynamicWindow(toolWindow, toolWindow.windowNumber)` to remove it from the array and update the count. `closeAllDynamicWindows()` iterates over a `.slice()` copy of the array because closing each window mutates the original array.

**Modal window.** `modalWindow` sets `modality: Qt.ApplicationModal`, `flags: Qt.Dialog`, and `transientParent: root`. While visible, the main window ignores input; Cancel/Confirm update the status and close it.

> `pragma ComponentBehavior: Bound` at the top of `Main.qml` lets the nested `Component` (`dynamicWindowComponent`) and the `Window` children safely reference the outer `root` id. Without it, qmllint warns about unqualified access from inside a `Component`.

> Closing a dynamic window only hides it — the object is still parented to `root`. For true memory release, call `destroy()` (for example via `Qt.callLater(() => win.destroy())` after removing it from the list). The example keeps the objects for simplicity and to illustrate `close()` semantics.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 05.Multiple_Windows / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — separate OS windows (multi-window flows).
// Goal  : show the three ways to open another window from QML:
//           1. a declarative Window declared in Main.qml, shown/hidden on demand
//           2. dynamic windows created at runtime with Component.createObject()
//           3. a modal window (modality) that blocks the main window
//         Prefer in-window navigation (StackView / tabs) for page flows; use
//         separate windows for inspectors, tools, dialogs and multi-monitor UIs.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
pragma ComponentBehavior: Bound

import QtQuick

// QtQuick.Controls: Button, TextField, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root (main) window of the application.
Window {
    id: root

    width: 980
    height: 800
    visible: true
    minimumWidth: 860
    minimumHeight: 740
    title: qsTr("10.05 — Multiple Windows")

    color: "#12141c"

    // ----------------------------------------------------------------
    // Shared state between the main window and its child windows.
    // ----------------------------------------------------------------
    property string status: "Main window ready"
    property string inspectorNote: "(nothing sent yet)"

    // Dynamic-window bookkeeping: keep references so the windows are not
    // garbage-collected, and count how many are currently open.
    property var dynamicWindows: []
    property int dynamicTotalCreated: 0

    // Create a new Window on every call from the Component below.
    function openDynamicWindow() {
        root.dynamicTotalCreated += 1
        const win = dynamicWindowComponent.createObject(root, {
            windowNumber: root.dynamicTotalCreated
        })
        if (!win) {
            root.status = "Failed to create a dynamic window"
            return
        }
        root.dynamicWindows.push(win)
        root.status = "Opened dynamic window #" + root.dynamicTotalCreated
            + " (open: " + root.dynamicWindows.length + ")"
    }

    // Called by each dynamic window from its onClosing handler.
    function forgetDynamicWindow(win, windowNumber) {
        const idx = root.dynamicWindows.indexOf(win)
        if (idx !== -1)
            root.dynamicWindows.splice(idx, 1)
        root.status = "Closed dynamic window #" + windowNumber
            + " (open: " + root.dynamicWindows.length + ")"
    }

    // Close every dynamic window (each close() triggers forgetDynamicWindow).
    function closeAllDynamicWindows() {
        const open = root.dynamicWindows.slice()
        for (let i = 0; i < open.length; ++i)
            open[i].close()
        if (open.length > 0)
            root.status = "Closed all " + open.length + " dynamic window(s)"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Multiple windows — separate OS windows from QML"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "A Window is a top-level OS window. Declare one in QML and call show() / close(), or create windows at runtime. Bindings between windows still work because they share the same QML engine."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // ROW OF CARDS — declarative child + dynamic windows
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // ================================================================
            // CARD 1 — declarative child Window
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    Label {
                        text: "1 · Declarative child window"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "inspectorWindow is declared once below in this same file (visible: false). Calling show() and close() only changes its visibility, so it keeps its contents between openings."
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            text: "Open Inspector"
                            onClicked: {
                                inspectorWindow.show()
                                inspectorWindow.raise()
                                root.status = "Inspector window opened"
                            }
                        }

                        Button {
                            text: "Close Inspector"
                            enabled: inspectorWindow.visible
                            onClicked: inspectorWindow.close()
                        }
                    }

                    // Bound directly to the property written by the inspector.
                    Label {
                        Layout.fillWidth: true
                        text: "Main window received: " + root.inspectorNote
                        color: "#7aa2f7"
                        font.pixelSize: 14
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Window properties like visible are also bindable; transientParent keeps the inspector stacked above the main window."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // ================================================================
            // CARD 2 — dynamic windows
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    Label {
                        text: "2 · Dynamic windows — Component.createObject()"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Each click creates a brand-new Window instance from dynamicWindowComponent. Keep a reference to every created window (here in dynamicWindows) so it is not garbage-collected while open."
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            text: "Open dynamic window"
                            onClicked: root.openDynamicWindow()
                        }

                        Button {
                            text: "Close all dynamic"
                            enabled: root.dynamicWindows.length > 0
                            onClicked: root.closeAllDynamicWindows()
                        }
                    }

                    Label {
                        text: "Open: " + root.dynamicWindows.length
                              + "  ·  created so far: " + root.dynamicTotalCreated
                        color: "#7aa2f7"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Open several at once — each one is independent and carries its own window number."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 3 — modal window
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 160
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 16

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Label {
                        text: "3 · Modal dialog window"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "modalWindow sets modality: Qt.ApplicationModal, so while it is open the main window ignores input. Use this for confirmations and blocking dialogs; use in-window pages for everything else."
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }

                ColumnLayout {
                    spacing: 10

                    Button {
                        text: "Open modal window"
                        onClicked: {
                            modalWindow.show()
                            root.status = "Modal window opened"
                        }
                    }

                    Label {
                        text: modalWindow.visible ? "Modal is open" : "Modal is closed"
                        color: modalWindow.visible ? "#7aa2f7" : "#7c86a8"
                        font.pixelSize: 12
                        Layout.alignment: Qt.AlignHCenter
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS BAR
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            radius: 10
            color: "#202433"
            border.color: "#2f3547"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 16
                verticalAlignment: Text.AlignVCenter
                text: root.status
                color: "#c0caf5"
                font.pixelSize: 14
                elide: Text.ElideRight
            }
        }
    }

    // ========================================================================
    // DECLARATIVE CHILD WINDOW — created once, hidden until show().
    // ========================================================================
    Window {
        id: inspectorWindow

        width: 440
        height: 300
        visible: false
        title: "Inspector — child window"
        color: "#1c1f2b"

        // Keep this window stacked above the main window.
        transientParent: root

        onClosing: root.status = "Inspector window closed"

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            Label {
                text: "Declarative child Window"
                color: "white"
                font.pixelSize: 18
                font.bold: true
            }

            Label {
                Layout.fillWidth: true
                text: "This window is part of Main.qml. Closing it only hides it; the TextField text and the window state are kept for the next time it is opened."
                color: "#9aa5ce"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            TextField {
                id: noteField
                Layout.fillWidth: true
                placeholderText: "Type a note for the main window…"
                color: "white"
                placeholderTextColor: "#7c86a8"
                background: Rectangle {
                    color: "#202433"
                    radius: 8
                    border.color: noteField.activeFocus ? "#7aa2f7" : "#2f3547"
                    border.width: 1
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    text: "Send to main window"
                    onClicked: {
                        root.inspectorNote = noteField.text.length > 0
                                ? noteField.text
                                : "(empty note)"
                        root.status = "Note sent from inspector window"
                    }
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: "Close"
                    onClicked: inspectorWindow.close()
                }
            }

            Item { Layout.fillHeight: true }
        }
    }

    // ========================================================================
    // DYNAMIC WINDOW TEMPLATE — used by root.openDynamicWindow().
    // ========================================================================
    Component {
        id: dynamicWindowComponent

        Window {
            id: toolWindow

            // Filled in by createObject({ windowNumber: n }).
            property int windowNumber: 0

            width: 380
            height: 230
            visible: true
            title: "Dynamic tool #" + toolWindow.windowNumber
            color: "#202433"
            transientParent: root

            // Remove this window from the main window's bookkeeping list.
            onClosing: root.forgetDynamicWindow(toolWindow, toolWindow.windowNumber)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                Label {
                    text: "Dynamic window #" + toolWindow.windowNumber
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "Created at runtime with Component.createObject(). Every click on 'Open dynamic window' creates another independent instance."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true

                    Button {
                        text: "Close me"
                        onClicked: toolWindow.close()
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "transientParent: main"
                        color: "#7c86a8"
                        font.pixelSize: 11
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // MODAL WINDOW — ApplicationModal blocks the main window while open.
    // ========================================================================
    Window {
        id: modalWindow

        width: 420
        height: 220
        visible: false
        title: "Confirm action"
        color: "#202433"

        modality: Qt.ApplicationModal
        flags: Qt.Dialog
        transientParent: root

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            Label {
                text: "Modal window"
                color: "white"
                font.pixelSize: 18
                font.bold: true
            }

            Label {
                Layout.fillWidth: true
                text: "While this window is visible, the main window does not receive input. Confirm or cancel to close it."
                color: "#9aa5ce"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Item { Layout.fillWidth: true }

                Button {
                    text: "Cancel"
                    onClicked: {
                        root.status = "Modal window: cancelled"
                        modalWindow.close()
                    }
                }

                Button {
                    text: "Confirm"
                    highlighted: true
                    onClicked: {
                        root.status = "Modal window: confirmed"
                        modalWindow.close()
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `Window { id: root; visible: true }` | The main application window |
| `property var dynamicWindows: []` | JS array tracking the dynamically created, currently open windows |
| `property int dynamicTotalCreated: 0` | Ever-increasing counter used to number new windows |
| `function openDynamicWindow()` | Creates a window from `dynamicWindowComponent`, stores it, updates status |
| `dynamicWindowComponent.createObject(root, { windowNumber: … })` | Instantiates a new `Window` with an initial property value |
| `if (!win) { root.status = "Failed…"; return }` | Checks for creation failure |
| `function forgetDynamicWindow(win, windowNumber)` | Removes a closing window from the array and updates the open count |
| `function closeAllDynamicWindows()` | Closes every tracked window using a copy of the array |
| `Window { id: inspectorWindow; visible: false; transientParent: root }` | Declarative child window, hidden until `show()` |
| `inspectorWindow.show()` / `.raise()` | Shows the window and brings it to the front |
| `enabled: inspectorWindow.visible` | Disables "Close Inspector" when it is already hidden |
| `onClosing: root.status = "Inspector window closed"` | Reacts when the user closes the window via the title bar |
| `root.inspectorNote = noteField.text.length > 0 ? noteField.text : "(empty note)"` | Sends data from the inspector to the main window |
| `property int windowNumber: 0` inside the dynamic Window template | Filled by `createObject()` before show |
| `visible: true` on the dynamic Window template | Makes each dynamically created window appear immediately |
| `onClosing: root.forgetDynamicWindow(toolWindow, toolWindow.windowNumber)` | Cleans up the dynamic window when closed by the user or by code |
| `modality: Qt.ApplicationModal` | Blocks input to all application windows while visible |
| `flags: Qt.Dialog` | Gives the modal window a dialog-style frame (no minimize/maximize buttons on most platforms) |
| `transientParent: root` on inspector, dynamic and modal windows | Keeps secondary windows stacked above the main window |
| `pragma ComponentBehavior: Bound` | Binds nested Components to outer ids (`root`) and silences qmllint unqualified-access warnings |
| `Label { text: modalWindow.visible ? "Modal is open" : "Modal is closed" }` | Binding across windows: updates automatically when the modal opens/closes |

---

## 7. Common mistakes

- ❌ **Declaring a `Window` inside a `Rectangle` or `ColumnLayout`.** A `Window` is top-level only; declare it as a child of another `Window`/`ApplicationWindow` (or in its own file), not inside an `Item`.
- ❌ **Trying to anchor a `Window` inside the main window.** Anchors/layouts don't apply to top-level windows; use `x`/`y`, `width`/`height`, `transientParent`.
- ❌ **Creating a dynamic `Window` without showing it.** A `Window` defaults to `visible: false`. Either set `visible: true` in the `Component` template or call `win.show()` after `createObject()`.
- ❌ **Losing the reference to a dynamic window.** Keep created windows in an array/property if you need to close or update them later (and to make ownership obvious).
- ❌ **Assuming `close()` destroys a declarative window.** It only hides it — its content and state remain. Use `destroy()` for real cleanup; note you cannot reuse a destroyed object.
- ❌ **Expecting `modality` to work before `show()`.** Modality applies only while the window is visible.
- ❌ **Opening an `ApplicationModal` window with no way to close it.** Provide Cancel/Confirm (or Esc handling) or the app's main window becomes unusable.
- ❌ **Using separate windows for ordinary page navigation.** Pages should change in place (StackView/tabs/Loader); separate windows are for tools, inspectors, dialogs, and multi-monitor UIs.
- ❌ **Closing the main window while tool windows are open.** By default the app quits only when the last window closes; explicitly close/destroy children in the main window's `onClosing` if they should not outlive it.
- ❌ **Forgetting `transientParent`.** Without it, child windows can end up behind the main window or get independent taskbar entries on some platforms.
- ❌ **Using `Qt.WindowModal` when you need to block the whole app (or vice versa).** `WindowModal` blocks the transient parent; `ApplicationModal` blocks every window of the application.
- ❌ **Forgetting `pragma ComponentBehavior: Bound` when an inline `Component` references an outer id.** It causes qmllint unqualified-access warnings and can hide scoping bugs.
- ❌ **Creating unbounded dynamic windows on every click.** Track a maximum or reuse windows; each window is a real OS resource.

---

## 8. Exercise

1. Add a `message` property to the dynamic window template, pass `{ windowNumber: …, message: "Hello from main" }` in `createObject()`, and display it inside the window.
2. Add a close confirmation to `modalWindow`: use `onClosing: function(close) { if (!confirmed) close.accepted = false }` with a `property bool confirmed: false` that Confirm sets before calling `close()`.
3. Make the inspector a toggle: bind its button text/visibility to `inspectorWindow.visible` or set `inspectorWindow.visible = !inspectorWindow.visible`.
4. Add a second modal window with `modality: Qt.WindowModal` and check that it blocks the main window only (with the inspector open, try interacting with both).
5. Destroy dynamic windows for real: after `close()` removes a window from the array, call `win.destroy()` (e.g. via `Qt.callLater`) and log the result.
6. **Stretch:** move the dynamic window template into its own file `ToolWindow.qml` (a root `Window`), add it to `QML_FILES`, and instantiate it with `Qt.createComponent("ToolWindow.qml")` + `createObject(root, { … })`. Compare the ergonomics with the inline `Component`.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I open a second window?** | Declare a `Window` and call `show()`, or create one from a `Component` with `createObject()` (and make sure it becomes visible). |
| **How do I pass data to a window?** | Set its properties: `createObject(root, { foo: 1 })` for dynamic windows, property bindings/assignments for declared ones. |
| **Why does the inspector keep its `TextField` text after closing?** | `close()` hides the declarative window; the QML object stays alive. |
| **What is the difference between `close()` and `destroy()`?** | `close()` requests closing (can be vetoed via `onClosing`; hides the window). `destroy()` frees the object. |
| **What does `transientParent` do?** | Declares the parent window; the child stays stacked above it and `WindowModal` modality blocks the parent. |
| **`ApplicationModal` vs `WindowModal`?** | `ApplicationModal` blocks all app windows; `WindowModal` blocks only the transient parent; `NonModal` blocks nothing. |
| **What does `flags: Qt.Dialog` do?** | Gives the window a dialog frame (often no minimize/maximize buttons) and can affect taskbar grouping; set `modality` separately. |
| **Does closing the main window close child windows?** | Not automatically on all platforms; close them explicitly in `onClosing`, or design them as children of the main window in the object tree. |
| **Can I use `anchors` or `Layout` on a `Window`?** | No — only on items inside it. Position a window with `x`/`y` and size with `width`/`height`. |
| **How do I put a window on a specific screen?** | Use the `screen` property (e.g. `window.screen = Qt.application.screens[1]`) and set `x`/`y`; see the `Screen` docs. |
| **Should I use `Window` or `ApplicationWindow`?** | `ApplicationWindow` adds `header`, `footer`, `menuBar`, `statusBar`, and palette support; plain `Window` is enough for tool windows and dialogs. |

---

**Previous:** [04 — Loader](../04.Loader/README.md)  
**Next:** [06 — Navigation Controller](../06.Navigation_Controller/README.md)
