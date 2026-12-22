# 07 — Multi-Screen App Structure

> **Goal:** before writing layout code, write the app's **screen inventory** — how many screens the app has, what each one is for, and what its structure is — then give every screen its own file, share components in `components/`, and let one tiny app shell navigate between them. The **Audio Player** media-player screenshot is the worked case study.

**The one-sentence version:**

> Count the screens first (splash, home, info, ...), split each screen into named regions/components, hide overlays out of the screen count, and let `Main.qml` host every screen in a `StackView` — screens emit navigation signals, the shell pushes, pops or replaces them.

This topic is part of [chapter 12 — QML Code Organization and Design Structure](../README.md).

![Screenshot of the Audio Player HomeScreen built from an AppHeader, PlayerArtwork, TrackInfo, SeekBar, TransportControls, VolumeControl and StatusBar.](images/home-audio-player.png)

*The HomeScreen of the [`example/`](example) app — the screenshot's visible regions mapped to separate QML component files.*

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

Topics 01–06 split **one screen** into regions and components. A real application rarely has only one screen. Before drawing regions, answer a bigger question: **how many screens does this app have, and what is each one?**

A **screen** is a full, navigable page that occupies the app's content area and is hosted by a shell (`StackView`, `SwipeView`, `TabBar` + `StackLayout`, `Loader`, ...). A **dialog, popup, drawer, context menu, tooltip, toast or inline error banner** is an **overlay** layered on top of a screen, not a screen in the inventory.

### Step A — Write the screen inventory first

For every candidate screen, write one row: number, name, file, purpose, internal structure and how you enter/leave it. In this example the inventory is **3 screens**:

| # | Screen | File | Purpose | Internal structure | Entered by | Leaves by |
|---|---|---|---|---|---|---|
| 1 | **Splash** | `screens/SplashScreen.qml` | Boot/branding while the app initializes | One file: centered logo + title + tagline, animated progress bar + %, `Skip →`, footer labels | `StackView.initialItem` | `finished()` → shell calls `replace(HomeScreen)` |
| 2 | **Home** (Audio Player) | `screens/HomeScreen.qml` | Main player screen matching the reference screenshot | `AppHeader` + body (`PlayerArtwork` + `TrackInfo`, `SeekBar`, `TransportControls`, `VolumeControl`) + `StatusBar` | Replaces Splash | `openInfo()` signal → shell calls `push(InfoScreen)` |
| 3 | **Info** | `screens/InfoScreen.qml` | Read-only screen map, region map, project tree and navigation flow | `AppHeader` with Back + 2×2 `InfoCard` grid + `StatusBar` | Pushed from Home | `back()` signal → shell calls `pop()` |

Typical apps also have **optional further screens**; add them to the inventory when needed, not because a list says so:

| Possible screen | Typical purpose | File | Components it would reuse |
|---|---|---|---|
| **Settings** | Playback preferences, theme, output device | `screens/SettingsScreen.qml` | `AppHeader`, `StatusBar`, switches/sliders |
| **Playlist / Queue** | List of upcoming tracks | `screens/PlaylistScreen.qml` | `AppHeader`, `StatusBar`, list delegates |
| **Favorites** | Saved tracks | `screens/FavoritesScreen.qml` | `AppHeader`, `TrackInfo`, `StatusBar` |
| **About / Licenses** | Version and attribution | `screens/AboutScreen.qml` | `AppHeader`, `InfoCard`, `StatusBar` |

The shell owns the count:

```text
Screens: 3 (Splash, Home, Info)
Overlays (not counted as screens): any dialogs / popups / banners added later
Shell: Main.qml → Window + StackView
```

### Step B — Look at each screen from the full view down

Every screen gets the topic 01 treatment, scaled to its complexity:

```text
Screen 1 — SplashScreen.qml (simple: stays one file, no shared components)
┌──────────────────────────────────────────────────┐
│              decorative backdrop disc            │
│          ┌────────────────────────────┐          │
│          │  logo disc + ♪             │          │
│          │  Audio Player              │          │
│          │  Multi-screen QML app ...  │          │
│          │  progress bar + %          │          │
│          │  Skip →                    │          │
│          └────────────────────────────┘          │
│ Screen 1 of 3 · SplashScreen.qml     (footer)    │
└──────────────────────────────────────────────────┘

Screen 2 — HomeScreen.qml (the Audio Player screenshot case study)
┌──────────────────────────────────────────────────┐
│ AppHeader        "Audio Player" + Info button    │
├──────────────────────────────────────────────────┤
│        PlayerArtwork          TrackInfo          │
│        (art + waveform)       Unknown Title      │
│                               artist · meta      │
│ SeekBar          00:00 ─────●───── 00:00         │
│ TransportControls  [Open…] [Radio]               │
│                    ◀◀  ▶  ■  ▶▶                 │
│ VolumeControl     Vol ────●── 60%                │
├──────────────────────────────────────────────────┤
│ StatusBar        message             hint        │
└──────────────────────────────────────────────────┘

Screen 3 — InfoScreen.qml (read-only, no playback state)
┌──────────────────────────────────────────────────┐
│ AppHeader   ← Back   Track & App Info            │
├──────────────────────────────────────────────────┤
│ InfoCard 1: screen inventory │ InfoCard 2: Home  │
│ InfoCard 3: project structure│ InfoCard 4: flow  │
├──────────────────────────────────────────────────┤
│ StatusBar        message             hint        │
└──────────────────────────────────────────────────┘
```

### The Audio Player screenshot — visible region → component mapping

The attached reference is a **dark media player** with a white OS title bar (`Audio Player`), a centered player-attached layout, a large square album-art block with a headphones/waveform graphic on the left, `Unknown Title` text to its right, a `00:00 — slider — 00:00` timeline, blue source buttons (folder/radio), circular transport buttons (previous / play / stop / next), a speaker icon + cyan volume slider + `60%`, and a status strip. The example reproduces that structure **without external image assets**: the artwork is drawn from rectangles, a disc, a music note and waveform bars.

| Visible region in the screenshot | Component file | How it behaves in the example |
|---|---|---|
| White window title bar `Audio Player` | `Main.qml` (`Window.title`) | `title: qsTr("Audio Player")` — the OS window chrome |
| Top app title `Audio Player` + Info action | `components/AppHeader.qml` | Shared header; `actionText: "Info"` emits `actionClicked()` |
| Square artwork with headphones + waveform | `components/PlayerArtwork.qml` | Asset-free artwork: dark tile, disc + `♪`, waveform bars; `playing` tints it with `Theme.accent` |
| `Unknown Title` + artist/meta to the right | `components/TrackInfo.qml` | `title`, `subtitle`, `meta`; default `"Unknown Title"` until a track is loaded |
| `00:00` · seek slider · `00:00` timeline | `components/SeekBar.qml` | One row: elapsed time, `Slider`, total duration; dragging previews elapsed time; release emits `seekRequested(seconds)` |
| Blue folder/radio source buttons | `components/TransportControls.qml` | Source row: `Open…` loads a demo track, `Radio` reports demo mode |
| Circular previous / play / stop / next buttons | `components/TransportControls.qml` | Four `RoundButton`s; disabled until `hasTrack`; emit `previousRequested()`, `playPauseRequested()`, `stopRequested()`, `nextRequested()` |
| Speaker icon + cyan volume slider + `60%` | `components/VolumeControl.qml` | Starts at `60%`; live percentage; emits `volumeChanged(percent)` |
| Bottom status strip | `components/StatusBar.qml` | Shared status message + right hint (`"Vol 60% · 3 screens"`) |
| (InfoScreen cards, not in the screenshot) | `components/InfoCard.qml` | Reused four times by `InfoScreen` for the screen map, region list, project tree and navigation flow |

### Step C — Host the screens in one tiny shell

`Main.qml` is not a screen. It owns the `Window` and the `StackView`, creates one `Component` per screen, and reacts to each screen's navigation signal:

```text
Main.qml (app shell)
└── Window (title "Audio Player" — OS title bar)
    └── StackView
        ├── initialItem: SplashScreen
        │       onFinished  → stack.replace(homeComponent)   // no back to splash
        ├── HomeScreen
        │       onOpenInfo  → stack.push(infoComponent)
        └── InfoScreen
                onBack      → stack.pop()
```

Why `replace` for Splash and `push` / `pop` for Info?

- `replace` removes Splash from the stack, so pressing Back from Home can never return to a finished splash.
- `push` adds Info on top of Home; Home remains alive underneath with its playback state; `pop` returns to it.

Screens never reference `StackView` or `Main.qml`. They only emit navigation signals; the shell decides what those signals mean. That keeps screens reusable in a different shell (`SwipeView`, `TabBar`, tests).

---

## 2. Key properties and API

### Screens and shell — contract

| File | Type | Public API | Owns state? | Knows about shell? |
|---|---|---|---|---|
| `Main.qml` | `Window` + `StackView` | `stack` (private), 3 inline `Component`s | No screen state; navigation only | Yes — it *is* the shell |
| `screens/SplashScreen.qml` | Screen 1 | `signal finished()`, `bootProgress` read-only usage, `finish()` | Boot timer + animation only | No — emits `finished()` |
| `screens/HomeScreen.qml` | Screen 2 | `signal openInfo()`, playback properties (`hasTrack`, `playing`, `trackTitle`, `duration`, `position`, `volumePercent`, ...), methods | **Yes — single source of truth for playback** | No — emits `openInfo()` |
| `screens/InfoScreen.qml` | Screen 3 | `signal back()` | No (read-only) | No — emits `back()` |

### Shared components — public API

| Component | Properties (with defaults) | Signals | Used by |
|---|---|---|---|
| `AppHeader.qml` | `title`, `subtitle`, `actionText: ""`, `showBack: false`, `backText: "← Back"` | `actionClicked()`, `backClicked()` | Home, Info |
| `PlayerArtwork.qml` | `playing: false`, `glyph: "♪"` | — | Home |
| `TrackInfo.qml` | `title: "Unknown Title"`, `subtitle: "Unknown Artist"`, `meta: "Unknown Type"` | — | Home |
| `SeekBar.qml` | `position: 0`, `duration: 0` | `seekRequested(real seconds)` | Home |
| `TransportControls.qml` | `hasTrack: false`, `playing: false` | `openRequested()`, `radioRequested()`, `previousRequested()`, `playPauseRequested()`, `stopRequested()`, `nextRequested()` | Home |
| `VolumeControl.qml` | `initialPercent: 60`, `readonly percent` | `volumeChanged(int percent)` | Home |
| `StatusBar.qml` | `message: "Ready"`, `hint: ""`, `dotColor: Theme.success` | — | Home, Info |
| `InfoCard.qml` | `title: "Card title"`, `body: "Card body"`, `accent: Theme.accent` | — | Info (×4) |

### Design tokens used from `Theme.qml`

| Category | Tokens |
|---|---|
| Colors | `bg`, `surface`, `surfaceRaised`, `surfaceHover`, `artworkBg`, `border`, `textPrimary`, `textSecondary`, `textMuted`, `accent`, `accentHover`, `accentPressed`, `accentAlt`, `success`, `danger` |
| Spacing | `spacingTiny: 4`, `spacingSmall: 8`, `spacingMedium: 16`, `spacingLarge: 24`, `spacingXLarge: 32` |
| Radii | `radiusSmall: 8`, `radiusMedium: 14`, `radiusLarge: 22` |
| Typography | `fontTiny: 11`, `fontSmall: 12`, `fontMedium: 14`, `fontLarge: 20`, `fontTitle: 28`, `fontHero: 34` |

### Layout API used by the screens

| Property / pattern | Where | Why |
|---|---|---|
| `implicitHeight: 78` / `46` | `AppHeader`, `StatusBar` | Natural fixed bar height; the screen layout uses it without hard-coding numbers |
| `Layout.fillWidth: true` | Bars, `SeekBar`, `VolumeControl`, body column | Fill the screen width |
| `Layout.fillHeight: true` + spacer `Item`s | Both top and bottom of the Home body | Vertically center the player block in the remaining space |
| Spacer `Item { Layout.fillWidth: true }` on both sides of the artwork row | `HomeScreen` | Horizontally centers the artwork + `TrackInfo` pair at any window width |
| `Layout.maximumWidth: 760` / `420` | `SeekBar` / `VolumeControl` | Keep controls readable instead of stretching edge to edge |
| `implicitHeight: content.implicitHeight + Theme.spacingLarge * 2` | `InfoCard` | Card height follows its wrapped body text plus padding |
| `GridLayout { columns: 2 }` | `InfoScreen` | 2×2 card grid for the screen inventory/project map |
| `anchors.fill: parent` | Each screen root, `Main` → `StackView` | Propagate the window size down to the shell and screens |

### How the pieces scale with the screen count

Adding screen **4** (`SettingsScreen.qml`) touches exactly four places: create `screens/SettingsScreen.qml`, add it to `QML_FILES` in `CMakeLists.txt`, add a navigation signal + `Component` + `push`/`replace` in `Main.qml`, and update the inventory table/docs. Existing screens and shared components stay unchanged. When a screen itself grows multiple regions, make it a folder with one combining QML file and split regions inside it (topics 01 and 02) — the shell still sees one screen type.

---

## 3. Signals, methods and handlers

### Navigation signals (screens → shell)

| Signal | Declared in | Emitted by | Handled in `Main.qml` | Effect |
|---|---|---|---|---|
| `finished()` | `SplashScreen.qml` | 2 s boot `Timer` or `Skip →` button (`finish()` guard) | `onFinished: stack.replace(homeComponent)` | Swaps Splash for Home; Splash is gone from history |
| `openInfo()` | `HomeScreen.qml` | `AppHeader.onActionClicked` | `onOpenInfo: stack.push(infoComponent)` | Pushes Info over Home |
| `back()` | `InfoScreen.qml` | `AppHeader.onBackClicked` | `onBack: stack.pop()` | Pops Info, back to Home |

```qml
// Screen declares its intent, never imports StackView.
signal openInfo()

// Shell decides how to move.
Component {
    id: homeComponent
    HomeScreen {
        onOpenInfo: stack.push(infoComponent)
    }
}
```

### Component signals (child → screen)

| Signal | Declared in | Emitted from | Handled in `HomeScreen.qml` | Screen state changed |
|---|---|---|---|---|
| `actionClicked()` | `AppHeader` | Info button | `onActionClicked: home.openInfo()` | Emits navigation signal up to shell |
| `seekRequested(real seconds)` | `SeekBar` | Slider release / keyboard move | `onSeekRequested: (seconds) => home.seekTo(seconds)` | `position` clamped to `[0, duration]` |
| `openRequested()` | `TransportControls` | `Open…` button | `onOpenRequested: home.loadDemoTrack()` | Loads first demo track, `hasTrack = true`, duration 210 s, status text |
| `radioRequested()` | `TransportControls` | `Radio` button | `onRadioRequested: { statusMessage = "Radio — demo mode ..." }` | Status message only (no stream backend) |
| `previousRequested()` | `TransportControls` | `◀◀` `RoundButton` | `onPreviousRequested: home.cycleTrack(-1)` | Cycles track index backwards, keeps playing if it was playing |
| `playPauseRequested()` | `TransportControls` | center `RoundButton` | `onPlayPauseRequested: home.togglePlayback()` | Toggles `playing`, updates status |
| `stopRequested()` | `TransportControls` | `■` `RoundButton` | `onStopRequested: home.stopPlayback()` | `playing = false`, `position = 0`, updates status |
| `nextRequested()` | `TransportControls` | `▶▶` `RoundButton` | `onNextRequested: home.cycleTrack(1)` | Cycles track index forwards, keeps playing if it was playing |
| `volumeChanged(int percent)` | `VolumeControl` | `Slider.onMoved` | `onVolumeChanged: (percent) => home.volumePercent = percent` | Updates live percentage and status hint |
| `backClicked()` | `AppHeader` | Back button (`InfoScreen`) | `onBackClicked: root.back()` | Emits navigation signal up to shell |

### Screen methods

| Function | File | What it does |
|---|---|---|
| `finish()` | `SplashScreen.qml` | Sets `_booted` guard and emits `finished()` once (Timer + Skip cannot double-fire) |
| `formatTime(seconds)` | `SeekBar.qml`, `HomeScreen.qml` | Formats seconds as `mm:ss` for labels/status messages |
| `loadDemoTrack()` | `HomeScreen.qml` | Loads `demoQueue[trackIndex]` into the screen state; resets `position = 0` |
| `cycleTrack(delta)` | `HomeScreen.qml` | Moves to previous/next demo track, wrapping modulo queue length; keeps playback state |
| `togglePlayback()` | `HomeScreen.qml` | Requires a loaded track; toggles `playing` and updates status |
| `stopPlayback()` | `HomeScreen.qml` | Stops playback, resets position to 0, updates status |
| `seekTo(seconds)` | `HomeScreen.qml` | Clamps target position into `[0, duration]` |

### Data flow summary

```text
                Main.qml (shell: Window + StackView)
                   │ push / pop / replace
                   ▼
        ┌──────────────────────────────┐
        │ HomeScreen.qml               │  ← single source of truth
        │ hasTrack, playing, position, │     for playback state
        │ duration, volumePercent, ... │
        └───┬───────────┬──────────┬───┘
   props    │    props  │  props   │   props
   down     ▼           ▼          ▼   down
  PlayerArtwork      SeekBar   TransportControls   VolumeControl
                        │           │                  │
                        └───────────┴──────────────────┘
                         signals up (seek/open/play/stop/next/volume)
```

Sibling components never reference each other. `SeekBar` does not call `TransportControls`; `PlayerArtwork` does not read `TrackInfo`. They only receive properties from `HomeScreen` and emit signals back to it. The `Timer` in `HomeScreen` simulates a playback clock (500 ms tick while `playing && hasTrack`); in a real app its signal would come from a C++ media-player backend.

---

## 4. How the example is built

### Project structure

```text
07.Multi_Screen_App_Structure/
├── README.md
├── images/
│   ├── splash-screen.png       ← captured Screen 1
│   ├── home-audio-player.png   ← captured Screen 2 (Audio Player)
│   └── info-screen.png         ← captured Screen 3
└── example/
    ├── CMakeLists.txt          # Qt6 Quick/QuickControls2/QuickLayouts; singleton property; 13 QML_FILES
    ├── main.cpp                # QGuiApplication + QQmlApplicationEngine::loadFromModule
    ├── Main.qml                # app shell: Window + StackView, 3 inline screen Components
    ├── Theme.qml               # design-token singleton (pragma Singleton + QtObject)
    ├── qmldir                  # preview helper: singleton Theme 1.0 Theme.qml
    ├── screens/
    │   ├── SplashScreen.qml    # Screen 1 — one file, no components
    │   ├── HomeScreen.qml      # Screen 2 — Audio Player composition + playback state
    │   └── InfoScreen.qml      # Screen 3 — InfoCard grid, read-only
    └── components/
        ├── AppHeader.qml
        ├── PlayerArtwork.qml
        ├── TrackInfo.qml
        ├── SeekBar.qml
        ├── TransportControls.qml
        ├── VolumeControl.qml
        ├── StatusBar.qml
        └── InfoCard.qml
```

**Count:** 3 screens + 8 shared component files + 1 shell + 1 theme singleton = **13 QML files**. The Audio Player HomeScreen itself composes **7 components** (including shared `AppHeader` and `StatusBar`); `InfoCard` is shared by InfoScreen (4 instances) and `AppHeader`/`StatusBar` are shared by Home and Info.

### Screen inventory drives the folder tree

Every screen in the inventory gets exactly one file in `screens/`:

- **SplashScreen** is simple → stays one file with no imports from `components/`.
- **HomeScreen** is the rich case study → composes 7 components; owns the playback state; emits `openInfo()`.
- **InfoScreen** is read-only → composes `AppHeader` (with Back), four `InfoCard`s and `StatusBar`; emits `back()`.

Components live in `components/` so both HomeScreen and InfoScreen can reuse `AppHeader` / `StatusBar`, and so the Audio Player pieces are isolated in their own small files. Components never import screens.

### CMake and preview setup

`CMakeLists.txt` does three important things:

1. **Registers the singleton before the module:**
   ```cmake
   set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
   qt_add_qml_module(appMultiScreenAppStructureExample
       URI MultiScreenAppStructureExample
       VERSION 1.0
       QML_FILES
           Main.qml
           Theme.qml
           screens/SplashScreen.qml
           screens/HomeScreen.qml
           screens/InfoScreen.qml
           components/AppHeader.qml
           components/PlayerArtwork.qml
           components/TrackInfo.qml
           components/SeekBar.qml
           components/TransportControls.qml
           components/VolumeControl.qml
           components/StatusBar.qml
           components/InfoCard.qml
   )
   ```
   The generated build `qmldir` contains `singleton Theme 1.0 Theme.qml` plus one entry per nested screen/component file.

2. **Lists every nested QML file in `QML_FILES`** — forgetting a screen or component makes source preview work while the built app fails with `Type ... is not a type`.

3. **Links the needed Qt modules:** `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`.

For source-tree previews (`qml Main.qml`, no CMake), the example adds:

- `example/qmldir` with `singleton Theme 1.0 Theme.qml` (preview helper only; not in `QML_FILES`),
- `import "."` and `import "screens"` in `Main.qml`,
- `import ".."` and `import "../components"` in screens,
- `import ".."` in components to resolve `Theme`.

In the CMake module all listed types are registered by base name, so those directory imports are harmless.

### Navigation and screen-count flow

```text
App launch
   │
   ▼
SplashScreen (auto-finish 2 s or Skip)
   │ finished() ──► Main.stack.replace(homeComponent)
   ▼
HomeScreen (Audio Player; playback state stays here)
   │ openInfo() ──► Main.stack.push(infoComponent)
   ▼
InfoScreen (read-only screen map/project tree)
   │ back() ──► Main.stack.pop()
   ▼
HomeScreen (same instance, playback state preserved)
```

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below.

**Preview gallery (captured from the running example):**

| Screen 1 — Splash | Screen 2 — Home / Audio Player | Screen 3 — Info |
|---|---|---|
| [![Splash screen with logo, title, progress bar and Skip button](images/splash-screen.png)](images/splash-screen.png)<br>**SplashScreen** — one file, no shared components | [![Audio Player HomeScreen with artwork, Unknown Title, seek bar, source/transport buttons and volume](images/home-audio-player.png)](images/home-audio-player.png)<br>**HomeScreen** — Audio Player split into 7 components | [![Info screen with four cards for screen inventory, regions, project structure and navigation](images/info-screen.png)](images/info-screen.png)<br>**InfoScreen** — shared cards, read-only |

> **Build & run:** open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`. CMake target: `appMultiScreenAppStructureExample`; QML module URI: `MultiScreenAppStructureExample`.

### `Main.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : multi-screen app structure — screen inventory + Audio Player case study.
// Goal  : count and name the screens first, then let ONE tiny app shell host
//         them in a StackView. Screens never navigate themselves: they emit
//         navigation signals and Main.qml decides how to move.
//
// Screen inventory (3 screens):
//   1. SplashScreen  — boot/branding; emits finished()
//   2. HomeScreen    — the Audio Player layout (the screenshot case study);
//                      emits openInfo()
//   3. InfoScreen    — screen map + project structure; emits back()
//
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// Bound component behavior: lets the inline Components below reference the
// outer `stack` id cleanly (Qt 6 best practice; keeps qmllint quiet).
pragma ComponentBehavior: Bound

// QtQuick: Window.
import QtQuick

// QtQuick.Controls: StackView.
import QtQuick.Controls

// Local qmldir: resolves the Theme singleton when previewing with `qml Main.qml`.
// In the CMake module the type is also registered, so this import is harmless.
import "."

// Directory import so `qml Main.qml` finds SplashScreen, HomeScreen, InfoScreen.
// In the CMake module they are registered by base name as well.
import "screens"

// Root OS window = the app shell. It contains NO screen layout of its own.
Window {
    id: root

    width: 1020
    height: 760
    minimumWidth: 760
    minimumHeight: 640
    visible: true
    title: qsTr("Audio Player")
    color: Theme.bg

    // ------------------------------------------------------------------------
    // Navigation shell: one StackView hosts every screen in the inventory.
    // ------------------------------------------------------------------------
    StackView {
        id: stack
        anchors.fill: parent
        initialItem: splashComponent
    }

    // ------------------------------------------------------------------------
    // Screen 1 — Splash. `replace` swaps it for Home, so Back never returns
    // to the splash screen.
    // ------------------------------------------------------------------------
    Component {
        id: splashComponent

        SplashScreen {
            onFinished: stack.replace(homeComponent)
        }
    }

    // ------------------------------------------------------------------------
    // Screen 2 — Home (Audio Player). It asks to open Info; the shell pushes.
    // ------------------------------------------------------------------------
    Component {
        id: homeComponent

        HomeScreen {
            onOpenInfo: stack.push(infoComponent)
        }
    }

    // ------------------------------------------------------------------------
    // Screen 3 — Info. It asks to go back; the shell pops it.
    // ------------------------------------------------------------------------
    Component {
        id: infoComponent

        InfoScreen {
            onBack: stack.pop()
        }
    }
}
```

### `Theme.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure / example / Theme.qml
// ----------------------------------------------------------------------------
// The THEME singleton: every color, spacing, radius and font size used by the
// multi-screen Audio Player example lives in this one file.
//
// `pragma Singleton` + QtObject => one shared instance, read as `Theme.bg`,
// `Theme.accent`, ... from screens and components without creating anything.
//
// CMake note: CMakeLists.txt has
//   set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
// BEFORE qt_add_qml_module(...). For `qml Main.qml` previews the local qmldir
// registers `singleton Theme 1.0 Theme.qml`.
// ============================================================================

pragma Singleton

// QtQuick: provides QtObject.
import QtQuick

QtObject {
    // ------------------------------------------------------------------------
    // COLORS — semantic names, shared by all 3 screens and every component
    // ------------------------------------------------------------------------
    readonly property color bg: "#12141c"             // window / screen background
    readonly property color surface: "#171a24"        // header / footer / panels
    readonly property color surfaceRaised: "#1c1f2b"  // cards on top of panels
    readonly property color surfaceHover: "#232838"   // hovered interactive surface
    readonly property color artworkBg: "#0d0f15"      // player artwork backdrop
    readonly property color border: "#2f3547"         // dividers and outlines
    readonly property color textPrimary: "#ffffff"    // titles and values
    readonly property color textSecondary: "#9aa5ce"  // supporting text
    readonly property color textMuted: "#7c86a8"      // captions and hints
    readonly property color accent: "#7aa2f7"         // primary action color
    readonly property color accentHover: "#93b4fa"    // hovered primary action
    readonly property color accentPressed: "#5d85e0"  // pressed primary action
    readonly property color accentAlt: "#e79ac4"      // secondary highlight
    readonly property color success: "#5fd39a"        // playing / ready status
    readonly property color danger: "#f7768e"         // error / stop highlight

    // ------------------------------------------------------------------------
    // SPACING SCALE
    // ------------------------------------------------------------------------
    readonly property int spacingTiny: 4
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 16
    readonly property int spacingLarge: 24
    readonly property int spacingXLarge: 32

    // ------------------------------------------------------------------------
    // CORNER RADII
    // ------------------------------------------------------------------------
    readonly property int radiusSmall: 8
    readonly property int radiusMedium: 14
    readonly property int radiusLarge: 22

    // ------------------------------------------------------------------------
    // TYPOGRAPHY (pixel sizes)
    // ------------------------------------------------------------------------
    readonly property int fontTiny: 11
    readonly property int fontSmall: 12
    readonly property int fontMedium: 14
    readonly property int fontLarge: 20
    readonly property int fontTitle: 28
    readonly property int fontHero: 34
}
```

### `qmldir`

```text
singleton Theme 1.0 Theme.qml
```

### `screens/SplashScreen.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / screens/SplashScreen.qml
// ----------------------------------------------------------------------------
// SCREEN 1 of 3 — Splash.
//
// Structure:
//   ┌──────────────────────────────────────────────┐
//   │ centered hero: logo + app title + tagline    │
//   │ animated progress bar + percentage           │
//   │ Skip button                                  │
//   │ footer: "Screen 1 of 3 · SplashScreen.qml"   │
//   └──────────────────────────────────────────────┘
//
// A splash screen is simple, so it stays ONE file with no shared components.
// It owns only its boot progress and emits finished() when it is done; the app
// shell (Main.qml) listens and replaces it with HomeScreen.
// ============================================================================

// QtQuick: Rectangle, Timer, NumberAnimation, anchors.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    color: Theme.bg

    // ------------------------------------------------------------------------
    // Public API: navigation intent only. The splash never touches StackView.
    // ------------------------------------------------------------------------
    signal finished()

    // Guards against emitting finished() twice (timer + Skip button).
    property bool _booted: false
    property real bootProgress: 0

    function finish() {
        if (_booted)
            return
        _booted = true
        root.finished()
    }

    // Auto-finish after a short boot delay and animate the progress bar.
    Timer {
        interval: 2000
        running: true
        repeat: false
        onTriggered: root.finish()
    }

    NumberAnimation {
        target: root
        property: "bootProgress"
        from: 0
        to: 1
        duration: 1700
        easing.type: Easing.InOutQuad
        running: true
    }

    // Decorative backdrop disc (purely visual, private).
    Rectangle {
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height) * 0.72
        height: width
        radius: width / 2
        color: Theme.surface
        opacity: 0.45
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: Math.min(parent.width - 120, 460)
        spacing: Theme.spacingMedium

        // Logo: rounded disc + music note (no external image asset needed).
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 112
            Layout.preferredHeight: 112
            radius: 56
            color: Theme.surfaceRaised
            border.color: Theme.accent
            border.width: 2

            Label {
                anchors.centerIn: parent
                text: "♪"
                color: Theme.accent
                font.pixelSize: 52
                font.bold: true
            }
        }

        Label {
            Layout.fillWidth: true
            text: "Audio Player"
            color: Theme.textPrimary
            font.pixelSize: Theme.fontHero
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }

        Label {
            Layout.fillWidth: true
            text: "Multi-screen QML app · Splash → Home → Info"
            color: Theme.textSecondary
            font.pixelSize: Theme.fontMedium
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
        }

        Item { Layout.preferredHeight: Theme.spacingSmall }

        // Progress bar drawn from rectangles so it works with every style.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 8
            radius: 4
            color: Theme.surfaceRaised
            border.color: Theme.border
            border.width: 1

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * root.bootProgress
                radius: 4
                color: Theme.accent
            }
        }

        Label {
            Layout.fillWidth: true
            text: Math.round(root.bootProgress * 100) + "%"
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
            horizontalAlignment: Text.AlignHCenter
        }

        Button {
            Layout.alignment: Qt.AlignHCenter
            text: "Skip →"
            onClicked: root.finish()
        }
    }

    // Footer labels (private implementation).
    Label {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spacingLarge
        text: "Screen 1 of 3 · SplashScreen.qml"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }

    Label {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.spacingLarge
        text: "Simple screen: one file, no header/components"
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
    }
}
```

### `screens/HomeScreen.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / screens/HomeScreen.qml
// ----------------------------------------------------------------------------
// SCREEN 2 of 3 — Home / Audio Player (the screenshot case study).
//
// Structure (top to bottom):
//   ┌─────────────────────────────────────────────────────┐
//   │ AppHeader            "Audio Player" title + Info    │
//   ├─────────────────────────────────────────────────────┤
//   │ body                                                 │
//   │   Row: PlayerArtwork (audio icon) + TrackInfo        │
//   │   SeekBar             elapsed · slider · total       │
//   │   TransportControls   Open · Radio / Prev Play Stop Next│
//   │   VolumeControl       Vol · slider · 60%             │
//   ├─────────────────────────────────────────────────────┤
//   │ StatusBar            status message + volume hint    │
//   └─────────────────────────────────────────────────────┘
//
// This screen is the single source of truth for playback state. Components
// receive data DOWN through properties and report intent UP through signals.
// Navigation (openInfo) is also a signal; Main.qml pushes InfoScreen.
// ============================================================================

// QtQuick: Rectangle, Timer.
import QtQuick

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme singleton (local qmldir for preview).
import ".."

// Shared components used by this screen.
import "../components"

Rectangle {
    id: home

    color: Theme.bg

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal openInfo()

    // ------------------------------------------------------------------------
    // Screen-level state — single source of truth for the Audio Player screen.
    // Initial values match the reference screenshot: Unknown Title, 00:00 and
    // volume 60%.
    // ------------------------------------------------------------------------
    property bool hasTrack: false
    property bool playing: false
    property int trackIndex: 0
    property string trackTitle: "Unknown Title"
    property string trackSubtitle: "Unknown Artist"
    property string trackMeta: "Unknown Type"
    property string trackFile: ""
    property real duration: 0          // seconds
    property real position: 0          // seconds
    property int volumePercent: 60
    property string statusMessage: "No file loaded — press Open to load a demo track"

    // Two dummy tracks demonstrate Next / Previous without any audio backend.
    readonly property var demoQueue: [
        {
            title: "Midnight Drive",
            subtitle: "Demo Artist",
            meta: "MP3 · Demo Album",
            file: "midnight_drive.mp3",
            duration: 210
        },
        {
            title: "Second Wind",
            subtitle: "Demo Artist",
            meta: "MP3 · Single",
            file: "second_wind.mp3",
            duration: 185
        }
    ]

    // "mm:ss" formatter used by the status line and by loadDemoTrack().
    function formatTime(seconds) {
        var total = Math.max(0, Math.floor(seconds))
        var minutes = Math.floor(total / 60)
        var secs = total % 60
        return (minutes < 10 ? "0" : "") + minutes + ":" + (secs < 10 ? "0" : "") + secs
    }

    function loadDemoTrack() {
        var track = demoQueue[home.trackIndex]
        hasTrack = true
        playing = false
        trackTitle = track.title
        trackSubtitle = track.subtitle
        trackMeta = track.meta
        trackFile = track.file
        duration = track.duration
        position = 0
        statusMessage = "Ready — " + trackFile + " (" + formatTime(duration) + ")"
    }

    function cycleTrack(delta) {
        if (!hasTrack) {
            statusMessage = "Press Open first to load a demo track"
            return
        }
        var wasPlaying = playing
        trackIndex = (trackIndex + delta + demoQueue.length) % demoQueue.length
        loadDemoTrack()

        // Keep playing if the user was playing when Next/Previous was pressed.
        if (wasPlaying) {
            playing = true
            statusMessage = "Playing — " + trackTitle
        }
    }

    function togglePlayback() {
        if (!hasTrack) {
            statusMessage = "No file loaded — press Open first"
            return
        }
        playing = !playing
        statusMessage = playing ? "Playing — " + trackTitle
                                : "Paused — " + trackTitle
    }

    function stopPlayback() {
        playing = false
        position = 0
        statusMessage = hasTrack ? "Stopped — " + trackTitle
                                 : "No file loaded — press Open to load a demo track"
    }

    function seekTo(seconds) {
        position = Math.max(0, Math.min(seconds, duration))
    }

    // ------------------------------------------------------------------------
    // Simulated playback clock: advances the screen's `position` once per tick.
    // A real app would replace this Timer with a MediaPlayer backend signal.
    // ------------------------------------------------------------------------
    Timer {
        interval: 500
        repeat: true
        running: home.playing && home.hasTrack
        onTriggered: {
            if (home.position + 0.5 >= home.duration) {
                home.position = home.duration
                home.playing = false
                home.statusMessage = "Finished — " + home.trackTitle
            } else {
                home.position += 0.5
            }
        }
    }

    // ------------------------------------------------------------------------
    // Screen composition
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AppHeader {
            Layout.fillWidth: true
            title: "Audio Player"
            subtitle: "HomeScreen — player layout split into 7 components"
            actionText: "Info"
            onActionClicked: home.openInfo()
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: Theme.spacingXLarge
            Layout.rightMargin: Theme.spacingXLarge
            Layout.topMargin: Theme.spacingMedium
            Layout.bottomMargin: Theme.spacingMedium
            spacing: Theme.spacingMedium

            Item { Layout.fillHeight: true }

            // Artwork + metadata row (the screenshot's icon + title block).
            // Spacer items on both sides keep the pair horizontally centered.
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXLarge

                Item { Layout.fillWidth: true }

                PlayerArtwork {
                    Layout.preferredWidth: 180
                    Layout.preferredHeight: 180
                    playing: home.playing
                }

                TrackInfo {
                    Layout.preferredWidth: 380
                    title: home.trackTitle
                    subtitle: home.trackSubtitle
                    meta: home.trackMeta
                }

                Item { Layout.fillWidth: true }
            }

            // Elapsed time + progress slider + total time.
            SeekBar {
                Layout.fillWidth: true
                Layout.maximumWidth: 760
                Layout.alignment: Qt.AlignHCenter
                position: home.position
                duration: home.duration
                onSeekRequested: (seconds) => home.seekTo(seconds)
            }

            // Open / Radio source buttons + Previous · Play/Pause · Stop · Next.
            TransportControls {
                Layout.alignment: Qt.AlignHCenter
                hasTrack: home.hasTrack
                playing: home.playing
                onOpenRequested: home.loadDemoTrack()
                onRadioRequested: {
                    home.statusMessage = "Radio — demo mode (no streaming backend)"
                }
                onPreviousRequested: home.cycleTrack(-1)
                onPlayPauseRequested: home.togglePlayback()
                onStopRequested: home.stopPlayback()
                onNextRequested: home.cycleTrack(1)
            }

            // Volume label + slider + live percentage (starts at 60%).
            VolumeControl {
                Layout.fillWidth: true
                Layout.maximumWidth: 420
                Layout.alignment: Qt.AlignHCenter
                initialPercent: home.volumePercent
                onVolumeChanged: (percent) => home.volumePercent = percent
            }

            Item { Layout.fillHeight: true }
        }

        StatusBar {
            Layout.fillWidth: true
            message: home.statusMessage
            hint: "Vol " + home.volumePercent + "% · 3 screens"
            dotColor: home.playing ? Theme.success
                                   : (home.hasTrack ? Theme.accent : Theme.textMuted)
        }
    }
}
```

### `screens/InfoScreen.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / screens/InfoScreen.qml
// ----------------------------------------------------------------------------
// SCREEN 3 of 3 — Info.
//
// Structure:
//   ┌─────────────────────────────────────────────────────┐
//   │ AppHeader      "Track & App Info" + ← Back           │
//   ├─────────────────────────────────────────────────────┤
//   │ GridLayout (2 columns) of InfoCard components:       │
//   │   1. Screen inventory — 3 screens                    │
//   │   2. HomeScreen regions — the Audio Player split     │
//   │   3. Project structure — shell/screens/components    │
//   │   4. Navigation flow — signals handled by Main.qml   │
//   ├─────────────────────────────────────────────────────┤
//   │ StatusBar                                            │
//   └─────────────────────────────────────────────────────┘
//
// A read-only screen: it owns no application state. It reuses AppHeader,
// InfoCard and StatusBar, and emits back() so the shell can pop it.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Layouts: ColumnLayout, GridLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme singleton (local qmldir for preview).
import ".."

// Shared components.
import "../components"

Rectangle {
    id: root

    color: Theme.bg

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal back()

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AppHeader {
            Layout.fillWidth: true
            title: "Track & App Info"
            subtitle: "InfoScreen — read-only screen map and project structure"
            showBack: true
            backText: "← Back to Player"
            onBackClicked: root.back()
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: Theme.spacingLarge
            spacing: Theme.spacingMedium

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: Theme.spacingMedium
                rowSpacing: Theme.spacingMedium

                InfoCard {
                    Layout.fillWidth: true
                    title: "1 · Screen inventory — 3 screens"
                    body: "SplashScreen → boot, branding and progress.\nHomeScreen → Audio Player (the screenshot layout).\nInfoScreen → this screen map and project structure.\nDialogs, popups and error banners are overlays — not screens in the count."
                    accent: Theme.accent
                }

                InfoCard {
                    Layout.fillWidth: true
                    title: "2 · HomeScreen regions (Audio Player)"
                    body: "AppHeader · PlayerArtwork · TrackInfo · SeekBar · TransportControls · VolumeControl · StatusBar.\nEach region is one file in components/ and only HomeScreen knows the playback state."
                    accent: Theme.success
                }

                InfoCard {
                    Layout.fillWidth: true
                    title: "3 · Project structure"
                    body: "Main.qml = app shell (Window + StackView).\nscreens/ = one file per navigable screen.\ncomponents/ = reusable pieces shared by screens.\nTheme.qml = design tokens singleton.\nCMakeLists.txt lists every QML path in QML_FILES."
                    accent: Theme.accentAlt
                }

                InfoCard {
                    Layout.fillWidth: true
                    title: "4 · Navigation flow"
                    body: "SplashScreen --finished()--> stack.replace(HomeScreen)\nHomeScreen --openInfo()--> stack.push(InfoScreen)\nInfoScreen --back()--> stack.pop()\nScreens emit signals; only Main.qml calls StackView."
                    accent: Theme.accent
                }
            }

            Item { Layout.fillHeight: true }
        }

        StatusBar {
            Layout.fillWidth: true
            message: "Info screen — no playback state, only shared header/cards/footer"
            hint: "3 screens · StackView"
            dotColor: Theme.accent
        }
    }
}
```

### `components/AppHeader.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/AppHeader.qml
// ----------------------------------------------------------------------------
// Shared top bar used by HomeScreen and InfoScreen.
//
// Public API:
//   properties : title, subtitle, actionText ("" hides the action button),
//                showBack, backText
//   signals    : actionClicked(), backClicked()
//
// The header only reports clicks; the screen decides what they mean.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme singleton from the local qmldir during `qml` preview.
import ".."

Rectangle {
    id: root

    implicitHeight: 78
    color: Theme.surface

    // ------------------------------------------------------------------------
    // Public API (all with defaults so AppHeader {} is valid on its own)
    // ------------------------------------------------------------------------
    property string title: "Screen title"
    property string subtitle: "Screen subtitle"
    property string actionText: ""       // e.g. "Info"; empty hides the button
    property bool showBack: false
    property string backText: "← Back"

    signal actionClicked()
    signal backClicked()

    // Bottom divider between the header and the screen body.
    Rectangle {
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.border
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingLarge
        anchors.rightMargin: Theme.spacingLarge
        spacing: Theme.spacingMedium

        // Optional Back button (used by InfoScreen).
        Button {
            visible: root.showBack
            text: root.backText
            onClicked: root.backClicked()
        }

        // Accent bar.
        Rectangle {
            Layout.preferredWidth: 8
            Layout.preferredHeight: 40
            radius: 4
            color: Theme.accent
        }

        // Title + subtitle column fills the remaining width.
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Label {
                Layout.fillWidth: true
                text: root.title
                color: Theme.textPrimary
                font.pixelSize: Theme.fontLarge + 2
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                Layout.fillWidth: true
                text: root.subtitle
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideRight
            }
        }

        // Optional action button (used by HomeScreen for "Info").
        Button {
            visible: root.actionText.length > 0
            text: root.actionText
            onClicked: root.actionClicked()
        }
    }
}
```

### `components/PlayerArtwork.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/PlayerArtwork.qml
// ----------------------------------------------------------------------------
// The album-art / waveform block of the Audio Player HomeScreen.
//
// In the reference media-player screenshot this is the big audio icon next to
// the track metadata. The example has no image assets, so it draws a vinyl-like
// disc, a music note and a small waveform from rectangles.
//
// Public API:
//   property bool playing : tints the artwork and waveform with the accent
//   property string glyph : center symbol (default "♪")
// ============================================================================

// Bound behavior: the Repeater delegate below reads the outer `root.playing`.
pragma ComponentBehavior: Bound

// QtQuick: Rectangle, Row, Repeater.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    property bool playing: false
    property string glyph: "♪"

    implicitWidth: 180
    implicitHeight: 180
    radius: Theme.radiusLarge
    color: Theme.artworkBg
    border.width: root.playing ? 2 : 1
    border.color: root.playing ? Theme.accent : Theme.border

    // Inner disc.
    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 0.68
        height: width
        radius: width / 2
        color: Theme.surfaceRaised
        border.width: 1
        border.color: Theme.border

        Label {
            anchors.centerIn: parent
            text: root.glyph
            color: root.playing ? Theme.accent : Theme.textSecondary
            font.pixelSize: parent.height * 0.36
            font.bold: true
        }
    }

    // Small waveform strip near the bottom edge.
    Row {
        id: waveRow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.spacingMedium
        height: 30
        spacing: 4

        Repeater {
            // Fixed bar heights (in px) so the component stays asset-free.
            model: [10, 20, 30, 16, 26, 12, 22, 12, 18, 8]

            delegate: Rectangle {
                required property int modelData

                width: 4
                height: modelData
                radius: 2
                y: waveRow.height - height
                color: root.playing ? Theme.accent : Theme.textMuted
            }
        }
    }
}
```

### `components/TrackInfo.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/TrackInfo.qml
// ----------------------------------------------------------------------------
// The track-metadata block of the Audio Player HomeScreen: title, artist/author
// and a small meta line (type / format / filename).
//
// Matches the screenshot's metadata column next to the audio icon: it starts
// with "Unknown Title" until a track is loaded.
//
// Public API:
//   property string title    : main track title
//   property string subtitle : artist / author line
//   property string meta     : optional third line; hidden when empty
// ============================================================================

// QtQuick: Item.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

ColumnLayout {
    id: root

    property string title: "Unknown Title"
    property string subtitle: "Unknown Artist"
    property string meta: "Unknown Type"

    spacing: 2

    Label {
        Layout.fillWidth: true
        text: root.title
        color: Theme.textPrimary
        font.pixelSize: Theme.fontTitle
        font.bold: true
        elide: Text.ElideRight
    }

    Label {
        Layout.fillWidth: true
        text: root.subtitle
        color: Theme.textSecondary
        font.pixelSize: Theme.fontMedium
        elide: Text.ElideRight
    }

    Label {
        Layout.fillWidth: true
        visible: root.meta.length > 0
        text: root.meta
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        elide: Text.ElideRight
    }
}
```

### `components/SeekBar.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/SeekBar.qml
// ----------------------------------------------------------------------------
// The progress row of the Audio Player screenshot: elapsed time, a Slider and
// the total duration. While the user drags, the elapsed label previews the
// handle position; releasing emits seekRequested(seconds) so the screen can
// move its single `position` state.
//
// Public API:
//   property real position : current playback position in seconds (input)
//   property real duration : total track duration in seconds (input)
//   signal seekRequested(real seconds)
//
// Layout: elapsed time · slider · total time in ONE row, like the screenshot's
// 00:00 ─────●───── 00:00 timeline.
// ============================================================================

// QtQuick: Item.
import QtQuick

// QtQuick.Controls: Label, Slider.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

RowLayout {
    id: root

    property real position: 0
    property real duration: 0

    signal seekRequested(real seconds)

    // "mm:ss" formatting, shared by both labels.
    function formatTime(seconds) {
        var total = Math.max(0, Math.floor(seconds))
        var minutes = Math.floor(total / 60)
        var secs = total % 60
        return (minutes < 10 ? "0" : "") + minutes + ":" + (secs < 10 ? "0" : "") + secs
    }

    spacing: Theme.spacingSmall

    // Elapsed time on the left (previews the handle while dragging).
    Label {
        Layout.preferredWidth: 40
        text: root.formatTime(slider.pressed ? slider.value : root.position)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignLeft
    }

    Slider {
        id: slider

        Layout.fillWidth: true
        enabled: root.duration > 0
        from: 0
        to: Math.max(1, root.duration)

        // Follow playback only while the user is not dragging. Binding on value
        // keeps the handle in sync after a drag or a keyboard move.
        Binding on value {
            when: !slider.pressed
            value: root.position
            restoreMode: Binding.RestoreNone
        }

        // Seek once, when the handle is released.
        onPressedChanged: {
            if (!pressed && root.duration > 0)
                root.seekRequested(value)
        }

        // Keyboard arrows move without pressing: seek immediately.
        onMoved: {
            if (!pressed && root.duration > 0)
                root.seekRequested(value)
        }
    }

    // Total duration on the right.
    Label {
        Layout.preferredWidth: 40
        text: root.formatTime(root.duration)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignRight
    }
}
```

### `components/TransportControls.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/TransportControls.qml
// ----------------------------------------------------------------------------
// The playback buttons from the media-player screenshot:
//   Open / Previous / Play-Pause / Stop / Next
//
// It is a stateless control component: it receives booleans (hasTrack, playing)
// and emits signals for what the user wants. HomeScreen owns the real state.
//
// Public API:
//   property bool hasTrack : enables Previous / Play / Stop / Next
//   property bool playing  : switches the middle button between Play and Pause
//   signals: openRequested(), radioRequested(), previousRequested(),
//            playPauseRequested(), stopRequested(), nextRequested()
// ============================================================================

// QtQuick: base QML types.
import QtQuick

// QtQuick.Controls: Button, RoundButton.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

ColumnLayout {
    id: root

    property bool hasTrack: false
    property bool playing: false

    signal openRequested()
    signal radioRequested()
    signal previousRequested()
    signal playPauseRequested()
    signal stopRequested()
    signal nextRequested()

    spacing: Theme.spacingSmall

    // Source buttons (the blue folder/radio buttons in the screenshot).
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.spacingSmall

        Button {
            text: "Open…"
            highlighted: true
            onClicked: root.openRequested()
        }

        Button {
            text: "Radio"
            highlighted: true
            onClicked: root.radioRequested()
        }
    }

    // Circular transport buttons: Previous · Play/Pause · Stop · Next.
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.spacingMedium

        RoundButton {
            implicitWidth: 46
            implicitHeight: 46
            text: "◀◀"
            enabled: root.hasTrack
            onClicked: root.previousRequested()
        }

        RoundButton {
            implicitWidth: 54
            implicitHeight: 54
            text: root.playing ? "II" : "▶"
            highlighted: true
            enabled: root.hasTrack
            onClicked: root.playPauseRequested()
        }

        RoundButton {
            implicitWidth: 46
            implicitHeight: 46
            text: "■"
            enabled: root.hasTrack
            onClicked: root.stopRequested()
        }

        RoundButton {
            implicitWidth: 46
            implicitHeight: 46
            text: "▶▶"
            enabled: root.hasTrack
            onClicked: root.nextRequested()
        }
    }
}
```

### `components/VolumeControl.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/VolumeControl.qml
// ----------------------------------------------------------------------------
// The volume row of the media-player screenshot: label, Slider and the live
// percentage ("60%" initially, matching the screenshot).
//
// Public API:
//   property int initialPercent       : starting volume (0–100)
//   readonly property int percent     : current value, derived from the Slider
//   signal volumeChanged(int percent) : emitted while the user drags
// ============================================================================

// QtQuick: Item.
import QtQuick

// QtQuick.Controls: Label, Slider.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

RowLayout {
    id: root

    property int initialPercent: 60
    readonly property int percent: Math.round(volumeSlider.value)

    signal volumeChanged(int percent)

    spacing: Theme.spacingSmall

    Label {
        text: "Vol"
        color: Theme.textSecondary
        font.pixelSize: Theme.fontSmall
    }

    Slider {
        id: volumeSlider

        Layout.fillWidth: true
        from: 0
        to: 100
        stepSize: 1
        value: root.initialPercent

        onMoved: root.volumeChanged(root.percent)
    }

    Label {
        Layout.preferredWidth: 44
        text: root.percent + "%"
        color: Theme.textPrimary
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignRight
    }
}
```

### `components/StatusBar.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/StatusBar.qml
// ----------------------------------------------------------------------------
// Shared status strip at the bottom of HomeScreen and InfoScreen.
//
// Public API:
//   property string message  : left status text
//   property string hint     : optional right-side hint; hidden when empty
//   property color  dotColor : status dot color
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    implicitHeight: 46
    color: Theme.surface

    property string message: "Ready"
    property string hint: ""
    property color dotColor: Theme.success

    // Top divider line.
    Rectangle {
        anchors.top: parent.top
        width: parent.width
        height: 1
        color: Theme.border
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.spacingLarge
        anchors.rightMargin: Theme.spacingLarge
        spacing: Theme.spacingSmall

        Rectangle {
            Layout.preferredWidth: 10
            Layout.preferredHeight: 10
            radius: 5
            color: root.dotColor
        }

        Label {
            Layout.fillWidth: true
            text: root.message
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSmall
            elide: Text.ElideRight
        }

        Label {
            visible: root.hint.length > 0
            text: root.hint
            color: Theme.textMuted
            font.pixelSize: Theme.fontSmall
        }
    }
}
```

### `components/InfoCard.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/InfoCard.qml
// ----------------------------------------------------------------------------
// Reusable info card used by InfoScreen to show the screen inventory, the
// HomeScreen split, the project tree and the navigation flow.
//
// Public API:
//   property string title  : card heading
//   property string body   : wrapped body text
//   property color  accent : dot color
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    property string title: "Card title"
    property string body: "Card body"
    property color accent: Theme.accent

    radius: Theme.radiusMedium
    color: Theme.surfaceRaised
    border.color: Theme.border
    border.width: 1

    // Content-sized height: content height + top/bottom padding (24 × 2).
    implicitHeight: content.implicitHeight + Theme.spacingLarge * 2

    ColumnLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Theme.spacingLarge
        anchors.rightMargin: Theme.spacingLarge
        spacing: Theme.spacingSmall

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: root.accent
            }

            Label {
                Layout.fillWidth: true
                text: root.title
                color: Theme.textPrimary
                font.pixelSize: Theme.fontMedium
                font.bold: true
                elide: Text.ElideRight
            }
        }

        Label {
            Layout.fillWidth: true
            text: root.body
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSmall
            wrapMode: Text.WordWrap
        }
    }
}
```

---

## 6. Line by line

### `Main.qml` — the app shell

- **`pragma ComponentBehavior: Bound`** — lets the inline `Component`s below reference the outer `stack` id cleanly while keeping `qmllint` quiet.
- **`import "."` / `import "screens"`** — resolve `Theme` (via local `qmldir`) and the three screen types during `qml Main.qml` preview; harmless in the CMake module.
- **`Window { title: "Audio Player"; color: Theme.bg }`** — the OS window/white title bar; the only file that knows about the window.
- **`StackView { id: stack; initialItem: splashComponent }`** — the navigation shell. It starts on screen 1 (Splash).
- **`Component { id: splashComponent; SplashScreen { onFinished: stack.replace(homeComponent) } }`** — screen 1 entry; `replace` drops Splash from history.
- **`Component { id: homeComponent; HomeScreen { onOpenInfo: stack.push(infoComponent) } }`** — screen 2 entry; `push` keeps Home underneath Info.
- **`Component { id: infoComponent; InfoScreen { onBack: stack.pop() } }`** — screen 3 entry; `pop` returns to Home.
- **No layout, no playback state, no colors beyond `Theme.bg`** — the shell only hosts and navigates screens.

### `Theme.qml` and `qmldir` — shared tokens and preview registration

- **`pragma Singleton` + `QtObject`** — one non-visual theme instance for the whole app; screens/components read `Theme.<token>` directly.
- **Color tokens** — semantic names (`bg`, `surface`, `surfaceRaised`, `surfaceHover`, `artworkBg`, `border`, `textPrimary`, `textSecondary`, `textMuted`, `accent`, `accentHover`, `accentPressed`, `accentAlt`, `success`, `danger`); no component contains a hex literal.
- **Spacing/radius/typography scales** — `spacingTiny`..`spacingXLarge`, `radiusSmall`..`radiusLarge`, `fontTiny`..`fontHero`; use tokens instead of magic numbers.
- **`qmldir` line `singleton Theme 1.0 Theme.qml`** — local preview helper for `qml Main.qml`; CMake generates its own build `qmldir` from `QT_QML_SINGLETON_TYPE`. Not listed in `QML_FILES`.
- **CMake order** — `set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)` appears **before** `qt_add_qml_module(...)`; otherwise `Theme.x` resolves to `undefined` at runtime.

### `screens/SplashScreen.qml` — Screen 1 (simple, single file)

- **`Signal finished()`** — the only external API besides `finish()`; the screen never touches `StackView`.
- **`property bool _booted` + `property real bootProgress`** — local boot state; `_booted` prevents double `finished()` when the 2 s `Timer` and `Skip →` race.
- **`Timer { interval: 2000; onTriggered: root.finish() }`** — completes boot automatically.
- **`NumberAnimation { target: root; property: "bootProgress"; duration: 1700 }`** — animates the progress bar from 0 to 1.
- **Centered `ColumnLayout`** — logo disc + `♪`, `"Audio Player"`, tagline `"Multi-screen QML app · Splash → Home → Info"`, progress bar rectangle filled by `bootProgress`, live `%` label, `Skip →` button.
- **Footer labels** — `"Screen 1 of 3 · SplashScreen.qml"` and `"Simple screen: one file, no header/components"`; plain labels anchored to the bottom corners.
- **No `components/` imports** — Splash is simple enough to stay one file (don't split for its own sake).

### `screens/HomeScreen.qml` — Screen 2 (Audio Player composition + state owner)

- **Public API** — `signal openInfo()`; the screen never calls `stack.push` itself.
- **Screen state** — `hasTrack`, `playing`, `trackIndex`, `trackTitle`, `trackSubtitle`, `trackMeta`, `trackFile`, `duration`, `position`, `volumePercent`, `statusMessage`. Initial values reproduce the screenshot: `"Unknown Title"`, `"Unknown Artist"`, `"Unknown Type"`, `00:00`, volume `60%`.
- **`demoQueue`** — two inline demo tracks so Open/Next/Previous work without any C++ audio backend.
- **`formatTime(seconds)`** — `mm:ss` formatting for status messages.
- **`loadDemoTrack()`** — sets `hasTrack = true`, resets `position = 0`, copies the queue entry into screen properties, sets duration/path/status.
- **`cycleTrack(delta)`** — requires a track; moves index modulo queue length; preserves `playing` if it was playing while loading the next track.
- **`togglePlayback()` / `stopPlayback()` / `seekTo()`** — the only mutation helpers; children call them through handlers.
- **Playback clock `Timer`** — 500 ms tick, `running: home.playing && home.hasTrack`; advances `position`; at duration stops and sets `"Finished — ..."`.
- **Composition** — `ColumnLayout` with `AppHeader { title: "Audio Player"; actionText: "Info"; onActionClicked: home.openInfo() }`, centered body column, and `StatusBar` with live message/hint/dot color.
- **Artwork + metadata row** — `RowLayout` with equal `Item { Layout.fillWidth: true }` spacers on both sides so `PlayerArtwork` + `TrackInfo` stay horizontally centered; passes `playing` down and track data down.
- **`SeekBar`** — receives `position` and `duration`; `onSeekRequested: (seconds) => home.seekTo(seconds)`.
- **`TransportControls`** — receives `hasTrack`/`playing`; wires all 6 signals to screen functions/status.
- **`VolumeControl`** — receives `initialPercent: home.volumePercent`; `onVolumeChanged` stores the new percent for the hint and next bindings.
- **Layout space** — `Item { Layout.fillHeight: true }` above and below the player block centers it vertically in the body.

### `screens/InfoScreen.qml` — Screen 3 (read-only)

- **Public API** — `signal back()` only; the screen owns no playback state and never pushes/pops the shell.
- **Composition** — `ColumnLayout` with `AppHeader { title: "Track & App Info"; showBack: true; backText: "← Back to Player"; onBackClicked: root.back() }`, a body `ColumnLayout`, and `StatusBar`.
- **`GridLayout { columns: 2 }`** — four `InfoCard`s showing (1) screen inventory, (2) HomeScreen regions, (3) project structure, (4) navigation flow. It documents the app's structure inside the app.
- **Only data is card text/titles** — no buttons beyond header Back, no playback controls.

### `components/AppHeader.qml`

- **Root `Rectangle`** — `implicitHeight: 78`, `color: Theme.surface`, bottom divider rectangle (`height: 1`, `Theme.border`).
- **Public API** — `title`, `subtitle`, `actionText` (empty hides button), `showBack`, `backText`; signals `actionClicked()`, `backClicked()`.
- **RowLayout** — optional Back `Button`, accent bar (`8 × 40`, `Theme.accent`), title/subtitle `ColumnLayout` taking remaining width with `elide: Text.ElideRight`, optional action `Button`.
- **Defaults on every property** — `AppHeader {}` renders valid placeholder text.

### `components/PlayerArtwork.qml`

- **`pragma ComponentBehavior: Bound`** — allows the waveform `Repeater` delegate to read outer `root.playing`.
- **Root `Rectangle`** — `implicitWidth/Height: 180`, `radius: Theme.radiusLarge`, `color: Theme.artworkBg`, border tinted `Theme.accent` while playing.
- **Inner disc** — centered circle (`width * 0.68`), `Theme.surfaceRaised`, border, centered `Label` with `root.glyph` (`♪`), colored accent while playing.
- **Waveform strip** — `Row` anchored bottom center with `Repeater { model: [10, 20, 30, ...] }`; delegate `Rectangle` heights from model, color accent while playing else `Theme.textMuted`.
- **Asset-free** — no external image files needed for the screenshot's headphones/waveform look.

### `components/TrackInfo.qml`

- **`ColumnLayout`** with `spacing: 2`; public `title`, `subtitle`, `meta` all with defaults.
- **Three `Label`s** — title (`Theme.fontTitle`, bold, `Theme.textPrimary`), subtitle (`Theme.fontMedium`, `Theme.textSecondary`), optional meta line (`visible: root.meta.length > 0`, `Theme.fontSmall`, `Theme.textMuted`); all fill width and elide on the right.

### `components/SeekBar.qml`

- **Root `RowLayout`** — single timeline row: elapsed `Label` (fixed 40 px, left-aligned), `Slider` filling width, total `Label` (fixed 40 px, right-aligned). `spacing: Theme.spacingSmall`.
- **API** — `position`, `duration` inputs; `signal seekRequested(real seconds)`.
- **`formatTime(seconds)`** — `mm:ss` helper used by both labels and the drag preview.
- **Elapsed label** — `root.formatTime(slider.pressed ? slider.value : root.position)`; shows live handle position while dragging, actual playback position otherwise.
- **`Slider`** — `enabled: root.duration > 0`, `from: 0`, `to: Math.max(1, root.duration)`.
- **`Binding on value { when: !slider.pressed; value: root.position; restoreMode: Binding.RestoreNone }`** — follows playback while not dragging; doesn't fight the user.
- **`onPressedChanged`** — releasing the handle while `duration > 0` emits `seekRequested(value)` once.
- **`onMoved`** — keyboard movement seeks immediately (when not pressed).

### `components/TransportControls.qml`

- **Root `ColumnLayout`** with two centered rows; public `hasTrack` and `playing`, plus 6 signals: `openRequested`, `radioRequested`, `previousRequested`, `playPauseRequested`, `stopRequested`, `nextRequested`.
- **Source row** — two highlighted `Button`s: `Open…` and `Radio`; always enabled so the user can load something.
- **Transport row** — four `RoundButton`s: `◀◀`, `▶`/`II`, `■`, `▶▶`; sizes 46/54/46/46, `spacing: Theme.spacingMedium`.
- **Enabled state** — previous/play/stop/next are `enabled: root.hasTrack`; the middle button is `highlighted: true` and switches label with `root.playing`.
- **Stateless** — the component never stores track or playback state; it only emits what the user asked for.

### `components/VolumeControl.qml`

- **Root `RowLayout`** — `Vol` label, `Slider` filling width, percentage label (fixed 44 px, right-aligned).
- **Public API** — `initialPercent: 60`, `readonly property int percent: Math.round(volumeSlider.value)`, `signal volumeChanged(int percent)`.
- **`Slider`** — `from: 0`, `to: 100`, `stepSize: 1`, `value: root.initialPercent`; `onMoved: root.volumeChanged(root.percent)` for live updates.

### `components/StatusBar.qml`

- **Root `Rectangle`** — `implicitHeight: 46`, `color: Theme.surface`, top divider (`height: 1`, `Theme.border`).
- **Public API** — `message`, `hint` (empty hides right label), `dotColor` (default `Theme.success`).
- **`RowLayout`** — 10 px status dot, message label filling width with elide, optional hint label on the right; shared by Home and Info.

### `components/InfoCard.qml`

- **Root `Rectangle`** — `radius: Theme.radiusMedium`, `color: Theme.surfaceRaised`, `border.color: Theme.border`, `border.width: 1`.
- **Public API** — `title`, `body`, `accent` with defaults.
- **Height** — `implicitHeight: content.implicitHeight + Theme.spacingLarge * 2` so cards grow with their text.
- **Content** — title row with accent dot + bold title label, then body `Label` with `wrapMode: Text.WordWrap`; used four times in `InfoScreen`.

### `CMakeLists.txt` and `main.cpp`

- **`find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)`** — Quick for scene graph, Controls for `Button`/`RoundButton`/`Slider`/`StackView`, Layouts for `ColumnLayout`/`RowLayout`/`GridLayout`.
- **`set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)`** — before `qt_add_qml_module`.
- **`QML_FILES`** — lists all 13 QML files including nested `screens/...` and `components/...` paths.
- **`main.cpp`** — `QGuiApplication`, `QQmlApplicationEngine`, `objectCreationFailed` → exit(-1) queued, `engine.loadFromModule("MultiScreenAppStructureExample", "Main")`, `app.exec()`.

---

## 7. Common mistakes

- ❌ **Starting layout code before counting screens.** Without an inventory you discover a needed splash/settings/info page late and bolt it onto `Main.qml`. List screens first; each needs a file and a reason.
- ❌ **Counting overlays as screens.** Dialogs, popups, tooltips, menus and error banners sit on top of a screen and do not get a `screens/...Screen.qml` entry or a `StackView` push.
- ❌ **Forgetting Splash from the count or pushing it.** Show Splash via `StackView.initialItem` and `replace` it with Home; `push`ing it leaves a back entry to a finished splash.
- ❌ **Letting screens call `stack.push`/`stack.pop` themselves.** A screen that references the shell's id cannot be reused or tested in another shell; emit `openInfo()` / `back()` and let `Main.qml` navigate.
- ❌ **One giant HomeScreen file.** The Audio Player screen has obvious regions; keep them in `PlayerArtwork`, `TrackInfo`, `SeekBar`, `TransportControls`, `VolumeControl` and compose them.
- ❌ **Copying the header/status strip into every screen.** Use shared `AppHeader` and `StatusBar`; only screen-specific props (`title`, `actionText`, `showBack`) change.
- ❌ **Putting navigation state in `HomeScreen`.** Playback state belongs to the screen; whether Info is visible belongs to the shell's `StackView`.
- ❌ **Forgetting nested screens/components in `QML_FILES`.** `qml Main.qml` preview finds files on disk, but the built app fails with `Type InfoScreen is not a type` (or `AppHeader is not a type`).
- ❌ **Duplicate base names.** `screens/InfoCard.qml` and `components/InfoCard.qml` collide; keep unique PascalCase file names across the module.
- ❌ **Raw colors or magic numbers inside screens/components.** Use the `Theme.qml` singleton; register it with `QT_QML_SINGLETON_TYPE TRUE` **before** `qt_add_qml_module`.
- ❌ **Forgetting the local `qmldir` when previewing with `qml Main.qml`.** The `qml` runtime does not run CMake, so `singleton Theme 1.0 Theme.qml` must exist and `Main.qml` needs `import "."`.
- ❌ **Using `visible` to "navigate" between screens with all screens always alive.** For real navigation use a shell (`StackView` here, or `SwipeView`/`StackLayout`); then only the active screen is the navigable page and history is explicit.
- ❌ **Not disabling transport controls before a track is loaded.** `TransportControls` receives `hasTrack` and disables previous/play/stop/next; otherwise clicks call screen functions with no track.
- ❌ **Letting child components mutate parent inputs.** `SeekBar` emits `seekRequested`; `HomeScreen` updates `position`. Children never assign the parent's properties directly.

---

## 8. Exercise

1. **Add a fourth screen `SettingsScreen.qml`:** create `screens/SettingsScreen.qml` using `AppHeader` (Back) and `StatusBar`; add `openSettings()` signal to HomeScreen and an `Info`/settings button, push/pop it in `Main.qml`, and add the file to `QML_FILES`. Update the screen inventory table and `InfoScreen` card 1 to "4 screens".
2. **Change the screen count deliberately.** Add `screens/PlaylistScreen.qml` shown from Home via a `Playlist` button; verify `StackView.depth` and that Back returns to the same Home playback state.
3. **Extract a reusable `SourceButtons.qml`** from the source row of `TransportControls` (`Open…`/`Radio`), with signals `openRequested()` and `radioRequested()`. Compose it inside `TransportControls`; update the CMake `QML_FILES` and the project tree.
4. **Split `HomeScreen` into a folder** once you feel it is growing: create `screens/home/HomeScreen.qml` plus a `player/PlayerBody.qml` composer for the artwork/track/seek/transport/volume block, and keep the parent seeing one screen type. Update the CMake paths.
5. **Add a fourth Info card or a `Settings` card** using `InfoCard`; check that long wrapped text grows the card because of `implicitHeight: content.implicitHeight + Theme.spacingLarge * 2`.
6. **Add a "Now Playing" overlay** as a `Popup` in `HomeScreen` (not a screen). Confirm your screen inventory count stays 3 while the overlay opens/closes.
7. **Add a `TrackInfo` placeholder refactor:** change defaults to a real loading state (`"Loading…"`), pass actual fields from `HomeScreen`, and keep the component API unchanged.
8. **Theme restyle:** change `Theme.accent` and `Theme.bg` in `Theme.qml` and rebuild; confirm all three screens and the player components follow without editing any screen/component file.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I know how many screens my app has?** | List every full-page view a user navigates to (splash, home, info, settings, list, ...). Give each one a row in the inventory with purpose/file/structure/entry/exit. Overlays (dialogs, popups, banners) are not screens. |
| **Does a splash screen count as a screen?** | Yes — it occupies the full content area and is navigated from. Show it as `StackView.initialItem` and `replace` it with Home so Back cannot return to it. |
| **Where does the screen count live in code?** | In the shell: one `Component` + one stack rule per screen in `Main.qml`; each screen is one file in `screens/`. The docs/inventory table mirrors the same count. |
| **Why a `StackView` in `Main.qml` rather than `visible` toggles?** | `StackView` gives explicit history (`push`/`pop`/`replace`), keeps one active page, and keeps `Main.qml` tiny. `SwipeView`/`TabBar`+`StackLayout` are alternatives for swipe/tab navigation. |
| **Who owns playback state?** | `HomeScreen` — `hasTrack`, `playing`, `position`, `duration`, `volumePercent`, `statusMessage`. Shared components receive props down and emit signals up. |
| **Why doesn't `InfoScreen` keep playback state?** | It only displays the screen map and project structure; state belongs to the screen that owns the feature (Home). |
| **Where do components go?** | `components/` for pieces reused by screens or shared across screens; a screen-only simple region can start next to its screen and move to `components/` when reused. Screens go in `screens/`. |
| **What must I update when adding a screen or component?** | Create the QML file, add its relative path to `QML_FILES` in `CMakeLists.txt`, add its navigation entry/handler in `Main.qml` (screens) or import/instantiate it (components), and update the inventory docs. |
| **Why did `qml Main.qml` work but the built app say `Type ... is not a type`?** | A nested screen/component file is missing from `QML_FILES`. Source preview sees the disk; the CMake module only knows listed files. |
| **Why is there a `qmldir` file in `example/`?** | It is only a preview helper for `qml Main.qml` (`singleton Theme 1.0 Theme.qml`). The compiled app uses CMake's generated `qmldir`; the helper is not in `QML_FILES`. |
| **Why did `Theme.x` become `undefined` in the built app?** | The `QT_QML_SINGLETON_TYPE TRUE` property was missing or set after `qt_add_qml_module`. It must be set before the module is created. |
| **How do I keep the artwork asset-free?** | `PlayerArtwork` draws the disc, `♪`, and waveform from rectangles and labels using `Theme` tokens; no external image files are required. |
| **What about the InfoCard grid being empty at the bottom?** | The cards are top-aligned inside a filling column with a spacer; the window can be resized and cards keep their natural height. |
| **How does the Audio Player differ from a real media backend?** | `HomeScreen` uses a `Timer` and two inline demo tracks to simulate playback; the screen/component API is ready to be driven by a C++ `MediaPlayer` backend later. |

---

**Previous:** [06 — Refactoring and Shared Components](../06.Refactoring_and_Shared_Components/README.md)  
**Next:** [Chapter 12 — QML Code Organization and Design Structure](../README.md)
