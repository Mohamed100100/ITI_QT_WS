# 01 — StackView

> **Goal:** navigate with a history stack — push pages, pass data, go back with pop, and swap the top page with replace.

**The one-sentence version:**

> `StackView` is a navigation stack: `push()` puts a page on top, `pop()` removes it, and `depth` tells you how many pages are waiting below.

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

`StackView` (Qt Quick Controls) manages a **stack of pages** and shows only the top one. It is the standard container for flows where the user moves forward and then goes **Back**:

- **wizards** (step 1 → step 2 → step 3)
- **drill-down lists** (categories → items → item details)
- **settings sub-pages** (Settings → Network → Wi-Fi)

```qml
import QtQuick
import QtQuick.Controls

ApplicationWindow {
    width: 400
    height: 300
    visible: true

    StackView {
        id: stack
        anchors.fill: parent
        initialItem: "HomePage.qml"
    }
}
```

From anywhere in a page you can then call:

```qml
stack.push("DetailsPage.qml", { itemId: 42 })   // push a URL + initial properties
stack.push(detailsComponent, { itemId: 42 })    // or push a Component
stack.pop()                                     // go back one page
stack.pop(null)                                 // go back to the root page
stack.replace(settingsComponent)                // swap the top page (same depth)
```

Pages are usually wrapped in a [`Page`](https://doc.qt.io/qt-6/qml-qtquick-controls-page.html) — a `Control` whose point is to give a page standard `header`, `footer`, `title` and `background` slots. `StackView` itself can hold any `Item`, so `Page` is a convenience, not a requirement.

**When to use it:** whenever "Back" must undo the last navigation step. If the user should only switch between fixed sections, use [`TabBar + StackLayout`](../03.TabBar_StackLayout/README.md). If the user should swipe between a handful of slides without a history, use [`SwipeView`](../02.SwipeView/README.md).

---

## 2. Key properties and API

### `StackView`

| Property / method | Type | What it does |
|---|---|---|
| `initialItem` | `Item` / `Component` / `url` | The first page pushed onto an empty stack |
| `currentItem` | `Item` (read-only) | The page currently on top |
| `depth` | `int` (read-only) | Number of pages on the stack (root = 1) |
| `busy` | `bool` (read-only) | `true` while a push/pop/replace transition is running |
| `pushEnter` / `pushExit` / `popEnter` / `popExit` / `replaceEnter` / `replaceExit` | `Transition` | Animations used by stack operations (the Basic style slides horizontally) |
| `push(item, properties, operation)` | method | Add a page on top of the stack |
| `pop(item, operation)` | method | Remove the top page; `pop(null)` pops back to the root |
| `replace(item, properties, operation)` | method | Replace the top page without changing `depth` |
| `clear()` | method | Remove all pages from the stack |

The `item` argument of `push()` / `replace()` can be an **already-created Item**, a **Component**, or a **URL string**. `properties` is an optional map applied to the new page before it is shown.

### `Page`

| Property | Type | What it does |
|---|---|---|
| `header` | `Item` | Optional header area (e.g. a toolbar) |
| `footer` | `Item` | Optional footer area |
| `title` | `string` | Page title (some styles display it in the header) |
| `background` | `Item` | Background of the page (override it for dark themes) |
| `padding` | `real` | Space between the page edges and its content |

---

## 3. Signals, methods and handlers

| Signal / method | When it fires / what it does |
|---|---|
| `pushed()` → `onPushed` | A page was pushed onto the stack |
| `popped()` → `onPopped` | The top page was popped |
| `replaced()` → `onReplaced` | The top page was replaced |
| `currentItemChanged()` → `onCurrentItemChanged` | The visible page changed for any reason |
| `depthChanged()` → `onDepthChanged` | The stack grew or shrank |
| `busyChanged()` → `onBusyChanged` | A transition started or finished |
| `push(item, properties)` | Returns the item that was pushed (or `null` on failure) |
| `pop()` / `pop(null)` | `pop()` goes back one page; `pop(null)` unwinds to the root |
| `replace(item, properties)` | Swaps the top page, keeping the stack depth |

Two practical points:

- **`push()` with a Component or URL creates a fresh page** each time; pushing the **same Item instance** twice does not clone it.
- **`pop(null)` is the "back to home" operation** for wizards and deep drill-downs. It pops every page above the root in one call.
- **`depth` is 1 at the root** — guard Back buttons with `enabled: stack.depth > 1`.

---

## 4. How the example is built

The example is a single window with a toolbar and a `StackView` holding four inline `Component` pages:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card
    │   └── ColumnLayout
    │       ├── Toolbar RowLayout
    │       │   ├── Button "‹ Pop back"      (enabled when depth > 1)
    │       │   ├── Button "Pop to root"     (stack.pop(null))
    │       │   └── Label "depth: n ..."
    │       ├── Divider
    │       └── StackView (initialItem: homeComponent)
    │           ├── homeComponent      → Home page (root)
    │           ├── detailsComponent   → Details page (itemId, itemName)
    │           ├── wizardComponent    → Wizard step 1..3 (step)
    │           └── settingsComponent  → Settings page (reached via replace)
    └── Label (footer hint)

Components (created on demand by push / replace):
    homeComponent      → root page: opens details, wizard, replace settings
    detailsComponent   → shows params; can push another details page (drill-down)
    wizardComponent    → one page per step; Finish calls pop(null)
    settingsComponent  → demonstrates replace() and pop back
```

Everything is driven by the `StackView` API: the Home page pushes Details with `{ itemId: 42, itemName: "Mechanical Keyboard" }`, the Details page can push a **nested** Details page on top, the wizard pushes one page per step, and the toolbar always reflects `stack.depth`. A divider keeps the toolbar visually separate from the sliding pages.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 01.StackView / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — StackView (push / pop history).
// Goal  : show how StackView behaves like a navigation stack:
//           • initialItem / push() / pop() / replace() / pop(null)
//           • passing parameters to a pushed page: push(component, { ... })
//           • depth and currentItem change as the stack grows and shrinks
//           • recursive drill-down pages (a details page pushing another)
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
pragma ComponentBehavior: Bound

import QtQuick

// QtQuick.Controls: StackView, Page, Button, Label.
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
    title: qsTr("10.01 — StackView")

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
            text: "StackView — push, pop and replace pages"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "StackView keeps a history stack of pages. push() adds a page on top, pop() goes back, replace() swaps the current page, and pop(null) returns to the root. Use it for wizards, settings sub-pages and drill-down flows."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — the navigation stack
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

                // Toolbar above the stack: controls driven from the outside.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    // Back is only meaningful when something is below the top.
                    Button {
                        text: "‹ Pop back"
                        enabled: stack.depth > 1
                        onClicked: stack.pop()
                    }

                    // pop(null) unwinds the whole history back to the root page.
                    Button {
                        text: "Pop to root"
                        enabled: stack.depth > 1
                        onClicked: stack.pop(null)
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "depth: " + stack.depth
                              + (stack.depth > 1 ? "  ·  can go back" : "  ·  root page")
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                // Thin divider between toolbar and pages.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------------
                // THE STACK VIEW
                // ------------------------------------------------------------------
                // initialItem is the page shown first; the stack starts at depth 1.
                StackView {
                    id: stack
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    initialItem: homeComponent

                    // Fires whenever the top page changes (push, pop, replace).
                    onCurrentItemChanged: console.log("StackView currentItem changed, depth =", depth)
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER HINT
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Pages are Components here: push(detailsComponent, { itemId: 42 }) creates a fresh page and applies the properties before it is shown."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }

    // ========================================================================
    // PAGE 1 — Home (the root page)
    // ========================================================================
    Component {
        id: homeComponent

        Page {
            id: homePage

            // Every page paints its own dark card background.
            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Home — the root page"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "This page is the initialItem of the StackView. The buttons below push new pages on top of it; the stack keeps this Home page alive underneath, so returning to it restores it unchanged."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    // push(component, properties) creates a Details page and
                    // passes two values: itemId and itemName.
                    Button {
                        text: "Open item #42"
                        onClicked: stack.push(detailsComponent, {
                            itemId: 42,
                            itemName: "Mechanical Keyboard"
                        })
                    }

                    Button {
                        text: "Open item #7"
                        onClicked: stack.push(detailsComponent, {
                            itemId: 7,
                            itemName: "USB-C Hub"
                        })
                    }

                    // A multi-step wizard pushes a fresh page per step.
                    Button {
                        text: "Start wizard"
                        onClicked: stack.push(wizardComponent, { step: 1 })
                    }

                    // replace() swaps the top page instead of growing the stack.
                    Button {
                        text: "Replace with Settings"
                        onClicked: stack.replace(settingsComponent)
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Tip: click 'Open item #42', then push another detail from that page — depth grows to 3 and Pop back unwinds one level at a time."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // PAGE 2 — Details (receives itemId and itemName via push())
    // ========================================================================
    Component {
        id: detailsComponent

        Page {
            id: detailsPage

            // Properties declared on the page become the properties that
            // push(component, { itemId: 42, ... }) sets before the page appears.
            property int itemId: 0
            property string itemName: "Unnamed item"

            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Details — " + detailsPage.itemName
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                // Shows the parameter values passed through push().
                Label {
                    Layout.fillWidth: true
                    text: "Received through push(): itemId = " + detailsPage.itemId
                          + ", itemName = \"" + detailsPage.itemName + "\""
                    color: "#7aa2f7"
                    font.pixelSize: 15
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "Each push(detailsComponent, …) creates a new instance of this page. Pushing again from here nests another Details page on top — a typical drill-down flow."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    // Recursive drill-down: push the same component with new
                    // parameters. The previous page stays on the stack below.
                    Button {
                        text: "Drill down (" + (detailsPage.itemId + 1) + ")"
                        onClicked: stack.push(detailsComponent, {
                            itemId: detailsPage.itemId + 1,
                            itemName: "Nested item #" + (detailsPage.itemId + 1)
                        })
                    }

                    Button {
                        text: "‹ Pop back"
                        onClicked: stack.pop()
                    }

                    Button {
                        text: "Replace with Settings"
                        onClicked: stack.replace(settingsComponent)
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // PAGE 3 — Wizard (one pushed page per step)
    // ========================================================================
    Component {
        id: wizardComponent

        Page {
            id: wizardPage

            // Which step this instance represents. push(..., { step: n })
            // sets it before the page is created for display.
            property int step: 1

            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Wizard — step " + wizardPage.step + " of 3"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: wizardPage.step === 1
                          ? "Step 1: choose an account type. Press Next to push step 2."
                          : wizardPage.step === 2
                            ? "Step 2: fill in your details. Press Next to push step 3."
                            : "Step 3: review and finish. Finish pops all the way back to Home."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                // Each wizard step is a separate stack entry, so Back / Pop
                // moves one step at a time and keeps the earlier steps alive.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Back one step"
                        enabled: stack.depth > 1
                        onClicked: stack.pop()
                    }

                    Button {
                        text: "Next step ›"
                        visible: wizardPage.step < 3
                        onClicked: stack.push(wizardComponent, {
                            step: wizardPage.step + 1
                        })
                    }

                    Button {
                        text: "Finish — back to root"
                        visible: wizardPage.step === 3
                        onClicked: stack.pop(null)
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // PAGE 4 — Settings (reached with replace(), not push())
    // ========================================================================
    Component {
        id: settingsComponent

        Page {
            id: settingsPage

            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Settings — swapped in with replace()"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "replace() destroyed the page that was on top and put this Settings page in its place. The stack depth did not change, so Pop back returns to whatever was below the replaced page."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Pop back"
                        enabled: stack.depth > 1
                        onClicked: stack.pop()
                    }

                    Button {
                        text: "Pop to root"
                        enabled: stack.depth > 1
                        onClicked: stack.pop(null)
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `StackView { id: stack; initialItem: homeComponent }` | Creates the stack with Home as the root page (depth 1) |
| `enabled: stack.depth > 1` | Disables Back when there is nothing below the top page |
| `stack.pop()` | Removes the top page and returns to the previous one |
| `stack.pop(null)` | Pops every page above the root in one step |
| `stack.replace(settingsComponent)` | Swaps the current page without adding a stack entry |
| `stack.push(detailsComponent, { itemId: 42, itemName: "…" })` | Creates a fresh Details page and sets its properties before display |
| `property int itemId: 0` / `property string itemName: "…"` | The page's API for values passed through `push()` |
| `onCurrentItemChanged: console.log(…)` | Logs the page change and shows how `depth` updates |
| `background: Rectangle { color: "#181b26"; radius: 12 }` | Gives each `Page` a dark card background matching the window |
| `wizardPage.step` pushed as `{ step: step + 1 }` | Each wizard step is a separate stack entry, so Back moves one step |
| `text: "Drill down (" + (itemId + 1) + ")"` | Recursive drill-down: the same component is pushed with new parameters |
| `Page { id: … }` | Optional page chrome (`header`, `footer`, `background`) around content |

---

## 7. Common mistakes

- ❌ **Calling `stack.push(someItem)` twice with the same Item instance.** An Item can only live in one place; pushing a **Component** or **URL** creates a new page each time.
- ❌ **Forgetting `enabled: stack.depth > 1` on a Back button.** At the root, `pop()` does nothing — the button should be disabled.
- ❌ **Using `pop()` when you mean `pop(null)` (or vice versa).** `pop()` backs up one page; `pop(null)` returns to the root.
- ❌ **Expecting `replace()` to add history.** Replace keeps `depth`; the old page is gone. Use `push()` if Back should return to it.
- ❌ **Trying to read another page's id from outside.** Pass data through `push(component, { … })` or a controller; don't reach into `currentItem` internals.
- ❌ **Forgetting `import QtQuick.Controls`.** `StackView` and `Page` are Controls types (and `ApplicationWindow` too).
- ❌ **Using `visible`/`z` tricks instead of a stack.** You get no back history and no page lifecycle; `StackView` already does it properly.
- ❌ **Hard-coding URLs or component ids in every page.** For larger apps route navigation through a controller (see [06 — Navigation Controller](../06.Navigation_Controller/README.md)).
- ❌ **Adding pages without a `clip: true` on the stack.** During slide transitions, neighbouring pages can paint outside the stack's bounds.
- ❌ **Calling `pop()` inside `Component.onCompleted` of a page.** The page is not fully on the stack yet; schedule it or react to user input.

---

## 8. Exercise

1. Add a "Confirm" page that receives a `title` and `message` property and has an "OK" button calling `stack.pop(null)`.
2. Add a footer to the Details page with `footer: Rectangle { ... }` and place a "Delete" button there.
3. Log the stack `depth` in `onPushed` and `onPopped` instead of using a binding; watch the order of signals.
4. Try pushing the Settings page with `stack.push(settingsComponent)` and compare Back behaviour with `replace()`.
5. Use a URL page instead of a Component: create `DetailsPage.qml`, add it to `QML_FILES`, and call `stack.push("DetailsPage.qml", { itemId: 42 })`.
6. **Stretch:** add a `TextField` on the Home page and bind `enabled: stack.currentItem` checks so the field keeps its text while a Details page is on top.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is `initialItem`?** | The first page pushed onto an empty `StackView` (an Item, Component or URL). |
| **What does `pop(null)` do?** | Pops all pages above the root, returning to `initialItem`. |
| **How do I pass data to a pushed page?** | `stack.push(component, { itemId: 42 })` — keys become properties on the page. |
| **What is the difference between `push` and `replace`?** | `push` grows the stack (Back returns); `replace` swaps the top page at the same depth. |
| **How do I know if I can go back?** | `stack.depth > 1` (or check `stack.currentItem !== initialItem`). |
| **Can I use a URL instead of a Component?** | Yes — `stack.push("DetailsPage.qml", { itemId: 42 })`. Remember to list the file in `QML_FILES`. |
| **Does `StackView` destroy popped pages?** | Yes — once a page is popped it is destroyed (unless you kept a reference), so state is lost. Pages **below** the top stay alive. |
| **Can I disable the slide animation?** | Yes — override the `pushEnter`/`popExit`/… transitions or pass `StackView.Immediate` as the operation. |
| **Does `StackView` work inside a tab?** | Yes — a common layout is tabs at the top with a separate `StackView` inside each tab. |

---

**Previous:** [09 — Qt Quick Controls](../../09.QuickControls/README.md)  
**Next:** [02 — SwipeView](../02.SwipeView/README.md)
