# Gallery App

> **Project type:** Multi-screen Qt 6 Quick application built with QML, Qt Quick Controls, Layouts and Qt Multimedia.
>
> **Goal:** combine navigation, timers, animations, models/views, popups and audio into one polished demo app with a splash screen, a live home dashboard, a horizontal image gallery, and an about screen.

This project is part of [Projects](../README.md).

---

## Screenshot

![Gallery App home dashboard](screenshots/gallery-home.png)

*Gallery App home dashboard with date/time/temperature cards and Gallery/About navigation.*

## Overview

Gallery App is a desktop QML application that opens with an animated splash screen, automatically transitions to a home dashboard, and lets the user open a horizontally scrolling gallery and an about page. Navigation is managed by a single `StackView` in `Main.qml`; each screen is a separate QML file.

```text
Main.qml (Window + StackView)
   │
   ▼ initialItem
Splash.qml ──(5 s Timer, stop music)──► replace ──► HomeScreen.qml
                                                     │
                                  ┌──────────────────┴──────────────────┐
                                  ▼                                     ▼
                              Gallery.qml                           About.qml
                       (push on Gallery button)              (push on About button)
                                  │                                     │
                                  └────────────── pop (←) ──────────────┘
```

The gallery data is a local `ListModel` of team members with an image, name, type and availability flag. A horizontal `ListView` renders the cards, a modal `Popup` shows details for the selected card, and a toggle button starts/stops timed auto-scrolling with background music.

---

## Features

- **StackView navigation** — `Splash` → `HomeScreen` → `Gallery` / `About`, with `push` and `pop` transitions.
- **Animated splash screen** — gradient background, logo, app name, `BusyIndicator`, splash audio playback via `MediaPlayer` + `AudioOutput`, and a 5-second `Timer` that stops the music and replaces the screen with the Home dashboard.
- **Live Home dashboard**
  - Date card using `Qt.formatDate(...)` (`dd MMM yyyy` and `dddd`).
  - Time card updated every second by a `Timer` using `Qt.formatTime(..., "hh:mm:ss")`.
  - Simulated temperature card, randomly changed every 3 seconds, colour-coded green (`≤ 30 °C`) or red (`> 30 °C`).
  - Centered app branding and hover-animated **Gallery** / **About** navigation buttons.
- **Horizontal gallery**
  - `ListView { orientation: ListView.Horizontal }` with `clip: true`, custom flick deceleration/velocity and 60%-width cards that reveal a hint of the next card.
  - Each card shows an image with an async loading placeholder, an availability badge (green or red), and the person's name.
  - Hover animation: card scales to `1.03` and its border changes to blue.
  - Left/right arrow buttons scroll by 200 px and appear only when hidden content exists in that direction.
  - Scroll indicator thumb sized/positioned from `contentX`, `contentWidth` and `width`.
  - “Swipe to explore” hint that fades out after 3 seconds.
  - Detail `Popup`: modal, focusable, centred, animated enter/exit (opacity + scale), close button, image, name, divider and availability badge; dark overlay behind it.
  - Auto-scroll toggle (`▶` / `⏸`): a repeating 2.6-second `Timer` advances the list by ~70% of the visible width and plays the gallery music.
- **About screen** — back button, pulsing logo animation, app description, feature list (`Repeater`), tech-stack pills and footer.
- **Theme** — dark purple gradients (`#0f0c29 → #302b63 → #24243e`), translucent white cards, blue (`#3b82f6`) and green (`#10b981`) accents, emoji icons.

---

## Project structure

```text
Gallery_APP/
├── CMakeLists.txt        # appGallery_APP executable + QML module URI Gallery_APP
├── main.cpp              # QGuiApplication + QQmlApplicationEngine, loads Gallery_APP/Main
├── Main.qml              # 640×480 Window; StackView with initialItem: Splash
├── Splash.qml            # Gradient splash, logo, BusyIndicator, MediaPlayer, 5 s Timer
├── HomeScreen.qml        # Date/time/temperature cards, branding, Gallery/About buttons
├── Gallery.qml           # ListModel + horizontal ListView + arrows + popup + auto-scroll
├── About.qml             # About screen with feature list, tech pills and back button
├── resource.qrc          # Images and audio compiled into qrc:/ resources
├── images/
│   ├── egypt.png         # Splash logo
│   ├── belady.jpg        # Image resource
│   ├── cropped_circle_image.png
│   ├── images.png
│   └── 110/              # Ten member images used by the gallery ListModel
└── sounds/
    ├── splash_audio.mp3  # Splash screen music
    └── gallery.mp3       # Auto-scroll background music
```

> `.gitignore` in this folder ignores Qt Creator user files and build directories; `build/` artifacts are generated, not source files.

---

## Screen-by-screen breakdown

### `Main.qml` — app shell

- Creates the `Window` (`width: 640`, `height: 480`, `visible: true`).
- Hosts a `StackView` filling the window with `initialItem: Splash {}`.
- Child screens reach the stack through dynamic QML lookup (`stackView.push(...)` / `stackView.pop()` / `stackView.replace(...)`).

### `Splash.qml` — splash screen

- Gradient background and a centered `Column` with logo, “Gallery App” title, “Explore Your Memories” subtitle and `BusyIndicator`.
- `Component.onCompleted` calls `splashMusic.play()`; `AudioOutput` volume is `1.0`.
- A one-shot `Timer` (`interval: 5000`) stops the music and calls:

```qml
stackView.replace(Qt.createComponent("HomeScreen.qml"))
```

### `HomeScreen.qml` — dashboard

- **Top `Row`:** three info cards (`150×80`, rounded, translucent):
  - **Date** — formatted with `Qt.formatDate(new Date(), "dd MMM yyyy")` / `"dddd"`.
  - **Time** — `Qt.formatTime(new Date(), "hh:mm:ss")`, refreshed by a 1000 ms repeating `Timer`.
  - **Temperature** — `Math.floor(Math.random() * 15 + 25)` (25–39 °C), refreshed by a 3000 ms repeating `Timer`; text colour binds to `temp > 30 ? "#ef4444" : "#22c55e"`.
- **Center `Column`:** blue rounded logo tile with 🖼️, “Gallery App” heading, tagline.
- **Bottom `Row`:** two 140×50 rounded buttons with `MouseArea { hoverEnabled: true; cursorShape: Qt.PointingHandCursor }`, `ColorAnimation` on hover, and click handlers that push `Gallery.qml` or `About.qml`.

### `Gallery.qml` — horizontal gallery

#### Data model

```qml
ListModel {
    id: productModel

    ListElement {
        name: "Mohamed Gamal"
        type: "Landscape"
        availability: false
        imageSource: "qrc:/images/110/gemy.png"
    }
    // ... 10 entries total
}
```

Each entry has four roles: `name`, `type`, `availability` and `imageSource`. The header badge binds `productModel.count + " items"`. The `type` role is stored in the model and passed to the popup, but its on-screen `Text` items are currently commented out in `Gallery.qml`, so only name, image and availability are shown.

#### Header and navigation

- Header bar: back button (`stackView.pop()`), centered “🖼️ Gallery” title, and `10 items` count badge.

#### ListView and delegate

- Anchored between the header and the scroll indicator.
- `orientation: ListView.Horizontal`, `spacing: 20`, `clip: true`, `flickDeceleration: 1500`, `maximumFlickVelocity: 2500`.
- Delegate width = `galleryList.width * 0.6` so part of the next card is visible.
- Image container uses `PreserveAspectFit`, `asynchronous: true`, `antialiasing: true`; while `status !== Image.Ready` a pulsing placeholder (🖼️) is shown.
- Clicking a card sets `detailPopup.productName`, `productType`, `productAvailability`, `productImage`, then calls `open()`.

#### Scroll helpers

| Element | Behaviour |
|---|---|
| Left arrow | `visible: galleryList.contentX > 0`; click subtracts 200 from `contentX`, clamped with `Math.max(..., 0)` |
| Right arrow | `visible: galleryList.contentX < (galleryList.contentWidth - galleryList.width)`; click adds 200, clamped with `Math.min(..., contentWidth - width)` |
| Scroll indicator | Thumb width proportional to visible/total content width; `x` computed from scroll ratio; animated with `Behavior on x` |
| Swipe hint | Fades out after 3 s (`Timer` + `Behavior on opacity`) |
| Auto-scroll | Bottom-center toggle button `▶`/`⏸`; repeating 2600 ms `Timer` scrolls by `galleryList.width * 0.7` and plays `qrc:/sounds/gallery.mp3` |

#### Detail popup

- `Popup` centered on the screen, `width: parent.width * 0.8`, `height: parent.height * 0.6`.
- `modal: true`, `focus: true`, `closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside`.
- Enter transition fades/scales from `0.9 → 1` over 200 ms; exit reverses over 150 ms.
- Dark overlay `Rectangle` (`#80000000`) is visible while the popup is open.
- Close button (`✕`) calls `detailPopup.close()`; availability badge shows ✓ Available (green) or ✕ Unavailable (red).

### `About.qml` — about screen

- Header with back button (`stackView.pop()`).
- Pulsing logo (`SequentialAnimation on scale` looping 1.0 ↔ 1.05).
- Description card, feature list generated with `Repeater`, and tech-stack pills (“Qt 6”, “QML”, “Qt Quick”).

---

## Resources and audio

`resource.qrc` registers the assets under the `/` prefix so QML reads them through `qrc:/` paths:

| Resource | Used by |
|---|---|
| `qrc:/images/egypt.png` | Splash screen logo |
| `qrc:/images/110/*` | Gallery `ListModel` images (10 members) |
| `qrc:/sounds/splash_audio.mp3` | Splash screen `MediaPlayer` |
| `qrc:/sounds/gallery.mp3` | Gallery auto-scroll `MediaPlayer` |

`MediaPlayer` is connected to an `AudioOutput` (`volume: 1` on splash, `0.8` in the gallery). The gallery music starts/stops with the auto-scroll toggle.

---

## Build and run

### Requirements

- Qt 6.5 or newer (`qt_standard_project_setup(REQUIRES 6.5)`, `import QtMultimedia 6.5`)
- CMake 3.16+
- Qt modules: Quick, Quick Controls, Quick Layouts, and **Qt Multimedia** with FFmpeg/GStreamer backend available at runtime
- A C++ compiler with C++17 support

### Command line (Linux / Ninja)

```bash
cmake -S Projects/Gallery_APP -B /tmp/build-gallery \
      -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-gallery
/tmp/build-gallery/appGallery_APP
```

Or open `Projects/Gallery_APP/CMakeLists.txt` in Qt Creator and run the `appGallery_APP` target.

### Using the app

1. Wait through the 5-second splash screen (or watch it transition automatically).
2. On Home, click **Gallery** to open the horizontal gallery, or **About** for the about screen.
3. In Gallery:
   - drag/flick horizontally, or click the ◀ / ▶ arrows;
   - hover a card to highlight it;
   - click a card to open the detail popup (close with ✕, Escape, or clicking outside);
   - click the bottom-center ▶ button to start auto-scroll with music; click ⏸ to stop.
4. Use the ← back button to return to the Home screen.

---

## Technical notes and limitations

- **Local data only:** the gallery is a `ListModel` in `Gallery.qml`; no network or database is involved.
- **Fixed window size:** `Main.qml` sets 640×480; the layouts use fixed pixel sizes and percentages rather than responsive breakpoints, so very small/large windows may clip or leave empty space. The window title is still the default `"Hello World"` in `Main.qml` — change it to `"Gallery App"` if desired.
- **Simulated temperature:** the Home card uses `Math.random()`, not a real sensor.
- **`type` role is not shown:** `Gallery.qml` contains commented-out `Text` elements for `model.type` and `detailPopup.productType`.
- **Navigation relies on dynamic lookups:** child screens call `stackView.replace(...)`, `stackView.push(...)` and `stackView.pop()` even though `stackView` is defined in `Main.qml`; keep the ids/names in sync if you refactor.
- **Audio needs a Qt Multimedia backend** installed on the machine; on headless/offscreen environments the app still runs but audio output is not audible.

---

## Related chapters

- [08 — Positioners, Layouts and Model/View](../../08.Positioners_Layouts_ModelView/README.md) — `Row`, `Column`, `ListView`, `ListModel`, delegates
- [09 — Qt Quick Controls](../../09.QuickControls/README.md) — `StackView`, `BusyIndicator`, `Popup`, controls styling
- [12 — QML Code Organization](../../12.QML_Code_Organization/README.md) — decomposing multi-screen apps and reusable components

---

**Parent:** [Projects](../README.md)
