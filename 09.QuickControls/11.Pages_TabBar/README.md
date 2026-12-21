# 11 — Pages + TabBar

> **Goal:** combine TabBar + StackLayout for tabs with StackView + Page for push/pop navigation.

**The one-sentence version:**

> `TabBar` holds `TabButton`s and reports `currentIndex`; bind a `StackLayout` to it for tabs, and use `StackView` + `Page` inside a tab for push/pop navigation.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing a TabBar with Home, Profile and Settings tabs and a StackView page.](images/pages-tabbar.png)

*Screenshot of the [`example/`](example) app — the Home tab with a `StackView` page, plus Profile and Settings tabs.*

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

There are two related navigation patterns, and the example shows both:

**1. Tabs — `TabBar` + `StackLayout`**

`TabBar` is a row of `TabButton`s. It tracks the selected tab in `currentIndex`. `StackLayout` shows exactly one child — the one at its own `currentIndex`. Binding them together is the classic tab UI:

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

TabBar {
    id: tabBar
    TabButton { text: "Home" }
    TabButton { text: "Profile" }
}

StackLayout {
    currentIndex: tabBar.currentIndex
    Rectangle { color: "tomato" }
    Rectangle { color: "steelblue" }
}
```

**2. Pages — `StackView` + `Page`**

`StackView` is a navigation stack. `push()` adds a page on top, `pop()` removes it. `Page` is a container with optional `header`/`footer` and a background, designed to be shown inside a `StackView`:

```qml
StackView {
    id: stackView
    initialItem: pageA
}

Button { text: "Next"; onClicked: stackView.push(pageB) }
Button { text: "Back"; onClicked: stackView.pop() }
```

`StackView` can hold any `Item`, but `Page` gives you a page background plus standard header/footer slots.

---

## 2. Key properties

### `TabBar` / `TabButton`

| Property | Type | What it does |
|---|---|---|
| `TabBar.currentIndex` | `int` | Index of the selected tab |
| `TabBar.count` | `int` (read-only) | Number of tabs |
| `TabBar.position` | `enum` | Where the tab bar sits in its parent (used by ApplicationWindow) |
| `TabButton.text` | `string` | Label of one tab |
| `TabButton.checked` | `bool` | Whether that tab is selected (managed by TabBar) |

### `StackLayout` (from `QtQuick.Layouts`)

| Property | Type | What it does |
|---|---|---|
| `currentIndex` | `int` | Which child is visible |
| `count` | `int` (read-only) | Number of children (pages) |

### `StackView`

| Property / method | Type | What it does |
|---|---|---|
| `initialItem` | `Item` / `Component` | First page shown |
| `currentItem` | `Item` (read-only) | The visible page |
| `depth` | `int` (read-only) | Number of pages on the stack |
| `push(item)` | method | Add a page on top |
| `pop()` | method | Remove the top page |
| `replace(item)` | method | Replace the top page |
| `clear()` | method | Remove all pages except the root |

### `Page`

| Property | Type | What it does |
|---|---|---|
| `header` | `Item` | Optional header area (e.g. a toolbar) |
| `footer` | `Item` | Optional footer area |
| `title` | `string` | Page title (style-defined) |
| `background` | `Item` | Background of the page |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `TabBar.currentIndexChanged` → `onCurrentIndexChanged` | The selected tab changed |
| `TabButton.clicked()` → `onClicked` | A tab button was clicked |
| `StackView.pushed()` → `onPushed` | A page was pushed |
| `StackView.popped()` → `onPopped` | A page was popped |
| `StackView.currentItemChanged` → `onCurrentItemChanged` | The visible page changed |

Because `StackLayout.currentIndex: tabBar.currentIndex` is a binding, switching tabs needs no handler at all — the layout follows the bar automatically.

---

## 4. How the example is built

The example uses one window with a header, a `TabBar`, and a `StackLayout`:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── TabBar
    │   ├── TabButton "Home"
    │   ├── TabButton "Profile"
    │   └── TabButton "Settings"
    └── StackLayout (currentIndex: tabBar.currentIndex)
        ├── [tab 0] Rectangle → StackView (initialItem: pageAComponent)
        │           ├── Page A: "Go to page B" → stackView.push(pageBComponent)
        │           └── Page B: "Go back" → stackView.pop()
        ├── [tab 1] Rectangle → Profile text
        └── [tab 2] Rectangle → Settings switches

Components (created on demand):
    pageAComponent → Page with Label + Button "Go to page B"
    pageBComponent → Page with Label + Button "Go back"
```

The "Home" tab demonstrates `StackView` + `Page`, while "Profile" and "Settings" show plain pages. The `stack depth` label in the Home tab is bound to `stackView.depth`.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 11.Pages_TabBar / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Pages, TabBar and StackView.
// Goal  : show the two common navigation patterns:
//           • TabBar + StackLayout: switch between tabs with the same index
//           • StackView + Page: push / pop a page stack (back navigation)
//           • TabButton: one tab button inside a TabBar
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: TabBar, TabButton, StackView, Page, Button, Switch, Label.
import QtQuick.Controls

// QtQuick.Layouts: StackLayout, ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 760
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("09.11 — Pages + TabBar")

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
            text: "TabBar + Pages — tabbed navigation and a page stack"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "TabBar holds TabButtons and reports currentIndex. Bind a StackLayout's currentIndex to it and exactly one page is shown. Inside a tab, a StackView + Page gives you push/pop navigation."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // TABS
        // --------------------------------------------------------------------
        TabBar {
            id: tabBar
            Layout.fillWidth: true

            TabButton { text: "Home" }
            TabButton { text: "Profile" }
            TabButton { text: "Settings" }
        }

        // --------------------------------------------------------------------
        // PAGES — one per tab, shown by currentIndex
        // --------------------------------------------------------------------
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // The StackLayout shows the child whose index matches the tab.
            currentIndex: tabBar.currentIndex

            // ================================================================
            // TAB 0 — Home: a StackView with two Pages
            // ================================================================
            Rectangle {
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                radius: 14

                StackView {
                    id: stackView
                    anchors.fill: parent
                    anchors.margins: 12

                    // The first Page shown when the StackView appears.
                    initialItem: pageAComponent

                    // Simple depth indicator, bound to the stack.
                    Label {
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 8
                        text: "stack depth: " + stackView.depth
                        color: "#7c86a8"
                        font.pixelSize: 11
                    }
                }
            }

            // ================================================================
            // TAB 1 — Profile
            // ================================================================
            Rectangle {
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                radius: 14

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 10

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Profile"
                        color: "white"
                        font.pixelSize: 24
                        font.bold: true
                    }

                    Label {
                        text: "This page is shown when TabBar.currentIndex is 1."
                        color: "#9aa5ce"
                        font.pixelSize: 14
                    }
                }
            }

            // ================================================================
            // TAB 2 — Settings
            // ================================================================
            Rectangle {
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                radius: 14

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 8

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "Settings"
                        color: "white"
                        font.pixelSize: 24
                        font.bold: true
                    }

                    Switch { text: "Dark mode" }
                    Switch { text: "Notifications"; checked: true }
                }
            }
        }
    }

    // ------------------------------------------------------------------------
    // The two Pages used by the StackView in the Home tab.
    // They are declared as Components so StackView creates a fresh page each
    // time push() is called.
    // ------------------------------------------------------------------------

    Component {
        id: pageAComponent

        Page {
            background: Rectangle { color: "#202433"; radius: 10 }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 14

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Home · StackView page A"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    text: "This is a Page inside a StackView."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                }

                Button {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Go to page B"
                    onClicked: stackView.push(pageBComponent)
                }
            }
        }
    }

    Component {
        id: pageBComponent

        Page {
            background: Rectangle { color: "#252a3a"; radius: 10 }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 14

                Label {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Home · StackView page B"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    text: "Pushed on top of page A. Pop to go back."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                }

                Button {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Go back"
                    onClicked: stackView.pop()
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
| `TabBar { id: tabBar }` | Holds the tab buttons and tracks `currentIndex` |
| `TabButton { text: "Home" }` | One tab; `TabBar` manages its checked state |
| `StackLayout { currentIndex: tabBar.currentIndex }` | Shows the page that matches the selected tab |
| `Rectangle { ... }` | Each `StackLayout` child is one tab's page |
| `StackView { initialItem: pageAComponent }` | Starts the stack with page A |
| `Component { id: pageAComponent; Page { ... } }` | Reusable page created when pushed |
| `stackView.push(pageBComponent)` | Adds page B on top of page A |
| `stackView.pop()` | Removes the top page and returns to page A |
| `text: "stack depth: " + stackView.depth` | Live binding to the stack depth |
| `background: Rectangle { color: ... }` | Custom page background |

---

## 7. Common mistakes

- ❌ **Forgetting `import QtQuick.Layouts` for `StackLayout`.** `StackLayout` is a layout, not a Controls type.
- ❌ **Putting extra items inside `StackLayout` that are not pages.** Every child counts as a page; wrap non-page content in a container.
- ❌ **Adding `TabButton`s outside a `TabBar`.** A bare `TabButton` is just a checkable button; the `TabBar` provides the selection logic.
- ❌ **Pushing the same `Page` instance twice.** `StackView` manages ownership; push a `Component` or a fresh instance.
- ❌ **Mixing `SwipeView` and `StackView` responsibilities.** `SwipeView` is flat swiping; `StackView` is a stack with back navigation.
- ❌ **Forgetting to give `StackLayout` a size.** Inside a layout it needs `Layout.fillWidth` / `Layout.fillHeight`; otherwise it has no room to show pages.
- ❌ **Calling `pop()` on the last page.** Check `depth > 1` before popping if the root page must stay.

---

## 8. Exercise

1. Add a fourth tab "About" with a `Label` and verify the `StackLayout` needs a fourth child.
2. Give `Page` A a `header: Label { text: "Page A"; ... }` and observe the header area.
3. Add a "Replace" button that calls `stackView.replace(pageBComponent)`.
4. Bind a `Label` in the window to `stackView.depth` (outside the StackView) and watch it change while switching tabs.
5. **Stretch:** use a `SwipeView` for the tabs instead of a `StackLayout` (bind `SwipeView.currentIndex: tabBar.currentIndex` and sync back), and compare the two approaches.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Which import do I need for `StackLayout`?** | `import QtQuick.Layouts`. |
| **How do I link tabs to pages?** | `StackLayout { currentIndex: tabBar.currentIndex }`. |
| **How do I add a page at runtime?** | `stackView.push(pageOrComponent)`. |
| **How do I go back?** | `stackView.pop()` (or `pop()` triggered by the system back button on mobile). |
| **What is the difference between `StackView` and `SwipeView`?** | `StackView` is a push/pop stack; `SwipeView` is a flat set of pages you swipe between. |
| **What is `Page` for?** | A page container for `StackView`, with `header`, `footer` and `background` slots. |
| **Why are my `TabButton`s not switching?** | They must be inside a `TabBar`, and the `StackLayout.currentIndex` must be bound or set. |
| **Can `StackView` hold non-`Page` items?** | Yes, any `Item` works; `Page` just adds the page chrome. |

---

**Previous:** [10 — Switch](../10.Switch/README.md)  
**Next:** [Roadmap](../../ROADMAP.md)
