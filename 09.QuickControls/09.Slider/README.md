# 09 — Slider

> **Goal:** pick one value along a track: range, step, orientation, and live-vs-release updates.

**The one-sentence version:**

> `Slider` is a single-handle control with `from`, `to`, `value`, `stepSize`, `orientation` and `live`.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing horizontal, vertical and stepped non-live Slider controls.](images/slider.png)

*Screenshot of the [`example/`](example) app — horizontal, vertical and stepped non-live sliders.*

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

`Slider` lets the user select a single numeric value by dragging a handle along a track.

```qml
import QtQuick
import QtQuick.Controls

Slider {
    from: 0
    to: 100
    value: 50
    stepSize: 1
    onValueChanged: console.log(value)
}
```

- `from` / `to` define the range, `value` is the current number.
- `stepSize` snaps the value; `0` means continuous.
- `orientation: Qt.Vertical` makes it vertical (provide a height).
- `live` controls whether the bound `value` updates while dragging (`true`, default) or only on release (`false`).
- `Slider` and [`RangeSlider`](../07.RangleSlider/README.md) share the same range/step concepts; `RangeSlider` simply has two handles.

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `from` | `real` | `0.0` | Minimum value |
| `to` | `real` | `1.0` | Maximum value |
| `value` | `real` | `from` | Current value |
| `stepSize` | `real` | `0` | Snap increment (`0` = continuous) |
| `orientation` | `enum` | `Qt.Horizontal` | `Qt.Horizontal` or `Qt.Vertical` |
| `live` | `bool` | `true` | Update `value` continuously while dragging |
| `pressed` | `bool` (read-only) | `false` | `true` while dragged/pressed |
| `position` | `real` (read-only) | — | `value` mapped to `0..1` |
| `visualPosition` | `real` (read-only) | — | Mirrored position for right-to-left layouts |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `valueChanged()` → `onValueChanged` | `value` changes (drag or code) |
| `moved()` → `onMoved` | Only user interaction moved the handle |
| `pressedChanged()` → `onPressedChanged` | Press started/finished |
| `positionChanged()` → `onPositionChanged` | Normalized position changed |

Prefer `onMoved` for logging/analytics (user-driven), and `onValueChanged` for keeping UI bindings up to date.

---

## 4. How the example is built

The example has three cards:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card 1: Horizontal slider — volume (0–100)
    │   ├── Slider (from 0, to 100, value 50, stepSize 1)
    │   └── Labels "Volume: 50%" and "dragging… / released"
    ├── RowLayout
    │   ├── Card 2: Vertical slider — brightness (0–255)
    │   │   ├── Slider (orientation: Qt.Vertical, height 180)
    │   │   └── Label "Brightness: 128"
    │   └── Card 3: stepSize: 10 and live: false
    │       ├── Slider (from 0, to 100, value 40, stepSize 10, live: false)
    │       └── Label "Value: 40"
    └── Spacer
```

Card 3 demonstrates two behaviours at once: the handle snaps to multiples of 10, and the label only changes when the handle is released.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 09.Slider / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Slider.
// Goal  : show the single-handle slider:
//           • from / to / value / stepSize
//           • orientation: Qt.Horizontal (default) and Qt.Vertical
//           • live: false → value updates only when the handle is released
//           • pressed / moved / valueChanged signals
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: Slider, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 760
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("09.09 — Slider")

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
            text: "Slider — pick one value along a track"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Slider is the one-handle control. Use `from` and `to` for the limits, `stepSize` for snapping, and `orientation` to lay it out vertically. By default `value` changes live while dragging."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — horizontal slider
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 230
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "1 · Horizontal slider — volume (0 – 100)"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 12

                Slider {
                    id: volumeSlider
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: 50
                    stepSize: 1

                    // onMoved fires only for user interaction.
                    onMoved: console.log("volume moved to", Math.round(value))
                }

                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: "Volume: " + Math.round(volumeSlider.value) + "%"
                        color: "#7aa2f7"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: volumeSlider.pressed ? "dragging…" : "released"
                        color: "#7c86a8"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 320
            spacing: 16

            // ================================================================
            // CARD 2 — vertical slider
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
                    text: "2 · Vertical slider — brightness (0 – 255)"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 24

                    Slider {
                        id: brightnessSlider
                        Layout.preferredWidth: 70
                        Layout.preferredHeight: 180
                        Layout.alignment: Qt.AlignVCenter

                        orientation: Qt.Vertical
                        from: 0
                        to: 255
                        value: 128
                        stepSize: 1
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 8

                        Label {
                            text: "Brightness: " + Math.round(brightnessSlider.value)
                            color: "#7aa2f7"
                            font.pixelSize: 18
                            font.bold: true
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "With orientation: Qt.Vertical the track runs bottom-to-top."
                            color: "#7c86a8"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // ================================================================
            // CARD 3 — stepSize and live: false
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
                    text: "3 · stepSize: 10 and live: false"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    // stepSize snaps the value; live: false only updates the
                    // bound value when the user releases the handle.
                    Slider {
                        id: stepSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        value: 40
                        stepSize: 10
                        live: false
                    }

                    Label {
                        text: "Value: " + stepSlider.value
                        color: "#7aa2f7"
                        font.pixelSize: 18
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Drag the handle and release: the label only updates on release because live is false. Values snap to multiples of 10."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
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
| `from: 0; to: 100; value: 50` | Initial range and value |
| `stepSize: 1` | Snap to whole numbers |
| `onMoved` | Fires only for user dragging |
| `volumeSlider.pressed` | Shows "dragging…" while the user holds the handle |
| `orientation: Qt.Vertical` | Vertical track (needs `Layout.preferredHeight`) |
| `from: 0; to: 255; value: 128` | Brightness scale |
| `stepSize: 10` | Snaps to 0, 10, 20, … |
| `live: false` | Bound `value` updates only when the handle is released |

---

## 7. Common mistakes

- ❌ **Expecting `from`/`to` to default to 0–100.** They default to `0`–`1`.
- ❌ **Forgetting a height on a vertical slider.** Without a height (or layout size) it has no track to drag.
- ❌ **Using `live: false` to mean "disabled".** `live: false` only delays the value update until release; the slider still works.
- ❌ **Assuming `stepSize` rounds the initial value.** Set an initial `value` that lies on a step to avoid a jump.
- ❌ **Doing heavy work in `onValueChanged`.** It fires many times per second while dragging; throttle or use `onMoved`/release.
- ❌ **Confusing `value` with `position`.** `value` is in `from..to`; `position` is normalized `0..1`.
- ❌ **Reading `slider.value` as an int.** It is a `real`; use `Math.round` for display.

---

## 8. Exercise

1. Change the brightness slider to `orientation: Qt.Horizontal` and see it stretch across the card.
2. Add a `Label` that shows `stepSlider.position` as a percentage.
3. Add a button that calls `volumeSlider.increase()` / `volumeSlider.decrease()`.
4. Set `stepSize: 0` on the step slider and observe continuous movement.
5. **Stretch:** bind the vertical brightness slider to the window background's `color` (e.g. `Qt.rgba(b/255, b/255, b/255, 1)`).

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I set the range?** | `from` and `to`. |
| **How do I snap values?** | `stepSize: 10` (0 means continuous). |
| **How do I make it vertical?** | `orientation: Qt.Vertical` and give it a height. |
| **What does `live: false` do?** | `value` updates only when the handle is released. |
| **`onValueChanged` vs `onMoved`?** | `valueChanged` fires for any change; `moved` only for user dragging. |
| **How do I disable it?** | `enabled: false`. |
| **Can I show ticks?** | Not built in for `Slider`; add tick marks as separate `Rectangle`s or use a `Dial`/custom background. |
| **`Slider` or `RangeSlider`?** | One value → `Slider`; a min–max range → `RangeSlider`. |

---

**Previous:** [08 — Flickable + ScrollBar](../08.Flickable_ScrollBar/README.md)  
**Next:** [10 — Switch](../10.Switch/README.md)
