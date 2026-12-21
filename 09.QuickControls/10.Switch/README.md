# 10 — Switch

> **Goal:** use the sliding on/off toggle, react to state changes, and let it drive other properties.

**The one-sentence version:**

> `Switch` is a two-state control with a `checked` boolean and the familiar sliding look; use it for settings that apply immediately.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing Switch controls for settings and for driving other properties.](images/switch.png)

*Screenshot of the [`example/`](example) app — Wi-Fi / Bluetooth settings switches and switches driving other properties.*

---

## Table of contents

1. [What it is](#1-what-it-is)
2. [Key properties](#2-key-properties)
3. [Signals and handlers](#3-signals-and-handlers)
4. [How the example is built](#4-how-the-example-is-built)
5. [Example in this folder](#5-example-in-this-folder)
6. [Line by line](#6-line-by-line)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)
9. [Quick Q&A](#9-quick-qa)

---

## 1. What it is

`Switch` is an on/off toggle rendered as a sliding thumb.

```qml
import QtQuick
import QtQuick.Controls

Switch {
    text: "Wi-Fi"
    checked: true
    onCheckedChanged: console.log("Wi-Fi:", checked ? "ON" : "OFF")
}
```

Like every control in this chapter it is an `AbstractButton`, so it supports `text`, `checked`, `enabled`, focus, keyboard activation and `ButtonGroup`. The difference from [`CheckBox`](../02.CheckBox/README.md) is mostly semantics:

- **CheckBox** — a choice in a form ("I agree", "Option A and B").
- **Switch** — an immediate on/off setting ("Wi-Fi", "Dark mode") that typically takes effect at once.

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `checked` | `bool` | `false` | On (`true`) / off (`false`) state |
| `text` | `string` | `""` | Label shown next to the switch |
| `enabled` | `bool` | `true` | Disables the switch |
| `position` | `real` (read-only) | — | Thumb position `0..1` (useful for custom styling) |
| `pressed` | `bool` (read-only) | `false` | `true` while pressed |
| `checkable` | `bool` | `true` | Inherited; switch is always checkable |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `toggled()` → `onToggled` | The user flipped the switch |
| `checkedChanged()` → `onCheckedChanged` | `checked` changed (user or code) |
| `clicked()` → `onClicked` | The switch was clicked |
| `positionChanged()` → `onPositionChanged` | The thumb animates between positions |

Use `onCheckedChanged` for driving state; `onToggled` if you only want to react to the user's action.

---

## 4. How the example is built

The example has two cards plus a status bar:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── RowLayout
    │   ├── Card 1: Wi-Fi and Bluetooth
    │   │   ├── Switch "Wi-Fi" + Label status
    │   │   └── Switch "Bluetooth" + Label status
    │   └── Card 2: A switch driving other properties
    │       ├── Switch "Show secret message"
    │       ├── Label "You found the secret!" (visible bound to checked)
    │       ├── Switch "Disabled switch" (enabled: false)
    │       └── Hint label
    └── Status bar
```

The two settings switches update both their own status `Label`s and the shared status bar. In Card 2, the secret message's `visible` property is bound directly to `secretSwitch.checked`.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 10.Switch / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Switch.
// Goal  : show the on/off switch:
//           • checked is the on/off state, text is the label
//           • onCheckedChanged / onToggled react to changes
//           • a switch can drive other properties (visible, enabled, …)
//           • Switch vs CheckBox: a switch is an action, a checkbox is a choice
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: Switch, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 700
    visible: true
    minimumWidth: 860
    minimumHeight: 640
    title: qsTr("09.10 — Switch")

    color: "#12141c"

    // Status line text.
    property string status: "Ready"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Switch — a sliding on/off toggle"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Switch is a two-state control with the familiar sliding look. `checked` holds the state; `onCheckedChanged` and `onToggled` tell you when it flips. Use a Switch for settings that take effect immediately."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 320
            spacing: 16

            // ================================================================
            // CARD 1 — settings switches
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 16
                    text: "1 · Settings — Wi-Fi and Bluetooth"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 6

                    Switch {
                        id: wifiSwitch
                        text: "Wi-Fi"
                        onCheckedChanged: {
                            wifiStatus.text = checked ? "Wi-Fi is ON" : "Wi-Fi is OFF"
                            root.status = "Wi-Fi: " + (checked ? "ON" : "OFF")
                        }
                    }

                    Label {
                        id: wifiStatus
                        text: "Wi-Fi is OFF"
                        color: "#7c86a8"
                        font.pixelSize: 12
                        leftPadding: 16
                    }

                    Switch {
                        id: bluetoothSwitch
                        text: "Bluetooth"
                        onCheckedChanged: {
                            bluetoothStatus.text = checked ? "Bluetooth is ON" : "Bluetooth is OFF"
                            root.status = "Bluetooth: " + (checked ? "ON" : "OFF")
                        }
                    }

                    Label {
                        id: bluetoothStatus
                        text: "Bluetooth is OFF"
                        color: "#7c86a8"
                        font.pixelSize: 12
                        leftPadding: 16
                    }
                }
            }

            // ================================================================
            // CARD 2 — switch driving other properties
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 16
                    text: "2 · A switch driving other properties"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    Switch {
                        id: secretSwitch
                        text: "Show secret message"
                        onToggled: root.status = "secret message: "
                                               + (checked ? "shown" : "hidden")
                    }

                    // The label's visibility is bound to the switch state.
                    Label {
                        text: "You found the secret!"
                        visible: secretSwitch.checked
                        color: "#7aa2f7"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Switch {
                        text: "Disabled switch"
                        checked: true
                        enabled: false
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Switch also has checked, text and position; the whole control is just a styled AbstractButton, so it works with ButtonGroup too."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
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

        Item { Layout.fillHeight: true }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `Switch { text: "Wi-Fi" }` | The toggle with its label |
| `onCheckedChanged: ...` | Reacts to any state change |
| `wifiStatus.text = checked ? "…" : "…"` | Updates a sibling label |
| `onToggled` | Reacts only to user toggles |
| `visible: secretSwitch.checked` | Binding on another item's property |
| `enabled: false` | A disabled switch (still visible) |
| `root.status = ...` | Writes the shared status bar text |

---

## 7. Common mistakes

- ❌ **Binding `checked: someCondition` and then expecting user toggles to work.** A binding is replaced when the user flips the switch; keep a property on a parent and bind `checked: parent.someFlag`, then update `someFlag` in `onToggled`.
- ❌ **Using a `Switch` for every boolean choice in a form.** CheckBoxes read better for independent options; switches are for settings that apply immediately.
- ❌ **Forgetting `import QtQuick.Controls`.** `Switch` and `Label` are Controls types.
- ❌ **Styling only `indicator`.** A Switch is drawn with `indicator`/`contentItem`; if you need a custom look, override both consistently or switch the Controls style.
- ❌ **Using `onClicked` to read the *new* state.** Read `checked` in `onToggled` / `onCheckedChanged` instead.
- ❌ **Disabling with `visible: false`.** Use `enabled: false` to keep the layout stable.

---

## 8. Exercise

1. Bind the window background color to the `Dark mode` switch on the Settings tab of [`11.Pages_TabBar`](../11.Pages_TabBar/README.md).
2. Add a `Switch` that disables another switch (`enabled: !master.checked`).
3. Put two switches in a `ButtonGroup` and see that they become exclusive.
4. Show the thumb `position` in a label while toggling to watch the animation.
5. **Stretch:** build a small settings panel with three switches and a summary label ("2 of 3 enabled").

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I read the state?** | `checked` (boolean). |
| **What is the difference from `CheckBox`?** | Same API family; `Switch` is for immediate on/off settings, `CheckBox` for form choices. |
| **How do I react to a toggle?** | `onToggled` (user) or `onCheckedChanged` (any change). |
| **How do I set it on by default?** | `checked: true`. |
| **Why doesn't my binding work after clicking?** | Clicking overwrites a bound `checked`. Bind to a parent property and update that property in the handler. |
| **Can it be disabled?** | `enabled: false`. |
| **Can I use it in a group?** | Yes — `ButtonGroup` works with any `AbstractButton`. |
| **How do I style it?** | Override `indicator` and `contentItem`, or change the Controls style. |

---

**Previous:** [09 — Slider](../09.Slider/README.md)  
**Next:** [11 — Pages + TabBar](../11.Pages_TabBar/README.md)
