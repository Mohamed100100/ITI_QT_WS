# 05 — SwipeView + PageIndicator

> **Goal:** build a swipeable page container and a dot indicator that follows it (and can jump to a page).

**The one-sentence version:**

> `SwipeView` shows one page at a time and lets the user swipe between them; `PageIndicator` draws one dot per page and mirrors `currentIndex`.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing a SwipeView on page 1 with PageIndicator dots and Previous and Next buttons.](images/swipeview-pageindicator.png)

*Screenshot of the [`example/`](example) app — three colour pages, `PageIndicator` dots and Previous / Next controls.*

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

`SwipeView` is a page container: each direct child is a page, exactly one page is visible, and the user can swipe horizontally (or vertically with `orientation`) between them.

```qml
import QtQuick
import QtQuick.Controls

SwipeView {
    anchors.fill: parent
    Rectangle { color: "tomato" }
    Rectangle { color: "steelblue" }
}
```

`PageIndicator` is the companion control that draws dots (or your own `delegate`) for a `count` of pages and highlights `currentIndex`:

```qml
PageIndicator {
    count: swipeView.count
    currentIndex: swipeView.currentIndex
    interactive: true
}
```

Use them together for onboarding screens, image galleries, or a few fixed "pages" that don't need a navigation stack. For many pages or back-stack navigation, see [`StackView`](../11.Pages_TabBar/README.md).

---

## 2. Key properties

### `SwipeView`

| Property | Type | Default | What it does |
|---|---|---|---|
| `count` | `int` (read-only) | — | Number of pages |
| `currentIndex` | `int` | `0` | Index of the visible page |
| `orientation` | `enum` | `Qt.Horizontal` | Swipe direction (`Qt.Horizontal` / `Qt.Vertical`) |
| `interactive` | `bool` | `true` | Allow the user to swipe |
| `isCurrentItem` | attached | — | `true` on the visible page |

### `PageIndicator`

| Property | Type | Default | What it does |
|---|---|---|---|
| `count` | `int` | `0` | Number of dots |
| `currentIndex` | `int` | `0` | Highlighted dot |
| `interactive` | `bool` | `false` | Let the user click a dot to change the page |
| `delegate` | `Component` | style | Custom dot item |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `SwipeView.currentIndexChanged` → `onCurrentIndexChanged` | Page changed (swipe or code) |
| `PageIndicator.currentIndexChanged` → `onCurrentIndexChanged` | Dot changed — with `interactive: true`, when the user clicks a dot |
| `PageIndicator` also has `pressed` / `released` | Pointer interaction with a dot |

When `PageIndicator` is `interactive`, the usual wiring is:

```qml
PageIndicator {
    count: swipeView.count
    currentIndex: swipeView.currentIndex
    interactive: true
    onCurrentIndexChanged: swipeView.currentIndex = currentIndex
}
```

The binding keeps the dots in sync with swipes; the handler pushes a dot click back to the view.

---

## 4. How the example is built

The example wraps the pager in one large card:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card
    │   └── ColumnLayout
    │       ├── SwipeView (4 colored pages)
    │       ├── PageIndicator (interactive: true)
    │       └── RowLayout
    │           ├── Button "‹ Previous" (disabled on page 0)
    │           ├── Button "Next ›" (disabled on last page)
    │           └── Label "Page n of 4"
    └── Footer tip
```

The four pages are plain colored `Rectangle`s with a centered `Label`, so the example needs no image resources.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 05.SwipeView_PageIndicator / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — SwipeView + PageIndicator.
// Goal  : show how to page through full-screen content:
//           • SwipeView holds pages; only the current one is shown
//           • count / currentIndex track the pages
//           • PageIndicator draws dots and can be made interactive
//           • Previous / Next buttons drive the same currentIndex
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: SwipeView, PageIndicator, Button, Label.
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
    title: qsTr("09.05 — SwipeView + PageIndicator")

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
            text: "SwipeView + PageIndicator — swipe between pages"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "SwipeView displays one child page at a time and lets the user swipe (or flick) horizontally between them. PageIndicator mirrors the page count and current index as a row of dots."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // MAIN CARD — the page area
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // SwipeView: every direct child is one page. It sizes each
                // child to fill its own area automatically.
                SwipeView {
                    id: swipeView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    // Each child is a page.
                    Rectangle {
                        color: "#e05d44"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 1 · Red"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }

                    Rectangle {
                        color: "#37b26c"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 2 · Green"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }

                    Rectangle {
                        color: "#4f8cff"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 3 · Blue"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }

                    Rectangle {
                        color: "#bb9af7"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 4 · Purple"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }
                }

                // PageIndicator: one dot per page. interactive: true lets the
                // user click a dot to jump to that page.
                PageIndicator {
                    id: indicator
                    Layout.alignment: Qt.AlignHCenter
                    count: swipeView.count
                    currentIndex: swipeView.currentIndex
                    interactive: true

                    // When the user clicks a dot the indicator changes its
                    // index; push that change back into the SwipeView.
                    onCurrentIndexChanged: swipeView.currentIndex = currentIndex
                }

                // Buttons that drive the same currentIndex.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Previous"
                        enabled: swipeView.currentIndex > 0
                        onClicked: swipeView.currentIndex -= 1
                    }

                    Button {
                        text: "Next ›"
                        enabled: swipeView.currentIndex < swipeView.count - 1
                        onClicked: swipeView.currentIndex += 1
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "Page " + (swipeView.currentIndex + 1) + " of " + swipeView.count
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER TIP
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "SwipeView pages are all created up front; only the current page is visible. For many pages use a StackView or load pages with a Loader."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `SwipeView { ... }` | Page container; each child is a page |
| `clip: true` | Prevents the off-screen page from drawing outside the view |
| `PageIndicator { count: swipeView.count }` | One dot per page |
| `currentIndex: swipeView.currentIndex` | Bind the active dot to the visible page |
| `interactive: true` | Dots can be clicked |
| `onCurrentIndexChanged: swipeView.currentIndex = currentIndex` | Push dot clicks back to the view |
| `enabled: swipeView.currentIndex > 0` | Disables "Previous" on the first page |
| `swipeView.currentIndex -= 1` / `+= 1` | Programmatic page change |

---

## 7. Common mistakes

- ❌ **Adding a non-page child (e.g. a toolbar) to `SwipeView`.** Every direct child becomes a page; put chrome outside the `SwipeView`.
- ❌ **Forgetting to bind `PageIndicator.count`.** Without `count: swipeView.count` no dots are drawn.
- ❌ **Setting `interactive: true` without syncing back.** A click changes the indicator but not the view; add `onCurrentIndexChanged`.
- ❌ **Putting hundreds of pages in a `SwipeView`.** All pages are created up front; use `StackView` or load pages lazily.
- ❌ **Relying on `currentIndex` being valid after removing pages.** Clamp it when the count changes.
- ❌ **Ignoring `orientation`.** The default is horizontal; set `Qt.Vertical` for vertical swiping.

---

## 8. Exercise

1. Change the swipe direction with `orientation: Qt.Vertical` and verify the pages move up/down.
2. Make the `PageIndicator` non-interactive (`interactive: false`) and confirm dot clicks no longer change the page.
3. Add a fifth page and see the indicator update automatically.
4. Replace the dots with a custom `delegate` (e.g. a small rounded rectangle whose width depends on `index === pageIndicator.currentIndex`).
5. **Stretch:** add a `CheckBox` "Loop" — when checked, pressing Next on the last page jumps to page 0.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between `SwipeView` and `StackView`?** | `SwipeView` is a flat set of pages you swipe between; `StackView` is a push/pop navigation stack. |
| **How do I show dots?** | Add a `PageIndicator` with `count: swipeView.count` and `currentIndex: swipeView.currentIndex`. |
| **How do I make dots clickable?** | `interactive: true` and sync clicks back with `onCurrentIndexChanged`. |
| **How do I change page from code?** | Set `swipeView.currentIndex` or call `incrementCurrentIndex()` / `decrementCurrentIndex()`. |
| **Are pages created lazily?** | No — all direct children are created immediately. |
| **Can I disable swiping?** | `interactive: false` on the `SwipeView` (buttons can still change the page). |
| **Can I use images as pages?** | Yes — put an `Image` (with `fillMode`) as each page child. |
| **Does `PageIndicator` work with `ListView`?** | Yes — bind `count`/`currentIndex` to the list instead of the `SwipeView`. |

---

**Previous:** [04 — Dial / Knob](../04.Dial_Knob/README.md)  
**Next:** [06 — ProgressBar](../06.ProgressBar/README.md)
