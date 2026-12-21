# 00 — Button

> **Goal:** learn the standard push button — its visual variants, checkable mode, and the click lifecycle.

**The one-sentence version:**

> `Button` is a clickable control with `text`, a `clicked` signal, and built-in variants (`highlighted`, `flat`, `enabled`, `checkable`).

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing standard, highlighted, flat, disabled and checkable buttons with a RoundButton counter and status bar.](images/button.png)

*Screenshot of the [`example/`](example) app — standard, highlighted, flat and disabled buttons, checkable style buttons, `RoundButton` counters and the live status bar.*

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

`Button` is the basic push button of **Qt Quick Controls**. It is a styled `AbstractButton` that already handles hover, press, focus and keyboard activation, so you put the text on `text` and react to `onClicked` instead of wiring a `MouseArea` yourself.

```qml
import QtQuick
import QtQuick.Controls

Button {
    text: "Save"
    onClicked: console.log("saved")
}
```

`Button`, like every control in this chapter, comes from `QtQuick.Controls` — **not** from `QtQuick`. `RoundButton` is the same control with a circular shape; it is handy for `+`, `−` and icon-style actions.

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `text` | `string` | `""` | The label shown on the button |
| `enabled` | `bool` | `true` | Greys the button out and blocks input |
| `highlighted` | `bool` | `false` | Draws the button with the style's accent color |
| `flat` | `bool` | `false` | No background until hovered or pressed |
| `checkable` | `bool` | `false` | Turns the button into a two-state toggle |
| `checked` | `bool` | `false` | The current state when `checkable` is `true` |
| `pressed` | `bool` (read-only) | `false` | `true` while the button is held down |
| `autoRepeat` | `bool` | `false` | Keep emitting `clicked` while held |
| `icon.source` | `url` | `""` | Optional icon next to the text |
| `display` | `enum` | style | Whether to show text, icon or both |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `clicked()` → `onClicked` | A full press-and-release inside the button completed |
| `pressed()` → `onPressed` | The mouse/touch went down on the button |
| `released()` → `onReleased` | The mouse/touch was released (inside or outside) |
| `canceled()` → `onCanceled` | The press was cancelled (release outside) |
| `doubleClicked()` → `onDoubleClicked` | A double click occurred |
| `pressAndHold()` → `onPressAndHold` | The button was held down long enough |
| `toggled()` → `onToggled` | Only for checkable buttons: `checked` changed by the user |

---

## 4. How the example is built

The example is a single window with three cards:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card 1: "Variants"
    │   ├── Button "Standard"
    │   ├── Button "Highlighted"  (highlighted: true)
    │   ├── Button "Flat"         (flat: true)
    │   └── Button "Disabled"     (enabled: false)
    ├── RowLayout
    │   ├── Card 2: "Checkable buttons"
    │   │   └── 3 × Button with checkable: true
    │   └── Card 3: "RoundButton and click signals"
    │       ├── RoundButton "+" / Label count / RoundButton "−"
    │       └── Button watching pressed → released → clicked
    └── Status bar: Label showing the last action
```

Every button writes its message into the window's `status` property, and the status bar is bound to it — so you can see exactly which signal fired.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 00.Button / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Button (and RoundButton).
// Goal  : show the button's variants and signals:
//           • text, highlighted, flat, enabled
//           • checkable / checked / toggled
//           • RoundButton
//           • pressed → released → clicked lifecycle
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item, property bindings.
import QtQuick

// QtQuick.Controls: Button, RoundButton, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout and the Layout.* attached properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 760
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("09.00 — Button")

    // Window background color.
    color: "#12141c"

    // Status line text, updated by the buttons below.
    property string status: "Ready — click a button"
    // Counter for the RoundButton demo.
    property int count: 0

    // Outer page stack.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Button — a clickable control"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Button is Qt Quick Controls' push button. It comes with text, visual variants (highlighted, flat, disabled), an optional checkable mode and signals for every stage of a click."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — the visual variants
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
                text: "Variants — standard, highlighted, flat, disabled"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 12

                // Normal button: uses the style's accent color on press.
                Button {
                    text: "Standard"
                    onClicked: root.status = "Standard clicked"
                }

                // highlighted: true gives the button the style's accent color.
                Button {
                    text: "Highlighted"
                    highlighted: true
                    onClicked: root.status = "Highlighted clicked"
                }

                // flat: true removes the background until hovered/pressed.
                Button {
                    text: "Flat"
                    flat: true
                    onClicked: root.status = "Flat clicked"
                }

                // enabled: false greys the button and blocks all input.
                Button {
                    text: "Disabled"
                    enabled: false
                }

                // Spacer: pushes the buttons to the left.
                Item { Layout.fillWidth: true }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW — checkable buttons and RoundButton
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 280
            spacing: 16

            // ================================================================
            // CARD 2 — checkable buttons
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
                    text: "Checkable buttons — toggle on/off"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    // checkable: true turns the button into a two-state button.
                    // `checked` holds the state and `toggled` fires on change.
                    Button {
                        text: "Bold"
                        checkable: true
                        Layout.fillWidth: true
                        onToggled: root.status = "Bold: " + (checked ? "ON" : "OFF")
                    }

                    Button {
                        text: "Italic"
                        checkable: true
                        Layout.fillWidth: true
                        onToggled: root.status = "Italic: " + (checked ? "ON" : "OFF")
                    }

                    Button {
                        text: "Underline"
                        checkable: true
                        checked: true
                        Layout.fillWidth: true
                        onToggled: root.status = "Underline: " + (checked ? "ON" : "OFF")
                    }
                }
            }

            // ================================================================
            // CARD 3 — RoundButton and the click lifecycle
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
                    text: "RoundButton and click signals"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    // RoundButton is a circular Button — good for + / − / icons.
                    RowLayout {
                        spacing: 12

                        RoundButton {
                            text: "+"
                            onClicked: {
                                root.count += 1
                                root.status = "RoundButton + → count " + root.count
                            }
                        }

                        Label {
                            text: "Count: " + root.count
                            color: "white"
                            font.pixelSize: 18
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                        }

                        RoundButton {
                            text: "−"
                            onClicked: {
                                root.count = Math.max(0, root.count - 1)
                                root.status = "RoundButton − → count " + root.count
                            }
                        }
                    }

                    // Shows the three main signals in order.
                    Button {
                        text: "Watch pressed / released / clicked"
                        Layout.fillWidth: true
                        onPressed: root.status = "pressed"
                        onReleased: root.status = "released"
                        onClicked: root.status = "clicked (after released)"
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Tip: `clicked` fires only after a press and a release inside the button."
                        color: "#7c86a8"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS BAR — reflects the last action.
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
| `property string status: "Ready …"` | Stores the text shown in the status bar |
| `highlighted: true` | Uses the style's accent color |
| `flat: true` | Removes the normal background (checkable flat buttons are common in toolbars) |
| `enabled: false` | Disables the button completely |
| `checkable: true` | Makes the button keep an on/off state in `checked` |
| `onToggled` | Fires when the user flips a checkable button |
| `RoundButton` | A circular `Button` — the `+` / `−` pair modifies `root.count` |
| `onPressed` / `onReleased` / `onClicked` | Show the order of the click lifecycle in the status bar |
| `Item { Layout.fillWidth: true }` | Spacer that pushes buttons to the left inside a `RowLayout` |

---

## 7. Common mistakes

- ❌ **Forgetting `import QtQuick.Controls`.** Without it, `Button` and `Label` are unknown types.
- ❌ **Using `onClick` instead of `onClicked`.** QML handlers are `on` + capitalized signal name.
- ❌ **Adding a `MouseArea` inside a `Button`.** `Button` already handles mouse/touch/keyboard input; the inner `MouseArea` swallows events.
- ❌ **Reading `checked` on a normal button.** It only changes when `checkable: true`.
- ❌ **Using `visible: false` to "disable" a button.** That removes it from the layout; use `enabled: false` to keep the spot but block clicks.
- ❌ **Styling with hard-coded colors everywhere.** Prefer the style palette, or override `background` / `contentItem` once, consistently.
- ❌ **Long-running work in `onClicked`.** It runs on the GUI thread and freezes the UI; start it asynchronously.

---

## 8. Exercise

1. Add a `Button` whose `onClicked` increments a counter and show the counter in a `Label`.
2. Set `autoRepeat: true` and `autoRepeatDelay: 500` on a button; hold it down and watch `clicked` repeat.
3. Make the "Bold" checkable button actually change the status bar's `font.bold` (bind `font.bold: boldButton.checked`).
4. Add a `Button` with `icon.source` pointing to a small image (or use a Unicode character in `text` as a quick stand-in).
5. Wrap the three checkable buttons in a `ButtonGroup` and see how exclusive selection behaves.
6. **Stretch:** replace the status `Label` with a `Text` whose `color` changes based on the last action, using a `function` in the root window.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Which import do I need?** | `import QtQuick.Controls` (in addition to `import QtQuick`). |
| **What is the difference between `pressed` and `clicked`?** | `pressed` fires on mouse-down; `clicked` fires after a press and a release inside the button. |
| **How do I make a toggle button?** | Set `checkable: true` and read `checked`, or handle `onToggled`. |
| **How do I make a round button?** | Use `RoundButton` instead of `Button`. |
| **How do I disable a button?** | `enabled: false`. |
| **Why does `highlighted` do nothing in my custom style?** | Some styles ignore it; override `background`/`contentItem` or use the style's accent palette. |
| **Can a `Button` contain children?** | Yes, but prefer `text` + `icon`; for complex content override `contentItem` instead of nesting arbitrary Items. |
| **Is `Button` the same as `MouseArea`?** | No — `Button` is a full control (focus, keyboard, hover, press states, styling); use `MouseArea` only on plain items. |

---

**Previous:** [08 — Positioners, Layouts and Model/View](../../08.Positioners_Layouts_ModelView/README.md)  
**Next:** [01 — BusyIndicator](../01.BusyIndicator/README.md)
