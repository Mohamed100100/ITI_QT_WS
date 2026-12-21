# 01 — MessageDialog

> **Goal:** use the built-in `MessageDialog` to ask the user a question with a title, message, informative text and standard buttons, then react to the answer with `onAccepted` and `onRejected`.

**The one-sentence version:**

> Declare one `MessageDialog` with `text`, `informativeText` and `buttons: MessageDialog.Ok | MessageDialog.Cancel`, call `open()`, and handle `onAccepted` / `onRejected` (and optionally `onButtonClicked`).

This topic is part of [chapter 06 — QML More Elements](../../README.md) — second topic in the [Dialogs group](../README.md).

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

`MessageDialog` is the standard message box from `QtQuick.Dialogs`. It shows a title, a main message (`text`), optional additional information (`informativeText`) and a set of standard buttons (`buttons`). It is the QML equivalent of `QMessageBox` and is ideal for confirmations, warnings and simple notifications where a custom popup is not needed.

```text
MessageDialog
├── title            "Confirm action"
├── text             "Apply the new Wi-Fi profile?"          ← main question
├── informativeText  "The device will disconnect …"           ← extra detail
└── buttons          MessageDialog.Ok | MessageDialog.Cancel
        │
        ├── OK ──────► accepted() ──► onAccepted
        └── Cancel ──► rejected() ──► onRejected
```

### Standard buttons and acceptance

`buttons` is a **flag combination** of standard buttons. Use the bitwise OR operator `|` to show more than one:

```qml
buttons: MessageDialog.Ok | MessageDialog.Cancel
// or
buttons: MessageDialog.Yes | MessageDialog.No
```

Common flags include `Ok`, `Cancel`, `Yes`, `No`, `Save`, `Open`, `Close`, `Apply`, `Retry`, `Ignore`, `Abort`. The dialog decides whether a button accepts or rejects the dialog based on its standard role:

- **Accepting buttons** (`Ok`, `Yes`, `Save`, ...) → `onAccepted`
- **Rejecting buttons** (`Cancel`, `No`, `Close`, ...) → `onRejected`

If you need to distinguish individual buttons (for example Ok vs Apply), connect to `onButtonClicked` as the example does. `onAccepted` / `onRejected` are still the right place for the common yes/no flow.

The reference lessons (`11.Dialog/01.Messagedialog` and `OnSession/session_4/dialogue/Main.qml`) show the same basics: a button opens the dialog, `buttons` combines `MessageDialog.Ok | MessageDialog.Cancel`, and `onAccepted` / `onRejected` log the user's choice.

---

## 2. Key properties and API

### `MessageDialog` properties

| Member | Type | Default | Meaning |
|---|---|---|---|
| `title` | `string` | `""` | Title bar text of the dialog |
| `text` | `string` | `""` | Main question or message (the large text) |
| `informativeText` | `string` | `""` | Secondary explanation shown under the main text |
| `detailedText` | `string` | `""` | Extra detail, often shown behind a "Show details" expander depending on the platform |
| `buttons` | `StandardButtons` flags | platform default | Which standard buttons appear; combine flags with `\|` |
| `visible` | `bool` | `false` | Whether the dialog is showing; normally use `open()` / `close()` |
| `modality` | `Qt::WindowModality` | platform default | Whether the dialog blocks its parent window |
| `result` | `int` | `0` | `MessageDialog.Accepted` or `MessageDialog.Rejected` |

### Common standard button flags

| Flag | Typical role | Triggers |
|---|---|---|
| `MessageDialog.Ok` | Accept | `accepted` |
| `MessageDialog.Cancel` | Reject | `rejected` |
| `MessageDialog.Yes` | Accept | `accepted` |
| `MessageDialog.No` | Reject | `rejected` |
| `MessageDialog.Close` | Reject | `rejected` |
| `MessageDialog.Save`, `MessageDialog.Apply` | Accept | `accepted` |
| `MessageDialog.Retry` | Accept | `accepted` |
| `MessageDialog.Abort`, `MessageDialog.Ignore` | Reject / role-specific | inspect with `buttonClicked` if needed |

### Why `Ok | Cancel`?

`Ok` means "proceed with the action" and `Cancel` means "do not proceed". The `accepted` / `rejected` split then maps directly to the branch in your handler: apply the change in `onAccepted`, leave everything as it was in `onRejected`. For a three-way question (Yes / No / Cancel) you would include all three flags and distinguish them in `onButtonClicked`.

### Supporting QML concepts in the example

| Concept in `Main.qml` | Syntax | Purpose |
|---|---|---|
| Message text | `text: "Apply the new Wi-Fi profile?"` | Main question |
| Extra explanation | `informativeText: "The device will ..."` | Secondary line |
| Button flags | `buttons: MessageDialog.Ok \| MessageDialog.Cancel` | Two standard buttons |
| Opening | `messageDialog.open()` | Show the dialog from a `Button` |
| Result counters | `acceptedCount`, `rejectedCount` | Visible feedback in the UI |

---

## 3. Signals, methods and handlers

### Handlers on `MessageDialog`

| Handler | Fires when | Typical use |
|---|---|---|
| `onAccepted` | An accepting button (`Ok`, `Yes`, ...) is clicked | Perform the confirmed action |
| `onRejected` | A rejecting button (`Cancel`, `No`, ...) is clicked or the dialog is closed | Cancel the action / do nothing |
| `onButtonClicked: function(button, role)` | Any button is clicked; receives the specific `StandardButton` and its `ButtonRole` | Distinguish between several accepting or rejecting buttons |

### The example's handlers

```qml
MessageDialog {
    id: messageDialog
    title: "Confirm action"
    text: "Apply the new Wi-Fi profile?"
    informativeText: "The device will disconnect and reconnect with the updated settings."
    buttons: MessageDialog.Ok | MessageDialog.Cancel

    onAccepted: {
        root.acceptedCount += 1
        root.status = "Accepted — OK clicked"
    }

    onRejected: {
        root.rejectedCount += 1
        root.status = "Rejected — Cancel clicked or closed"
    }

    onButtonClicked: function(button, role) {
        if (button === MessageDialog.Ok) {
            root.lastButton = "Ok (role " + role + ")"
        } else if (button === MessageDialog.Cancel) {
            root.lastButton = "Cancel (role " + role + ")"
        } else {
            root.lastButton = "Other (role " + role + ")"
        }
    }
}
```

### How the signals relate to each other

Clicking **OK** fires `buttonClicked(MessageDialog.Ok, ...)` **and** `accepted()`. Clicking **Cancel** fires `buttonClicked(MessageDialog.Cancel, ...)` **and** `rejected()`. That means you can handle the simple yes/no flow with `onAccepted` / `onRejected` only, and add `onButtonClicked` when the same acceptance outcome needs to know which specific button was used. The example updates `lastButton` in `onButtonClicked` while keeping the main status logic in `onAccepted` / `onRejected`.

### Methods

| Method | Meaning |
|---|---|
| `open()` | Show the dialog and return immediately |
| `close()` | Hide the dialog without accepting |
| `accept()` / `reject()` | Finish the dialog programmatically as accepted or rejected |
| `done(result)` | Finish with a specific result code |

`open()` is non-blocking just like `ColorDialog.open()`: the handler runs later when the user chooses a button.

---

## 4. How the example is built

### Project structure

```text
06.QML_More_Elements/
└── 00.Dialogs/
    └── 01.Messagedialog/
        ├── README.md
        └── example/
            ├── CMakeLists.txt   # links Quick, QuickControls2, QuickLayouts, QuickDialogs2
            ├── main.cpp         # starts QGuiApplication + QQmlApplicationEngine
            └── Main.qml         # summary card + MessageDialog + feedback card
```

### Build configuration

Like `ColorDialog`, `MessageDialog` comes from `QtQuick.Dialogs`, so the dialog example links the extra module:

```cmake
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts QuickDialogs2)

qt_add_qml_module(appMessageDialogExample
    URI MessageDialogExample
    VERSION 1.0
    QML_FILES
        Main.qml
)

target_link_libraries(appMessageDialogExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts Qt6::QuickDialogs2
)
```

### Layout of `Main.qml`

1. **Window and state** — `status`, `lastButton`, `acceptedCount` and `rejectedCount`.
2. **Header** — title and a one-line description.
3. **Left card** — a readable summary of the dialog configuration (`title`, `text`, `informativeText`, `buttons`). This is useful in a revision example because every configured property is visible at a glance.
4. **Right card** — the "Open message dialog" button and live feedback labels for the status, last button and counters.
5. **`MessageDialog` object** — declared at window level, hidden until `open()` is called from the button.

### Why keep separate counters?

The dialog itself only reports events; it has no memory of how many times it was used. Storing `acceptedCount`, `rejectedCount`, `status` and `lastButton` in `Main.qml` demonstrates the typical pattern: **the parent owns the application state, the dialog only reports what happened**. That keeps the UI easy to test — clicking OK increments one label, clicking Cancel increments another.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml) below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 06.QML_More_Elements / 00.Dialogs / 01.Messagedialog / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : MessageDialog — a standard message box with a title, main text,
//         optional informative text and a combination of standard buttons.
//
// `open()` shows the dialog. Clicking an accepting button (Ok, Yes, ...) emits
// `accepted`; clicking Cancel/No or closing the dialog emits `rejected`.
// `buttonClicked(button, role)` reports exactly which button was pressed.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// QtQuick.Dialogs: MessageDialog and the other standard dialogs.
import QtQuick.Dialogs

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 860
    height: 560
    minimumWidth: 620
    minimumHeight: 460
    visible: true
    title: qsTr("06.01 — MessageDialog")
    color: "#12141c"

    // Feedback shown in the window after the dialog is used.
    property string status: "No dialog opened yet"
    property string lastButton: "—"
    property int acceptedCount: 0
    property int rejectedCount: 0

    // Shows the pre-configured dialog.
    function openMessageDialog() {
        messageDialog.open()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "MessageDialog — ask the user a question"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "MessageDialog combines a title, main text, informative text and standard button flags. Handle the user's answer with onAccepted and onRejected."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Card: the dialog configuration shown as a readable summary.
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
                    spacing: 12

                    Label {
                        text: "Configured dialog"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "title: \"Confirm action\""
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "text: \"Apply the new Wi-Fi profile?\""
                        color: "#c0caf5"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "informativeText: \"The device will disconnect and reconnect with the updated settings.\""
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "buttons: MessageDialog.Ok | MessageDialog.Cancel"
                        color: "#5fd39a"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // Card: trigger and live feedback.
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
                    spacing: 12

                    Button {
                        Layout.fillWidth: true
                        text: "Open message dialog"
                        onClicked: root.openMessageDialog()
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        text: "Status: " + root.status
                        color: "#e79ac4"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Last button: " + root.lastButton
                        color: "#c0caf5"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Accepted: " + root.acceptedCount
                        color: "#5fd39a"
                        font.pixelSize: 13
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Rejected: " + root.rejectedCount
                        color: "#f7768e"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    // The MessageDialog itself. It is hidden until open() is called.
    MessageDialog {
        id: messageDialog

        // Title shown in the dialog's title bar.
        title: "Confirm action"

        // Main question / message text.
        text: "Apply the new Wi-Fi profile?"

        // Extra explanation shown under the main text.
        informativeText: "The device will disconnect and reconnect with the updated settings."

        // Standard buttons combined with the bitwise OR operator.
        buttons: MessageDialog.Ok | MessageDialog.Cancel

        // Fires for accepting buttons such as Ok or Yes.
        onAccepted: {
            root.acceptedCount += 1
            root.status = "Accepted — OK clicked"
        }

        // Fires for Cancel/No or when the dialog is closed.
        onRejected: {
            root.rejectedCount += 1
            root.status = "Rejected — Cancel clicked or closed"
        }

        // Reports the exact standard button that was pressed.
        onButtonClicked: function(button, role) {
            if (button === MessageDialog.Ok) {
                root.lastButton = "Ok (role " + role + ")"
            } else if (button === MessageDialog.Cancel) {
                root.lastButton = "Cancel (role " + role + ")"
            } else {
                root.lastButton = "Other (role " + role + ")"
            }
        }
    }
}
```

---

## 6. Line by line

### Imports and window

| Lines | What it does |
|---|---|
| `import QtQuick`, `QtQuick.Controls`, `QtQuick.Layouts` | Layout and controls used by the cards and buttons. |
| `import QtQuick.Dialogs` | Makes `MessageDialog` available. |
| `Window { id: root ... }` | Dark window with title `06.01 — MessageDialog`. |

### State and helper function

| Member | What it does |
|---|---|
| `status` | Main feedback string, e.g. `"Accepted — OK clicked"`. |
| `lastButton` | Filled by `onButtonClicked` with the specific standard button and role. |
| `acceptedCount` / `rejectedCount` | Separate counters for the two outcomes. |
| `openMessageDialog()` | Calls `messageDialog.open()`; keeping the call in a function makes the button handler short and clear. |

### Layout and cards

| Part | What it does |
|---|---|
| Header labels | Title + explanation of `title`, `text`, `informativeText` and `buttons`. |
| Left `Rectangle` card | Displays the exact strings and the `Ok \| Cancel` flag combination, colour-coded for readability. |
| Open `Button` | Triggers `root.openMessageDialog()` in `onClicked`. |
| Feedback labels | Bind to `root.status`, `root.lastButton`, `root.acceptedCount` and `root.rejectedCount` — updates are automatic. |

### `MessageDialog` block

| Line | What it does |
|---|---|
| `MessageDialog { id: messageDialog }` | Creates one dialog object at window level; invisible until opened. |
| `title: "Confirm action"` | Dialog title bar text. |
| `text: "Apply the new Wi-Fi profile?"` | Main question. |
| `informativeText: "The device will ..."` | Additional explanation below the main text. |
| `buttons: MessageDialog.Ok \| MessageDialog.Cancel` | Shows two standard buttons using bitwise OR of flags. |
| `onAccepted` | Increments `acceptedCount` and sets `status` to the accepted message. |
| `onRejected` | Increments `rejectedCount` and sets `status` to the rejected message. |
| `onButtonClicked: function(button, role)` | Compares the `button` parameter with `MessageDialog.Ok` and `MessageDialog.Cancel` and stores a description with the role. |

### CMake and `main.cpp`

| Part | What it does |
|---|---|
| `find_package(... QuickDialogs2)` + `target_link_libraries(... Qt6::QuickDialogs2)` | Makes the `QtQuick.Dialogs` plugin available to the built executable. |
| `qt_add_qml_module` | Registers `Main.qml` under URI `MessageDialogExample`. |
| `engine.loadFromModule("MessageDialogExample", "Main")` | Loads the module from `main.cpp`. |

---

## 7. Common mistakes

- ❌ **Forgetting `import QtQuick.Dialogs` or `Qt6::QuickDialogs2`.** The dialog type will not resolve or the built app will not deploy the plugin.
- ❌ **Calling `open()` on a dialog that is not in the window's object tree.** Declare the `MessageDialog` as a child of the window (or another object with a window context) so it has a parent window.
- ❌ **Using `accepted` for all buttons.** Cancel and No trigger `rejected`; handle both signals when offering more than one button.
- ❌ **Using booleans or custom strings for `buttons`.** It expects standard button flags combined with `|`, such as `MessageDialog.Ok | MessageDialog.Cancel`.
- ❌ **Treating `onRejected` as an error.** The user simply chose not to continue — keep existing state and optionally update a status message.
- ❌ **Trying to place `MessageDialog` inside a layout.** It is a non-visual dialog object; put it at window level.
- ❌ **Ignoring the `role` parameter in `onButtonClicked`.** The same button flag can have different roles on different platforms; use the button flag for identity and `role` for its meaning if needed.
- ❌ **Assuming the dialog blocks the code after `open()`.** Like all Qt Quick dialogs, it is asynchronous; do the follow-up work in the signal handlers.

---

## 8. Exercise

1. **Add a second question:** create a second `MessageDialog` with `buttons: MessageDialog.Yes | MessageDialog.No` and a button that opens it; report which was selected in `status`.
2. **Ask before resetting:** make the "reset" action open this dialog first; only clear `acceptedCount` / `rejectedCount` in `onAccepted`.
3. **Show details:** add `detailedText` with a longer technical explanation and observe how your platform displays it.
4. **Use only `onButtonClicked`:** remove `onAccepted` / `onRejected`, update all feedback from `onButtonClicked(button, role)` by comparing against the standard button flags, and note why the split handlers are usually more convenient.
5. **Build a confirm helper pattern:** add a function `ask(title, message)` that assigns `messageDialog.title` and `messageDialog.text` before calling `open()`, and reuse it from two buttons.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Which module provides `MessageDialog`?** | `QtQuick.Dialogs` (CMake component `QuickDialogs2`, target `Qt6::QuickDialogs2`). |
| **How do I show OK and Cancel?** | `buttons: MessageDialog.Ok \| MessageDialog.Cancel`. |
| **How do I react to OK vs Cancel?** | `onAccepted` for OK/Yes/accepting buttons, `onRejected` for Cancel/No/closing. |
| **How do I know exactly which button was pressed?** | Use `onButtonClicked: function(button, role)` and compare `button` with `MessageDialog.Ok`, `MessageDialog.Cancel`, etc. |
| **What is the difference between `text` and `informativeText`?** | `text` is the main question/message; `informativeText` is the smaller explanatory text below it. |
| **Can I use three or more buttons?** | Yes — OR the flags together and distinguish the choice in `onButtonClicked`. |
| **Does `open()` block until the user answers?** | No; it returns immediately and handlers fire later. |
| **Does the dialog store the user's choice?** | Not as application state; your `onAccepted` / `onRejected` handlers should update your own properties. |
| **Why declare the dialog outside the cards?** | It is a non-visual object; placing it at window level keeps layout code clean and gives it the window as its parent. |

---

**Previous:** [00 — ColorDialog](../00.ColorDialog/README.md)  
**Next:** [00 — Transforms](../../01.Transforms_and_Animations/00.Transforms/README.md)
