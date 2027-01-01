# 10 — Navigation Between Pages

> **Goal:** learn every standard way to move between pages in Qt 6 / QML — `StackView` for push/pop history, `SwipeView` for paging, `TabBar` + `StackLayout` for persistent tabs, `Loader` for lazy swap-in-place views, separate `Window`s for multi-window desktop tools — and how to put them behind a clean route-based navigation controller.

This is chapter **10**, right after [09 — Qt Quick Controls](../09.QuickControls/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> **Navigation in QML is about choosing the right container for the flow — a stack when the user must go back, a pager when they swipe, tabs when sections keep state, a loader when memory matters, and separate windows for desktop tools — and then keeping page coupling out of it with route names.**

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 01 | **StackView** | [`01.StackView`](01.StackView/README.md) | Push/pop/replace history, `Page` chrome, passing parameters, recursive drill-down, wizards, `pop(null)` |
| 02 | **SwipeView** | [`02.SwipeView`](02.SwipeView/README.md) | Horizontal paging, `currentIndex`/`count`, `PageIndicator`, two-way sync, `interactive: false` |
| 03 | **TabBar + StackLayout** | [`03.TabBar_StackLayout`](03.TabBar_StackLayout/README.md) | Persistent tabs with state kept, `StackLayout.currentIndex`, scroll/list state, form inputs surviving tab switches |
| 04 | **Loader** | [`04.Loader`](04.Loader/README.md) | Lazy loading from QML files, `source`/`sourceComponent`, unloading, `status`, async loading, page lifecycle |
| 05 | **Multiple Windows** | [`05.Multiple_Windows`](05.Multiple_Windows/README.md) | Declarative child windows, dynamic `Component.createObject()` windows, modality, sharing data across windows |
| 06 | **Navigation Controller** | [`06.Navigation_Controller`](06.Navigation_Controller/README.md) | Route registry, `navigate`/`replace`/`back`/`reset`, history, guards, decoupled pages, QML vs C++ architecture |

> **Note on the extra topic:** the five navigation *containers* are topics 01–05. Topic **06** is the architectural layer that most real apps add on top of one of them (usually `StackView`) so pages navigate by **route name** instead of hard-coding each other's files and components.

---

## 1. What navigation means in Qt Quick

In this chapter, **navigation** means changing what the user sees in response to an action:

- pressing **Back** and expecting the previous screen (history) — `StackView`
- **swiping** between onboarding slides or gallery pages — `SwipeView` + `PageIndicator`
- clicking a **tab** in a persistent top/bottom navigation bar — `TabBar` + `StackLayout`
- loading a **heavy/rare view** on demand and freeing it afterwards — `Loader`
- opening an **inspector, tool palette or dialog** as its own OS window — `Window`

All of these live in the same Qt 6 QML world:

| Type | Module | Role |
|---|---|---|
| `StackView`, `SwipeView`, `TabBar`, `TabButton`, `Page`, `TabBar` | `QtQuick.Controls` | Navigation containers, tabs, and page chrome |
| `StackLayout` | `QtQuick.Layouts` | Shows one child at a time while keeping all children alive |
| `Loader` | `QtQuick` | Loads one item from a URL or `Component`, destroys it on swap |
| `Window` | `QtQuick` | A top-level OS window |
| `SplitView`, `Drawer`, `SwipeView`, `PageIndicator` | `QtQuick.Controls` | Related navigation/responsive helpers (covered elsewhere or as side notes) |

### A page is just an `Item` (usually a `Page`)

None of these containers requires a special "page" class. A page is usually:

- a `Rectangle`/`Item` with content (as in the examples), or
- a [`Page`](https://doc.qt.io/qt-6/qml-qtquick-controls-page.html) when you want `header`, `footer`, `title`, and `background` slots, or
- a separate `.qml` file (e.g. `SettingsPage.qml`) loaded by URL or via a `Component`.

The container decides **which** page is visible and **when** pages are created/destroyed. Your job is to pick the container whose lifecycle matches the flow.

---

## 2. The five patterns at a glance

| Pattern | How pages change | History stack? | Keeps page state? | Page instantiation | Lifecycle summary | Best for | Avoid when |
|---|---|---|---|---|---|---|---|
| **`StackView`** | `push()` / `pop()` / `replace()` | **Yes** (depth grows/shrinks) | **While on stack** (below the top); popped pages are destroyed | On push (fresh instance for a `Component`/URL) | Pages below the top stay alive; top page is visible; popping destroys the page; `pop(null)` unwinds to root | Drill-down flows, wizards, settings sub-pages, "Android-style" Back | Switching between fixed, equal sections (use tabs); swiping slides |
| **`SwipeView`** (+ `PageIndicator`) | Swipe gesture or `currentIndex = n` | **No** (index-based only; Back = `index - 1`) | **Yes** — all children stay alive | All pages up front (direct children) | Every page is created eagerly; moving between them only changes visibility/position; state is preserved | Onboarding slides, tutorials, image carousels, a small fixed set of swipeable screens | Many/heavy pages; when you need a real Back stack; semantic tabs |
| **`TabBar` + `StackLayout`** | Tab click or `currentIndex` (bind both) | **No** | **Yes** — hidden children are not destroyed | All pages up front (children of `StackLayout`) | Every page is created eagerly; `StackLayout` hides all but the current child; state (counters, scroll, forms) survives | Persistent top/bottom tabs, dashboard sections, settings categories | Many heavy pages (eager memory cost); flows where Back must return to the previous page; swipe paging |
| **`Loader`** | `source = "Page.qml"` / `sourceComponent = …` / `active` | **No** (unless you code it) | **No** — the old item is destroyed on swap | One page at a time, on demand | Changing `source` destroys the old item and creates the new one; `source: ""` or `active: false` unloads completely; `status` reports Null/Ready/Loading/Error | Heavy or rarely used views, lazy tabs, "swap in place" modes, freeing memory | Flows that need state preserved or a Back history; simple screens that are cheap to keep alive |
| **Separate `Window`s** | `show()` / `hide()` / `close()` / `createObject()` | **No** (the OS window manager manages windows) | Declarative windows **keep state** across `show()`/`close()`; dynamic windows keep state while not destroyed | Declarative: at startup (hidden); dynamic: on `createObject()` | `close()` hides rather than destroys; `destroy()` frees; modal windows block input according to `modality` | Inspectors, tool palettes, dialogs/confirmations, multi-monitor tools | Standard in-window page navigation (use `StackView`/tabs/Loader) |
| **Navigation controller** (layer over one of the above, usually `StackView`) | `nav.navigate("route", params)` / `replace` / `back` / `reset` | **Yes**, if backed by `StackView` (controller keeps `history`) | Inherits from the driven container (`StackView` + `Component` routes → kept while on stack) | Inherits from the container — controller resolves a route name to a `Component`/URL | Same as the underlying container; the controller just resolves names and tracks `history`/`currentRoute` | Multi-page apps with guards, deep links, analytics, testable page decoupling | Tiny examples with two inline pages — direct `StackView` is simpler |

### The shorter version (the four page containers)

| Pattern | History stack? | Keeps page state? | Best for |
|---|---|---|---|
| **`StackView`** | Yes | While on stack | Drill-down & Back navigation |
| **`SwipeView`** | Index-based | Usually yes (all alive) | Swiping / onboarding |
| **`TabBar` + `StackLayout`** | No | Yes | Persistent sections / tabs |
| **`Loader`** | No (unless you code it) | No (unloads on swap) | Heavy / rarely used views |

> **Remember:** the `History?` column means *built-in history*. You can always add history on top of tabs, swipes, or a `Loader` yourself (an array of page states/indices), but if Back is a first-class part of the flow, `StackView` (or a controller over it) is the right foundation.

---

## 3. Which pattern should you pick?

Start from the **user flow**, not from the container:

```text
Does the user need Back to undo the last navigation step?
├── Yes → StackView  (or a navigation controller over StackView)
└── No
    ├── Is it a fixed row/column of top-level sections the user clicks repeatedly?
    │   └── Yes → TabBar + StackLayout  (state kept, tabs semantic/keyboard-friendly)
    ├── Is it a handful of slides/pages the user flips through by swiping?
    │   └── Yes → SwipeView + PageIndicator
    ├── Is it a heavy/rare view you want to load on demand and free when hidden?
    │   └── Yes → Loader  (lift state out if it must survive)
    └── Is it an inspector, tool palette, or blocking dialog in a desktop app?
        └── Yes → separate Window  (declarative, dynamic, or modal)
```

### Decision guide by scenario

| You are building… | Use | Why |
|---|---|---|
| A multi-step checkout / setup wizard | `StackView` | Push each step; Back returns to the previous step; `pop(null)` finishes at the root |
| Categories → items → item details | `StackView` | Natural drill-down history; `push(details, { itemId })` passes the selected id |
| Settings with sub-pages (Settings → Network → Wi-Fi) | `StackView` (possibly inside a tab) | Back unwinds one level; page title/header come from `Page` |
| Onboarding tutorial with 3–5 slides | `SwipeView` + `PageIndicator` | Swipe is the expected interaction; dots show progress |
| Image gallery / product carousel | `SwipeView` (or `ListView` for large sets) | Horizontal paging built in; all pages stay alive for a small set |
| App with Dashboard / Notes / Profile tabs | `TabBar` + `StackLayout` | Tabs are semantic, keyboard accessible; state survives tab switches |
| Tabs where each tab has its own drill-down | `TabBar` + `StackLayout` containing a `StackView` per tab | Tabs switch sections; each section keeps its own Back stack |
| A heavy report / map / media editor opened occasionally | `Loader` | Created only when requested; destroyed when hidden; frees memory |
| A tab that is expensive and should load lazily | `TabBar` + `StackLayout` with a `Loader` inside that tab, `active: tabBar.currentIndex === n` | Tab structure stays; heavy content loads on first use (state must be lifted or accepted as lost) |
| Inspector / layer list / property editor beside the main canvas | Separate `Window` (declarative or dynamic) | Independent OS window can be moved to another monitor; main window stays interactive (unless modal) |
| "Are you sure?" confirmation | Modal `Window` (`Qt.ApplicationModal`/`Qt.WindowModal`) or a `Dialog`/`Popup` | Blocks input until the user decides |
| Many pages with auth rules, deep links, analytics | Navigation controller (`QtObject` in QML or C++ `QObject`) over `StackView` | Pages navigate by route name; guards and history live in one place |

### Common combinations that work well

| Layout | Structure |
|---|---|
| **App shell with tabs + drill-down** | `TabBar` + `StackLayout` at the top level; each tab page contains its own `StackView` for sub-pages |
| **Master–detail desktop app** | Main `Window` with `StackView`/tabs + a declarative inspector `Window` with `transientParent: main` |
| **Lazy tabs** | `TabBar` + `StackLayout`; wrap each heavy page in a `Loader` whose `active` is bound to `tabBar.currentIndex === index` |
| **Wizard with heavy steps** | `StackView` pushing URL pages; make heavy steps load `asynchronous` or push a `Loader` page that loads content async |
| **Route-driven app** | One `NavigationController` owning a `StackView`; pages call `nav.navigate("name", params)` |

**One owner rule.** Don't let two mechanisms fight over the same container: e.g. don't both bind `StackLayout.currentIndex` to `tabBar.currentIndex` *and* reassign it in `onClicked`. Similarly, if a controller tracks `history`, pages should call the controller, not `stackView.push()` directly. One source of truth per container keeps state and history predictable.

---

## 4. Lifecycle and state: what survives navigation?

This is the question that decides most navigation bugs. Here is when items are **created, hidden, and destroyed**:

| Container | Created | Hidden (not destroyed) | Destroyed | State preserved? |
|---|---|---|---|---|
| `StackView` | `initialItem` at start; each `push()` creates a new page from the `Component`/URL | Pages **below** the current top stay instantiated but hidden | On `pop()` (the popped page) and `replace()` (the replaced page); `pop(null)` destroys everything above the root | Yes for pages still on the stack; **no** for popped pages |
| `SwipeView` | All direct children at component completion | Non-current pages are moved off-screen / hidden (still alive) | When the `SwipeView` itself is destroyed | **Yes** — all pages stay alive |
| `TabBar` + `StackLayout` | All `StackLayout` children at component completion | Every non-current child (`StackLayout` sets visibility) | When the `StackLayout` itself is destroyed | **Yes** — hidden children keep properties, `ListView.contentY`, text fields, etc. |
| `Loader` | When `source`/`sourceComponent` is set and `active: true` | — (only one item exists) | On source change / `source: ""` / `active: false` | **No** — new item starts from defaults every load |
| Declarative `Window` | At startup (even with `visible: false`) | `close()`/`hide()` hides it; object stays alive | When the parent/`destroy()` destroys it | **Yes** — content/state kept |
| Dynamic `Window` (`createObject`) | On `createObject()` | `close()`/`hide()` hides it | `destroy()` or parent destruction | Yes while the object exists; create new = fresh state |
| Navigation controller | With the app (a `QtObject`) | — | With the app | Holds `history`/`currentRoute`; page state follows the underlying container |

### Page lifecycle hooks

Every QML page can react to creation and destruction:

```qml
Rectangle {
    Component.onCompleted: console.log("page created")
    Component.onDestruction: console.log("page destroyed")
}
```

The [`04.Loader`](04.Loader/README.md) example logs both on its three page files; run it and watch `created` / `destroyed` appear in the terminal as you switch pages. In a `StackView`, the same hooks show that pages **below** the top are not destroyed by `push()` — only `pop()`/`replace()` destroys them.

### If state must survive leaving a page

| Approach | How | Notes |
|---|---|---|
| **Keep the page alive** | `StackLayout` tabs, or `SwipeView` children | Simplest; costs memory for all pages |
| **Lift the state up** | Store it in a property on the window/root, a shared `QtObject`, or a `ListModel`/C++ model; bind/load it when a `Loader` re-creates the page | Lets `Loader` free the view while the data survives; pass it back with `setSource(url, props)` or a shared model |
| **Persistent storage** | `Settings` (Qt.labs.settings / QtCore) or your backend | Survives app restarts; overkill for transient UI state |
| **Controller/state object** | A `QtObject` or C++ `QObject` holding app state (current user, draft form, filter) | The page reads/writes the shared state; navigation and data stay separate |

> **Tip:** decide state ownership *before* choosing the container. "This counter should reset when the user leaves" → `Loader` is fine. "The user's draft must still be there when they come back" → `StackLayout` or lift the draft into a model.

---

## 5. Passing data between pages

Every container has a natural way to hand data to a page:

| Pattern | How to pass data | Example |
|---|---|---|
| **`StackView`** | `push(componentOrUrl, { itemId: 42, itemName: "…" })` — the map keys become properties on the pushed page | [`01.StackView`](01.StackView/README.md): `stack.push(detailsComponent, { itemId: 42, … })` |
| **`StackView` URL page** | Same map with a URL: `stack.push("DetailsPage.qml", { itemId: 42 })`; the page declares `property int itemId` | Page in `QML_FILES` |
| **`TabBar` + `StackLayout`** | Pages are siblings created up front: bind a shared model/property, or give each page an `id` and pass values with properties/signals | In [`03`](03.TabBar_StackLayout/README.md) the pages are self-contained; in real apps put shared state on `root` or a model |
| **`SwipeView`** | Pages are direct children: use ids for one-off composition, or a shared model for larger sets | Pass `index`/model data via your own component properties |
| **`Loader`** | `loader.setSource("Page.qml", { clicks: 10 })` for initial properties; or bind properties to a shared model after `onLoaded` | `04.Loader` reads `item` inside `onLoaded` |
| **Separate `Window`** | Declarative: assign/bind properties on the window object (`inspectorWindow.someProp`, `root.inspectorNote`). Dynamic: `createObject(root, { windowNumber: 3 })` | [`05.Multiple_Windows`](05.Multiple_Windows/README.md) shares `root.inspectorNote` via a binding |
| **`NavigationController`** | `nav.navigate("details", { itemId: 42 })` → the controller forwards the params to `stackView.push(routes["details"], params)` | [`06.Navigation_Controller`](06.Navigation_Controller/README.md) |

### Best practices for page parameters

- **Declare the page's protocol.** On a pushed page declare `property int itemId: 0` and `property string itemName: ""` (or use `required property` in components). The `push()` map keys must match those properties; typos silently become dynamic properties instead of failing.
- **Pass plain data, not live UI objects.** Pass an `itemId` or a record, not another page's `Item`/`TextField`. The receiving page can look up the record in a shared model. This keeps pages decoupled and safe across `Loader` reloads or window boundaries.
- **Prefer "pull from state" for shared data.** For current user, settings, cart, etc., pass only the ID and let the page read the shared state object/model. Navigation parameters are like function arguments, not global variables.
- **Returning data (child → parent).** Options: the parent passes a callback signal, the page emits a signal and the parent connects to it (works well for `StackView` `currentItem` or a `Loader` `item` inside `onLoaded`), or both sides write to a shared state object/model. Avoid reaching into `stack.currentItem` internals from unrelated pages.
- **`Loader` initial properties only work at load time.** `setSource(url, props)` applies props to the newly created item. If you need to update it later, wait for `status === Loader.Ready` and set a property on `loader.item` (or better, bind to a shared model).
- **`Window` properties work like any QML properties.** When both windows live in the same engine, bindings across them are live; using a shared state object avoids long chains like `root.parentWindow.someProperty`.

---

## 6. Architecture: route names and a navigation controller

Calling `stack.push(detailsComponent, …)` from every page works for a demo, but scales poorly:

- every page must know every other page's file/component/id;
- renaming or moving a page means editing many files;
- adding a login guard, analytics event, or transition rule means touching every navigation call;
- deep links and state restoration have nowhere central to live.

A **navigation controller** puts a small layer between pages and the container:

```text
Page button ──▶ nav.navigate("details", { itemId: 42 })
                     │
                     ▼
             routes["details"] ──▶ Component / URL
                     │
                     ▼
                 StackView.push(...)   +   history / currentRoute updated
                     │
                     ▼
              signals: navigated(route) / navigationFailed(route)
```

The example controller in [`06.Navigation_Controller`](06.Navigation_Controller/README.md) is a `QtObject` with:

```qml
property StackView stackView: null
property var routes: ({})            // "routeName" -> Component
property var history: []             // route names on the stack
property string currentRoute: ""

function register(route, component)  // once at startup
function navigate(route, params)     // push; returns bool
function replace(route, params)      // swap top; returns bool
function back()                      // pop one; returns bool
function reset(route, params)        // clear + push; returns bool

signal navigated(string route)
signal navigationFailed(string route)
```

Pages then only say:

```qml
nav.navigate("details", { itemId: 42, itemName: "Mechanical Keyboard" })
nav.navigate("settings")
nav.back()
nav.reset("home")
```

### What belongs in a controller

| Responsibility | Notes |
|---|---|
| **Route table** | Map names to `Component`s (or URLs/`Component`s created once). Register in `Component.onCompleted` before the first navigation |
| **History / current route** | Keep in sync with the stack on every `push`/`replace`/`pop` |
| **Guards** | Block or redirect routes (not logged in, unsaved changes, permission checks) — emit `navigationFailed` or a dedicated `navigationBlocked(reason)` signal |
| **Default / not-found route** | Fall back to an error/404 page instead of leaving the stack unchanged if that suits the UX |
| **Analytics / logging** | The `navigated(route)` signal is a single hook for screen tracking, logging, tests |
| **Params contract** | Document each route's expected params; validate ids where needed |
| **Transitions** | Choose per-route or per-direction transitions (push right-to-left, back left-to-right) |
| **Deep links / restore** | Parse an external route string (URL, notification, command-line arg) and rebuild the stack with `reset`/`navigate` |

### QML controller vs C++ controller

| | QML `QtObject` / singleton | C++ `QObject` / `QML_ELEMENT` / `QML_SINGLETON` |
|---|---|---|
| Best for | UI-only routing, prototypes, small/medium apps | Routing tied to auth, backend, deep links, startup restoration, analytics, or shared across QML modules |
| Route definitions | `Component`s registered in QML | Could hold URLs / `QUrl` / route ids / factory functions; the `StackView` can stay in QML and be assigned to the controller |
| Effort | Very low | Requires exposing `Q_PROPERTY`, `Q_INVOKABLE`, signals, and registering the type (see [chapter 26 in the roadmap](../ROADMAP.md)) |
| Testability | Good for pure QML apps | Easier to unit-test with Qt Test without a GUI |
| Typical API | Same names: `register`, `navigate`, `replace`, `back`, `reset`, `navigated`, `navigationFailed` | Same API, C++ types |

You can start with a QML `QtObject` and later move the same API to C++ without rewriting pages — pages still call `nav.navigate("details", …)`. For a small app, a QML singleton (`pragma Singleton` + `qmldir` / CMake `QT_QML_SINGLETON_TYPE`) avoids passing the controller around; for an app with real business rules, a C++ controller or backend service is the cleaner home.

### Back handling in practice

- **Toolbar / on-screen Back button:** call `nav.back()` / `stack.pop()`; disable the button when `depth <= 1` (or let `nav.back()` return `false`).
- **Hardware/system Back (Android, some desktop WMs):** forward the platform back event to the controller — if the stack is at the root, let the system handle it (e.g. exit or show a "press back again to exit" toast); if pages have unsaved changes, let the current page veto the pop and show a confirmation.
- **Guards before popping:** before `stackView.pop()`, ask the current page (or controller) whether leaving is allowed (`if (!currentPage.canLeave()) return`). Keep access to the page minimal — a signal or a small interface function on the page is cleaner than poking at arbitrary internals.
- **After a wizard finishes:** `pop(null)` (or `nav.reset("home")`) clears intermediate pages so Back doesn't step back into the wizard. `StackView.clear()` is immediate (no transition); `pop(null)` animates back to the root.
- **Avoid double navigation:** guard against quick double-clicks pushing the same route twice (disable the button while `stack.busy`, or check `currentRoute`).

### Extras worth adding as your app grows

- **Route constants** instead of repeating `"home"` / `"details"` strings: a JS object of constants in the controller, a QML singleton, or a C++ enum/`QString` constants.
- **Safe route lookup:** guard against inherited object keys (use `Object.prototype.hasOwnProperty.call(routes, name)`, a null-prototype object, or a `Map`/C++ `QHash`) — otherwise `routes["toString"]` looks like a valid route.
- **History binding:** if the UI binds to `history`, reassign the array (`nav.history = nav.history.concat([route])`) so QML's property-change notification fires; in-place `push()`/`pop()` do not notify.
- **Lazy routes:** map a route to a `Component { Loader { source: "HeavyPage.qml" } }` or create the `Component` on first use to avoid instantiating every page at startup.
- **Per-route transitions:** store a transition enum/name per route or choose based on push/back direction, keeping navigation UX consistent.

---

## 7. How the examples are built

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
10.Navigation_Between_Pages/01.StackView/
├── README.md          ← the topic notes
└── example/           ← complete CMake project
    ├── CMakeLists.txt
    ├── main.cpp
    └── Main.qml
```

Two topics use more than one QML file:

```text
04.Loader/example/                   06.Navigation_Controller/example/
├── CMakeLists.txt                   ├── CMakeLists.txt
├── main.cpp                         ├── main.cpp
├── Main.qml                         ├── Main.qml
├── HomePage.qml                     └── NavigationController.qml
├── SettingsPage.qml
└── HeavyPage.qml
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — links `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`; registers all QML files as a QML module (`URI <Topic>Example`, e.g. `StackViewExample`) |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine::loadFromModule("<Topic>Example", "Main")` (fully commented) |
| `Main.qml` (and extra pages) | The QML demo — every line commented |
| Extra QML files | `HomePage.qml`, `SettingsPage.qml`, `HeavyPage.qml` for Loader; `NavigationController.qml` for the controller; all listed in `QML_FILES` |

Shared conventions across the six examples:

- **Dark card UI** (`#12141c` window, `#1c1f2b` cards, `#2f3547` borders, `#7aa2f7` accents) so navigation changes are easy to see.
- **Self-contained examples** — no external images, models, or C++ classes; each project builds and runs on its own.
- **The relevant API is the star** — one nav container per topic, with a toolbar/status/read-out that makes depth, index, status, route, or window count visible.
- **`pragma ComponentBehavior: Bound`** in examples where nested `Component`s or delegates reference outer ids (`01.StackView`, `05.Multiple_Windows`, `06.Navigation_Controller`); this keeps `qmllint` clean and scoping explicit.
- **Verified with Qt 6.10.2**: every example passes `qmllint` with no warnings, builds with CMake/Ninja, and launches cleanly.
- **CMake `QML_FILES` matters** — especially for `Loader` (page URLs must be embedded) and for `NavigationController.qml` (imported as a local QML type from the same module).

---

## 8. How to run the examples

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 10.Navigation_Between_Pages/01.StackView/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appStackViewExample
```

Replace `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable and QML module URI per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `01.StackView` | `appStackViewExample` | `StackViewExample` |
| `02.SwipeView` | `appSwipeViewExample` | `SwipeViewExample` |
| `03.TabBar_StackLayout` | `appTabBarStackLayoutExample` | `TabBarStackLayoutExample` |
| `04.Loader` | `appLoaderExample` | `LoaderExample` |
| `05.Multiple_Windows` | `appMultipleWindowsExample` | `MultipleWindowsExample` |
| `06.Navigation_Controller` | `appNavigationControllerExample` | `NavigationControllerExample` |

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 10.Navigation_Between_Pages/04.Loader/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the `example/` folder so relative page files (`HomePage.qml`, `SettingsPage.qml`, …) resolve. The `qml` tool works on the filesystem; in the CMake build the same URLs resolve inside the embedded QML module, which is why the extra pages must be in `QML_FILES`.

---

## 9. Common mistakes across all patterns

- ❌ **Using `visible: false` + `z` to fake navigation.** You lose history, lifecycle, keyboard navigation, and animations; use the right container.
- ❌ **Choosing the container by habit instead of lifecycle.** `StackView` for tabs loses state/Back semantics; `Loader` for a form loses the user's input; `StackLayout` with 20 heavy pages eats memory.
- ❌ **Forgetting `enabled: stack.depth > 1`** on Back buttons — `pop()` at the root does nothing, leaving a dead button.
- ❌ **Calling `stack.push(sameItem)` twice.** Push a `Component` or URL to get a fresh page; an `Item` instance can only be in one place.
- ❌ **Not listing extra QML pages in `QML_FILES`.** `qml Main.qml` works from the folder, but the CMake-built app can't find `"SettingsPage.qml"`.
- ❌ **Expecting `Loader` or `pop()` to keep state.** Both destroy pages; keep state in the container that stays alive or lift it to a model/parent.
- ❌ **Forgetting `import QtQuick.Layouts`** for `StackLayout`, and `import QtQuick.Controls` for `StackView`/`TabBar`/`SwipeView`/`Page`.
- ❌ **Mixing navigation owners.** If a controller tracks history, pages must not call `stackView.push()` directly; if `StackLayout.currentIndex` is bound to `tabBar.currentIndex`, don't also assign it imperatively.
- ❌ **Pages hard-coding each other's files/components.** Pass data/route names instead; use a navigation controller for non-trivial apps.
- ❌ **Passing live UI items across pages/windows in params.** Pass plain data or ids and read shared state from a model/controller.
- ❌ **Hard-coding `x`/`y`/`width`/`height` for pages instead of using layout fills and anchors.** Navigation containers resize their content; pages should follow their parent (use `anchors.fill` / `Layout.fillWidth`/`fillHeight`) — see [chapter 11 — Resizing and Responsive Layouts](../11.Resizing_and_Responsive_Layouts/README.md).
- ❌ **Declaring a `Window` inside a `Rectangle`/`ColumnLayout`.** `Window` is top-level only; declare it as a child of another `Window`/`ApplicationWindow` or in its own file.
- ❌ **Closing vs destroying windows.** `close()` hides; `destroy()` frees. And `ComponentBehavior: Bound` is needed when nested `Component`s reference outer ids cleanly.
- ❌ **Ignoring error cases.** Unknown routes (`navigationFailed`), `Loader.Error`, missing page files, and failed `createObject()` should all be visible to the developer or user, not silent blank screens.

---

## 10. Key takeaways

- **Pick the container by lifecycle and user flow:** `StackView` = Back history; `SwipeView` = swipeable flat pages; `TabBar` + `StackLayout` = persistent tabs with state kept; `Loader` = lazy swap-in-place and memory savings; `Window` = separate OS top-level windows (inspectors/tools/dialogs).
- **History vs state are different axes:** `StackView` has history but destroys popped pages; `StackLayout`/`SwipeView` keep state but have no history; `Loader` has neither unless you build it.
- **State survival is a design decision:** keep pages alive (`StackLayout`/`SwipeView`), or lift state to a model/parent when using `Loader` or pop-able pages.
- **Pass plain data, not page objects:** `push(component, { itemId })`, `setSource(url, props)`, `createObject(root, props)`, or controller `navigate(route, params)`; share long-lived state through a model/controller.
- **One owner per navigation container:** bind tabs ↔ StackLayout; don't mix direct stack calls with a controller that tracks history.
- **A navigation controller earns its keep** in multi-page apps: route names decouple pages, centralize guards/transitions/analytics, and make deep links/state restoration possible. QML `QtObject`/singleton for UI routing, C++ `QObject`/singleton when routing meets app logic.
- **Guard the edges:** disable Back at root, handle unknown routes and `Loader.Error`, check `createObject()` for `null`, and close/destroy secondary windows deliberately.
- **Pages should be responsive to their container:** anchor/fill the page content so it works inside any window size; see [chapter 11](../11.Resizing_and_Responsive_Layouts/README.md).

---

## 11. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — source exercises for pages, navigation and controls.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8) — including *StackView and Page* and *Navigate between pages*.
- Qt documentation: [StackView](https://doc.qt.io/qt-6/qml-qtquick-controls-stackview.html) · [Page](https://doc.qt.io/qt-6/qml-qtquick-controls-page.html) · [SwipeView](https://doc.qt.io/qt-6/qml-qtquick-controls-swipeview.html) · [PageIndicator](https://doc.qt.io/qt-6/qml-qtquick-controls-pageindicator.html) · [TabBar](https://doc.qt.io/qt-6/qml-qtquick-controls-tabbar.html) · [TabButton](https://doc.qt.io/qt-6/qml-qtquick-controls-tabbutton.html) · [StackLayout](https://doc.qt.io/qt-6/qml-qtquick-layouts-stacklayout.html) · [Loader](https://doc.qt.io/qt-6/qml-qtquick-loader.html) · [Window](https://doc.qt.io/qt-6/qml-qtquick-window-window.html) · [ApplicationWindow](https://doc.qt.io/qt-6/qml-qtquick-controls-applicationwindow.html) · [QQuickWindow / modality](https://doc.qt.io/qt-6/qml-qtquick-window-window.html#modality-prop) · [Dynamic QML object creation](https://doc.qt.io/qt-6/qtqml-javascript-dynamicobjectcreation.html) · [Qt Quick Controls](https://doc.qt.io/qt-6/qtquick-controls-qmlmodule.html).
- Related chapters: [09 — Qt Quick Controls](../09.QuickControls/README.md) · [11 — Resizing and Responsive Layouts](../11.Resizing_and_Responsive_Layouts/README.md) · [08 — Positioners, Layouts and Model/View](../08.Positioners_Layouts_ModelView/README.md).

---

**Previous chapter:** [09 — Qt Quick Controls](../09.QuickControls/README.md)  
**Next chapter:** [11 — Resizing and Responsive Layouts](../11.Resizing_and_Responsive_Layouts/README.md)
