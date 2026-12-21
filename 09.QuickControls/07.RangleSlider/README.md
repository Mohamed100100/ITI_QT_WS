# 07 — RangeSlider

> **Goal:** pick a range with two handles: from/to limits, first/second values, step snapping, and vertical orientation.

**The one-sentence version:**

> `RangeSlider` is a `Slider` with two handles — `first.value` and `second.value` — that cannot cross each other.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing horizontal and vertical RangeSlider controls with two handles.](images/rangeslider.png)

*Screenshot of the [`example/`](example) app — a horizontal price range, a vertical range and Reset / Select all buttons.*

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

`RangeSlider` lets the user choose **two** values on one track — a minimum and a maximum.

```qml
import QtQuick
import QtQuick.Controls

RangeSlider {
    from: 0
    to: 1000
    first.value: 200
    second.value: 800
    stepSize: 10
}
```

Key details:

- `from` / `to` set the **outer limits** of the track.
- `first` and `second` are **`Slider` objects** — read `first.value` and `second.value`. There is no single `value` property on `RangeSlider`.
- The two handles cannot pass each other: dragging `first` past `second` stops it at `second`'s value (and vice versa).
- `orientation: Qt.Vertical` turns the control upright; `first` stays the lower value and `second` the upper value.

> **About the folder name:** this folder is called `07.RangleSlider` to match the source session. The Qt type itself is spelled **`RangeSlider`**.

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `from` | `real` | `0.0` | Lowest possible value (left/bottom end) |
| `to` | `real` | `1.0` | Highest possible value (right/top end) |
| `stepSize` | `real` | `0` | Snap increment; `0` = continuous |
| `first.value` | `real` | — | Value of the left/lower handle |
| `second.value` | `real` | — | Value of the right/upper handle |
| `first.position` / `second.position` | `real` (read-only) | — | Handles' normalized `0..1` positions |
| `orientation` | `enum` | `Qt.Horizontal` | Horizontal or vertical layout |
| `pressed` | `bool` (read-only) | `false` | `true` while either handle is dragged |
| `first.pressed` / `second.pressed` | `bool` (read-only) | `false` | Which handle is being dragged |

`RangeSlider` exposes `first` and `second` as full `Slider` instances, so you can also read `first.pressed`, call `first.increase()` / `first.decrease()`, etc.

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `first.valueChanged` → `first.onValueChanged` | The lower handle moved (drag or code) |
| `second.valueChanged` → `second.onValueChanged` | The upper handle moved |
| `first.moved` / `second.moved` | Only for user dragging of that handle |
| `pressedChanged` → `onPressedChanged` | Dragging started/stopped |
| `first.positionChanged` / `second.positionChanged` | Normalized position changed |

Bind labels directly to `first.value` / `second.value`; use `first.moved` / `second.moved` if you need to distinguish user input from programmatic changes.

---

## 4. How the example is built

The example has two cards side by side:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── RowLayout
    │   ├── Card 1: Horizontal price filter
    │   │   ├── RangeSlider (0–1000, stepSize 10, first 200, second 800)
    │   │   ├── Label "$200 – $800"
    │   │   ├── Label "Range width: $600"
    │   │   └── Buttons Reset / Select all
    │   └── Card 2: Vertical range
    │       ├── RangeSlider (orientation: Qt.Vertical, 0–100)
    │       └── Labels "Low: 25" / "High: 75"
    └── Footer note
```

**Reset** sets the handles back to `200` and `800`; **Select all** moves them to `from` and `to`.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 07.RangleSlider / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — RangeSlider.
// Goal  : show the two-handle slider used to pick a range:
//           • from / to / stepSize set the scale and the snapping
//           • first.value and second.value are the two handles
//           • orientation: Qt.Vertical turns it upright
//           • the handles cannot cross each other
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: RangeSlider, Button, Label.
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
    title: qsTr("09.07 — RangeSlider")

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
            text: "RangeSlider — pick a minimum and a maximum"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "RangeSlider is a Slider with two handles: `first.value` and `second.value` bound the selected range. `from` and `to` set the outer limits, `stepSize` snaps the values, and the handles stop when they meet."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 360
            spacing: 16

            // ================================================================
            // CARD 1 — horizontal price range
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
                    text: "1 · Horizontal range — price filter"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 14

                    Label {
                        text: "Select a price range:"
                        color: "#c0caf5"
                        font.pixelSize: 14
                    }

                    // Two handles on one track.
                    // first.value = left handle, second.value = right handle.
                    RangeSlider {
                        id: priceSlider
                        Layout.fillWidth: true

                        from: 0
                        to: 1000
                        stepSize: 10
                        first.value: 200
                        second.value: 800
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "$" + Math.round(priceSlider.first.value)
                              + "  –  $" + Math.round(priceSlider.second.value)
                        color: "#7aa2f7"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Range width: $" + Math.round(priceSlider.second.value
                                                           - priceSlider.first.value)
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 10

                        Button {
                            text: "Reset"
                            onClicked: {
                                priceSlider.first.value = 200
                                priceSlider.second.value = 800
                            }
                        }

                        Button {
                            text: "Select all"
                            onClicked: {
                                priceSlider.first.value = priceSlider.from
                                priceSlider.second.value = priceSlider.to
                            }
                        }
                    }
                }
            }

            // ================================================================
            // CARD 2 — vertical range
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
                    text: "2 · Vertical range — orientation"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 24

                    RangeSlider {
                        id: verticalSlider
                        Layout.preferredWidth: 70
                        Layout.preferredHeight: 200
                        Layout.alignment: Qt.AlignVCenter

                        orientation: Qt.Vertical
                        from: 0
                        to: 100
                        stepSize: 1
                        first.value: 25
                        second.value: 75
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 10

                        Label {
                            text: "Low:  " + Math.round(verticalSlider.first.value)
                            color: "#7aa2f7"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        Label {
                            text: "High: " + Math.round(verticalSlider.second.value)
                            color: "#7aa2f7"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "On a vertical RangeSlider `first` is the lower value and `second` the upper value, just like the horizontal one."
                            color: "#7c86a8"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER NOTE
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Tips: stepSize: 0 makes the range continuous; set first.value > second.value and the control swaps them. RangeSlider lives in QtQuick.Controls alongside Slider."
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
| `RangeSlider { from: 0; to: 1000; stepSize: 10 }` | Sets the scale and snapping |
| `first.value: 200; second.value: 800` | Initial positions of the two handles |
| `priceSlider.first.value` | Reads the lower handle in the label binding |
| `priceSlider.second.value - priceSlider.first.value` | Computes the width of the selected range |
| `priceSlider.first.value = priceSlider.from` | Programmatic move to the track start |
| `orientation: Qt.Vertical` | Vertical track; give it a height |
| `first.value: 25; second.value: 75` | Range on the vertical slider |

---

## 7. Common mistakes

- ❌ **Reading `rangeSlider.value`.** `RangeSlider` has no single `value` — use `first.value` and `second.value`.
- ❌ **Comparing `first` and `second` to each other after a drag.** They never cross, but if you set them from code, assign `first` first or let the control adjust.
- ❌ **Forgetting `from` / `to`.** Defaults are `0`–`1`, so values like `200` clamp to `1`.
- ❌ **Setting `stepSize` that does not divide `to - from`.** Handles may not land exactly on `to`.
- ❌ **Using `onValueChanged` on the RangeSlider itself.** It has no `valueChanged`; attach handlers to `first` / `second`.
- ❌ **Vertical RangeSlider without a height.** Like `Slider`, it needs an explicit height (or layout size).
- ❌ **Expecting `first` to be the left handle after `orientation: Qt.Vertical`.** `first` stays the lower value (bottom), `second` the upper value (top).

---

## 8. Exercise

1. Set `stepSize: 50` and observe the snapping on the price slider.
2. Bind the "Select all" button to a `CheckBox` so checking it moves both handles to the ends.
3. Add a `Label` that warns when the selected range is narrower than $100.
4. Use `first.onMoved` and `second.onMoved` to log only user drags.
5. **Stretch:** link two `RangeSlider`s so the second one's `from`/`to` follow the first one's selected range.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I read the two values?** | `rangeSlider.first.value` and `rangeSlider.second.value`. |
| **Can the handles cross?** | No — they stop when they meet. |
| **How do I set the overall limits?** | `from` and `to`. |
| **How do I snap to increments?** | `stepSize: 10` (or any value). |
| **Why does my RangeSlider show 0–1?** | You forgot `from`/`to`; the defaults are `0`–`1`. |
| **How do I make it vertical?** | `orientation: Qt.Vertical` plus a height. |
| **Why is the folder called `07.RangleSlider`?** | It keeps the source session's folder spelling; the Qt type is `RangeSlider`. |
| **What is the difference from two `Slider`s?** | One track, two handles, and the control keeps the handles ordered. |

---

**Previous:** [06 — ProgressBar](../06.ProgressBar/README.md)  
**Next:** [08 — Flickable + ScrollBar](../08.Flickable_ScrollBar/README.md)
