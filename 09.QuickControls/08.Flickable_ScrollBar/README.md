# 08 — Flickable + ScrollBar

> **Goal:** make content larger than its viewport scrollable with a Flickable and show the position with ScrollBar.

**The one-sentence version:**

> `Flickable` scrolls its children when `contentWidth` / `contentHeight` exceed its own size; attach a `ScrollBar` to show and drag the position.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing a vertically scrollable Flickable with a ScrollBar and a horizontal chip list.](images/flickable-scrollbar.png)

*Screenshot of the [`example/`](example) app — a vertical flickable with a visible scrollbar and a horizontal chip strip.*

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

`Flickable` is the scrolling surface underneath every QML view (`ListView`, `GridView`, …). It has a viewport (its own `width`/`height`) and a content area (`contentWidth`/`contentHeight`). When the content is larger and `clip: true` is set, the user can drag/flick it and the position changes in `contentX` / `contentY`.

```qml
import QtQuick
import QtQuick.Controls

Flickable {
    width: 300
    height: 200
    clip: true
    contentWidth: width
    contentHeight: column.implicitHeight

    Column {
        id: column
        width: parent.width
        Repeater { model: 30; Rectangle { width: 300; height: 40 } }
    }

    ScrollBar.vertical: ScrollBar {
        policy: ScrollBar.AlwaysOn
    }
}
```

`ScrollBar` is attached to the Flickable through the `ScrollBar.vertical` and `ScrollBar.horizontal` attached properties. Once attached, the Flickable positions it and keeps its handle in sync with `contentY` / `contentX`.

---

## 2. Key properties

### `Flickable`

| Property | Type | What it does |
|---|---|---|
| `contentWidth` | `real` | Total width of the content |
| `contentHeight` | `real` | Total height of the content |
| `contentX` / `contentY` | `real` | Current scroll offset |
| `clip` | `bool` | Clip children that fall outside the viewport |
| `interactive` | `bool` | Allow user dragging/flicking |
| `boundsBehavior` | `enum` | Whether content can overshoot the edges |
| `atXEnd` / `atYEnd` | `bool` (read-only) | `true` when scrolled to the far end |
| `contentItem` | `Item` | The item that holds all children |

### `ScrollBar`

| Property | Type | What it does |
|---|---|---|
| `policy` | `enum` | `ScrollBar.AsNeeded`, `AlwaysOn`, `AlwaysOff` |
| `active` | `bool` | Whether the bar is visible/interactive |
| `size` | `real` (read-only) | Handle length relative to the content (`0..1`) |
| `position` | `real` (read-only) | Handle position (`0..1`) |
| `orientation` | `enum` | `Qt.Vertical` / `Qt.Horizontal` |

Attach them with `ScrollBar.vertical: ScrollBar { ... }` and `ScrollBar.horizontal: ScrollBar { ... }` inside the `Flickable`.

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `contentXChanged` / `contentYChanged` | The scroll offset changed |
| `movementStarted` / `movementEnded` | A drag or flick began/ended |
| `flickStarted` / `flickEnded` | A flick animation began/ended |
| `atXEndChanged` / `atYEndChanged` | Reached/left the end of the content |
| `ScrollBar` has no signals you usually handle | It follows the Flickable automatically |

Use `contentY` in a binding to show a read-out (the example does this) or to trigger "load more" logic when `atYEnd` becomes `true`.

---

## 4. How the example is built

The example has two cards:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card 1: Vertical flick
    │   ├── Flickable (clip: true, contentHeight: listColumn.implicitHeight)
    │   │   ├── Column with Repeater → 30 rows
    │   │   └── ScrollBar.vertical (policy: AlwaysOn)
    │   ├── Label "contentY: n / max"
    │   └── Buttons Top / Bottom
    └── Card 2: Horizontal flick
        ├── Flickable (contentWidth: chipRow.implicitWidth)
        │   ├── Row with Repeater → 15 chips
        │   └── ScrollBar.horizontal (policy: AsNeeded)
        └── ...
```

Notice how the **content** sets its own natural size (`listColumn.implicitHeight`, `chipRow.implicitWidth`) and the `Flickable` copies it into `contentHeight` / `contentWidth`.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 08.Flickable_ScrollBar / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Flickable + ScrollBar.
// Goal  : show how to scroll content larger than its viewport:
//           • Flickable: contentWidth / contentHeight + clip: true
//           • ScrollBar.vertical / ScrollBar.horizontal attached to a Flickable
//           • ScrollBar policy: AlwaysOn / AsNeeded / AlwaysOff
//           • reading contentY and scrolling programmatically
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Column, Row, Repeater, Flickable.
import QtQuick

// QtQuick.Controls: ScrollBar, Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 800
    visible: true
    minimumWidth: 860
    minimumHeight: 720
    title: qsTr("09.08 — Flickable + ScrollBar")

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
            text: "Flickable + ScrollBar — scroll content larger than the view"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Flickable is the scrolling surface underneath every view. Set contentWidth / contentHeight to the size of the content, enable clip, and attach a ScrollBar to show where you are."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — vertical Flickable
        // --------------------------------------------------------------------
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
                text: "1 · Vertical flick — 30 rows with an always-visible scroll bar"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            // Flickable fills the card below the title.
            Flickable {
                id: verticalFlick
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                clip: true

                // Content size: width follows the viewport, height is the
                // natural height of the Column inside.
                contentWidth: width
                contentHeight: listColumn.implicitHeight

                Column {
                    id: listColumn
                    width: verticalFlick.width

                    Repeater {
                        model: 30

                        Rectangle {
                            width: listColumn.width
                            height: 48
                            color: index % 2 === 0 ? "#252a3a" : "#202433"

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                text: "Row " + (index + 1)
                                color: "#c0caf5"
                                font.pixelSize: 13
                            }
                        }
                    }
                }

                // Attached vertical scroll bar: Flickable positions it at its
                // right edge and links it to contentY automatically.
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AlwaysOn
                }
            }

            // Read-out row overlaid at the bottom of the card.
            RowLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 16
                spacing: 10

                Label {
                    text: "contentY: " + Math.round(verticalFlick.contentY)
                          + " / " + Math.round(Math.max(0, verticalFlick.contentHeight
                                                         - verticalFlick.height))
                    color: "#7c86a8"
                    font.pixelSize: 12
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: "Top"
                    onClicked: verticalFlick.contentY = 0
                }

                Button {
                    text: "Bottom"
                    onClicked: verticalFlick.contentY =
                               Math.max(0, verticalFlick.contentHeight - verticalFlick.height)
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 2 — horizontal Flickable
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 190
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "2 · Horizontal flick — chips with an as-needed scroll bar"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            Flickable {
                id: horizontalFlick
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                clip: true
                contentWidth: chipRow.implicitWidth
                contentHeight: height

                Row {
                    id: chipRow
                    spacing: 10

                    Repeater {
                        model: 15

                        Rectangle {
                            width: 150
                            height: 72
                            radius: 10
                            color: Qt.hsla(index / 15, 0.55, 0.55, 1)

                            Label {
                                anchors.centerIn: parent
                                text: "Chip " + (index + 1)
                                color: "white"
                                font.pixelSize: 14
                                font.bold: true
                            }
                        }
                    }
                }

                // Attached horizontal scroll bar: appears only when needed.
                ScrollBar.horizontal: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
            }
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `contentWidth: width` | Vertical list: content is as wide as the viewport |
| `contentHeight: listColumn.implicitHeight` | Total height of the 30 rows |
| `clip: true` | Hides rows outside the viewport |
| `ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOn }` | Attached vertical bar, always visible |
| `ScrollBar.horizontal: ScrollBar { policy: ScrollBar.AsNeeded }` | Attached horizontal bar, only when needed |
| `verticalFlick.contentY = 0` | Scroll to the top from code |
| `contentHeight - height` | Maximum `contentY` (the scrollable distance) |
| `Repeater { model: 30 }` | Creates the 30 rows inside the Column |
| `Repeater { model: 15 }` | Creates the 15 chips inside the Row |
| `Qt.hsla(index / 15, 0.55, 0.55, 1)` | Distinct chip colors |

---

## 7. Common mistakes

- ❌ **Forgetting `contentHeight` / `contentWidth`.** Without them the Flickable thinks the content fits and never scrolls.
- ❌ **Using `column.height` instead of `column.implicitHeight`.** A `Column`/`Row` has height `0` unless anchored or given a size; `implicitHeight` is its natural size.
- ❌ **Forgetting `clip: true`.** Content draws outside the viewport and over neighbouring items.
- ❌ **Expecting a `ScrollBar` to appear by itself.** You must attach it with `ScrollBar.vertical` / `ScrollBar.horizontal`.
- ❌ **Setting `policy: AlwaysOff`.** The bar is hidden and not interactive.
- ❌ **Using `Flickable` for a very large list.** It creates all children; use `ListView` with a model for thousands of items.
- ❌ **Overriding `contentY` with a binding.** Scrolling is user-driven; bindings on `contentY` fight the flick. Set it imperatively when needed.

---

## 8. Exercise

1. Change `policy` to `ScrollBar.AlwaysOff` and see that the bar disappears (scrolling still works).
2. Add a `Label` that shows "Bottom reached!" when `verticalFlick.atYEnd` is true.
3. Increase the number of rows from `30` to `300` and notice that all of them are created (why `ListView` is better for huge data).
4. Remove `clip: true` and observe the rows overflowing the card.
5. **Stretch:** add a search field (or a simple `Slider` on `contentY`) that scrolls the vertical list programmatically.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Why doesn't my Flickable scroll?** | `contentHeight` (or `contentWidth`) is not larger than the viewport, or you forgot `clip: true`. |
| **How do I attach a scroll bar?** | `ScrollBar.vertical: ScrollBar { }` / `ScrollBar.horizontal: ScrollBar { }` inside the Flickable. |
| **What does `policy` do?** | `AsNeeded` (default), `AlwaysOn`, `AlwaysOff`. |
| **How do I scroll from code?** | Assign `contentY` / `contentX` (e.g. `flick.contentY = 0`). |
| **How do I know I reached the end?** | `atYEnd` / `atXEnd`. |
| **Why is my Column's height 0?** | A `Column`/`Row` sizes to its children only through `implicitHeight`/`implicitWidth`; use those for content size. |
| **Flickable or ListView?** | `Flickable` for a small fixed set of custom items; `ListView` for large, model-driven, recyclable lists. |
| **Can I use both scroll bars at once?** | Yes — attach both `ScrollBar.vertical` and `ScrollBar.horizontal`. |

---

**Previous:** [07 — RangeSlider](../07.RangleSlider/README.md)  
**Next:** [09 — Slider](../09.Slider/README.md)
