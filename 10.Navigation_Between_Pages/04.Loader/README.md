# 04 — Loader

> **Goal:** load pages lazily from separate QML files, swap them in place, and free memory when a page is hidden.

**The one-sentence version:**

> `Loader` creates one item from a URL (`source`) or a `Component` (`sourceComponent`); changing `source` destroys the old page and creates the new one, and `source: ""` unloads it completely.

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

`Loader` (Qt Quick) is a **single-slot view** for lazy loading. It takes either:

- `source`: a URL to a QML file (e.g. `"SettingsPage.qml"`), or
- `sourceComponent`: a `Component` defined inline or elsewhere.

and instantiates **one** item from it. That item is available as `item`. When the source changes, the old item is destroyed and the new one is created; setting `source` to `""` (or `active: false`) unloads the item entirely, freeing its memory.

```qml
Loader {
    id: pageLoader
    anchors.fill: parent
    source: "HomePage.qml"      // created on demand
    asynchronous: true          // don't block the first frame
}
// Later, from code:
pageLoader.source = "SettingsPage.qml"   // destroys HomePage, creates SettingsPage
pageLoader.source = ""                   // destroys the current page (status = Loader.Null)
```

For **initial properties**, use the `setSource()` method:

```qml
pageLoader.setSource("DetailsPage.qml", { itemId: 42, editable: false })
```

You can observe the load with `status` and `progress`:

| `status` | Meaning |
|---|---|
| `Loader.Null` | Nothing loaded (or `active` is `false`) |
| `Loader.Ready` | The item has been created |
| `Loader.Loading` | The item is still being loaded (visible with `asynchronous: true` or network URLs) |
| `Loader.Error` | Loading failed (missing file, syntax error, …) |

**When to use it:** heavy or rarely used pages (`Settings`, `About`, a report, a map, a media panel), mode switches where the hidden page does not need to keep state, and lazy tabs.

**When NOT to use it:** when state must survive leaving the page. The base `Loader` destroys the page on every swap — if you want the page alive and state kept, use [`TabBar` + `StackLayout`](../03.TabBar_StackLayout/README.md) or [`StackView`](../01.StackView/README.md) (pages below the top survive). If you want a Back history, you need to implement it yourself or use `StackView`.

| | `Loader` | `StackView` | `StackLayout` |
|---|---|---|---|
| Pages alive at once | 1 | All pages on the stack | All children |
| State when leaving | **Lost** (destroyed) | Kept while below top; lost on pop | **Kept** |
| History / Back | No (you implement it) | **Yes** | No |
| Lazy creation | **Yes** | Yes (on push) | No (all up front) |
| Best for | Heavy / rare views, swap-in-place | Wizards, drill-down | Persistent tabs |

**If you need both lazy views and persistent state**, lift the state out of the page: keep it in the parent window, a shared model (`ListModel`, C++ model), or a settings object, and bind the page to it when it is re-created.

---

## 2. Key properties and API

### `Loader`

| Property / method | Type | Default | What it does |
|---|---|---|---|
| `source` | `url` | `""` | QML file to load. Assigning a new URL destroys the old item and creates the new one; `""` unloads |
| `sourceComponent` | `Component` | `null` | Component to instantiate instead of a URL (mutually exclusive with `source`) |
| `active` | `bool` | `true` | When `false`, the Loader unloads/does not load its item; setting it back to `true` loads it. Same memory benefit as `source = ""` but keeps the configured source |
| `asynchronous` | `bool` | `false` | When `true`, the item is created in the background (status passes through `Loader.Loading`); useful for heavy pages so the UI is not frozen |
| `status` | `enum` (read-only) | `Loader.Null` | `Loader.Null`, `Loader.Ready`, `Loader.Loading`, `Loader.Error` |
| `item` | `object` (read-only) | `null` | The instantiated root object, or `null` when nothing is loaded |
| `progress` | `real` (read-only) | `0.0` | Load progress from `0.0` to `1.0` |
| `setSource(url, properties)` | method | — | Load `url` and apply an initial-properties map to the created item |

### Page files loaded by a `Loader`

| Requirement | Why |
|---|---|
| The page's root is an `Item` (usually `Rectangle` or `Page`) | A `Loader` instantiates visual items; it cannot load a `Window` |
| The file is listed in `QML_FILES` in `CMakeLists.txt` | So it is embedded in the QML module and reachable by relative URL |
| `anchors.fill: parent` (or nothing, if the Loader only provides geometry) | The Loader sizes the item to its own size; the page fills that area. In the example each page uses `anchors.fill: parent` |
| A clean default state | The page is re-created from scratch on every load; any local property starts at its default |

> **Relative URLs:** `"HomePage.qml"` is resolved relative to the QML file that contains the `Loader` (and, in a CMake module, inside the embedded module). That is why the page files must be listed in `QML_FILES`.

---

## 3. Signals, methods and handlers

| Signal / handler | When it fires |
|---|---|
| `loaded()` → `onLoaded` | The item finished loading and was created (access `item` here) |
| `statusChanged()` → `onStatusChanged` | `status` changed (`Null` → `Loading` → `Ready`, or `Error`) |
| `progressChanged()` → `onProgressChanged` | `progress` advanced during an asynchronous load |
| `itemChanged()` → `onItemChanged` | A new item replaced the old one or was unloaded (`item` may be `null`) |
| `sourceChanged()` → `onSourceChanged` | `source` was changed |
| `sourceComponentChanged()` → `onSourceComponentChanged` | `sourceComponent` was changed |
| `activeChanged()` → `onActiveChanged` | `active` toggled and the Loader loaded/unloaded |
| `asynchronousChanged()` → `onAsynchronousChanged` | `asynchronous` changed |

A safe pattern for interacting with the loaded page:

```qml
Loader {
    id: loader
    source: "SettingsPage.qml"

    onLoaded: {
        // item is guaranteed to exist here
        console.log("Loaded", source, "item =", item)
    }

    onStatusChanged: {
        if (status === Loader.Error)
            console.log("Failed to load", source)
    }
}
```

`item` is `null` until the load completes (and after unloading), so guard any access with `if (loader.item)` or do it inside `onLoaded`.

---

## 4. How the example is built

The example uses `Loader` as a tiny single-page router over three separate QML files:

```text
Main.qml (Window)
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card
    │   └── ColumnLayout
    │       ├── Toolbar RowLayout
    │       │   ├── Button "Home"      → contentLoader.source = "HomePage.qml"
    │       │   ├── Button "Settings"  → contentLoader.source = "SettingsPage.qml"
    │       │   ├── Button "Heavy"     → contentLoader.source = "HeavyPage.qml"
    │       │   ├── Button "Unload"    → contentLoader.source = ""
    │       │   ├── spacer
    │       │   └── CheckBox "asynchronous" → contentLoader.asynchronous
    │       ├── Divider
    │       ├── Viewport Rectangle
    │       │   ├── Loader (id: contentLoader, anchors.fill, margins: 8)
    │       │   │     source: "HomePage.qml", asynchronous: asyncCheck.checked
    │       │   │     onLoaded / onStatusChanged log and error handling
    │       │   └── Label "Nothing loaded…" (visible when status === Loader.Null)
    │       └── Read-out RowLayout
    │             "Loader.status = … · item alive|null"   "active: true"
    ├── Label status line
    └── Label tip

HomePage.qml      → local counter `clicks`, logs created/destroyed
SettingsPage.qml  → checkbox + slider, logs created/destroyed
HeavyPage.qml     → Timer counting seconds, logs created/destroyed
```

Every page logs `Component.onCompleted` and `Component.onDestruction`, so you can watch the lifecycle in the terminal:

```text
[HomePage] created
[Loader] loaded: HomePage.qml
[HomePage] destroyed
[SettingsPage] created
...
```

Because `Loader` destroys each page on swap, local state resets: tap HomePage's counter, switch to Settings, come back — the counter is 0. The HeavyPage timer also stops when the page is left, proving that the whole subtree (and its `Timer`) is gone. `Loader.status` is an integer enum, so `root.loaderStatusName()` maps it to human-readable text.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — Loader (lazy / swap-in-place pages).
// Goal  : show Loader as a lightweight single-page router:
//           • source: "HomePage.qml" loads a page and creates its item
//           • changing source destroys the old page and creates the new one
//           • setting source to "" (or active: false) unloads the page
//           • asynchronous: true loads without blocking the first frame
//           • status: Null / Loading / Ready / Error
//         Whereas StackLayout keeps pages alive, Loader trades state for
//         memory: pages are created on demand and freed when swapped out.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Loader, Button, CheckBox, Label.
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
    title: qsTr("10.04 — Loader")

    color: "#12141c"

    // Short message describing the last action.
    property string status: "HomePage.qml is loaded from the start."

    // Human-readable names for Loader.status (an int enum).
    function loaderStatusName(s) {
        if (s === Loader.Null) return "Null (unloaded)"
        if (s === Loader.Loading) return "Loading…"
        if (s === Loader.Ready) return "Ready"
        if (s === Loader.Error) return "Error"
        return "Unknown"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Loader — swap pages in place and free hidden ones"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Loader creates a single item from a URL (source) or a Component (sourceComponent). Changing the source destroys the old page and instantiates the new one; setting source to an empty string unloads it completely."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — toolbar + Loader viewport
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

                // Toolbar: one button per page, plus unload and async switch.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Home"
                        onClicked: {
                            contentLoader.source = "HomePage.qml"
                            root.status = "Requested HomePage.qml"
                        }
                    }

                    Button {
                        text: "Settings"
                        onClicked: {
                            contentLoader.source = "SettingsPage.qml"
                            root.status = "Requested SettingsPage.qml"
                        }
                    }

                    Button {
                        text: "Heavy"
                        onClicked: {
                            contentLoader.source = "HeavyPage.qml"
                            root.status = "Requested HeavyPage.qml"
                        }
                    }

                    // Unload: source = "" sets status to Loader.Null and
                    // destroys the current item, freeing its memory.
                    Button {
                        text: "Unload"
                        enabled: contentLoader.status !== Loader.Null
                        onClicked: {
                            contentLoader.source = ""
                            root.status = "Unloaded — the page was destroyed."
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // asyncCheck controls Loader.asynchronous on the fly.
                    CheckBox {
                        id: asyncCheck
                        text: "asynchronous"
                        checked: false
                    }
                }

                // Thin divider.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // VIEWPORT — the Loader fills this rectangle.
                // ------------------------------------------------------------
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: "#181b26"
                    border.color: "#2f3547"
                    border.width: 1

                    Loader {
                        id: contentLoader
                        anchors.fill: parent
                        anchors.margins: 8

                        // The initial page; Fun fact: the URL is relative to
                        // Main.qml and resolved inside the QML module.
                        source: "HomePage.qml"

                        // When true, the page is created asynchronously and
                        // Loader.status moves through Loader.Loading first.
                        asynchronous: asyncCheck.checked

                        // Log the lifecycle so you can watch it in the console.
                        onLoaded: console.log("[Loader] loaded:", source)
                        onStatusChanged: {
                            if (status === Loader.Error)
                                root.status = "Failed to load: " + source
                        }
                    }

                    // Shown only when nothing is loaded (status === Null).
                    Label {
                        anchors.centerIn: parent
                        visible: contentLoader.status === Loader.Null
                        text: "Nothing loaded.\nClick Home, Settings or Heavy above."
                        color: "#7c86a8"
                        font.pixelSize: 15
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                // ------------------------------------------------------------
                // LOADER READ-OUT
                // ------------------------------------------------------------
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Label {
                        text: "Loader.status = " + root.loaderStatusName(contentLoader.status)
                              + "  ·  item " + (contentLoader.item ? "alive" : "null")
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "active: " + contentLoader.active
                        color: "#7c86a8"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS + TIP
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: root.status
            color: "#c0caf5"
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Tip: press Tap me on HomePage, switch to Settings, then return to Home — the counter starts over, because Loader destroyed the old page."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
```

### `HomePage.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / HomePage.qml
// ----------------------------------------------------------------------------
// A page loaded by Loader from a separate QML file. Loader anchors.fill's the
// page area and destroys this item as soon as the source changes.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Root item of the page: fills the Loader that created it.
Rectangle {
    id: page

    anchors.fill: parent
    color: "transparent"

    // Local state — intentionally lost when Loader swaps this page away.
    property int clicks: 0

    // Lifecycle logs: watch the terminal to see the page created and destroyed.
    Component.onCompleted: console.log("[HomePage] created")
    Component.onDestruction: console.log("[HomePage] destroyed")

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Label {
            text: "HomePage.qml"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "This page lives in its own QML file and was created by Loader from source: \"HomePage.qml\". The Loader owns it: changing the source destroys it (Component.onDestruction) and creates the next page."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                text: "Tap me (+1)"
                onClicked: page.clicks += 1
            }

            Label {
                text: "Local counter: " + page.clicks
                color: "#7aa2f7"
                font.pixelSize: 16
                font.bold: true
            }

            Item { Layout.fillWidth: true }
        }

        Label {
            Layout.fillWidth: true
            text: "Switch to Settings, then come back here: the counter is 0 again because Loader unloaded this page. Use StackLayout or StackView if state has to survive."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
```

### `SettingsPage.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / SettingsPage.qml
// ----------------------------------------------------------------------------
// A second page loaded by Loader. Its checkbox and slider are local state that
// is recreated from scratch every time Loader reloads the file.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: page

    anchors.fill: parent
    color: "transparent"

    // Local state — reset every time Loader creates the page again.
    property bool notifications: true

    Component.onCompleted: console.log("[SettingsPage] created")
    Component.onDestruction: console.log("[SettingsPage] destroyed")

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Label {
            text: "SettingsPage.qml"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Loaded with source: \"SettingsPage.qml\". This page is a sibling file of Main.qml inside the same QML module."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        CheckBox {
            text: "Enable notifications"
            checked: page.notifications
            onClicked: page.notifications = checked
            palette.windowText: "white"
            palette.text: "white"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                text: "Volume: " + Math.round(volumeSlider.value)
                color: "#c0caf5"
                font.pixelSize: 14
                Layout.preferredWidth: 120
            }

            Slider {
                id: volumeSlider
                Layout.fillWidth: true
                from: 0
                to: 100
                value: 35
                stepSize: 1
            }
        }

        Label {
            Layout.fillWidth: true
            text: "Change the checkbox or slider, then visit another page and come back: Loader recreated this file, so you see the defaults again."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
```

### `HeavyPage.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / HeavyPage.qml
// ----------------------------------------------------------------------------
// A page meant to represent a heavy view. Toggle "asynchronous" on the main
// window before loading it: Loader creates the item without blocking the UI,
// and status moves through Loader.Loading before becoming Loader.Ready.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: page

    anchors.fill: parent
    color: "transparent"

    // Simple life counter to show this page is alive while it stays loaded.
    property int secondsOpen: 0

    Component.onCompleted: console.log("[HeavyPage] created")
    Component.onDestruction: console.log("[HeavyPage] destroyed")

    // Runs only while this page exists; destroyed with the page.
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: page.secondsOpen += 1
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Label {
            text: "HeavyPage.qml"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "A stand-in for a large, expensive page. Tick 'asynchronous' in the toolbar before pressing Heavy to let the Loader instantiate this file in the background (Loader.status goes Loading → Ready)."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        Label {
            text: "Open for " + page.secondsOpen + " second(s)"
            color: "#7aa2f7"
            font.pixelSize: 18
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "This timer belongs to the page, so it stops when Loader swaps to another page and starts from zero when Heavy is loaded again."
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
| `function loaderStatusName(s)` | Maps the integer `Loader.status` enum to a readable string |
| `contentLoader.source = "SettingsPage.qml"` | Swaps the page: the current item is destroyed, the new file is loaded |
| `contentLoader.source = ""` | Unloads the current page completely; `status` becomes `Loader.Null` |
| `enabled: contentLoader.status !== Loader.Null` | Disables "Unload" when nothing is loaded |
| `Loader { id: contentLoader; anchors.fill: parent; anchors.margins: 8 }` | Fills the viewport card with a small inset |
| `source: "HomePage.qml"` | Initial page, loaded as soon as the Loader is complete |
| `asynchronous: asyncCheck.checked` | Checkbox toggles background loading; with `true` you can see `Loader.Loading` before `Loader.Ready` |
| `onLoaded: console.log("[Loader] loaded:", source)` | Logs the lifecycle event |
| `onStatusChanged: if (status === Loader.Error) …` | Error handling: shows which file failed to load |
| `visible: contentLoader.status === Loader.Null` | Empty-state label shown only when the Loader is unloaded |
| `contentLoader.item ? "alive" : "null"` | Shows whether an item currently exists |
| `active: contentLoader.active` read-out | Displays the Loader's `active` state |
| `property int clicks: 0` + `Component.onCompleted/onDestruction` (HomePage) | Local state and lifecycle logs; shows state loss and destruction |
| `page.notifications` / `volumeSlider` (SettingsPage) | Form state that resets on every reload |
| `Timer { interval: 1000; repeat: true; running: true }` (HeavyPage) | Belongs to the page; stops when the Loader destroys the page |
| `QML_FILES Main.qml HomePage.qml SettingsPage.qml HeavyPage.qml` (CMakeLists) | Embeds all pages in the QML module so relative `source` URLs resolve |
| `anchors.fill: parent` in each page | Page root fills the Loader's rectangle |

---

## 7. Common mistakes

- ❌ **Forgetting to list the page file in `QML_FILES`.** `qml Main.qml` may work from the folder, but the CMake-built executable embeds only the listed files and fails to find `"SettingsPage.qml"`.
- ❌ **Expecting state to survive a swap.** Changing `source` destroys the previous item; lift persistent state to the parent/model or use `StackLayout`/`StackView`.
- ❌ **Accessing `loader.item.someProperty` before the page is loaded.** `item` is `null` until `Ready`; use `onLoaded` or check `loader.status === Loader.Ready`.
- ❌ **Setting both `source` and `sourceComponent`.** They are mutually exclusive; assigning one clears the other (and can break a binding you forgot about).
- ❌ **Mixing an imperative `source = …` with a declarative binding on `source`.** The assignment overwrites the binding. Keep one source of truth (e.g. bind `source` to a property when possible, or set it only from handlers).
- ❌ **Forgetting `asynchronous: true` for heavy pages.** A synchronous load blocks the UI thread while the page is created; async avoids a frozen first frame.
- ❌ **Not handling `Loader.Error`.** A missing/broken page leaves the viewport empty; show an error message or retry.
- ❌ **Using `Loader` as a navigation stack.** There is no Back history — you only have one page at a time. Use `StackView` for back-stack flows.
- ❌ **Leaving `active: false` and expecting the page to stay alive.** `active: false` unloads the item just like `source: ""`.
- ❌ **Using `Loader` to load a `Window`.** A Loader creates an `Item`; create top-level windows with a `Window` / `Component.createObject()` (see [05 — Multiple Windows](../05.Multiple_Windows/README.md)).
- ❌ **Relying on `qml Main.qml` semantics for module paths.** In the CMake app the URL resolves inside the QML module; in the `qml` tool it resolves on the filesystem — keep page files next to `Main.qml` in both cases.
- ❌ **Using a Loader per page in a `SwipeView` or `StackLayout` without thinking.** Hidden pages still exist as Loader items; if you need unloading, set `active` explicitly.

---

## 8. Exercise

1. Add `AboutPage.qml`, register it in `QML_FILES`, add an "About" button, and verify the page appears and logs creation/destruction.
2. Use `contentLoader.setSource("HomePage.qml", { clicks: 10 })` from a toolbar button and change `HomePage.qml` so its initial `clicks` value comes from the property (remove `= 0` or override it) — check that the counter starts at 10.
3. While "asynchronous" is checked, display `Math.round(contentLoader.progress * 100) + "%"` in the read-out (add a page with a `Timer` or a short `Component.onCompleted` delay to see `Loading`).
4. Try loading a non-existent file and add a visible error label bound to `contentLoader.status === Loader.Error`.
5. Replace the Unload button's `source = ""` with `active = false` / `active = true` and compare the read-out (`status`, `item`, `active`).
6. **Stretch:** lift `clicks` into the root window (`property int savedClicks: 0`), pass it into `HomePage` via `setSource("HomePage.qml", { clicks: root.savedClicks })`, and save it back in `onDestruction` (or before swapping). You now have **lazy loading with persistent state** — explain why this is more work than `StackLayout`.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between `source` and `sourceComponent`?** | `source` is a URL to a QML file; `sourceComponent` is an existing `Component` object. They are mutually exclusive. |
| **How do I unload a Loader?** | Set `source = ""` (or `sourceComponent = null`) or `active = false`. Both destroy the current item. |
| **How do I keep state?** | Don't keep it in the loaded page — put it in the parent or a shared model, or use `StackLayout`/`StackView` so the page is not destroyed. |
| **What does `Loader.status` return?** | `Loader.Null` (nothing loaded), `Loader.Ready`, `Loader.Loading`, or `Loader.Error`. |
| **How do I pass initial properties?** | `loader.setSource("HomePage.qml", { clicks: 10 })` — the keys become properties on the created item. |
| **When is `item` available?** | In `onLoaded`, or once `status === Loader.Ready`; otherwise it is `null`. |
| **What is `asynchronous` for?** | Creates the item in the background so a heavy page does not freeze the UI; status goes through `Loader.Loading`. |
| **Does `Loader` have history/Back?** | No. Use `StackView` or implement history yourself. |
| **Can `Loader` load a `Window`?** | No — it loads Items. For a top-level window use `Window` or `Component.createObject()`. |
| **Can a Loader be inside another Loader?** | Yes, nested Loaders are allowed — each owns its own item; unload the outer one to destroy the whole subtree. |
| **Can I create the item directly without a Loader?** | Yes, `loader.item` is the ordinary child item; you can also use `Component.createObject()`, but `Loader` handles geometry/lifecycle for visual items nicely. |

---

**Previous:** [03 — TabBar + StackLayout](../03.TabBar_StackLayout/README.md)  
**Next:** [05 — Multiple Windows](../05.Multiple_Windows/README.md)
