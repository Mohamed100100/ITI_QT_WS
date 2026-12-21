# 02 — SwipeView

> **Goal:** page through fixed screens with a horizontal swipe and mirror the position with PageIndicator.

**The one-sentence version:**

> `SwipeView` is a flat, index-based pager — every direct child is a page, exactly one is visible, and `PageIndicator` draws a dot per page.

This topic is part of [chapter 10 — Navigation Between Pages](../README.md).

---

## Table of contents

1. [What it is](#1-what-it-is)
2. [Key properties and API](#2-key-properties-and-api)
3. [Signals, methods and handlers](#3-signals-methods-and-handlers)
4. [How the example is built](#4-how-the-example-is-built)
5. [Example in this folder](#5-example-in-this-folder)
6. [Line by line](#6-line-by-line)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)
9. [Quick Q&A](#9-quick-qa)

---

## 1. What it is

`SwipeView` (Qt Quick Controls) lays its direct children out side by side and shows **one page at a time**. The user swipes/flicks horizontally between them; code can change `currentIndex`. It is the natural container for:

- **onboarding / intro slides**
- **image galleries and carousels**
- a small number of fixed mobile-style screens

```qml
import QtQuick
import QtQuick.Controls

SwipeView {
    id: swipeView
    anchors.fill: parent
    currentIndex: 0

    Rectangle { color: "tomato" }
    Rectangle { color: "steelblue" }
}
```

Pair it with a `PageIndicator` — a row of dots that mirrors the page count and highlights the current page:

```qml
PageIndicator {
    count: swipeView.count
    currentIndex: swipeView.currentIndex
    interactive: true
}
```

Important differences from the other navigation containers:

| | `SwipeView` | `StackView` | `TabBar` + `StackLayout` |
|---|---|---|---|
| History / Back | No (index only) | **Yes** (push/pop) | No |
| How pages change | Swipe or `currentIndex` | `push` / `pop` / `replace` | Tab click / `currentIndex` |
| Page instantiation | All pages up front | On push | All pages up front |
| State on leaving a page | Kept (page stays alive) | Kept while below top; destroyed when popped | Kept (hidden, not destroyed) |
| Best for | Onboarding, galleries | Wizards, drill-down | Fixed sections/tabs |

Because **all pages are created eagerly**, `SwipeView` is ideal for a handful of screens. For dozens of pages or a real back stack, use `StackView`, a `Loader`, or a `ListView`/`PageView` instead.

---

## 2. Key properties and API

### `SwipeView`

| Property / attached property | Type | Default | What it does |
|---|---|---|---|
| `count` | `int` (read-only) | — | Number of pages (= number of direct children) |
| `currentIndex` | `int` | `0` | Index of the visible page |
| `interactive` | `bool` | `true` | Whether the user can swipe (code can still change `currentIndex`) |
| `orientation` | `enum` | `Qt.Horizontal` | `Qt.Horizontal` or `Qt.Vertical` |
| `clip` | `bool` | `false` | Clip pages to the view bounds (set `true` during slides) |
| `SwipeView.isCurrentItem` | attached `bool` (read-only) | `false` | `true` on the page that is currently visible |
| `SwipeView.index` | attached `int` (read-only) | — | Each page's index in the SwipeView |

### `PageIndicator`

| Property | Type | Default | What it does |
|---|---|---|---|
| `count` | `int` | `0` | Number of dots |
| `currentIndex` | `int` | `0` | Dot that is highlighted |
| `interactive` | `bool` | `false` | Allow clicking a dot to change `currentIndex` |
| `delegate` | `Component` | style | Custom dot item (`index`, `count` available inside) |

> **Two-way sync tip:** when `interactive: true`, clicking a dot changes `PageIndicator.currentIndex` internally. A plain binding on `currentIndex` can be overwritten by that internal change — the example listens to both sides with `onCurrentIndexChanged` and a `Connections` block so the dots always stay in sync.

---

## 3. Signals, methods and handlers

| Signal / handler | When it fires |
|---|---|
| `SwipeView.currentIndexChanged()` → `onCurrentIndexChanged` | The visible page changed (swipe or code) |
| `SwipeView.currentItemChanged()` → `onCurrentItemChanged` | The current page item changed (fires after `currentIndexChanged`) |
| `SwipeView.isCurrentItemChanged` (attached) | A page became visible or hidden |
| `PageIndicator.currentIndexChanged()` → `onCurrentIndexChanged` | A dot was clicked (with `interactive: true`) or set from code |
| `PageIndicator.pressed` / `released` | Pointer interaction on the indicator |

Useful methods inherited from `SwipeView`'s item view API: `incrementCurrentIndex()` and `decrementCurrentIndex()`. Changing `currentIndex` in code does **not** require `interactive: true`.

---

## 4. How the example is built

The example is an onboarding flow inside one card:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card
    │   └── ColumnLayout
    │       ├── RowLayout — "Getting started" + "Page n of 4"
    │       ├── SwipeView (id: swipeView)
    │       │   ├── Rectangle Page 1 — "Welcome to your app"
    │       │   ├── Rectangle Page 2 — "Organise your work"
    │       │   ├── Rectangle Page 3 — "Share with your team"
    │       │   └── Rectangle Page 4 — "You're ready"
    │       ├── PageIndicator (id: pageIndicator, interactive: true)
    │       ├── Connections (SwipeView currentIndexChanged → indicator)
    │       ├── Divider
    │       └── RowLayout
    │           ├── CheckBox "Allow swiping"  → SwipeView.interactive
    │           ├── Button "Restart"          → currentIndex = 0
    │           ├── Button "‹ Back"           → currentIndex -= 1
    │           └── Button "Next › / Finish"  → currentIndex += 1 / done
    └── Label status line
```

`swipeView.currentIndex` is the single source of truth. The indicator, the page counter, the Back/Next enabled states, and the status line all follow it; the indicator can also write back to it when a dot is clicked.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 02.SwipeView / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — SwipeView (horizontal paging / onboarding).
// Goal  : show SwipeView + PageIndicator in a small onboarding flow:
//           • pages are direct children; exactly one is visible
//           • currentIndex / count / interactive
//           • PageIndicator with interactive dots, kept in sync both ways
//           • Next / Back / Finish / Restart buttons
//           • locking swipe input with interactive: false
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item, Connections.
import QtQuick

// QtQuick.Controls: SwipeView, PageIndicator, Button, CheckBox, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 780
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("10.02 — SwipeView")

    color: "#12141c"

    // Last action shown in the footer status line.
    property string status: "Swipe or use the buttons to move between pages."

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "SwipeView + PageIndicator — onboarding pages"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "SwipeView holds pages side by side and lets the user swipe horizontally between them. It is a flat pager (no back stack), which makes it ideal for onboarding slides, tutorials and a handful of fixed screens."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — pager + indicator + controls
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
                anchors.margins: 20
                spacing: 14

                // Top line of the card: title + current position read-out.
                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: "Getting started"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "Page " + (swipeView.currentIndex + 1) + " of " + swipeView.count
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                // ------------------------------------------------------------
                // SWIPE VIEW — every direct child is one page.
                // ------------------------------------------------------------
                SwipeView {
                    id: swipeView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    // Binding: ticking the checkbox enables/disables swiping.
                    interactive: swipeEnabled.checked

                    // Keep the indicator in sync when the page changes from
                    // swiping or from code. See the Connections below for the
                    // reverse direction (clicking an indicator dot).
                    onCurrentIndexChanged: {
                        if (pageIndicator.currentIndex !== currentIndex)
                            pageIndicator.currentIndex = currentIndex
                        root.status = "Now on page " + (currentIndex + 1) + " of " + count
                    }

                    // Page 1 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#1f2a44"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "1"
                                color: "#7aa2f7"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Welcome to your app"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "This is the first onboarding slide. Swipe left to go to page 2, or use the Next button below."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    // Page 2 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#203a32"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "2"
                                color: "#5fd39a"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Organise your work"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "SwipeView keeps every page in memory, so state is preserved when you flip away and back."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    // Page 3 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#3a2735"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "3"
                                color: "#e79ac4"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Share with your team"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Use interactive: false when you want to force the user to finish the flow with buttons only."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    // Page 4 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#2d2a4a"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "4"
                                color: "#b79cff"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "You're ready"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "This is the last slide. Press Finish to complete the onboarding, or Restart to start again."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }
                }

                // ------------------------------------------------------------
                // PAGE INDICATOR — dots that mirror the page count.
                // ------------------------------------------------------------
                PageIndicator {
                    id: pageIndicator
                    Layout.alignment: Qt.AlignHCenter
                    count: swipeView.count
                    interactive: true

                    // Clicking a dot changes pageIndicator.currentIndex; push
                    // that choice into the SwipeView.
                    onCurrentIndexChanged: {
                        if (swipeView.currentIndex !== currentIndex)
                            swipeView.currentIndex = currentIndex
                    }
                }

                // Keep the dots in sync when the page changes by swiping or
                // by pressing the buttons (works even after a dot click, when
                // a QML binding on currentIndex would have been overwritten).
                Connections {
                    target: swipeView
                    function onCurrentIndexChanged() {
                        pageIndicator.currentIndex = swipeView.currentIndex
                    }
                }

                // Divider between the pager and the controls.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // CONTROLS — checkbox, page buttons.
                // ------------------------------------------------------------
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    CheckBox {
                        id: swipeEnabled
                        text: "Allow swiping"
                        checked: true
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "Restart"
                        onClicked: {
                            swipeView.currentIndex = 0
                            root.status = "Restarted onboarding."
                        }
                    }

                    Button {
                        text: "‹ Back"
                        enabled: swipeView.currentIndex > 0
                        onClicked: swipeView.currentIndex -= 1
                    }

                    Button {
                        text: swipeView.currentIndex === swipeView.count - 1
                              ? "Finish"
                              : "Next ›"
                        onClicked: {
                            if (swipeView.currentIndex === swipeView.count - 1) {
                                root.status = "Onboarding complete — you reached the last page."
                            } else {
                                swipeView.currentIndex += 1
                            }
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS LINE
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: root.status
            color: "#c0caf5"
            font.pixelSize: 13
            elide: Text.ElideRight
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `SwipeView { id: swipeView }` | The pager; every direct child becomes a page |
| `clip: true` | Clips sliding pages to the SwipeView bounds |
| `interactive: swipeEnabled.checked` | Binding: the checkbox locks/unlocks swipe gestures |
| `onCurrentIndexChanged: …` | Updates the status line and keeps `pageIndicator` in sync |
| `PageIndicator { count: swipeView.count; interactive: true }` | Draws one dot per page and allows dot clicks |
| `onCurrentIndexChanged` on indicator | Pushes a dot click into `swipeView.currentIndex` |
| `Connections { target: swipeView; function onCurrentIndexChanged() … }` | Keeps the indicator in sync when swiping/buttons change the page |
| `swipeView.currentIndex -= 1` / `+= 1` | Programmatic Back / Next |
| `enabled: swipeView.currentIndex > 0` | Disables Back on the first page |
| `swipeView.currentIndex === swipeView.count - 1` | Detects the last page to show "Finish" instead of "Next ›" |
| `Rectangle { radius: 12; color: … }` as page | Pages can be any Item; here colored cards with centered `ColumnLayout` |

---

## 7. Common mistakes

- ❌ **Putting a toolbar or `PageIndicator` as a direct child of `SwipeView`.** Every direct child is a page; keep controls outside the `SwipeView` (as in the example).
- ❌ **Forgetting `count: swipeView.count` on `PageIndicator`.** No dots are drawn without it.
- ❌ **Using `interactive: true` and only binding `currentIndex`.** The internal click can overwrite the binding; sync back with `onCurrentIndexChanged` (the example does it in both directions).
- ❌ **Expecting a Back history.** `SwipeView` is a flat index; Back is just `currentIndex - 1`. Use `StackView` for real history.
- ❌ **Using `SwipeView` for many heavy pages.** All children are created up front; use `StackView`, `Loader`, or a model-driven view.
- ❌ **Forgetting `clip: true`.** The next page peeks outside the container's bounds during swipes.
- ❌ **Confusing `SwipeView` with `TabBar` + `StackLayout`.** `SwipeView` has no tab bar and no semantic "sections"; it is a pager.
- ❌ **Trying to set `swipeView.currentIndex` beyond `count - 1`.** It is clamped or ignored; guard calculations.
- ❌ **Using `visible: false` on a page to "skip" it.** Visibility is managed by `SwipeView`; omit the child instead.

---

## 8. Exercise

1. Set `orientation: Qt.Vertical` on the SwipeView and observe that swiping up/down moves between pages.
2. Uncheck "Allow swiping" and confirm the dots and buttons still work while dragging is blocked.
3. Add a fifth page and verify `PageIndicator`, the counter and the Finish state update automatically.
4. Give `PageIndicator` a custom `delegate` (for example a rounded `Rectangle` that is wider when `index === pageIndicator.currentIndex`).
5. Bind a `Label` on page 2 to `SwipeView.isCurrentItem`: `text: SwipeView.isCurrentItem ? "Visible!" : "Hidden"` and check it changes as you swipe.
6. **Stretch:** add a small `Image` or `BusyIndicator` inside one page and verify that page state persists when you leave and return (all pages stay alive).

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I know which page is visible?** | `swipeView.currentIndex` (0-based) or `swipeView.currentItem`. |
| **How many pages do I have?** | `swipeView.count` — the number of direct children. |
| **How do I show dots?** | Add a `PageIndicator` with `count: swipeView.count`. |
| **How do I make dots clickable?** | `interactive: true` on the `PageIndicator`, and sync its `currentIndexChanged` back to `SwipeView`. |
| **How do I disable swiping?** | `interactive: false`; code can still change `currentIndex`. |
| **Does `SwipeView` keep page state?** | Yes — pages stay alive when they move off-screen. |
| **Does it have a back stack?** | No. It is index-based; use `StackView` when you need push/pop history. |
| **Can I use it vertically?** | Yes — `orientation: Qt.Vertical`. |
| **What is `SwipeView.isCurrentItem`?** | An attached property that is `true` only on the visible page — useful for pausing timers/animations. |

---

**Previous:** [01 — StackView](../01.StackView/README.md)  
**Next:** [03 — TabBar + StackLayout](../03.TabBar_StackLayout/README.md)
