# 03 — TabBar + StackLayout

> **Goal:** switch between persistent sections with tabs while every page stays alive and keeps its state.

**The one-sentence version:**

> `TabBar` tracks the selected tab in `currentIndex`; binding a `StackLayout`'s `currentIndex` to it shows one page at a time without destroying the other pages.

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

`TabBar` (Qt Quick Controls) is a row of mutually exclusive `TabButton`s — the classic **tabs** control. It exposes the selected tab through `currentIndex` and `count`.

`StackLayout` (Qt Quick Layouts) is the page container that goes with it: it sizes all its children to fill the same rectangle, but makes **only the child at `currentIndex` visible**. The other children stay instantiated and keep their state (scroll position, text fields, counters, slider values).

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    anchors.fill: parent

    TabBar {
        id: bar
        Layout.fillWidth: true
        TabButton { text: "Home" }
        TabButton { text: "Profile" }
    }

    StackLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        currentIndex: bar.currentIndex

        HomePage {}
        ProfilePage {}
    }
}
```

**When to use it:** fixed top-level sections the user switches between repeatedly — Dashboard / Notes / Profile, Settings / Account, Mail / Calendar / Contacts. Use it when **switching away and coming back must preserve state**.

**When NOT to use it:**

- You need a **Back stack** (push/pop history). Put a `StackView` inside a tab, or use [`StackView`](../01.StackView/README.md) alone.
- The user should **swipe** between pages. That is [`SwipeView`](../02.SwipeView/README.md).
- There are **many heavy pages**. `StackLayout` instantiates them all eagerly; use a [`Loader`](../04.Loader/README.md) or `StackView` to create pages on demand.

| | `TabBar` + `StackLayout` | `SwipeView` | `StackView` |
|---|---|---|---|
| Navigation control | Tabs (mouse, touch, keyboard) | Swipe gesture / code | Push / pop / replace |
| History stack | No | No | **Yes** |
| Page state when hidden | **Kept** | **Kept** | Kept while below the top |
| Page creation | All up front | All up front | On push (destroyed on pop) |
| Best for | Persistent sections | Onboarding / galleries | Wizards / drill-down |

---

## 2. Key properties and API

### `TabBar`

| Property / method | Type | What it does |
|---|---|---|
| `currentIndex` | `int` | Index of the selected tab (two-way: setting it selects the tab) |
| `count` | `int` (read-only) | Number of tabs (= number of direct `TabButton` children) |
| `currentItem` | `TabButton` (read-only) | The currently selected tab button |
| `position` | `enum` | `TabBar.Header` (default) or `TabBar.Footer` |
| `spacing` | `real` | Space between tab buttons |
| `TabButton` | child item | One tab. Important properties: `text`, `icon.source`, `enabled`, `width`/`implicitWidth` |

Every **direct child** of a `TabBar` is a tab, and `TabBar` automatically gives them exclusive checked state.

### `StackLayout`

| Property | Type | What it does |
|---|---|---|
| `currentIndex` | `int` | Index of the visible child; all other children are hidden but alive |
| `count` | `int` (read-only) | Number of children (pages) |

### Sizing rules for a tabbed screen

| Item | Sizing to use | Why |
|---|---|---|
| Root `ColumnLayout` / `RowLayout` | `anchors.fill: parent` (or fills the window's content) | Makes the whole page follow the window |
| `TabBar` | `Layout.fillWidth: true` | Tabs span the full width |
| `StackLayout` | `Layout.fillWidth: true` and `Layout.fillHeight: true` | Pages get all remaining space |
| Page root inside `StackLayout` | no anchors; `StackLayout` sizes it to fill | `StackLayout` manages its children's geometry and visibility |
| Page content (`ColumnLayout`) | `anchors.fill: parent` + `anchors.margins` | Content fills its page |

> **Important:** `StackLayout` owns the visibility of its children. Don't set `visible: false` on a page yourself, and don't use anchors on the direct children of a `StackLayout` — let the layout place them.

---

## 3. Signals, methods and handlers

| Signal / handler | When it fires |
|---|---|
| `TabBar.currentIndexChanged()` → `onCurrentIndexChanged` | The selected tab changed (click, keyboard, or code) |
| `TabBar.countChanged()` → `onCountChanged` | A tab was added or removed |
| `TabButton.clicked()` → `onClicked` | A tab button was clicked (even if it was already selected) |
| `StackLayout.currentIndexChanged()` → `onCurrentIndexChanged` | The visible page changed |
| `StackLayout.countChanged()` → `onCountChanged` | A child was added or removed |

Useful details:

- `TabBar` supports **keyboard navigation** (arrow keys move between tabs) and automatically keeps `checked` in sync.
- Binding `StackLayout.currentIndex: tabBar.currentIndex` is the whole wiring — **no handler is needed**.
- `TabBar.currentIndex` is writable from code: `tabBar.currentIndex = 2` switches both the highlighted tab and the page.
- A `StackView` inside a tab gives you **per-tab history**: tabs on the outside, stack on the inside.

---

## 4. How the example is built

The example is a single window with a tab bar and three pages in a `StackLayout`:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card
    │   └── ColumnLayout
    │       ├── TabBar (id: tabBar)
    │       │   ├── TabButton "Dashboard"
    │       │   ├── TabButton "Notes"
    │       │   └── TabButton "Profile"
    │       ├── Divider
    │       └── StackLayout (currentIndex: tabBar.currentIndex)
    │           ├── Dashboard page  → Refresh counter + slider (state kept)
    │           ├── Notes page      → ListView of 40 notes (scroll offset kept)
    │           └── Profile page    → TextField + Switch + CheckBox (state kept)
    └── Label (footer hint)
```

Three kinds of state prove that pages stay alive:

1. **Dashboard**: a `refreshCount` property and an `itemsSlider.value`.
2. **Notes**: a `ListView` with 40 rows — `contentY` (scroll position) survives because the hidden delegate items are not destroyed.
3. **Profile**: a `TextField`, a `Switch`, and a `CheckBox` — text and toggles survive because the page was never unloaded.

The footer hint explains the trade-off: `StackLayout` keeps every page instantiated, so it is ideal for a handful of pages with state, but for many heavy pages prefer a `Loader` or `StackView`.

> The `TabBar` sets palette entries (`windowText`, `brightText`, `window`, `dark`, `mid`) so the default Basic-style tabs are readable on the dark card. Styles differ — palette overrides are a convenience here, not a full theming solution.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 03.TabBar_StackLayout / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — TabBar + StackLayout (persistent tabs).
// Goal  : show the persistent-tabs pattern where pages stay alive:
//           • TabBar holds TabButtons and exposes currentIndex
//           • StackLayout shows exactly the child at currentIndex
//           • changing tabs hides a page instead of destroying it, so
//             counters, sliders, typing and scroll positions survive
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item, ListView.
import QtQuick

// QtQuick.Controls: TabBar, TabButton, Button, CheckBox, Slider, TextField,
//                   Switch, ScrollBar, Label.
import QtQuick.Controls

// QtQuick.Layouts: StackLayout, ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 780
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("10.03 — TabBar + StackLayout")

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
            text: "TabBar + StackLayout — persistent tabs"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "TabBar tracks the selected tab in currentIndex. Bind a StackLayout's currentIndex to it and only one page is shown. Unlike a Loader or a StackView pop, the hidden pages stay alive — so their state is kept."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — tabs + pages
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

                // ------------------------------------------------------------
                // TAB BAR
                // ------------------------------------------------------------
                // Palette entries make the default Basic-style TabButtons
                // readable on our dark card.
                TabBar {
                    id: tabBar
                    Layout.fillWidth: true
                    palette.windowText: "white"
                    palette.brightText: "#9aa5ce"
                    palette.window: "#252a3a"
                    palette.dark: "#202433"
                    palette.mid: "#2f3547"

                    TabButton { text: "Dashboard" }
                    TabButton { text: "Notes" }
                    TabButton { text: "Profile" }
                }

                // Divider below the tab bar.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // STACK LAYOUT — one child per tab, all kept alive.
                // ------------------------------------------------------------
                StackLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // The binding is the whole wiring: selecting a tab shows
                    // the page with the same index. No handler needed.
                    currentIndex: tabBar.currentIndex

                    // ========================================================
                    // TAB 0 — Dashboard
                    // ========================================================
                    Rectangle {
                        id: dashboardPage
                        color: "transparent"

                        // Local state that survives tab switches.
                        property int refreshCount: 0

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 14

                            Label {
                                text: "Dashboard"
                                color: "white"
                                font.pixelSize: 22
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "This page is hidden when you switch tabs, not destroyed. Change the counter and the slider, visit the Notes tab, then come back — both keep their values."
                                color: "#9aa5ce"
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                            }

                            // Counter state
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Button {
                                    text: "Refresh +1"
                                    onClicked: dashboardPage.refreshCount += 1
                                }

                                Label {
                                    text: "Refresh count: " + dashboardPage.refreshCount
                                    color: "#7aa2f7"
                                    font.pixelSize: 16
                                    font.bold: true
                                }

                                Item { Layout.fillWidth: true }
                            }

                            // Slider state
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Label {
                                    text: "Items per page: " + Math.round(itemsSlider.value)
                                    color: "#c0caf5"
                                    font.pixelSize: 14
                                    Layout.preferredWidth: 160
                                }

                                Slider {
                                    id: itemsSlider
                                    Layout.fillWidth: true
                                    from: 5
                                    to: 50
                                    value: 20
                                    stepSize: 1
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "TabBar.currentIndex = " + tabBar.currentIndex
                                      + "  ·  count = " + tabBar.count
                                color: "#7c86a8"
                                font.pixelSize: 12
                            }

                            Item { Layout.fillHeight: true }
                        }
                    }

                    // ========================================================
                    // TAB 1 — Notes (a ListView whose scroll position survives)
                    // ========================================================
                    Rectangle {
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 10

                            Label {
                                text: "Notes"
                                color: "white"
                                font.pixelSize: 22
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Scroll the list, switch to another tab and come back — the ListView is still alive, so contentY is preserved."
                                color: "#9aa5ce"
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                            }

                            ListView {
                                id: notesList
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true
                                spacing: 6
                                model: 40

                                delegate: Rectangle {
                                    id: noteDelegate

                                    required property int index

                                    width: ListView.view.width
                                    height: 44
                                    radius: 8
                                    color: noteDelegate.index % 2 === 0 ? "#202433" : "#252a3a"

                                    Label {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left
                                        anchors.leftMargin: 12
                                        text: "Note " + (noteDelegate.index + 1)
                                              + " — scroll me, switch tabs, come back"
                                        color: "#c0caf5"
                                        font.pixelSize: 13
                                    }
                                }

                                // Attached scroll bar for the notes list.
                                ScrollBar.vertical: ScrollBar {
                                    policy: ScrollBar.AsNeeded
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "scroll offset: " + Math.round(notesList.contentY)
                                      + " / " + Math.round(Math.max(0, notesList.contentHeight
                                                                    - notesList.height))
                                color: "#7c86a8"
                                font.pixelSize: 12
                            }
                        }
                    }

                    // ========================================================
                    // TAB 2 — Profile (form inputs survive tab switches)
                    // ========================================================
                    Rectangle {
                        color: "transparent"

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 14

                            Label {
                                text: "Profile"
                                color: "white"
                                font.pixelSize: 22
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Type a name and toggle the switches. Switch to Dashboard and back — the form keeps what you entered because the page was never unloaded."
                                color: "#9aa5ce"
                                font.pixelSize: 14
                                wrapMode: Text.WordWrap
                            }

                            TextField {
                                id: nameField
                                Layout.fillWidth: true
                                placeholderText: "Type your name…"
                                color: "white"
                                placeholderTextColor: "#7c86a8"
                                background: Rectangle {
                                    color: "#202433"
                                    radius: 8
                                    border.color: nameField.activeFocus ? "#7aa2f7" : "#2f3547"
                                    border.width: 1
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Name: " + (nameField.text.length > 0
                                                 ? nameField.text
                                                 : "(not set yet)")
                                color: "#7aa2f7"
                                font.pixelSize: 14
                                font.bold: true
                            }

                            Switch {
                                id: notificationsSwitch
                                text: "Email notifications"
                                checked: true
                                palette.windowText: "white"
                                palette.text: "white"
                            }

                            CheckBox {
                                id: autoSaveCheck
                                text: "Auto-save drafts"
                                checked: true
                                palette.windowText: "white"
                                palette.text: "white"
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "State read-out: notifications="
                                      + (notificationsSwitch.checked ? "on" : "off")
                                      + ", auto-save="
                                      + (autoSaveCheck.checked ? "on" : "off")
                                color: "#7c86a8"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }

                            Item { Layout.fillHeight: true }
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER HINT
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "StackLayout keeps all tabs instantiated. For many heavy pages, consider a Loader or a StackView so unused pages can be freed."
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
| `TabBar { id: tabBar; Layout.fillWidth: true }` | Full-width tab strip inside the card's `ColumnLayout` |
| `TabButton { text: "Dashboard" }` ×3 | Each direct child of `TabBar` is one tab |
| `palette.windowText: "white"` … | Makes the default Basic-style TabButton text readable on the dark background |
| `StackLayout { currentIndex: tabBar.currentIndex }` | The binding: tab 0 → page 0, tab 1 → page 1, … |
| `Layout.fillWidth: true` / `Layout.fillHeight: true` | Makes the `StackLayout` take all space left by the tab bar |
| `Rectangle { id: dashboardPage; property int refreshCount: 0 }` | A page with local state; hidden, not destroyed, when another tab is selected |
| `onClicked: dashboardPage.refreshCount += 1` | Mutates the page's local state |
| `Slider { id: itemsSlider; from: 5; to: 50; value: 20; stepSize: 1 }` | Slider value also survives tab switches |
| `ListView { id: notesList; model: 40; clip: true }` | Scrollable list whose `contentY` survives tab switches |
| `delegate: Rectangle { id: noteDelegate; required property int index }` | Explicit `required property int index` declares the delegate's model index (Qt 6 best practice) |
| `color: noteDelegate.index % 2 === 0 ? … : …` | Qualified access avoids qmllint's unqualified-access warning |
| `ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }` | Attached scroll bar that appears only when needed |
| `Math.round(notesList.contentY) + " / " + …` | Live read-out of the scroll offset |
| `TextField { id: nameField }` | Form input kept alive while another tab is visible |
| `Switch { id: notificationsSwitch }` / `CheckBox { id: autoSaveCheck }` | Toggle states kept alive |
| `Item { Layout.fillHeight: true }` | Spacer that pushes content to the top of each page |
| `color: "transparent"` on each page | Lets the card's dark background show through |
| `enabled` / `visible` | Not used on the pages: `StackLayout` controls their visibility |

---

## 7. Common mistakes

- ❌ **Forgetting `import QtQuick.Layouts`.** `StackLayout` lives in Layouts, not Controls.
- ❌ **Forgetting `currentIndex: tabBar.currentIndex`.** The tabs move but the page never changes.
- ❌ **Adding non-page items inside `StackLayout`.** A divider or spacer inside the layout becomes an extra page and shifts every index. Keep decoration outside the layout.
- ❌ **Expecting `StackLayout` to destroy hidden pages.** It never does — hidden pages keep memory and state. For memory savings use `Loader`; for lazy push/pop use `StackView`.
- ❌ **Using `StackLayout` as a history stack.** There is no Back; switching tabs replaces the shown page. Use `StackView` when Back must return to the previous page.
- ❌ **Putting anchors on direct children of a `StackLayout`.** The layout sets their geometry; anchors conflict (and trigger warnings).
- ❌ **Setting `visible: false` on a page to hide it.** `StackLayout` manages visibility; setting it yourself fights the layout.
- ❌ **Putting heavy pages (big lists, maps, 3D views) in a `StackLayout`.** They are all created at startup; consider `Loader` with `active` or a `StackView` per tab.
- ❌ **Relying on `TabBar` palette on a non-Basic style.** Palette keys affect different styles differently; override `TabButton.background`/`contentItem` for full control.
- ❌ **Using a `TabBar` with `StackLayout` but forgetting that every child must be wrapped.** A page is one item; wrap its content in a single `Rectangle`/`Item`/page component.
- ❌ **Leaving `index` unqualified inside a `ListView` delegate.** In Qt 6 declare `required property int index` and give the delegate an `id` to avoid accidental shadowing and qmllint warnings.

---

## 8. Exercise

1. Add a fourth tab **About** and verify that the tab bar, the page switching and the footer still work with no extra wiring.
2. Add a `Label` in the toolbar or footer that shows `tabBar.currentIndex` and `tabBar.currentItem.text`, so you can see the current tab from outside the pages.
3. On the Dashboard page, add a "Refresh" timestamp (`Label { text: "Last refresh: " + new Date().toLocaleTimeString() }` updated in `onClicked`) and confirm it survives a visit to Notes.
4. Move each page into its own QML file (`DashboardPage.qml`, `NotesPage.qml`, `ProfilePage.qml`), add them to `QML_FILES` in `CMakeLists.txt`, and replace the inline `Rectangle`s with `DashboardPage {}` etc.
5. Add 10 rows to the Notes list with different heights and confirm the scroll offset read-out is preserved across tabs.
6. **Stretch:** replace the Notes page's content with a `Loader` whose `active` is bound to `tabBar.currentIndex === 1`. Compare memory/state behaviour with the always-alive version: which state is lost, and how would you lift that state to the window to keep it?

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Why are the pages kept alive?** | `StackLayout` only hides non-current children; it never destroys them, so all their properties and child items stay intact. |
| **How do I connect `TabBar` and `StackLayout`?** | Bind `StackLayout.currentIndex: tabBar.currentIndex`. |
| **How do I know which tab is selected?** | `tabBar.currentIndex` (0-based) or `tabBar.currentItem`. |
| **How many tabs/pages do I have?** | `tabBar.count` and `stackLayout.count`; keep them equal — one child per tab. |
| **Does switching tabs reset a `ListView` scroll position?** | No — the list stays alive, so `contentY` is preserved. |
| **Can I put a `StackView` inside a tab?** | Yes. Tabs stay on top and each tab can have its own push/pop history. |
| **How do I make only one tab instantiate its page?** | Replace that page with a `Loader` bound to `active: tabBar.currentIndex === n`. |
| **How do I switch tabs from code?** | `tabBar.currentIndex = 2` — the binding updates `StackLayout.currentIndex` automatically. |
| **Can I disable a tab?** | Yes: `TabButton { text: "Admin"; enabled: false }`. |
| **Does `StackLayout` animate page changes?** | No. It swaps instantly; use `StackView` (with transitions) or custom animations for animated transitions. |
| **Why does my page overflow the card when I resize?** | Make sure the outer `ColumnLayout` has `anchors.fill: parent` and the `StackLayout` has `Layout.fillWidth`/`Layout.fillHeight: true`; inside each page, anchor the inner `ColumnLayout` to the page (`anchors.fill: parent`). |

---

**Previous:** [02 — SwipeView](../02.SwipeView/README.md)  
**Next:** [04 — Loader](../04.Loader/README.md)
