# 06 — ProgressBar

> **Goal:** show determinate progress from 0 to 100 (or any range) and an indeterminate bar when the duration is unknown.

**The one-sentence version:**

> `ProgressBar` reports progress with `from` / `to` / `value`; set `indeterminate: true` when there is no percentage to show.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing a determinate ProgressBar at 62%, an indeterminate ProgressBar and a custom range ProgressBar.](images/progressbar.png)

*Screenshot of the [`example/`](example) app — determinate progress at 62%, an indeterminate bar and a custom 0–250 range.*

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

`ProgressBar` draws a horizontal bar whose fill length follows `value` inside `from..to`.

```qml
import QtQuick
import QtQuick.Controls

ProgressBar {
    from: 0
    to: 100
    value: 42
}
```

Two modes:

- **Determinate** (`indeterminate: false`, the default) — the bar shows `value` between `from` and `to`. Use it when you know the total.
- **Indeterminate** (`indeterminate: true`) — an animated stripe moves back and forth with no percentage. Use it when work is running but the total is unknown.

Compare with [`BusyIndicator`](../01.BusyIndicator/README.md): that one is a spinner for unknown durations; `ProgressBar` can also show unknown durations with `indeterminate: true`, but it is a bar rather than a spinner.

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `from` | `real` | `0.0` | Minimum value of the scale |
| `to` | `real` | `1.0` | Maximum value of the scale |
| `value` | `real` | `from` | Current progress |
| `indeterminate` | `bool` | `false` | Animated mode without a percentage |
| `position` | `real` (read-only) | — | `value` mapped to `0..1` |
| `orientation` | `enum` | `Qt.Horizontal` | Horizontal (default) or vertical |

`value` is clamped to `from..to`; `position` is useful when you want to drive another item from the progress (e.g. a custom bar).

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `valueChanged()` → `onValueChanged` | `value` was set to a new number |
| `positionChanged()` → `onPositionChanged` | The normalized position changed |

Most code drives `value` from a `Timer`, an animation, or a worker's progress signal rather than handling these signals. Bindings such as `text: Math.round(progressBar.value) + "%"` update automatically.

---

## 4. How the example is built

The example has three cards:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card 1: Determinate (0–100)
    │   ├── ProgressBar (value: root.progress)
    │   ├── Label "nn%"
    │   ├── Buttons Start/Pause and Reset
    │   └── Hint label
    ├── RowLayout
    │   ├── Card 2: Indeterminate (indeterminate: true)
    │   └── Card 3: Custom range (from 0, to 250, value 125)
    └── Spacer
```

A `Timer` adds `1` to `root.progress` every 50 ms while `root.running` is true, so a full bar takes about 5 seconds. Pressing **Reset** stops the timer and sets `progress = 0`.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 06.ProgressBar / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — ProgressBar.
// Goal  : show determinate and indeterminate progress:
//           • from / to / value → a bar that reports a percentage
//           • indeterminate: true → a busy bar when the duration is unknown
//           • a Timer drives a fake download, with Start / Pause / Reset
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Timer.
import QtQuick

// QtQuick.Controls: ProgressBar, Button, Label.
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
    title: qsTr("09.06 — ProgressBar")

    color: "#12141c"

    // Current progress value (0–100) for the determinate bar.
    property real progress: 0
    // True while the fake download timer is running.
    property bool running: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "ProgressBar — show how much is done"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "When you know the total, set from, to and value (determinate). When you do not, set `indeterminate: true` and the bar animates to show activity."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — determinate progress with controls
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 260
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "Determinate — from 0 to 100"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 12

                ProgressBar {
                    id: progressBar
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: root.progress
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Label {
                        text: Math.round(progressBar.value) + "%"
                        color: "#7aa2f7"
                        font.pixelSize: 20
                        font.bold: true
                        Layout.preferredWidth: 70
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: root.running ? "Pause" : "Start"
                        onClicked: root.running = !root.running
                    }

                    Button {
                        text: "Reset"
                        onClicked: {
                            root.running = false
                            root.progress = 0
                        }
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "The Timer below adds 1 to the value every 50 ms while running."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW — indeterminate and custom range
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            spacing: 16

            // ================================================================
            // CARD 2 — indeterminate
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
                    text: "Indeterminate — unknown duration"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    ProgressBar {
                        Layout.fillWidth: true
                        indeterminate: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "An interpolating bar with no percentage. Use when a task is running but you cannot report progress."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // ================================================================
            // CARD 3 — custom from / to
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
                    text: "Custom range — from 0 to 250"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    ProgressBar {
                        Layout.fillWidth: true
                        from: 0
                        to: 250
                        value: 125
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "125 / 250 — value does not have to be a percentage; from/to define the scale."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }

    // Fake download: adds 1 to progress every 50 ms while running.
    Timer {
        interval: 50
        repeat: true
        running: root.running
        onTriggered: {
            if (root.progress < 100) {
                root.progress += 1
            } else {
                root.running = false
            }
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `property real progress: 0` | Single source of truth for the determinate bar |
| `value: root.progress` | Binding, so the bar follows the number |
| `property bool running: false` | Starts/stops the fake download |
| `Button { text: root.running ? "Pause" : "Start" }` | Toggles `running` |
| `Reset` handler | Sets `running = false` and `progress = 0` |
| `indeterminate: true` | Enables the animated busy mode |
| `from: 0; to: 250; value: 125` | Shows that `from`/`to` need not be 0–100 |
| `Timer { interval: 50; repeat: true; running: root.running }` | Drives the progress value |

---

## 7. Common mistakes

- ❌ **Using a determinate bar for unknown duration.** Set `indeterminate: true` (or use a `BusyIndicator`).
- ❌ **Forgetting `from` / `to`.** The defaults are `0`–`1`, so a value of `50` fills the bar completely.
- ❌ **Setting `value` faster than the UI can paint.** Update at ~20–60 Hz (as the example does) instead of on every tiny step.
- ❌ **Updating `value` off the GUI thread.** Emit progress to the GUI thread and assign there.
- ❌ **Using `indeterminate: true` and expecting `value` to matter.** Value is ignored in indeterminate mode.
- ❌ **Forgetting to stop the timer when done.** The bar keeps re-running your timer if you never set `running = false`.

---

## 8. Exercise

1. Change `to` to `250` and divide `progress` by 2.5 in the label so it reads `0 %`–`100 %` again.
2. Make the bar go backwards (a "remaining" style) by binding `value` to `100 - root.progress`.
3. Add a `Button` "Finish" that jumps `progress` to `100`.
4. Replace the `Timer` with a `NumberAnimation` on `progress` and compare.
5. **Stretch:** show two bars — one for file upload and one for processing — driven by one timer with different speeds.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the default range?** | `from: 0`, `to: 1`. Set them explicitly for percentages. |
| **How do I show unknown duration?** | `indeterminate: true` (or use `BusyIndicator`). |
| **How do I show a percentage label?** | Bind a `Label`: `Math.round(bar.value) + "%"`. |
| **Can the range be 0–250?** | Yes — any `from`/`to` works; `value` is clamped. |
| **How do I drive it from C++?** | Emit a progress signal from the worker and set `value` in QML (or expose a `Q_PROPERTY`). |
| **What is `position`?** | The normalized `0..1` position derived from `value`. |
| **Can it be vertical?** | `orientation: Qt.Vertical` with an explicit height. |
| **Why doesn't the bar move?** | `value` is not changing — check the timer/worker or the binding. |

---

**Previous:** [05 — SwipeView + PageIndicator](../05.SwipeView_PageIndicator/README.md)  
**Next:** [07 — RangeSlider](../07.RangleSlider/README.md)
