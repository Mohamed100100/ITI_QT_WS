# 02 — CheckBox

> **Goal:** use checkboxes for independent boolean options, exclusive groups, and tristate selection.

**The one-sentence version:**

> `CheckBox` holds a `checked` boolean (and optionally a `checkState` for tristate); group several with `ButtonGroup.group` to make them exclusive.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing independent checkboxes, an exclusive ButtonGroup and a tristate Select all checkbox.](images/checkbox.png)

*Screenshot of the [`example/`](example) app — independent options, an exclusive `ButtonGroup`, and the tristate Select all box.*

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

`CheckBox` is a toggleable option. Each box is independent by default — the user can check any combination. Two features extend that:

- **`ButtonGroup.group: groupId`** — the attached property places the box in a group; a `ButtonGroup` is exclusive by default, so only one box in the group can be checked (radio-button behaviour).
- **`tristate: true`** — the box can show `Qt.Unchecked`, `Qt.PartiallyChecked`, or `Qt.Checked`. This is how a "Select all" box summarizes children.

```qml
import QtQuick
import QtQuick.Controls

CheckBox {
    text: "Enable notifications"
    checked: true
    onCheckedChanged: console.log(checked)
}
```

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `text` | `string` | `""` | Label shown next to the box |
| `checked` | `bool` | `false` | Two-state value (true/false) |
| `checkState` | `enum` | `Qt.Unchecked` | `Qt.Unchecked`, `Qt.PartiallyChecked`, `Qt.Checked` |
| `tristate` | `bool` | `false` | Allow the partially-checked state |
| `enabled` | `bool` | `true` | Disables the box (greyed out, no input) |
| `ButtonGroup.group` | attached | — | Assigns the box to a `ButtonGroup` |
| `ButtonGroup.exclusive` | `bool` | `true` | Whether the group keeps only one box checked |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `toggled()` → `onToggled` | The user changed `checked` |
| `checkedChanged()` → `onCheckedChanged` | `checked` changed (user or code) |
| `checkStateChanged()` → `onCheckStateChanged` | `checkState` changed (tristate) |
| `clicked()` → `onClicked` | The box was clicked |

For tristate boxes, `checkState` is the property to watch — `checked` is `true` only for `Qt.Checked`.

---

## 4. How the example is built

The example has three cards:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card 1: "Independent checkboxes"
    │   ├── CheckBox "Enable notifications" (checked)
    │   ├── CheckBox "Dark mode"
    │   └── CheckBox "Disabled option" (enabled: false)
    ├── RowLayout
    │   ├── Card 2: "Exclusive group"
    │   │   └── ButtonGroup + CheckBox Small / Medium / Large
    │   └── Card 3: "Tristate — Select all"
    │       ├── CheckBox allBox (tristate: true)
    │       └── CheckBox Apple / Pear / Plum
    └── Status bar
```

The `Select all` box is a pure summary: `syncSelection()` counts the three fruit boxes and sets `allBox.checkState` to `Unchecked` (0), `PartiallyChecked` (1–2) or `Checked` (3). Clicking it checks or clears all three.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 02.CheckBox / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — CheckBox.
// Goal  : show the three checkbox patterns:
//           • independent on/off options (checked, onCheckedChanged)
//           • an exclusive group (ButtonGroup.group) — like radio buttons
//           • a tristate "Select all" box (Qt.Unchecked / Qt.PartiallyChecked /
//             Qt.Checked)
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: CheckBox, ButtonGroup, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 720
    visible: true
    minimumWidth: 860
    minimumHeight: 660
    title: qsTr("09.02 — CheckBox")

    color: "#12141c"

    // Number of checked fruits; drives the tristate "Select all" box.
    property int checkedCount: 0
    // Status line text.
    property string status: "Ready"

    // Recompute the tristate checkbox from the three child checkboxes.
    function syncSelection() {
        let n = 0
        if (apple.checked) n += 1
        if (pear.checked) n += 1
        if (plum.checked) n += 1
        root.checkedCount = n

        if (n === 0)
            allBox.checkState = Qt.Unchecked
        else if (n === 3)
            allBox.checkState = Qt.Checked
        else
            allBox.checkState = Qt.PartiallyChecked
    }

    Component.onCompleted: syncSelection()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "CheckBox — a boolean option"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "CheckBox holds a checked state and, optionally, a tristate. Independent boxes let the user pick any combination; a ButtonGroup makes them exclusive like radio buttons."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — independent checkboxes
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "Independent checkboxes"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 4

                CheckBox {
                    text: "Enable notifications"
                    checked: true
                    onCheckedChanged: root.status = "notifications: " + (checked ? "on" : "off")
                }

                CheckBox {
                    text: "Dark mode"
                    onCheckedChanged: root.status = "dark mode: " + (checked ? "on" : "off")
                }

                CheckBox {
                    text: "Disabled option"
                    checked: true
                    enabled: false
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW — exclusive group and tristate
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 280
            spacing: 16

            // ================================================================
            // CARD 2 — exclusive group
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
                    text: "Exclusive group — one choice only"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                // ButtonGroup is exclusive by default: only one member can be
                // checked at a time. Assign a box to it with the attached
                // property ButtonGroup.group.
                ButtonGroup {
                    id: sizeGroup
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 4

                    CheckBox {
                        text: "Small"
                        checked: true
                        ButtonGroup.group: sizeGroup
                        onCheckedChanged: if (checked) root.status = "size: Small"
                    }

                    CheckBox {
                        text: "Medium"
                        ButtonGroup.group: sizeGroup
                        onCheckedChanged: if (checked) root.status = "size: Medium"
                    }

                    CheckBox {
                        text: "Large"
                        ButtonGroup.group: sizeGroup
                        onCheckedChanged: if (checked) root.status = "size: Large"
                    }
                }
            }

            // ================================================================
            // CARD 3 — tristate "Select all"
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
                    text: "Tristate — Select all"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 4

                    // tristate: true lets the box show three states.
                    // Qt.Unchecked, Qt.PartiallyChecked, Qt.Checked.
                    CheckBox {
                        id: allBox
                        text: "Select all (" + root.checkedCount + " / 3)"
                        tristate: true
                        onClicked: {
                            // Decide from the children, not from the click,
                            // so the parent stays a pure summary.
                            const turnOn = root.checkedCount < 3
                            apple.checked = turnOn
                            pear.checked = turnOn
                            plum.checked = turnOn
                            root.status = turnOn ? "selected all fruits" : "cleared all fruits"
                        }
                    }

                    CheckBox {
                        id: apple
                        text: "Apple"
                        onCheckedChanged: {
                            root.syncSelection()
                            root.status = "apple: " + (checked ? "on" : "off")
                        }
                    }

                    CheckBox {
                        id: pear
                        text: "Pear"
                        onCheckedChanged: {
                            root.syncSelection()
                            root.status = "pear: " + (checked ? "on" : "off")
                        }
                    }

                    CheckBox {
                        id: plum
                        text: "Plum"
                        onCheckedChanged: {
                            root.syncSelection()
                            root.status = "plum: " + (checked ? "on" : "off")
                        }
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
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `checked: true` | Starts checked |
| `onCheckedChanged: ...` | Runs whenever the state changes |
| `ButtonGroup { id: sizeGroup }` | Declares an exclusive group |
| `ButtonGroup.group: sizeGroup` | Attaches a `CheckBox` to that group |
| `tristate: true` | Enables `Qt.PartiallyChecked` |
| `checkState = Qt.PartiallyChecked` | Shows the "some children checked" state |
| `property int checkedCount: 0` | Keeps the "Select all (n / 3)" label in sync |
| `function syncSelection()` | Recomputes the parent state from the children |
| `Component.onCompleted: syncSelection()` | Runs once at start-up to initialise the label |
| `enabled: false` | A disabled checkbox — still visible, no input |

---

## 7. Common mistakes

- ❌ **Comparing `checkState` with `true`/`false`.** Use `Qt.Checked`, `Qt.Unchecked`, `Qt.PartiallyChecked`.
- ❌ **Expecting two checkboxes to be exclusive without a group.** They are independent unless attached to a `ButtonGroup`.
- ❌ **Using a `ButtonGroup` and expecting an already-checked box to uncheck.** Exclusive groups keep one box checked.
- ❌ **Using `onClicked` to react to tristate changes.** The click may change state in a way you did not expect — watch `onCheckStateChanged` and compute the target from your data.
- ❌ **Binding `checked` and also letting the user toggle it.** A binding is overwritten when the user clicks; use a handler + a separate source of truth.
- ❌ **Forgetting `import QtQuick.Controls`.** `CheckBox` and `ButtonGroup` are Controls types.

---

## 8. Exercise

1. Add a `CheckBox` that toggles the window's background between two colors (bind the `Rectangle`'s `color` to `checked`).
2. Add a "Select all" `CheckBox` for the independent card's boxes, reusing the tristate pattern from Card 3.
3. Change the exclusive `ButtonGroup` to `exclusive: false` and observe that multiple sizes can be checked at once.
4. Connect `onToggled` on one box and `onCheckedChanged` on another; log which fires and when.
5. **Stretch:** build a small form with two groups (size and color) plus a summary label that lists the selected size and color.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I make only one checkbox selectable?** | Put them in a `ButtonGroup` and set `ButtonGroup.group: group`. |
| **What is a tristate checkbox for?** | Summarizing other checkboxes ("Select all" showing partial when some are checked). |
| **What is the difference between `checked` and `checkState`?** | `checked` is boolean; `checkState` also has `Qt.PartiallyChecked`. |
| **How do I disable a checkbox?** | `enabled: false`. |
| **How do I react to a user toggle?** | `onToggled` (user only) or `onCheckedChanged` (any change). |
| **Does a checkbox support keyboard input?** | Yes — `AbstractButton` handles Space/Enter and focus. |
| **Can I style it?** | Yes — override `indicator` and `contentItem`, or set a different Controls style. |

---

**Previous:** [01 — BusyIndicator](../01.BusyIndicator/README.md)  
**Next:** [03 — ComboBox](../03.ComboBox/README.md)
