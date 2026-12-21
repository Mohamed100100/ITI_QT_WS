# 06 — Navigation Controller

> **Goal:** decouple pages from each other with a route-name controller that owns the stack, history and route table.

**The one-sentence version:**

> A navigation controller keeps a route table (name → Component), drives a `StackView`, and exposes `navigate()`, `replace()`, `back()` and `reset()`, so pages ask for a route name instead of hard-coding another page's file or component.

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

As an app grows, calling `stack.push(detailsComponent, …)` from every page couples pages to each other: rename a file, move a page into a module, or add an auth check, and you have to hunt through every `push()`. A small **navigation controller** fixes this by putting navigation behind **route names**.

The controller (`NavigationController.qml`, a `QtObject`) owns four things:

1. **`routes`** — a table mapping a route name (`"home"`, `"details"`, `"settings"`) to a `Component`.
2. **`stackView`** — the `StackView` it drives.
3. **`history`** — the route names currently on the stack, in order.
4. **`currentRoute`** — the route name on top, handy for toolbars and bindings.

It exposes four navigation operations:

```qml
nav.register("details", detailsComponent)              // once, at startup
nav.navigate("details", { itemId: 42 })                 // push (grows history)
nav.replace("settings")                                 // swap top (no history growth)
nav.back()                                              // pop one page
nav.reset("home")                                       // clear everything, start at "home"
```

Pages now navigate only by name:

```qml
Button { text: "Open item #42"; onClicked: nav.navigate("details", { itemId: 42 }) }
Button { text: "Back"; onClicked: nav.back() }
```

```text
Before (coupled)                         After (controller)

HomePage.qml ──push──▶ detailsComponent  HomePage.qml ──navigate("details")──▶ NavigationController
DetailsPage.qml ─push─▶ settingsComponent DetailsPage.qml ─navigate("settings")─▶   ├─ routes["details"]  → detailsComponent
SettingsPage.qml ─push─▶ homeComponent    SettingsPage.qml ─reset("home")────────▶   ├─ routes["settings"] → settingsComponent
(every page knows every other page)                                                  └─ StackView (owned)
```

**When to use a controller:** multiple pages/files, more than a trivial demo, navigation rules (login required, unsaved-changes guard), analytics/transitions per route, deep links, or when you want pages to be testable and movable independently.

**When direct `StackView` is enough:** a tiny example with one or two inline `Component` pages and no cross-page coupling — don't over-engineer.

### Where should the controller live? QML or C++?

| Placement | Good for | Notes |
|---|---|---|
| **QML `QtObject`** (this example) | Pure UI routing, small/medium apps, prototypes | Zero C++ boilerplate; routes are `Component`s; easy to read in the same language as the UI |
| **QML singleton** (`pragma Singleton` + `qmldir`, or CMake `QT_QML_SINGLETON_TYPE`) | App-wide nav shared by every page | One instance, no need to pass `nav` around |
| **C++ `QObject` / `QML_ELEMENT` / `QML_SINGLETON`** | Routing tied to app state: auth, backend, deep links, startup restore, analytics | Expose `Q_PROPERTY`/`Q_INVOKABLE`/signals; the `StackView` can still live in QML and be assigned to the controller via a property |

Either way, keep **one owner of the stack**: pages should never call `stackView.push()`/`pop()` directly if the controller tracks history.

### Extending the controller

A production controller usually adds:

- **Guards / redirects** — e.g. block `"settings"` when not logged in, redirect to `"login"`.
- **Defaults / 404 route** — fall back to a `"not-found"` page instead of failing.
- **Typed route names** — JS constants or a C++ enum/`QString` constants instead of repeating `"home"` everywhere.
- **Route metadata** — title, transitions, whether a route is a root tab.
- **State restoration / deep links** — parse a URL or app state and call `reset()`/`navigate()` to rebuild the stack.
- **Back handling** — toolbar Back, Android hardware back, and Esc all call `nav.back()`; a guard can ask pages "can I leave?" via a signal before popping.
- **Central logging / analytics** — the `navigated(route)` signal is the natural hook.

> **Warning about plain-object route maps:** `property var routes: ({})` inherits `Object.prototype`, so `routes["toString"]` is truthy even if you never registered it. Guard with `Object.prototype.hasOwnProperty.call(nav.routes, route)` or use a null-prototype object / `Map` in real apps. The example keeps the simple map for readability and guards with `!nav.routes[route]`, which is enough for its three fixed route names.

---

## 2. Key properties and API

### `NavigationController` (the `QtObject` in `NavigationController.qml`)

| Member | Type | What it does |
|---|---|---|
| `stackView` | `StackView` | The stack view this controller drives. Assign it from `Main.qml` (`stackView: stack`) |
| `routes` | `var` (object map) | Route table: route name → `Component`. Filled once via `register()` |
| `history` | `var` (array) | Route names in stack order, oldest first (parallel to the `StackView`) |
| `currentRoute` | `string` | Route name currently on top; `""` before the first navigation |
| `navigated(route)` | signal | Emitted after any successful navigate / replace / back / reset |
| `navigationFailed(route)` | signal | Emitted when the stack is missing or the route name is unknown |
| `register(route, component)` | method | Stores `component` under `route`; call once per page at startup |
| `navigate(route, params)` | method → `bool` | Pushes the route with optional initial properties; updates history/currentRoute |
| `replace(route, params)` | method → `bool` | Replaces the top page without adding a history entry |
| `back()` | method → `bool` | Pops one page and one history entry; returns `false` at depth 1 |
| `reset(route, params)` | method → `bool` | Clears the stack and pushes the route as the new root; `history = [route]` |

### Controller API vs raw `StackView`

| Need | Raw `StackView` | With controller |
|---|---|---|
| Show a page | `stack.push(component, { id: 42 })` | `nav.navigate("details", { id: 42 })` |
| Go back | `stack.pop()` + guard `depth > 1` | `nav.back()` (guard inside) |
| Replace top | `stack.replace(component)` | `nav.replace("settings")` |
| Reset | `stack.pop(null)` / `clear()` + push | `nav.reset("home")` |
| Know current page | `stack.currentItem` (an Item) | `nav.currentRoute` (a name) |
| Unknown page | Pass a wrong `undefined` component | `navigationFailed("typo")` signal |
| Change a page file | Edit every `push()` call | Edit one `register()` line |

### Rules of a healthy controller

1. **Register before navigating** — in `Component.onCompleted`, register all routes, then call `reset(...)`/`navigate(...)` for the initial route.
2. **One owner of the stack** — pages call `nav.*`, never `stack.push()` directly.
3. **Validate `params`** — keys must match properties declared on the route's root page; do not pass live UI items through params, pass plain data.
4. **Keep history and stack in sync** — every `push`/`pop`/`replace` in the controller updates both.
5. **Return a boolean and emit a signal** — callers can react; the toolbar/status bar can bind to `currentRoute` and listen to `navigationFailed`.

---

## 3. Signals, methods and handlers

| Signal / handler | When it fires / what it does |
|---|---|
| `navigated(route)` → `onNavigated` | A navigation operation succeeded. In the example, updates the status bar with route + stack depth |
| `navigationFailed(route)` → `onNavigationFailed` | `navigate`/`replace`/`reset` was called with an unknown route, or `stackView` was not set |
| `back()` returns `false` | Already at the root (`stack.depth <= 1`) or no stack view; no signals are emitted |
| `register()` | No signal; mutates the `routes` map in place (there is no `routesChanged` notification, which is fine because registration happens before navigation) |
| `currentRoute` changes | Property-changed signal fires when the controller assigns it; bind toolbar labels to it |

`navigate`/`replace`/`reset` also emit `stackView`'s normal signals (`pushed`, `replaced`, `currentItemChanged`, …). You can listen to those on the `StackView` for transitions, but the controller's own signals are simpler for app-level status.

---

## 4. How the example is built

The example splits navigation into a reusable controller file and the window that uses it:

```text
NavigationController.qml (QtObject, id: nav)
├── properties: stackView, routes ({ }), history ([ ]), currentRoute ("")
├── signals: navigated(route), navigationFailed(route)
└── functions:
    ├── register(route, component)
    ├── navigate(route, params)  → bool   (guards: stackView? route?)
    ├── replace(route, params)   → bool
    ├── back()                   → bool   (false when depth <= 1)
    └── reset(route, params)     → bool   (clear() + push(), history = [route])

Main.qml (Window)
├── NavigationController { id: nav; stackView: stack }
├── Connections { target: nav; onNavigated / onNavigationFailed → root.status }
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card
    │   └── ColumnLayout
    │       ├── Toolbar RowLayout
    │       │   ├── Button "‹ Back"            → nav.back(), enabled: stack.depth > 1
    │       │   ├── Button "Reset to Home"     → nav.reset("home")
    │       │   ├── Button "Try unknown route" → nav.navigate("does-not-exist")
    │       │   ├── spacer
    │       │   └── Label "route: '<currentRoute>' · depth: n"
    │       ├── Divider
    │       └── StackView { id: stack }        (no initialItem; controller drives it)
    ├── Status bar Rectangle → root.status
    └── Component.onCompleted: register home/details/settings + nav.reset("home")

Route Components (registered in Component.onCompleted):
    homeComponent     "home"     → buttons navigate to "details" (#42) and "settings"
    detailsComponent  "details"  → receives itemId / itemName; drill down / settings / back
    settingsComponent "settings" → Switch + "Save and reset → home" + back
```

**What happens at startup:** the `NavigationController` is created with `stackView: stack`; `Component.onCompleted` registers the three components and calls `nav.reset("home")`, which calls `stack.clear()`, pushes `homeComponent`, sets `history = ["home"]`, `currentRoute = "home"`, and emits `navigated("home")` → the status bar updates.

**What happens on navigation:**

- `nav.navigate("details", { itemId: 42, itemName: "Mechanical Keyboard" })` → `stack.push(routes["details"], params)` → `history.push("details")` → `currentRoute = "details"` → `navigated("details")`.
- Drilling down pushes another `"details"` — the same route and component can appear multiple times with different `itemId`s (history `["home", "details", "details"]`).
- `nav.back()` pops the stack and the history, then sets `currentRoute` to the new top of `history`.
- `nav.navigate("does-not-exist")` → controller logs a warning, emits `navigationFailed`, returns `false`, and the stack/status stay unchanged (the status bar shows the failure message).
- `nav.reset("home")` clears everything and starts a fresh single-page stack.

Pages never mention each other's ids or files — only route names and parameters. The `pragma ComponentBehavior: Bound` line at the top of `Main.qml` binds the nested route `Component`s to the outer `nav`/`root` ids and keeps qmllint clean.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `NavigationController.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 06.Navigation_Controller / example /
// NavigationController.qml
// ----------------------------------------------------------------------------
// A small, reusable QML navigation controller.
//
// Instead of pages pushing each other's files/components directly, every page
// asks the controller for a ROUTE NAME. The controller owns:
//   • the route table   (route name -> Component)
//   • the StackView      (the container that actually shows the pages)
//   • the history array  (which route is where on the stack)
//   • the currentRoute   (convenient for toolbars and bindings)
//
// Pages therefore never import or reference one another — you can rename,
// move or swap a page by changing one register() call in Main.qml.
// ============================================================================

import QtQuick
import QtQuick.Controls

QtObject {
    id: nav

    // The StackView this controller drives. Assign it from Main.qml.
    property StackView stackView: null

    // Route table: route name (string) -> Component.
    property var routes: ({})

    // Route names in stack order, oldest first (parallel to the StackView).
    property var history: []

    // Route name currently on top of the stack ("" before the first navigate).
    property string currentRoute: ""

    // Emitted after any successful navigation / go-back / reset.
    signal navigated(string route)

    // Emitted when a route name is unknown or the stack is missing.
    signal navigationFailed(string route)

    // Register a component under a route name. Call once per page at startup.
    function register(route, component) {
        nav.routes[route] = component
    }

    // Push a route on top of the stack. Returns true on success.
    function navigate(route, params) {
        if (!nav.stackView) {
            console.warn("NavigationController: stackView is not set")
            nav.navigationFailed(route)
            return false
        }
        if (!nav.routes[route]) {
            console.warn("NavigationController: unknown route '" + route + "'")
            nav.navigationFailed(route)
            return false
        }

        const args = params || {}
        nav.stackView.push(nav.routes[route], args)
        nav.history.push(route)
        nav.currentRoute = route
        nav.navigated(route)
        return true
    }

    // Swap the top route for another one (no history entry added).
    function replace(route, params) {
        if (!nav.stackView || !nav.routes[route]) {
            if (!nav.routes[route])
                console.warn("NavigationController: unknown route '" + route + "'")
            nav.navigationFailed(route)
            return false
        }

        nav.stackView.replace(nav.routes[route], params || {})
        if (nav.history.length > 0)
            nav.history[nav.history.length - 1] = route
        else
            nav.history.push(route)
        nav.currentRoute = route
        nav.navigated(route)
        return true
    }

    // Go one page back. Returns false when already at the root.
    function back() {
        if (!nav.stackView || nav.stackView.depth <= 1)
            return false

        nav.stackView.pop()
        nav.history.pop()
        nav.currentRoute = nav.history.length > 0
                ? nav.history[nav.history.length - 1]
                : ""
        nav.navigated(nav.currentRoute)
        return true
    }

    // Throw away the whole stack and start again at a given route.
    function reset(route, params) {
        if (!nav.stackView || !nav.routes[route]) {
            if (!nav.routes[route])
                console.warn("NavigationController: unknown route '" + route + "'")
            nav.navigationFailed(route)
            return false
        }

        // clear() is immediate (no transitions), so pushing right after is safe.
        nav.stackView.clear()
        nav.stackView.push(nav.routes[route], params || {})
        nav.history = [route]
        nav.currentRoute = route
        nav.navigated(route)
        return true
    }
}
```

### `Main.qml`

```qml
// ============================================================================
// 10.Navigation_Between_Pages / 06.Navigation_Controller / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation architecture — a central NavigationController.
// Goal  : show how pages can navigate by ROUTE NAME instead of hardcoding each
//         other's files or components:
//           • NavigationController.qml owns the route table and the StackView
//           • Main.qml registers every page once: nav.register("details", ...)
//           • pages call nav.navigate("details", { itemId: 42 }), nav.back()
//             and nav.reset("home") — they never mention another page's id
//           • the controller guards against unknown route names
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
pragma ComponentBehavior: Bound

import QtQuick

// QtQuick.Controls: StackView, Page, Button, Switch, Label.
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
    title: qsTr("10.06 — Navigation Controller")

    color: "#12141c"

    // Last controller message, shown in the footer.
    property string status: "Starting up…"

    // ------------------------------------------------------------------------
    // THE NAVIGATION CONTROLLER — one instance for the whole app.
    // ------------------------------------------------------------------------
    NavigationController {
        id: nav
        stackView: stack
    }

    // React to controller events (toolbar / status updates).
    Connections {
        target: nav

        function onNavigated(route) {
            root.status = "Navigated to route '" + route + "'  ·  depth "
                    + stack.depth
        }

        function onNavigationFailed(route) {
            root.status = "Navigation blocked: unknown route '" + route + "'"
        }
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
            text: "Navigation controller — pages navigate by route name"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Instead of pushing each other directly, pages ask a central controller to navigate to a named route. The controller resolves the route to a component, owns the StackView and its history, and rejects unknown names. Pages stay decoupled and easy to rename."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — toolbar + controlled StackView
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

                // Toolbar: asks the controller, never touches the StackView
                // directly except for reading depth.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Back"
                        enabled: stack.depth > 1
                        onClicked: nav.back()
                    }

                    Button {
                        text: "Reset to Home"
                        onClicked: nav.reset("home")
                    }

                    // Demonstrates the controller's unknown-route guard.
                    Button {
                        text: "Try unknown route"
                        onClicked: nav.navigate("does-not-exist")
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "route: '" + nav.currentRoute + "'  ·  depth: " + stack.depth
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // The StackView stays dumb: only the controller pushes/pops.
                StackView {
                    id: stack
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS BAR
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            radius: 10
            color: "#202433"
            border.color: "#2f3547"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 16
                verticalAlignment: Text.AlignVCenter
                text: root.status
                color: "#c0caf5"
                font.pixelSize: 14
                elide: Text.ElideRight
            }
        }
    }

    // ========================================================================
    // ROUTE TABLE — register every page once, then start at "home".
    // ========================================================================
    Component.onCompleted: {
        nav.register("home", homeComponent)
        nav.register("details", detailsComponent)
        nav.register("settings", settingsComponent)
        nav.reset("home")
    }

    // ========================================================================
    // ROUTE: "home"
    // ========================================================================
    Component {
        id: homeComponent

        Page {
            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Route: home"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "This page knows only route names: it calls nav.navigate(\"details\", …) and nav.navigate(\"settings\"). It never references another page's id, component or file."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Open item #42 → details"
                        onClicked: nav.navigate("details", {
                            itemId: 42,
                            itemName: "Mechanical Keyboard"
                        })
                    }

                    Button {
                        text: "Open settings"
                        onClicked: nav.navigate("settings")
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Behind the scenes navigate() pushes routes[\"details\"] onto the StackView, appends \"details\" to history and sets currentRoute. The toolbar and status bar update automatically."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // ROUTE: "details" — receives params passed to nav.navigate()
    // ========================================================================
    Component {
        id: detailsComponent

        Page {
            id: detailsPage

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
                    text: "Route: details — " + detailsPage.itemName
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "Parameters arrived as page properties: itemId = " + detailsPage.itemId
                          + ", itemName = \"" + detailsPage.itemName + "\""
                    color: "#7aa2f7"
                    font.pixelSize: 15
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "Notice that this page never names Home or Settings either — it simply navigates to route names."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Drill down → details"
                        onClicked: nav.navigate("details", {
                            itemId: detailsPage.itemId + 1,
                            itemName: "Nested item #" + (detailsPage.itemId + 1)
                        })
                    }

                    Button {
                        text: "Go to settings →"
                        onClicked: nav.navigate("settings")
                    }

                    Button {
                        text: "‹ Back"
                        onClicked: nav.back()
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }
    }

    // ========================================================================
    // ROUTE: "settings"
    // ========================================================================
    Component {
        id: settingsComponent

        Page {
            background: Rectangle {
                color: "#181b26"
                radius: 12
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 14

                Label {
                    text: "Route: settings"
                    color: "white"
                    font.pixelSize: 22
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "This page can go back with nav.back(), or throw away the stack and start fresh at the home route with nav.reset(\"home\")."
                    color: "#9aa5ce"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }

                Switch {
                    text: "Dark theme (demo setting)"
                    checked: true
                    palette.windowText: "white"
                    palette.text: "white"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Save and reset → home"
                        onClicked: nav.reset("home")
                    }

                    Button {
                        text: "‹ Back"
                        enabled: stack.depth > 1
                        onClicked: nav.back()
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
| `QtObject { id: nav }` | Lightweight non-visual object that holds the controller state and functions |
| `property StackView stackView: null` | Reference to the view; assigned in `Main.qml` with `stackView: stack` |
| `property var routes: ({})` | Route table (name → Component). Must be a JS object (`({})`), not an empty block |
| `property var history: []` | Route names parallel to the stack; `history[history.length - 1]` is the current route |
| `property string currentRoute: ""` | Bound in the toolbar label; updates automatically when assigned |
| `signal navigated(string route)` / `signal navigationFailed(string route)` | Controller events consumed by `Connections` in `Main.qml` |
| `nav.routes[route] = component` | Stores a route inside `register()` |
| `if (!nav.stackView) { console.warn(…); nav.navigationFailed(route); return false }` | Guard: controller used before being wired to a stack |
| `if (!nav.routes[route]) { …; return false }` | Guard: unknown route name |
| `const args = params || {}` | Lets callers omit `params` |
| `nav.stackView.push(nav.routes[route], args)` | Resolves the route name to a `Component` and pushes it with initial properties |
| `nav.history.push(route)` / `nav.history.pop()` | Keeps the route-name history in sync with the stack |
| `nav.history[nav.history.length - 1] = route` (replace) | Replaces the top history entry without adding a new one |
| `if (!nav.stackView \|\| nav.stackView.depth <= 1) return false` (back) | No-op at the root; the caller doesn't need to guard |
| `nav.stackView.clear()` then `push(...)` (reset) | `clear()` is immediate, so pushing right after does not race a transition |
| `nav.history = [route]` (reset) | Replaces the array (triggers change notification if anyone binds to `history`) |
| `NavigationController { id: nav; stackView: stack }` | Wires the controller to the `StackView` declared below it |
| `Connections { target: nav; function onNavigated(route) …; function onNavigationFailed(route) … }` | Updates `root.status` from controller signals |
| `Component.onCompleted: nav.register("home", homeComponent); …; nav.reset("home")` | Registers the route table and starts at `"home"` |
| `StackView { id: stack }` with no `initialItem` | Purely driven by the controller |
| `property int itemId: 0` / `property string itemName: "…"` on `detailsPage` | API for the params map passed to `nav.navigate("details", { … })` |
| `nav.navigate("details", { itemId: detailsPage.itemId + 1, … })` | Drill-down through route names only |
| `nav.navigate("does-not-exist")` | Demonstrates the unknown-route guard and `navigationFailed` |
| `pragma ComponentBehavior: Bound` | Allows nested `Component`s to reference the outer `nav`/`root` ids without qmllint warnings |
| `enabled: stack.depth > 1` | Toolbar Back disabled at the root (the controller also guards in `back()`) |

---

## 7. Common mistakes

- ❌ **Mixing direct `stack.push()`/`pop()` with `nav.navigate()`/`back()`.** The controller's `history`/`currentRoute` drift out of sync with the stack. Either route all navigation through the controller or none.
- ❌ **Forgetting `register()` before `reset()`/`navigate()`.** The guard rejects the unknown route and nothing appears; register everything in `Component.onCompleted` first.
- ❌ **Using `history = [route]` only in your head.** The stack holds items, not route names; keep the parallel `history` array updated on every push/pop/replace.
- ❌ **Using `stackView.pop(null)` in `back()`.** `pop(null)` unwinds to the root but pops only one history entry (or none) — history would lie. Use `pop()` once and pop one history entry (or recalculate history from a restart route).
- ❌ **Not replacing the array when the UI binds to `history`.** `history.push()` mutates in place and does not emit `property var history` change notifications, so a binding like `text: nav.history.join(" → ")` may not update. Reassign (`nav.history = nav.history.concat([route])`) or expose a `historyText`/`historyChanged` signal.
- ❌ **Assuming `routes["toString"]` is undefined.** Plain JS objects inherit `Object.prototype`; use `Object.hasOwn`/`hasOwnProperty` or a null-prototype map/`Map` for untrusted route names.
- ❌ **Repeating magic route strings across files.** Define constants (JS `readonly property string`, a QML singleton, or C++ constants/enum) so typos are caught in one place.
- ❌ **Passing UI items or models through `params`.** Pass plain data (`int`, `string`, arrays of primitives); the page should read shared app state from a model/backend, not reach into another page.
- ❌ **Creating more than one controller instance.** Every controller has its own `history`/`currentRoute`; use one instance (or a QML/C++ singleton) per navigation stack.
- ❌ **Forgetting to wire `stackView: stack` or creating the controller before the stack exists.** The binding `stackView: stack` in `Main.qml` is resolved by id; if assigned imperatively in JS, make sure `stack` exists first.
- ❌ **Not guarding unknown/forbidden routes.** A typo should leave the stack unchanged and notify (as `navigationFailed` does); add auth guards in the controller, not in each page.
- ❌ **Treating the controller as business logic.** Keep routing in it; put data loading/business rules in models/backend. The controller can call them for guards, but pages shouldn't own navigation rules.
- ❌ **Forgetting to update `currentRoute` after `replace()`/`back()`.** The toolbar would show a stale route; every operation in the controller assigns `currentRoute` and emits `navigated`.

---

## 8. Exercise

1. Add a `"profile"` route (a Component with a label/button) and register it; navigate to it from the Settings page and show its name in the toolbar.
2. Add an auth guard to `NavigationController`: a `property bool loggedIn: true` and, in `navigate()`, reject `"settings"` when `loggedIn` is `false` (emit `navigationFailed` with a reason or a new `navigationBlocked(route, reason)` signal) and show a message in `Main.qml`.
3. Add a convenience `goHome()` alias for `reset("home")`.
4. Bind a footer label to `nav.history.join(" → ")`. You will notice it may not update after `navigate`/`back` because the array is mutated in place — change those mutations to reassign `nav.history = …` and confirm the binding updates.
5. Add a default/not-found fallback instead of failing: if `routes[route]` is missing, redirect to a `"not-found"` route (and register it) unless already there.
6. **Stretch:** add a transition rule — push pages slide in from the right, back pops slide out to the right — by overriding the `StackView` transitions or exposing transition flags from the controller. Then make the controller a QML singleton (`pragma Singleton` + `qmldir` via CMake's `QT_QML_SINGLETON_TYPE`) and remove the local `NavigationController {}` instance.
7. **Stretch 2:** sketch the same API in C++ (`class NavigationController : public QObject` with `Q_PROPERTY`/`Q_INVOKABLE`/signals) and explain which parts of the controller need C++ (auth/backend/deep links) and which can stay in QML.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Why use a controller instead of calling `push()` directly?** | Pages stay decoupled from each other's files/components, history and current route have one owner, and guards/analytics/deep links get one place to live. |
| **Do I need a controller for a small app?** | No — direct `StackView` is fine for a toy or two inline pages. Add the controller when pages multiply or navigation rules appear. |
| **Where should the controller live?** | QML `QtObject` (or QML singleton) for pure UI routing; C++ `QObject`/`QML_SINGLETON` when routing needs auth, backend state, deep links, or startup restore. |
| **How are parameters passed?** | `nav.navigate("details", { itemId: 42 })` → `stackView.push(routes["details"], params)` → the keys are applied as properties on the page. |
| **Does the controller replace `StackView`?** | No — it wraps and drives a `StackView` (the same pattern can drive tabs or a `Loader`). |
| **How does `back()` know where to go?** | It uses the `history` array (`history.pop()`, then `currentRoute = history[history.length - 1]`), in parallel with `stackView.pop()`. |
| **Why keep `history` if `StackView` has `depth`?** | `StackView` tells you *how many* pages and *which item*, not the route names; the controller stores names for toolbars, guards and state restore. (Alternative: store the route on each page via params.) |
| **What happens on an unknown route?** | `console.warn`, `navigationFailed(route)` is emitted, the function returns `false`, and the stack/status stay unchanged. |
| **Can the controller drive other containers?** | Yes — the idea is container-agnostic: route → index/URL/item. This example uses `StackView` because it has real history. |
| **Why `pragma ComponentBehavior: Bound` in `Main.qml`?** | The nested route `Component`s reference outer ids (`nav`, `root`); without the pragma qmllint warns about unqualified access and scoping is less clear. |
| **Why `stackView.clear()` in `reset()` instead of `pop(null)`?** | `clear()` is immediate (no transition), so the following `push()` is safe; `pop(null)` animates and a push during that transition can be ignored or interact badly. |

---

**Previous:** [05 — Multiple Windows](../05.Multiple_Windows/README.md)  
**Next:** [Chapter 10 — Navigation Between Pages](../README.md)
