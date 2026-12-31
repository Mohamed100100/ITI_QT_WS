# 12 — QML Code Organization and Design Structure

> **Goal:** learn how to organize and write QML design code so that screens stay readable and components stay reusable: count and name the app's screens first, look at each full view, split it into header / body / bottom bar, give each piece its own QML file, compose them into a screen, compose screens in the app shell, and keep data flow, naming, component APIs, theming and refactoring consistent.

This is chapter **12**, right after [11 — Resizing and Responsive Layouts](../11.Resizing_and_Responsive_Layouts/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> **Start by counting the screens, then look at each full screen, cut it into a few named regions (header, body, bottom bar), put each region in its own QML file with a small API, let the screen compose them and own the shared state, and let the app shell host every screen — then repeat the same discipline for folders, naming, theming and shared components.**

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 01 | **Screen Decomposition** | [`01.Screen_Decomposition`](01.Screen_Decomposition/README.md) | Looking at the full view, slicing it into header / body / bottom bar, one QML file per region, composing them in a screen file, and hosting the screen in `Main.qml` |
| 02 | **Files, Folders and Naming** | [`02.Files_and_Naming`](02.Files_and_Naming/README.md) | `screens/` vs `components/`, PascalCase file names = type names, unique base names, `import "screens"` / `import "../components"`, and listing every nested file in `QML_FILES` |
| 03 | **Component API** | [`03.Component_API`](03.Component_API/README.md) | `id: root`, public properties with defaults, `property alias`, `readonly` derived values, signals with parameters, public functions, and keeping implementation private |
| 04 | **Data Flow and Composition** | [`04.Data_Flow_and_Composition`](04.Data_Flow_and_Composition/README.md) | Single source of truth in the screen, data down via properties, events up via signals, presentational vs stateless control components, siblings never talk directly |
| 05 | **Theme and Style System** | [`05.Theme_and_Style`](05.Theme_and_Style/README.md) | `Theme.qml` singleton with semantic design tokens, `pragma Singleton` + CMake `QT_QML_SINGLETON_TYPE`, themed components with no raw literals |
| 06 | **Refactoring and Shared Components** | [`06.Refactoring_and_Shared_Components`](06.Refactoring_and_Shared_Components/README.md) | Spotting copy-pasted UI blocks, extracting `SectionTitle.qml` / `ProductCard.qml`, when to split, and keeping selection state in the screen |
| 07 | **Multi-Screen App Structure** | [`07.Multi_Screen_App_Structure`](07.Multi_Screen_App_Structure/README.md) | Screen inventory (how many screens: splash, home, info, ...), per-screen structure, overlays vs screens, and the Audio Player screenshot split into components inside a `StackView` shell |

---

## 1. Why QML code organization matters

When you write a quick demo, everything tends to end up in one `Main.qml`: the title bar, some cards, a couple of buttons and the status line, all mixed with the state and click handlers. That works until the screen grows. Then:

- the file is hard to read — you scroll past layout, styling and logic to find one line,
- changing one region risks breaking another,
- the same visual block is copied several times and drifts out of sync,
- colors and spacing are repeated as raw hex values and numbers,
- components reach into each other's ids, so nothing can be moved or reused.

Organized QML is not about ceremony or dozens of tiny files. It is about making **structure and ownership visible**: each file has one job, each component has a small public API, state lives in one place, and data flows in one direction.

A real example is in this repo: [`Projects/Wireless_Control`](../Projects/Wireless_Control). Its `Main.qml` is an app shell with a `StackView`; each screen (`HomeScreen/HomeScreen.qml`, `WifiScreen/WifiScreen.qml`) composes smaller files (`Header.qml`, `Scan_Button.qml`, `Wifi_Button.qml`, ...). Every screen was first seen as a full view, then split into regions and buttons, and finally assembled. This chapter teaches the same workflow in small, focused examples.

### The workflow in one picture

```text
1. FULL VIEW                 2. SPLIT INTO REGIONS        3. SCREEN COMPOSES THEM
┌───────────────────────┐    ┌─────────────────────┐      DashboardScreen.qml
│ title · Refresh       │ →  │ AppHeader.qml       │ →    ColumnLayout {
├───────────────────────┤    ├─────────────────────┤          AppHeader { ... }
│ cards / main content  │    │ DashboardBody.qml   │          DashboardBody { ... }
├───────────────────────┤    ├─────────────────────┤          BottomBar { ... }
│ status strip          │    │ BottomBar.qml       │      }
└───────────────────────┘    └─────────────────────┘

4. APP SHELL HOSTS SCREENS
Main.qml
Window {
    StackView { initialItem: DashboardScreen { ... } }
}
```

---

## 2. The organization workflow, step by step

### Step 1 — Look at the full view first

Before writing QML, describe the screen in one sentence and sketch its big boxes. Ask: *what are the regions a user would name?* Usually those are:

- a **header** (title, subtitle, back button, actions),
- a **body** (cards, forms, lists, the main content),
- a **bottom bar** / footer (status, navigation hints, primary actions),
- optional **sidebar** or **side panel**.

### Step 2 — Decide each region's responsibility and API

For every box, write three lines before creating the file:

| Region | It shows | It needs from the screen (props down) | It reports to the screen (signals up) |
|---|---|---|---|
| Header | title, subtitle, Refresh button | `title`, `subtitle` | `refreshClicked()` |
| Body | status cards | `refreshCount` | — |
| Bottom bar | status line | `statusText` | — |

If a region needs nothing and reports nothing, that's fine — it is a purely presentational piece. If it needs half the application state, the decomposition is probably wrong: maybe it should be split further.

### Step 3 — Give each region its own QML file

Create one PascalCase file per region, place the root item with `id: root`, mark the public API at the top, and keep the internal layout/styling below. Use `implicitHeight` on fixed-height bars so the screen does not hard-code their sizes. The file name is the QML type name: `AppHeader.qml` becomes `AppHeader { }`.

### Step 4 — Create the screen file that composes the regions

The screen file (`DashboardScreen.qml`) does not draw the regions itself. It:

1. arranges them in a layout (`ColumnLayout` with header, flexible body, bottom bar),
2. owns the small amount of state shared between them (`property int refreshCount: 0`),
3. passes data down as properties and handles events coming up as signals.

```qml
ColumnLayout {
    anchors.fill: parent
    spacing: 0

    AppHeader {
        Layout.fillWidth: true
        title: "Wireless Control"
        subtitle: "Dashboard overview"
        onRefreshClicked: screen.refreshCount += 1
    }

    DashboardBody {
        Layout.fillWidth: true
        Layout.fillHeight: true
        refreshCount: screen.refreshCount
    }

    BottomBar {
        Layout.fillWidth: true
        statusText: "Ready · refreshed " + screen.refreshCount + " time(s)"
    }
}
```

### Step 5 — Let the app shell host the screen

`Main.qml` should stay tiny: the `Window`, global navigation, and the current screen. In a multi-screen app the shell is a `StackView`, `TabBar` + `StackLayout`, or a navigation controller (chapter 10); the shell pushes/loads screen files like `DashboardScreen.qml`. Screens never push themselves — they emit navigation signals (see topic 02).

### Step 6 — Repeat recursively: regions can become folders

If a region file becomes too large, apply the same process **inside it**, and let the folder structure grow with the complexity. A big screen can be a folder that contains a folder per region, each region folder containing several QML files plus **one combining QML file**:

```text
screens/
└── dashboard/                        ← big screen folder
    ├── DashboardScreen.qml           ← THE screen composer: header + body + bottom bar
    ├── header/                       ← header region folder
    │   ├── Header.qml               ← combines the pieces below (one entry QML)
    │   ├── HeaderTitle.qml
    │   ├── HeaderSearch.qml
    │   └── HeaderActions.qml
    ├── body/                         ← body region folder
    │   ├── DashboardBody.qml         ← combines the pieces below (one entry QML)
    │   ├── SummaryCards/
    │   │   ├── SummaryCards.qml      ← combines the summary card files
    │   │   └── SummaryCard.qml
    │   └── RecentList.qml
    └── bottomBar/                    ← bottom bar region folder
        ├── BottomBar.qml             ← combines status + version (one entry QML)
        ├── StatusText.qml
        └── VersionLabel.qml
```

The rule is always the same: **at every level there is exactly one QML file that composes/collects its children** — `DashboardScreen.qml` composes the header, body and bottom bar; `header/Header.qml` combines the title, search and actions; `body/DashboardBody.qml` combines `SummaryCards` and `RecentList`; `SummaryCards/SummaryCards.qml` combines the individual cards. You can keep nesting folders as deep as the complexity requires, or stop early and keep flat files when a region is simple.

Two practical consequences:

- **A folder is not a type by itself.** Only the composer file's name becomes the type used by the parent (`Header.qml` → `Header { }` inside `DashboardScreen.qml`), and the parts inside the folder are used by that composer.
- **Names stay unique in the module** and every nested file still goes in `QML_FILES` in `CMakeLists.txt`; the composer imports its sub-folders for `qml Main.qml` previews (`import "header"`, `import "body"`, ...). See [topic 02](02.Files_and_Naming/README.md) for the import and CMake details.

The small example in topic 01 stops at the first level (`AppHeader.qml`, `DashboardBody.qml`, `BottomBar.qml` next to `DashboardScreen.qml`) because each region is simple. The tree above is the same workflow scaled up — use it when a region has multiple parts of its own.

### How big should a file be?

There is no hard line count. Use these signals instead:

- **Split** when a file has more than one obvious visual region, multiple independent behaviors, or is hard to scan.
- **Extract a component** when a UI block repeats or has its own interaction (hover/click/validation).
- **Don't split** a 20-line one-off piece just to make more files — indirection has a cost too.

---

## 3. Folders, files and naming conventions

A QML module resolves types by **base file name**. That single rule drives most conventions:

```text
example/
├── Main.qml                 ← app shell (window + navigation), only file that navigates
├── screens/
│   ├── HomeScreen.qml       ← one file per navigable screen (<Name>Screen.qml)
│   └── SettingsScreen.qml
├── components/
│   ├── AppHeader.qml        ← shared pieces used by more than one screen
│   ├── InfoCard.qml
│   └── PrimaryButton.qml
├── Theme.qml                ← optional design-token singleton (topic 05)
└── qmldir                   ← optional source preview helper when using singletons
```

| Convention | Rule | Example |
|---|---|---|
| QML file / type | PascalCase, starts uppercase; file name = QML type | `InfoCard.qml` → `InfoCard { }` |
| Base names | Unique across the whole module (two `Header.qml` files collide) | `AppHeader.qml`, not two `Header.qml` |
| Screens | `screens/` folder, suffix `Screen` | `HomeScreen.qml`, `SettingsScreen.qml` |
| Shared components | `components/` folder, named by role | `PrimaryButton.qml`, `ProductCard.qml`, `SectionTitle.qml` |
| `id` | camelCase; root item is `id: root` | `root`, `stack`, `headerRow` |
| Properties | camelCase | `title`, `statusText`, `refreshCount` |
| Signals | camelCase event/verb | `refreshClicked()`, `openSettings()`, `back()` |
| Handlers | `on` + capitalized signal | `onRefreshClicked`, `onOpenSettings`, `onClicked` |
| Functions | camelCase verb | `reset()` |
| Booleans | `is`/`has` or clear adjective | `isScanning`, `active`, `canDecrement` |

### Registering nested files in CMake

Every QML file used by the example — including files in `screens/` and `components/` — must be listed in `QML_FILES` with its relative path:

```cmake
qt_add_qml_module(appFilesAndNamingExample
    URI FilesAndNamingExample
    VERSION 1.0
    QML_FILES
        Main.qml
        screens/HomeScreen.qml
        screens/SettingsScreen.qml
        components/AppHeader.qml
        components/InfoCard.qml
        components/PrimaryButton.qml
)
```

The generated build `qmldir` registers each file by base name (`HomeScreen 1.0 screens/HomeScreen.qml`, `AppHeader 1.0 components/AppHeader.qml`, ...). For source-tree previews with `qml Main.qml`, files also add directory imports (`import "screens"`, `import "../components"`), which are harmless in the CMake build.

Forgetting a nested file in `QML_FILES` is a common trap: `qml Main.qml` preview works (the file is found on disk), but the built app fails with `Type ... is not a type`.

---

## 4. Component APIs and one-way data flow

Two rules keep composed components independent:

### Rule 1 — Components expose a small, documented API

```qml
Rectangle {
    id: root

    // ── Public API ──
    property string title: "Card"
    property string value: "—"
    property color accent: "#7aa2f7"
    property bool active: false
    property alias badgeText: badge.text
    readonly property string summary: active ? value + " · online" : value + " · offline"
    signal toggled(bool active)
    function reset() { ... }

    // ── Private implementation ──
    // MouseArea, ColumnLayout, internal ids, colors, margins...
}
```

- **Every public property has a default**, so `StatusCard {}` is valid on its own.
- **`readonly` derived properties** (`summary`) compute from inputs; callers can read/bind but not assign.
- **Aliases are narrow**: `badgeText` exposes the text of one internal label without exposing the label itself.
- **Signals report events** (`toggled(bool active)`); **functions are commands** (`reset()`).
- **Internal ids and layout stay private** — callers never use `accentDot` or `layout`.

### Rule 2 — State lives in the screen; data flows down, events flow up

```text
          ┌────────────────────────────┐
          │        CounterScreen       │
          │   property int count: 0    │   ← single source of truth
          └──────┬──────────────▲──────┘
   props down    │              │    signals up
                 ▼              │
      ┌──────────────────┐  ┌──────────────────┐
      │  CounterDisplay  │  │ CounterControls  │
      │  read-only view  │  │ stateless, emits │
      └──────────────────┘  └──────────────────┘
```

- The screen passes `count: screen.count` to the display; bindings update automatically.
- The controls emit `increment()`, `decrement()`, `reset()`; the screen's handlers mutate `count`.
- The two children never reference each other; neither reaches into the other's ids.
- Cross-child effects always go through the screen: child A emits → screen updates state → child B's binding updates.

Full rules, examples and pitfalls are in [04 — Data Flow and Composition](04.Data_Flow_and_Composition/README.md).

---

## 5. Theme, style and shared components

### Design tokens in a singleton (`Theme.qml`)

Scattered hex colors and magic numbers drift apart. Put the design decisions in one `Theme.qml` singleton:

```qml
pragma Singleton
import QtQuick

QtObject {
    readonly property color bg: "#12141c"
    readonly property color surfaceRaised: "#1c1f2b"
    readonly property color border: "#2f3547"
    readonly property color textPrimary: "#ffffff"
    readonly property color accent: "#7aa2f7"
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 16
    readonly property int spacingLarge: 24
    readonly property int radiusMedium: 14
    readonly property int fontMedium: 14
}
```

Components then use semantic names only (`color: Theme.surfaceRaised`, `radius: Theme.radiusMedium`). Change a token once and every screen and component follows.

**CMake setup for a singleton:** `set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)` **before** `qt_add_qml_module(...)`. For `qml Main.qml` previews, add a tiny source `qmldir` containing `singleton Theme 1.0 Theme.qml` and `import "."` in `Main.qml`. The generated build `qmldir` must contain `singleton Theme 1.0 Theme.qml`. Details in [05 — Theme and Style System](05.Theme_and_Style/README.md).

### Extracting shared components

When the same visual block appears more than once (or twice and you have to fix a bug in both), extract it:

| Before (copy-pasted) | After (shared component) |
|---|---|
| The same `Rectangle` + `ColumnLayout` + badge + price + `MouseArea` repeated for every product | `components/ProductCard.qml` with `name`, `price`, `note`, `badge`, `accent`, `selected` and `signal chosen()` |
| The same heading layout repeated for every section | `components/SectionTitle.qml` with `text`, `subtitle`, `accent` |

Keep the component dumb: the screen owns `lastChoice` and passes `selected` down; the card emits `chosen()` and lets the screen decide. Keep styling inside the shared component (ideally reading theme tokens), not at each call site.

**When to extract:** rule of three (or as soon as duplication causes a bug/behavior to be fixed twice), or when a block has real complexity/behavior. **When not to:** a simple one-off block used once is clearer inline. Details and a full before/after in [06 — Refactoring and Shared Components](06.Refactoring_and_Shared_Components/README.md).

### Organization checklist for a new screen

1. Sketch the full view; label the big regions (header, body, bottom bar, sidebar).
2. For each region, write its public properties (data in) and signals (events out).
3. Create one PascalCase file per region; place id `root` and the public API block at the top. When a region gets complex, turn it into a folder with one combining QML file and split its parts inside — recursively, as deep as needed.
4. Create the screen file; arrange the regions in a layout; own the shared state there.
5. Host the screen from the app shell (`Main.qml` / `StackView`); screens emit navigation signals instead of pushing themselves.
6. Put reusable pieces in `components/`; screen files in `screens/`; keep base names unique.
7. Replace raw colors/spacing with tokens from `Theme.qml`.
8. List every QML file (including nested paths at every depth) in `QML_FILES` in `CMakeLists.txt`.
9. Run `qmllint`, build, click through the UI, and check both the preview (`qml Main.qml`) and the compiled app.

---

## Screen inventory: count screens, then split each one (Audio Player case study)

Before decomposing a screen, count how many screens the app has and what each one is for. A **screen** is a full navigable page hosted by the app shell; dialogs, popups, menus and error banners are **overlays** and do not enter the count.

The full example is [07 — Multi-Screen App Structure](07.Multi_Screen_App_Structure/README.md). Its inventory is **3 screens**:

| # | Screen | File | Structure | Navigation |
|---|---|---|---|---|
| 1 | **Splash** | `screens/SplashScreen.qml` | Single file: logo + title + tagline, progress bar + %, `Skip →`, footer | `StackView.initialItem`; `finished()` → shell `replace`s Home |
| 2 | **Home** (Audio Player) | `screens/HomeScreen.qml` | `AppHeader` + body (`PlayerArtwork` + `TrackInfo`, `SeekBar`, `TransportControls`, `VolumeControl`) + `StatusBar` | `openInfo()` → shell `push`es Info |
| 3 | **Info** | `screens/InfoScreen.qml` | `AppHeader` (Back) + 2×2 `InfoCard` grid + `StatusBar` | `back()` → shell `pop`s |

The **Audio Player** screenshot is split into these visible regions → component files:

| Screenshot region | Component |
|---|---|
| Window title bar `Audio Player` | `Main.qml` (`Window.title`) |
| Top app title + `Info` action | `components/AppHeader.qml` |
| Square headphones/waveform artwork | `components/PlayerArtwork.qml` |
| `Unknown Title` + artist/meta | `components/TrackInfo.qml` |
| `00:00` — seek slider — `00:00` | `components/SeekBar.qml` |
| Blue `Open…`/`Radio` source buttons + circular previous/play/stop/next | `components/TransportControls.qml` |
| Speaker/volume slider + `60%` | `components/VolumeControl.qml` |
| Bottom status strip | `components/StatusBar.qml` |
| Info screen cards (other screen) | `components/InfoCard.qml` |

![Audio Player HomeScreen built from separate component files](07.Multi_Screen_App_Structure/images/home-audio-player.png)

*The captured Audio Player HomeScreen: each visible region is its own file under `components/`, composed by `screens/HomeScreen.qml`.*

Typical extra screens (add only when needed): **Settings**, **Playlist/Queue**, **Favorites**, **About/Licenses**. When adding one, create `screens/<Name>Screen.qml`, add it to `QML_FILES`, and add its navigation rule in `Main.qml`.

The shell stays tiny: `Main.qml` owns the `Window` and `StackView`, with one inline `Component` per screen. Screens emit signals (`finished()`, `openInfo()`, `back()`) and never call `StackView` themselves. The shell reacts: `replace` Splash with Home (so Back never returns to Splash), `push` Info on top of Home, `pop` Info back to Home.

### Organization checklist for a screen in a multi-screen app

1. Add the screen to the inventory: name, file, purpose, structure, entry and exit.
2. Decide whether it is a screen or an overlay; only screens get `screens/...Screen.qml` entries.
3. Split the screen into its regions/components; share pieces through `components/`.
4. Let the screen own its state; children receive props down and emit signals up.
5. After processing signals from children, the screen emits navigation signals to the shell.
6. Let `Main.qml` host the screen in the shell (`StackView`/`SwipeView`/`StackLayout`); shell handles `push`/`pop`/`replace`.
7. List the new screen and its nested files in `QML_FILES`; verify preview and build.

---

## 6. Common organization mistakes at a glance

| Mistake | Symptom | Fix |
|---|---|---|
| One giant `Main.qml` | Hard to read; changing header breaks body | Split by regions (topic 01); keep `Main.qml` as shell |
| No screen inventory | Screens and overlays get tangled; a splash/info page is bolted on late | Count screens first: splash/home/info/...; overlays are not screens (topic 07) |
| Splash pushed instead of replaced | Back returns to the finished splash screen | Show Splash as `StackView.initialItem` and `replace` it with Home (topic 07) |
| Regions reaching into each other | Cross-file ids, `parent.parent`, hidden coupling | Props down, signals up through the screen (topic 04) |
| No defaults on public properties | `undefined` text or warnings when instantiated bare | Give every public property a default (topic 03) |
| Exposing internal items in the API | Callers bind to `card.innerLabel.text`; restyling breaks callers | Narrow `property alias` or dedicated properties (topic 03) |
| Duplicate QML base names | Module type collision or wrong file resolves | Unique PascalCase names; prefix/role-specific names (topic 02) |
| Missing nested file in `QML_FILES` | Preview works, built app fails with `Type ... is not a type` | List `screens/...`, `components/...` paths in CMake (topic 02) |
| Scattered hex colors / magic numbers | Inconsistent UI; restyling touches many files | `Theme.qml` singleton tokens (topic 05) |
| CMake singleton property after `qt_add_qml_module` | `Theme.x` is `undefined`; color assignment warnings | Move `set_source_files_properties(...)` before `qt_add_qml_module` (topic 05) |
| Copy-pasted cards/blocks | Fix applied in one place only; copies drift | Extract shared component with small API and a signal (topic 06) |
| Component mutating parent state | Caller's `selected` binding overwritten | Emit a signal; parent updates state and passes input down (topic 04/06) |
| Screens pushing themselves in `StackView` | Screen depends on shell id; not reusable in another shell | Emit navigation signals; shell handles push/pop (topic 02) |

---

## 7. How the examples are built

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
12.QML_Code_Organization/01.Screen_Decomposition/
├── README.md          ← the topic notes
└── example/           ← complete CMake project
    ├── CMakeLists.txt
    ├── main.cpp
    ├── Main.qml
    ├── DashboardScreen.qml
    ├── AppHeader.qml
    ├── DashboardBody.qml
    └── BottomBar.qml
```

The seven examples and their QML source layouts:

```text
12.QML_Code_Organization/
├── 01.Screen_Decomposition/example/        Main, DashboardScreen, AppHeader, DashboardBody, BottomBar
├── 02.Files_and_Naming/example/            Main, screens/HomeScreen, screens/SettingsScreen,
│                                           components/AppHeader, components/InfoCard, components/PrimaryButton
├── 03.Component_API/example/               Main, StatusCard
├── 04.Data_Flow_and_Composition/example/   Main, CounterScreen, CounterDisplay, CounterControls
├── 05.Theme_and_Style/example/             Main, Theme (singleton), ThemedCard, ThemedButton, qmldir (preview)
├── 06.Refactoring_and_Shared_Components/example/  Main, components/SectionTitle, components/ProductCard
└── 07.Multi_Screen_App_Structure/example/  Main (shell + StackView), Theme (singleton), qmldir (preview),
                                            screens/{SplashScreen, HomeScreen, InfoScreen},
                                            components/{AppHeader, PlayerArtwork, TrackInfo, SeekBar,
                                                        TransportControls, VolumeControl, StatusBar, InfoCard}
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — links `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`; registers all QML files as a QML module (`URI <Topic>Example`) |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine::loadFromModule("<Topic>Example", "Main")` (fully commented) |
| `Main.qml` | App shell — window + hosts the screen(s)/example content; every line commented |
| screens / components | The decomposed, reusable QML files — also fully commented; listed in `QML_FILES` |
| `qmldir` (topics 05 and 07) | Preview helper declaring `singleton Theme 1.0 Theme.qml`; not listed in `QML_FILES` |

Shared conventions across the seven examples:

- **Dark card UI** (`#12141c` window, `#1c1f2b` cards, `#2f3547` borders, `#7aa2f7` accents) so regions and components are easy to see. Topics 05 and 07 move these values into `Theme.qml` tokens.
- **Self-contained examples** — no external images, models or C++ classes; each project builds and runs on its own. The Audio Player artwork in topic 07 is drawn from rectangles/labels.
- **Small, visible demos** — each example shows the organization idea directly: one screen split into three regions, two screens sharing components, a card API exercised from `Main.qml`, a counter with one state owner, tokens restyling everything, six product cards extracted from copied markup, and a 3-screen app (Splash → Home Audio Player → Info) hosted by one `StackView`.
- **Interactive where it helps** — Refresh updates the body and bottom bar; Open Settings / Back navigate; clicking cards toggles/reports state; counter buttons mutate one shared count; primary/secondary buttons demonstrate themed states; product cards report selection; topic 07's player loads demo tracks, seeks, toggles play/stop, adjusts volume, and opens Info/Back.
- **Verified with Qt 6.10.2** — every example passes `qmllint` with no warnings, builds with CMake/Ninja, and launches cleanly.

---

## 8. How to run the examples

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 12.QML_Code_Organization/01.Screen_Decomposition/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appScreenDecompositionExample
```

Replace `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable and QML module URI per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `01.Screen_Decomposition` | `appScreenDecompositionExample` | `ScreenDecompositionExample` |
| `02.Files_and_Naming` | `appFilesAndNamingExample` | `FilesAndNamingExample` |
| `03.Component_API` | `appComponentApiExample` | `ComponentApiExample` |
| `04.Data_Flow_and_Composition` | `appDataFlowCompositionExample` | `DataFlowCompositionExample` |
| `05.Theme_and_Style` | `appThemeAndStyleExample` | `ThemeAndStyleExample` |
| `06.Refactoring_and_Shared_Components` | `appRefactoringSharedComponentsExample` | `RefactoringSharedComponentsExample` |
| `07.Multi_Screen_App_Structure` | `appMultiScreenAppStructureExample` | `MultiScreenAppStructureExample` |

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 12.QML_Code_Organization/01.Screen_Decomposition/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the `example/` folder:

- Examples with sub-folders (`02`, `06` and `07`) rely on their directory imports (`import "screens"`, `import "../components"`, `import "components"`, ...) to resolve the types in source previews.
- Examples `05` and `07` rely on the local `qmldir` (`singleton Theme 1.0 Theme.qml`) plus `import "."` in `Main.qml` so the `Theme` singleton resolves without CMake.
- In the CMake build all listed QML files are embedded in the module and `qt_add_qml_module` generates the module `qmldir` (including `singleton Theme 1.0 Theme.qml` for topics 05 and 07).

---

## 9. Common mistakes across all topics

- ❌ **Starting layout before counting screens.** Write the screen inventory first (splash, home, info, ...); overlays such as dialogs/popups/banners are not screens (topic 07).
- ❌ **Putting Splash on the stack with `push`.** Use `StackView.initialItem` and `replace` it with Home so Back cannot return to a finished splash (topic 07).
- ❌ **Putting a whole screen in `Main.qml`.** Keep `Main.qml` as the shell and split the screen into regions (topics 01, 07).
- ❌ **Splitting at every widget.** Split by meaningful regions first; extract components when a block repeats, has behavior, or a region grows (topics 01, 06).
- ❌ **Letting regions or siblings reference each other's ids.** Pass data down, emit signals up, let the screen coordinate (topic 04).
- ❌ **Child mutating a parent-owned input.** It overwrites the caller's binding; emit a signal and let the parent update its state (topics 03, 04, 06).
- ❌ **Forgetting defaults on public properties.** Components should be valid when instantiated with no configuration (topic 03).
- ❌ **Exposing internal items in a component's API.** Use narrow properties/aliases and keep layout ids private (topic 03).
- ❌ **Duplicate QML base names in different folders.** The module registers types by base name, so names collide (topic 02).
- ❌ **Not listing nested QML files in `QML_FILES`.** `qml Main.qml` may work while the built app fails with `Type ... is not a type` (topic 02).
- ❌ **Screens calling `StackView` methods directly.** Emit navigation signals and let the shell navigate (topic 02).
- ❌ **Hard-coding colors/spacing everywhere.** Use the `Theme.qml` singleton tokens; keep components free of raw literals (topic 05).
- ❌ **Forgetting `QT_QML_SINGLETON_TYPE` or putting it after `qt_add_qml_module`.** The singleton won't be registered in the generated `qmldir` (topic 05).
- ❌ **Previewing a themed example with `qml Main.qml` without the helper `qmldir`.** The `qml` tool does not run CMake (topic 05).
- ❌ **Copy-pasting UI blocks instead of extracting shared components.** Fixes land in one copy only; extract with a property/signal API and list the file in `QML_FILES` (topic 06).
- ❌ **Over-parameterizing a shared component.** If it has 20 props or `mode` flags, split into focused components or use children (topics 03, 06).
- ❌ **Extracting too early.** A simple one-off block used once is clearer inline; refactor at the second/third use or when real behavior/complexity appears (topic 06).

---

## 10. Key takeaways

- **Count the screens before decomposing any of them.** Write a short inventory (splash, home, info, optional extras), keep overlays out of the count, and give every screen one file in `screens/` and a clear structure.
- **Look at the full view first.** Sketch the big regions (header, body, bottom bar, ...) and give each one a file, a responsibility and a small API.
- **Decomposition is recursive, with one composer at every level.** Start with flat region files; when a region grows, make it a folder with its own parts and one QML file that combines them (`header/Header.qml` combines `HeaderTitle.qml`, `HeaderSearch.qml`, ...) and let the screen's composer collect the regions. Add folders only as complexity requires.
- **A screen composes regions; the app shell hosts screens.** `Main.qml` is the shell (`Window` + navigation); the screen file arranges its regions and owns shared state; region files know only themselves. The shell replaces Splash with Home and pushes/pops Info/other screens in response to screen signals.
- **Every QML file is a type.** Use PascalCase, unique base names, `screens/` for pages and `components/` for shared pieces; list every nested file in `QML_FILES`.
- **Components expose a small documented API:** properties with defaults, narrow aliases, `readonly` derived values, typed signals for events, functions for commands; keep implementation private.
- **One-way data flow:** the screen is the single source of truth; data goes down as properties, events go up as signals; siblings never reach into each other.
- **Centralize design decisions in a `Theme.qml` singleton** with semantic tokens; components bind to tokens rather than using hex colors and magic numbers. Register the singleton properly in CMake (and with `qmldir` for preview).
- **Refactor repeated UI into shared components** with properties for what varies and a signal for what happens; keep state and selection decisions in the screen.
- **Verify both worlds:** `qmllint` clean, `qml Main.qml` preview works (directory imports + helper `qmldir`), and the CMake-built app works (files embedded and registered by `qt_add_qml_module`).

---

## 11. References

- **Repo reference project:** [`Projects/Wireless_Control`](../Projects/Wireless_Control) — app shell `Main.qml` with `StackView`, screen files (`HomeScreen/HomeScreen.qml`, `WifiScreen/WifiScreen.qml`, `BluetoothScreen/BluetoothScreen.qml`) composing region/button files (`Header.qml`, `Scan_Button.qml`, `Wifi_Button.qml`, ...) and a full `QML_FILES` list.
- **Multi-screen Audio Player case study:** [07 — Multi-Screen App Structure](07.Multi_Screen_App_Structure/README.md) — the screen inventory, per-screen structure, screenshot region-to-component map and complete example.
- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — source exercises for components, signals and layouts.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8) — components, layouts and project structure lectures.
- Qt documentation: [QML Coding Conventions](https://doc.qt.io/qt-6/qml-codingconventions.html) · [QML Object Attributes](https://doc.qt.io/qt-6/qtqml-syntax-objectattributes.html) · [QML Singletons](https://doc.qt.io/qt-6/qml-singleton.html) · [QML Modules](https://doc.qt.io/qt-6/qtqml-modules-topic.html) · [qt_add_qml_module](https://doc.qt.io/qt-6/qt-add-qml-module.html) · [Defining QML Types from QML](https://doc.qt.io/qt-6/qtqml-documents-definetypes.html) · [Property Binding](https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html) · [Signal and Handler Event System](https://doc.qt.io/qt-6/qtqml-syntax-signals.html).
- Related chapters: [11 — Resizing and Responsive Layouts](../11.Resizing_and_Responsive_Layouts/README.md) · [10 — Navigation Between Pages](../10.Navigation_Between_Pages/README.md) · [09 — Qt Quick Controls](../09.QuickControls/README.md) · [08 — Positioners, Layouts and Model/View](../08.Positioners_Layouts_ModelView/README.md) · [07 — QML Custom Elements](../07.QML_CustomElements/README.md).

---

**Previous chapter:** [11 — Resizing and Responsive Layouts](../11.Resizing_and_Responsive_Layouts/README.md)  
**Next chapter:** [13 — QML and C++ Communication](../13.QML_CPP_Communication/README.md)
