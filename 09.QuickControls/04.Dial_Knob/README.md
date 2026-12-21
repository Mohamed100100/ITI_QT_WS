# 04 — Dial / Knob

> **Goal:** use the rotary Dial control — range, step, wrap — and restyle it into a custom knob.

**The one-sentence version:**

> `Dial` is a rotary value control with `from`, `to`, `value`, `stepSize` and `wrap`; "knob" is just the usual name for its look.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing three dials: basic, wrapping and custom-styled.](images/dial-knob.png)

*Screenshot of the [`example/`](example) app — a basic dial, a wrapping dial and a custom-styled knob.*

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

`Dial` lets the user rotate a handle to pick a value in a range. It behaves like a circular slider:

```qml
import QtQuick
import QtQuick.Controls

Dial {
    from: 0
    to: 100
    value: 25
    stepSize: 1
    onValueChanged: console.log(value)
}
```

Useful properties beyond the value range:

- **`stepSize`** snaps the value while dragging.
- **`wrap: true`** lets the value cross from `to` back to `from` continuously (e.g. 0°–360°).
- **`background` and `handle`** are plain Items that you can replace to build a custom knob design.

There is no separate `Knob` type in Qt Quick Controls — designers call `Dial` a knob, and the example's third card shows how to style it like one.

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `from` | `real` | `0` | Minimum value (at the start of the arc) |
| `to` | `real` | `1.0` | Maximum value |
| `value` | `real` | `from` | Current value |
| `stepSize` | `real` | `0` | Snap increment (`0` = continuous) |
| `wrap` | `bool` | `false` | Allow value to wrap around past the end |
| `angle` | `real` (read-only) | — | Handle angle in degrees, used for custom styling |
| `position` | `real` (read-only) | — | `value` mapped to `0..1` |
| `pressed` | `bool` (read-only) | `false` | `true` while the user drags the dial |
| `background` | `Item` | style | Background face of the dial |
| `handle` | `Item` | style | The rotating marker |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `valueChanged()` → `onValueChanged` | `value` changed (user or code) |
| `moved()` → `onMoved` | Only when the user moved the dial |
| `pressedChanged()` → `onPressedChanged` | Drag started/finished |
| `wrapped()` → `onWrapped` | `wrap` crossed the end and restarted |

Use `valueChanged` to drive labels; use `moved` if you only want user-initiated changes (e.g. to avoid logging while initialising).

---

## 4. How the example is built

The example shows three dials side by side:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── RowLayout
    │   ├── Card 1: Basic Dial
    │   │   ├── Dial (0–100, value 25, stepSize 1)
    │   │   ├── Label "Value: n"
    │   │   └── Buttons −10 / +10
    │   ├── Card 2: Wrap
    │   │   ├── Dial (0–360, value 90, stepSize 5, wrap: true)
    │   │   └── Label "Angle: n°"
    │   └── Card 3: Custom knob
    │       ├── Dial with custom background (circle)
    │       └── Dial with custom handle (rotating dot)
    └── Footer note
```

Card 3's `handle` uses the same two transforms as Qt's Basic style: a `Translate` to move the marker toward the rim, and a `Rotation` by `knob.angle` to turn it around the centre.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 04.Dial_Knob / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Dial (also called a "knob").
// Goal  : show the rotary control:
//           • from / to / value / stepSize
//           • wrap: true for a continuous 0–360° rotation
//           • styling the knob with custom `background` and `handle`
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Translate, Rotation.
import QtQuick

// QtQuick.Controls: Dial, Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 740
    visible: true
    minimumWidth: 860
    minimumHeight: 680
    title: qsTr("09.04 — Dial / Knob")

    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Dial — a rotary control (\"knob\")"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Dial lets the user rotate a handle between `from` and `to`. `stepSize` snaps the value, `wrap` lets it jump from the end back to the start, and the default look can be replaced with your own `background` and `handle`."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 400
            spacing: 16

            // ================================================================
            // CARD 1 — basic dial with from / to / value / stepSize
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
                    text: "1 · Basic Dial (0 – 100)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    Dial {
                        id: volumeDial
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 150

                        from: 0
                        to: 100
                        value: 25
                        stepSize: 1
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Value: " + Math.round(volumeDial.value)
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    // Small buttons to nudge the value programmatically.
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 8

                        Button {
                            text: "−10"
                            onClicked: volumeDial.value = Math.max(volumeDial.from,
                                                                    volumeDial.value - 10)
                        }

                        Button {
                            text: "+10"
                            onClicked: volumeDial.value = Math.min(volumeDial.to,
                                                                    volumeDial.value + 10)
                        }
                    }
                }
            }

            // ================================================================
            // CARD 2 — wrap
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
                    text: "2 · wrap: true (0 – 360°)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    Dial {
                        id: angleDial
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 150

                        from: 0
                        to: 360
                        value: 90
                        stepSize: 5
                        // wrap allows crossing from 360 back to 0.
                        wrap: true
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Angle: " + Math.round(angleDial.value) + "°"
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Drag past the end and the value wraps around to the start."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // ================================================================
            // CARD 3 — custom knob look (background + handle)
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
                    text: "3 · Custom knob (styled Dial)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 10

                    // A Dial with custom background and handle: this is the
                    // usual way to build a "knob" look from the stock Dial.
                    Dial {
                        id: knob
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 150
                        Layout.preferredHeight: 150

                        from: 0
                        to: 100
                        value: 60
                        stepSize: 1

                        // Round face.
                        background: Rectangle {
                            implicitWidth: 150
                            implicitHeight: 150
                            x: knob.leftPadding
                            y: knob.topPadding
                            width: knob.availableWidth
                            height: knob.availableHeight
                            radius: width / 2
                            color: "#202433"
                            border.color: knob.activeFocus ? "#7aa2f7" : "#2f3547"
                            border.width: 2
                        }

                        // Small marker that rotates around the centre by
                        // knob.angle (0° points up).
                        handle: Rectangle {
                            x: knob.background.x + knob.background.width / 2 - width / 2
                            y: knob.background.y + knob.background.height / 2 - height / 2
                            width: 16
                            height: 16
                            radius: width / 2
                            color: knob.pressed ? "#7aa2f7" : "white"

                            transform: [
                                Translate {
                                    y: -Math.min(knob.background.width,
                                                 knob.background.height) * 0.4
                                       + (knob.handle ? knob.handle.height / 2 : 0)
                                },
                                Rotation {
                                    angle: knob.angle
                                    origin.x: knob.handle ? knob.handle.width / 2 : 0
                                    origin.y: knob.handle ? knob.handle.height / 2 : 0
                                }
                            ]
                        }
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Volume: " + Math.round(knob.value) + "%"
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "background and handle are plain items — replace them to build any knob design."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER NOTE
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Dial is the control; \"knob\" is just the common name for its look. The same value API (from, to, value, stepSize, wrap) works in every style."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `from: 0; to: 100; value: 25` | Range and initial value of the basic dial |
| `stepSize: 1` | Snaps to whole numbers |
| `Math.round(volumeDial.value)` | Avoids long floating-point output in the label |
| Button `−10` / `+10` | Changes `value` from code, clamped with `Math.max`/`Math.min` |
| `wrap: true` | Continuous 0–360° rotation |
| `background: Rectangle { radius: width / 2 }` | Round face of the custom knob |
| `handle: Rectangle { ... }` | Small marker that rotates around the centre |
| `transform: [Translate, Rotation]` | Moves the marker to the rim and rotates it by `knob.angle` |
| `knob.pressed ? ... : ...` | Highlight while dragging |

---

## 7. Common mistakes

- ❌ **Expecting a `Knob` type.** There is only `Dial`; "knob" is its look/usage name.
- ❌ **Reading `angle` as the value.** `angle` is the handle angle in degrees (used for styling); `value` is the data.
- ❌ **Forgetting `wrap: true` for continuous rotation.** Without it the dial stops at `to`.
- ❌ **Setting `stepSize` that does not divide the range.** The last step may not land on `to`; choose a step that fits.
- ❌ **Custom handle without rotation.** A custom `handle` stays put unless you apply a `Rotation` by `dial.angle`.
- ❌ **Using `onValueChanged` for user-only logic.** It also fires when code sets `value`; use `onMoved` instead.
- ❌ **Giving the dial a tiny size with a custom background.** The background needs `width`/`height` (the example uses `availableWidth`/`availableHeight`).

---

## 8. Exercise

1. Set `stepSize: 10` on the first dial and observe how dragging snaps.
2. Add a `Label` that turns orange when the dial value is above 80 (bind `color` to a ternary).
3. Give the custom knob a different `handle` shape (e.g. a narrow `Rectangle`) and adjust its `Translate` so it sits on the rim.
4. Enable `wrap` on the basic dial and drag past either end.
5. **Stretch:** add a `Dial` that controls the volume of a `Slider` through a shared property, and vice versa.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Is `Dial` a knob?** | Yes — "knob" is the common name for a `Dial`. |
| **How do I set the range?** | `from`, `to`; the value is `value`. |
| **How do I snap values?** | `stepSize: 5` (or whatever increment you need). |
| **How do I make it rotate forever?** | `wrap: true` and a range that matches the cycle (e.g. `0`–`360`). |
| **How do I style it?** | Override `background` and `handle`; use `angle` for rotation. |
| **How do I detect user interaction only?** | `onMoved` fires only for user changes; `onPressed` tells you when dragging starts. |
| **What is `angle` for?** | Positioning a custom handle; it is derived from `value`. |
| **Does it support keyboard/focus?** | Yes — arrow keys adjust the value when it has focus. |

---

**Previous:** [03 — ComboBox](../03.ComboBox/README.md)  
**Next:** [05 — SwipeView + PageIndicator](../05.SwipeView_PageIndicator/README.md)
