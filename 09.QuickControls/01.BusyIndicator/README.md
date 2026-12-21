# 01 — BusyIndicator

> **Goal:** show an animated spinner while work of unknown duration is running.

**The one-sentence version:**

> `BusyIndicator` is a spinning control driven by one property — `running` — and used when you cannot report a percentage.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing a running BusyIndicator, size variants and a simulated loading card.](images/busyindicator.png)

*Screenshot of the [`example/`](example) app — the spinner running and idle, three size variants, and a simulated load that stops automatically.*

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

`BusyIndicator` shows that something is happening when you **do not know how long it will take**. It spins while `running` is `true` and stops when `running` becomes `false`.

```qml
import QtQuick
import QtQuick.Controls

BusyIndicator {
    running: true
    width: 64
    height: 64
}
```

Compare with [`ProgressBar`](../06.ProgressBar/README.md): use `ProgressBar` when you have a value from `from` to `to`, and `BusyIndicator` when you only know that work started.

---

## 2. Key properties

| Property | Type | Default | What it does |
|---|---|---|---|
| `running` | `bool` | `false` | Starts (`true`) and stops (`false`) the spinner animation |
| `width` / `height` | `real` | implicit | Size of the spinner — override it to scale the control |
| `enabled` | `bool` | `true` | When `false`, the spinner renders faded |
| `palette` | `palette` | style | Colors used by the style's drawing |

`BusyIndicator` has no `value` and no `progress` — it only communicates *busy*, not *how much*.

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `runningChanged()` → `onRunningChanged` | `running` was set to a different value |
| `pressed()` / `released()` | Inherited from `Control`; rarely useful on an indicator |

Most code simply **binds** `running` to a state (`running: root.loading`) instead of handling signals.

---

## 4. How the example is built

The example has two rows of cards:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── RowLayout
    │   ├── Card 1: "running = true / false"
    │   │   ├── BusyIndicator (96 × 96, running: root.loading)
    │   │   ├── Label "Loading…" / "Idle"
    │   │   └── Buttons Start / Stop (toggle root.loading)
    │   └── Card 2: "Sizes"
    │       └── 3 × BusyIndicator (32 px, 56 px, 84 px)
    └── Card 3: "Simulated load"
        ├── BusyIndicator (42 × 42)
        ├── Label with the result
        └── Button "Reload" → starts a 2 s Timer
```

A `Timer` finishes the fake load after 2 seconds and sets `root.loading = false`, which stops the spinner.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 01.BusyIndicator / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — BusyIndicator.
// Goal  : show the spinning "busy" control:
//           • running: true / false starts and stops the animation
//           • size is controlled with width / height
//           • a simulated load that starts and finishes on a Timer
//         Use BusyIndicator when the duration is UNKNOWN; use ProgressBar when
//         you can report a percentage.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Timer, ...
import QtQuick

// QtQuick.Controls: BusyIndicator, Button, Label.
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
    title: qsTr("09.01 — BusyIndicator")

    color: "#12141c"

    // True while the simulated load is running.
    property bool loading: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "BusyIndicator — a spinner for unknown durations"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "BusyIndicator shows that work is happening when you cannot say how long it will take. Bind its `running` property to your loading state; it spins while true and stops when set to false."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW — main toggle and size variants
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 300
            spacing: 16

            // ================================================================
            // CARD 1 — run / stop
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
                    text: "running = true / false"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 14

                    BusyIndicator {
                        id: busy
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 96
                        Layout.preferredHeight: 96
                        running: root.loading
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: busy.running ? "Loading…" : "Idle"
                        color: busy.running ? "#7aa2f7" : "#7c86a8"
                        font.pixelSize: 15
                        font.bold: true
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 10

                        Button {
                            text: "Start"
                            enabled: !root.loading
                            onClicked: root.loading = true
                        }

                        Button {
                            text: "Stop"
                            enabled: root.loading
                            onClicked: root.loading = false
                        }
                    }
                }
            }

            // ================================================================
            // CARD 2 — sizes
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
                    text: "Sizes — width and height"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 18

                    ColumnLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        BusyIndicator { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 32; Layout.preferredHeight: 32; running: true }
                        Label { Layout.alignment: Qt.AlignHCenter; text: "32 px"; color: "#7c86a8"; font.pixelSize: 11 }
                    }

                    ColumnLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        BusyIndicator { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 56; Layout.preferredHeight: 56; running: true }
                        Label { Layout.alignment: Qt.AlignHCenter; text: "56 px"; color: "#7c86a8"; font.pixelSize: 11 }
                    }

                    ColumnLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        BusyIndicator { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 84; Layout.preferredHeight: 84; running: true }
                        Label { Layout.alignment: Qt.AlignHCenter; text: "84 px"; color: "#7c86a8"; font.pixelSize: 11 }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 2 — a simulated load that finishes
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 170
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "Simulated load — the spinner stops when the Timer fires"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 16

                BusyIndicator {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    running: root.loading
                }

                Label {
                    Layout.fillWidth: true
                    text: root.loading
                          ? "Fetching data… (2 seconds)"
                          : "Result: 42 items loaded"
                    color: "#c0caf5"
                    font.pixelSize: 14
                }

                Button {
                    text: root.loading ? "Loading…" : "Reload"
                    enabled: !root.loading
                    onClicked: {
                        root.loading = true
                        loadTimer.restart()
                    }
                }
            }
        }

        // Spacer so the cards stay at the top.
        Item { Layout.fillHeight: true }
    }

    // One-shot timer: after 2 seconds the fake load finishes.
    Timer {
        id: loadTimer
        interval: 2000
        repeat: false
        onTriggered: root.loading = false
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `property bool loading: false` | One state flag that drives every spinner |
| `running: root.loading` | Binding: the spinner animates exactly while loading |
| `Layout.preferredWidth` / `Layout.preferredHeight` | Set the control's size inside a layout |
| `Timer { interval: 2000; onTriggered: ... }` | Ends the fake load after two seconds |
| `loadTimer.restart()` | Restarts the timer each time "Reload" is clicked |
| `enabled: !root.loading` | Prevents double-starting while a load is running |
| `SystemPalette` not needed | The control picks up the style's palette automatically |

---

## 7. Common mistakes

- ❌ **Using `BusyIndicator` when you have a percentage.** Use `ProgressBar` with `from`/`to`/`value` instead.
- ❌ **Forgetting to set `running: false`.** The spinner keeps spinning forever after the work is done.
- ❌ **Using `visible: running`.** `running: false` already hides the spinning; you rarely need to toggle `visible` too.
- ❌ **Giving it no size inside a layout.** Give it `Layout.preferredWidth` / `Layout.preferredHeight` (or explicit `width`/`height`).
- ❌ **Blocking the GUI thread.** A spinner cannot animate if a long synchronous operation blocks the event loop.
- ❌ **Assuming it reports progress.** `BusyIndicator` has no value; for progress use `ProgressBar`.

---

## 8. Exercise

1. Bind the spinner to a real condition, e.g. `running: !someCondition`, and toggle that condition from a `CheckBox`.
2. Change the indicator's size from `32` to `96` and observe how the animation scales.
3. Add a second `BusyIndicator` and a `Label` that says "Still loading…" only after 3 seconds (use a `Timer`).
4. Make the "Reload" button disabled while the timer is running (it already is) and re-enable it on completion.
5. **Stretch:** show a `BusyIndicator` inside a `ListView` delegate for items whose `status` role is `"loading"`.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I start/stop it?** | `running: true` / `running: false`, usually bound to a boolean. |
| **How do I change its size?** | Set `width`/`height` or `Layout.preferredWidth`/`Layout.preferredHeight`. |
| **Does `running: false` hide it?** | The spinning stops; the control still occupies its space. Use `visible: false` too if you want to free the space. |
| **BusyIndicator or ProgressBar?** | Unknown duration → `BusyIndicator`; known percentage → `ProgressBar`. |
| **Why does my spinner freeze?** | The GUI thread is blocked by synchronous work. Move the work to a thread or break it into chunks. |
| **Can I style it?** | Yes — override `background`, `contentItem` or the style's palette. |

---

**Previous:** [00 — Button](../00.Button/README.md)  
**Next:** [02 — CheckBox](../02.CheckBox/README.md)
