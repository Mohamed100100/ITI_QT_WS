# 00 — ColorDialog

> **Goal:** use Qt Quick Dialogs' built-in `ColorDialog` to let the user pick a colour, then apply the chosen `selectedColor` to your UI only when the dialog is accepted.

**The one-sentence version:**

> Declare one `ColorDialog`, call `open()` from a button, read `selectedColor` inside `onAccepted`, and leave the previous colour untouched in `onRejected`.

This topic is part of [chapter 06 — QML More Elements](../../README.md) — first topic in the [Dialogs group](../README.md).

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

`ColorDialog` is a **ready-made dialog** provided by the `QtQuick.Dialogs` QML module. It opens the platform's colour picker (or Qt's own fallback picker when the platform has none) so you do not have to build a colour wheel, sliders and OK/Cancel buttons yourself.

Two pieces make it work:

1. **Import the module** — `import QtQuick.Dialogs`. This is the Qt Quick Dialogs module (`Qt6::QuickDialogs2` in CMake), separate from `QtQuick.Controls`.
2. **Declare and open the dialog** — create a `ColorDialog { ... }` object as a child of your window. It stays hidden until you call `open()`.

```text
Button clicked
     │
     ▼
colorDialog.open()  ──►  platform colour picker appears
     │
     ├── user clicks OK / Choose ──► accepted() ──► read selectedColor
     │
     └── user clicks Cancel / closes ──► rejected() ──► keep old colour
```

**Why `onAccepted` instead of `onSelectedColorChanged`?** While the user drags around the picker, `selectedColor` can change many times. Usually your application only wants to commit a colour when the user confirms. Reading `selectedColor` in `onAccepted` models that "preview internally, apply on OK" flow; `onRejected` simply reports that the user cancelled so the UI can show a message without touching the current colour.

The example follows the same idea as the reference lessons: the reference repo's `11.Dialog/00.ColorDialog` and `OnSession/session_4/dialogue/Main.qml` both open a `ColorDialog` from a button and apply `selectedColor` in `onAccepted`.

---

## 2. Key properties and API

### `ColorDialog` properties and methods

| Member | Type | Default | Meaning |
|---|---|---|---|
| `title` | `string` | `""` | Text shown in the dialog's title bar |
| `selectedColor` | `color` | `"white"` | The colour currently chosen in the dialog. Read it after `onAccepted`; assign it before `open()` to preselect a colour |
| `options` | flag enum | `0` | Platform colour-dialog options (for example alpha-channel / native-dialog flags, depending on platform) |
| `visible` | `bool` | `false` | Whether the dialog is showing; usually use `open()` / `close()` instead |
| `modality` | `Qt::WindowModality` | platform default | Whether the dialog blocks its parent window |
| `result` | `int` | `0` | Dialog result (`ColorDialog.Accepted` or `ColorDialog.Rejected`) |

Inherited from the abstract dialog base:

| Method / signal | Meaning |
|---|---|
| `open()` | Show the dialog (non-blocking — the UI keeps running and handlers fire later) |
| `close()` | Hide the dialog without accepting |
| `accept()` / `reject()` | Programmatically finish the dialog as accepted or rejected |
| `accepted()` → `onAccepted` | The user confirmed the choice; read `selectedColor` here |
| `rejected()` → `onRejected` | The user cancelled or closed the dialog |

### The caller-side state in `Main.qml`

| Member in `Main.qml` | Type | Purpose |
|---|---|---|
| `selectedColor` | `color` | The colour currently previewed in the swatch; initialised to `"#7aa2f7"` |
| `status` | `string` | Last dialog result shown in the feedback card |
| `acceptedCount` | `int` | Counts how many times the user accepted a colour |
| `openColorDialog()` | function | Copies `selectedColor` into `colorDialog.selectedColor`, then calls `colorDialog.open()` |

### Why copy the current colour into the dialog before opening?

```qml
function openColorDialog() {
    colorDialog.selectedColor = root.selectedColor
    colorDialog.open()
}
```

Without this line the dialog would open with its own default (`white`) instead of the colour already shown in the preview. Assigning it right before `open()` makes the picker start from the current UI colour.

> **Avoid a binding loop:** do not write `selectedColor: root.selectedColor` on the `ColorDialog`. When the dialog is accepted, `root.selectedColor = colorDialog.selectedColor` plus that two-way binding would fight over the same property. Assign in the function and read in the handler instead.

---

## 3. Signals, methods and handlers

### Minimal signal handler pattern

```qml
ColorDialog {
    id: colorDialog
    title: "Choose a colour"

    onAccepted: {
        // Read the chosen colour ONCE, when the user confirms.
        root.selectedColor = colorDialog.selectedColor
        root.status = "Accepted → " + colorDialog.selectedColor
    }

    onRejected: {
        // Cancel or close: keep the colour we already had.
        root.status = "Rejected — colour unchanged"
    }
}
```

### `accepted` (`onAccepted`)

Emitted when the user confirms the dialog (OK / Choose). `selectedColor` contains the final choice. This is where application state should be updated.

### `rejected` (`onRejected`)

Emitted when the user presses Cancel or closes the dialog window. The dialog's `selectedColor` may still hold an intermediate value, so do **not** apply it here — leave your own stored colour unchanged and optionally update a status message.

### `open()` and related methods

```qml
Button {
    text: "Open color dialog"
    onClicked: {
        colorDialog.selectedColor = root.selectedColor // start from the current colour
        colorDialog.open()                            // returns immediately
    }
}
```

`open()` is asynchronous: it shows the dialog and returns while the user is still deciding. The `onAccepted` / `onRejected` handlers run later, when the user finishes. `close()` hides it without accepting; `accept()` and `reject()` let you finish it from code (useful in tests or when a second action should close it).

### `selectedColorChanged`

`ColorDialog` also emits `selectedColorChanged()` whenever `selectedColor` changes (including while the user is interacting with the picker). The example intentionally does **not** apply it live; it waits for `onAccepted` so the preview only changes on confirmation. If you ever need a live preview, listen to `onSelectedColorChanged` and keep a separate "pending" colour.

---

## 4. How the example is built

### Project structure

```text
06.QML_More_Elements/
└── 00.Dialogs/
    └── 00.ColorDialog/
        ├── README.md
        └── example/
            ├── CMakeLists.txt   # links Quick, QuickControls2, QuickLayouts, QuickDialogs2
            ├── main.cpp         # starts QGuiApplication + QQmlApplicationEngine
            └── Main.qml         # colour preview + ColorDialog + status card
```

### Build and run

The example uses the standard chapter CMake setup, with one extra component for dialogs:

```cmake
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts QuickDialogs2)

qt_add_qml_module(appColorDialogExample
    URI ColorDialogExample
    VERSION 1.0
    QML_FILES
        Main.qml
)

target_link_libraries(appColorDialogExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts Qt6::QuickDialogs2
)
```

`QuickDialogs2` provides the `QtQuick.Dialogs` module. The QML file imports it with `import QtQuick.Dialogs` and the built executable can then load the dialog plugin without extra deployment steps.

### Layout inside `Main.qml`

1. **Window and state** — a dark `Window` (`#12141c`) with `selectedColor`, `status` and `acceptedCount`.
2. **Header labels** — title and a short explanation of the dialog flow.
3. **Left card** — a `Rectangle` card (`#1c1f2b`) containing the live colour swatch bound to `root.selectedColor`. The label inside shows `selectedColor.toString()`.
4. **Right card** — "Open color dialog", "Reset to default blue", the status label and the accepted counter.
5. **The dialog itself** — one hidden `ColorDialog` at the bottom of the file. It is not visible at startup; only `open()` makes it appear.

### Why keep the dialog outside the cards?

The dialog is a non-visual QML object (its root is a `QObject`), so it does not participate in the `ColumnLayout`/`RowLayout` geometry. Declaring it at the window level keeps its lifetime tied to the window and makes it reachable from the `openColorDialog()` function. This also mirrors how the reference examples place `ColorDialog` next to the layout rather than inside it.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml) below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 06.QML_More_Elements / 00.Dialogs / 00.ColorDialog / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : ColorDialog — Qt Quick Dialogs' built-in colour picker.
//
// The dialog is created once as a child of the window and stays hidden until
// `open()` is called. When the user accepts, read `selectedColor`; when the
// user cancels or closes the dialog, `onRejected` runs and the previous
// colour stays in place.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// QtQuick.Dialogs: ColorDialog, MessageDialog, FileDialog, ...
import QtQuick.Dialogs

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 860
    height: 560
    minimumWidth: 620
    minimumHeight: 460
    visible: true
    title: qsTr("06.00 — ColorDialog")
    color: "#12141c"

    // Previewed colour (starts with the chapter's accent blue).
    property color selectedColor: "#7aa2f7"

    // Human-readable status of the last dialog interaction.
    property string status: "No dialog opened yet"

    // Count accepted choices (a tiny bit of observable state).
    property int acceptedCount: 0

    // Opens the dialog with the colour that is currently previewed.
    function openColorDialog() {
        colorDialog.selectedColor = root.selectedColor
        colorDialog.open()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "ColorDialog — pick a colour"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "import QtQuick.Dialogs gives you platform-native dialogs. Create the dialog once, call open() from a button, and read selectedColor in onAccepted."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Card: live colour preview.
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    Label {
                        text: "Current colour"
                        color: "#c0caf5"
                        font.pixelSize: 14
                        font.bold: true
                    }

                    // The swatch always shows root.selectedColor.
                    Rectangle {
                        id: swatch
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 12
                        color: root.selectedColor
                        border.color: "#2f3547"
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: root.selectedColor.toString()
                            color: "#12141c"
                            font.pixelSize: 14
                            font.bold: true
                        }
                    }
                }
            }

            // Card: controls and feedback.
            Rectangle {
                Layout.preferredWidth: 320
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    Label {
                        Layout.fillWidth: true
                        text: "Try the dialog"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Open color dialog"
                        onClicked: root.openColorDialog()
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Reset to default blue"
                        onClicked: {
                            root.selectedColor = "#7aa2f7"
                            root.status = "Reset to default blue"
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        text: "Status: " + root.status
                        color: "#e79ac4"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Accepted: " + root.acceptedCount
                        color: "#5fd39a"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    // The ColorDialog itself. It is invisible until open() is called.
    ColorDialog {
        id: colorDialog

        title: "Choose a colour"

        // Runs when the user confirms with OK / Choose.
        onAccepted: {
            root.selectedColor = colorDialog.selectedColor
            root.acceptedCount += 1
            root.status = "Accepted → " + colorDialog.selectedColor
        }

        // Runs when the user cancels or closes the dialog.
        onRejected: {
            root.status = "Rejected — colour unchanged"
        }
    }
}
```

---

## 6. Line by line

### Imports and window

| Lines | What it does |
|---|---|
| `import QtQuick` | Gives `Window`, `Rectangle`, anchors. |
| `import QtQuick.Controls` | Gives `Label` and `Button`. |
| `import QtQuick.Layouts` | Gives `ColumnLayout`, `RowLayout` and `Layout.*` sizing. |
| `import QtQuick.Dialogs` | Makes `ColorDialog` available (backed by `Qt6::QuickDialogs2`). |
| `Window { id: root ... }` | Root window with dark background, minimum size and title `06.00 — ColorDialog`. |

### State and helper function

| Lines | What it does |
|---|---|
| `property color selectedColor: "#7aa2f7"` | Current previewed colour; binding in the swatch updates automatically when this changes. |
| `property string status: ...` | Text shown in the feedback card. |
| `property int acceptedCount: 0` | Incremented in `onAccepted`. |
| `function openColorDialog()` | Sets `colorDialog.selectedColor` to the current preview so the picker opens on the right colour, then calls `colorDialog.open()`. |

### Cards

| Part | What it does |
|---|---|
| Left `Rectangle` card | Card styling (surface colour, border, radius) and a `ColumnLayout` with a heading. |
| `Rectangle { id: swatch }` | The preview swatch. `color: root.selectedColor` is a binding, so it follows every accepted choice. Its label shows the colour as text. |
| Right `Rectangle` card | Button to open the dialog, reset button, status label and accepted counter. |
| `Button { text: "Open color dialog" }` | Calls `root.openColorDialog()` from `onClicked`. |
| Reset `Button` | Sets `selectedColor` back to `"#7aa2f7"` and updates `status`. |
| Status / count labels | Bind directly to `root.status` and `root.acceptedCount`; no extra handlers are needed. |

### `ColorDialog` block

| Line | What it does |
|---|---|
| `ColorDialog { id: colorDialog }` | Declares the dialog once; it is hidden until `open()`. |
| `title: "Choose a colour"` | Title bar text. |
| `onAccepted: { ... }` | Copies `colorDialog.selectedColor` into `root.selectedColor`, increments `acceptedCount`, and writes the status string. |
| `onRejected: { ... }` | Only updates `status`; the current colour is preserved. |

### `CMakeLists.txt` and `main.cpp`

| Part | What it does |
|---|---|
| `find_package(... QuickDialogs2)` | Finds the Qt Quick Dialogs module so the target can link `Qt6::QuickDialogs2`. |
| `qt_add_qml_module(... URI ColorDialogExample ...)` | Registers `Main.qml` as the `ColorDialogExample` module. |
| `engine.loadFromModule("ColorDialogExample", "Main")` | Loads the QML module from `main.cpp`. |

---

## 7. Common mistakes

- ❌ **Forgetting `import QtQuick.Dialogs`.** `ColorDialog is not a type` — add the import and link `Qt6::QuickDialogs2` in CMake.
- ❌ **Reading `selectedColor` before the dialog is accepted.** The dialog is open and the user may still cancel; apply the colour inside `onAccepted`.
- ❌ **Applying a colour in `onRejected`.** Cancelling must leave the previous UI colour unchanged.
- ❌ **Omitting `QuickDialogs2` from CMake.** The source preview with `qml Main.qml` may work if your Qt environment finds the module, but the built app's target does not deploy the dialogs plugin.
- ❌ **Writing `selectedColor: root.selectedColor` on the dialog and assigning back in `onAccepted`.** That mixes a binding with an assignment and makes the flow hard to reason about; copy the value in `openColorDialog()` instead.
- ❌ **Trying to lay out the dialog in the `RowLayout`.** Dialogs are non-visual objects; declare them at window level, not as layout children.
- ❌ **Using the old pre-Qt-6 property name `color`.** In Qt 6 the property is `selectedColor`.

---

## 8. Exercise

1. **Start from a different colour:** change the initial `selectedColor` to `"#5fd39a"` and verify the picker opens with green preselected.
2. **Add an "alpha" toggle:** add a `CheckBox` that sets a boolean property; before `open()`, toggle `colorDialog.options` as appropriate on your platform (or simply describe what the option flag changes).
3. **Keep a history:** replace the single `status` string with a `ListModel` or a `property var history: []`; in `onAccepted` append the chosen colour and show the last three colours as small swatches.
4. **Use `onSelectedColorChanged` for a live preview:** add a temporary `pendingColor` property updated in that handler, bind a second swatch to it, and only commit `selectedColor` in `onAccepted`.
5. **Add a "Cancel" keyboard scenario:** verify that pressing Escape or closing the dialog window fires `onRejected` and leaves the swatch unchanged.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Which module provides `ColorDialog`?** | `QtQuick.Dialogs`, backed in CMake by the `QuickDialogs2` component / `Qt6::QuickDialogs2` target. |
| **Does `open()` block the UI?** | No. It shows the dialog and returns; results arrive later through `accepted` / `rejected`. |
| **Which property holds the chosen colour?** | `selectedColor`. |
| **Where should I apply the colour?** | In `onAccepted`, after reading `selectedColor`. |
| **What does `onRejected` mean?** | The user cancelled or closed the dialog; keep the previous state. |
| **Can I preselect a colour?** | Yes — assign `colorDialog.selectedColor = currentColor` before calling `open()`. |
| **Why not bind `selectedColor` to the preview?** | The dialog writes `selectedColor` internally while the user picks, and you would also assign the preview result back; copy the value before opening and apply it after acceptance instead. |
| **Does the dialog need to be visible in my layout?** | No — it is non-visual; declare it at window level and call `open()`. |
| **Why link `Qt6::QuickDialogs2` in CMake?** | It is the module that provides the `QtQuick.Dialogs` plugin used by the built application. |

---

**Previous:** [Dialogs group](../README.md)  
**Next:** [01 — MessageDialog](../01.Messagedialog/README.md)
