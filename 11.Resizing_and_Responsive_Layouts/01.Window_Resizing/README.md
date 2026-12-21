# 01 — Window Resizing

> **Goal:** make the application window resizable, constrain how far it can shrink or grow, and have its content follow every resize automatically.

**The one-sentence version:**

> A `Window` is resizable by default; set initial `width`/`height`, limit it with `minimumWidth`/`minimumHeight`/`maximum…`, and let the content root fill the window with `anchors.fill: parent` so no manual resize handler is ever needed.

This topic is part of [chapter 11 — Resizing and Responsive Layouts](../README.md).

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

A Qt Quick `Window` is a normal top-level OS window. By default the user can drag its edges to resize it, maximize it, or make it full screen. You influence that at two levels:

1. **The window itself** — initial size, minimum/maximum size, visibility state, flags.
2. **The content inside** — the root item(s) fill the window's content area with anchors or layouts, so they follow the window size automatically.

```qml
import QtQuick

Window {
    width: 960
    height: 720
    visible: true

    minimumWidth: 520      // the user cannot shrink below this
    minimumHeight: 440
    maximumWidth: 1600     // ...or grow above this
    maximumHeight: 1100

    Rectangle {
        anchors.fill: parent   // fills the content area; resizes with Window
        color: "#12141c"

        Text {
            anchors.centerIn: parent
            text: "content: " + parent.width + " × " + parent.height
        }
    }
}
```

**Resize handling is declarative.** You do **not** write an `onWidthChanged` handler that manually moves children around. Instead you describe the relationships once:

- the background uses `anchors.fill: parent`
- headers/footers anchor to the left/right (width follows) with a fixed height
- sidebars anchor to the top/bottom (height follows) with a fixed width
- content areas fill the space between them
- layouts (`RowLayout`, `ColumnLayout`, `GridLayout`) distribute space with `Layout.fillWidth` / `Layout.fillHeight`

Bindings then re-evaluate on every resize, so the UI is always in sync.

### Resizable vs fixed-size windows

| Goal | How to do it |
|---|---|
| Normal resizable window | Default behavior. Set initial `width`/`height` and sensible `minimumWidth`/`minimumHeight` |
| Limit the smallest usable size | Set `minimumWidth` / `minimumHeight` (based on your layout's minimum usable size) |
| Limit the largest size | Set `maximumWidth` / `maximumHeight` (default is unlimited) |
| Fixed-size window (no resize) | Set `minimumWidth: width` and `maximumWidth: width` (same for height). On some platforms `flags: Qt.MSWindowsFixedSizeDialogHint` or `Qt.Dialog` also removes resize handles |
| Start maximized / full screen | Set `visibility: Window.Maximized` / `Window.FullScreen` or assign at runtime |
| Window can be maximized | Default; control window buttons through `flags` (e.g. `Qt.WindowMaximizeButtonHint`) |

### A note on pixels and high DPI

Qt 6 enables **high-DPI scaling by default**: `width`/`height` and all item coordinates are in **device-independent pixels** and are scaled by the OS/display scale factor (e.g. 1.5× or 2×). You do not need manual `devicePixelRatio` math in QML — just avoid pixel-perfect assumptions and design with anchors/layouts and sensible minimum sizes. Test on a HiDPI display (or with `QT_SCALE_FACTOR=1.5`) to confirm text and icons remain readable.

### Window vs ApplicationWindow

- `Window` (`import QtQuick`) — plain top-level window; direct QML children go into its `contentItem`.
- `ApplicationWindow` (`import QtQuick.Controls`) — a `Window` with extra slots: `header`, `footer`, `menuBar`, `statusBar`, and palette/style integration. Resizing rules are identical.

**When to use this topic's approach:** every app that has a main window. Choose layout-based auto-resizing (later topics in this chapter) for the content; use this topic for the window-level constraints.

---

## 2. Key properties and API

### `Window`

| Property / method | Type | Default | What it does |
|---|---|---|---|
| `width` / `height` | `int` | `0` | Initial/current content-area size in device-independent pixels |
| `minimumWidth` / `minimumHeight` | `int` | `0` | Smallest size the user (or code) can resize to; `0` = no limit |
| `maximumWidth` / `maximumHeight` | `int` | `Number.POSITIVE_INFINITY` | Largest size allowed |
| `visible` | `bool` | `false` | Whether the window is shown. Set `true` or call `show()` |
| `visibility` | `enum` | `Window.Windowed` | `Window.Windowed`, `Window.Minimized`, `Window.Maximized`, `Window.FullScreen`, `Window.AutomaticVisibility`, `Window.Hidden` |
| `title` | `string` | — | Window title in the title bar / task switcher |
| `color` | `color` | white | Background color of the content area |
| `flags` | `Qt::WindowFlags` | `Qt.Window` | Window type/button hints, e.g. `Qt.Dialog`, `Qt.WindowStaysOnTopHint` |
| `contentItem` | `Item` (read-only) | — | The item that hosts the window's QML children; it fills the content area |
| `x` / `y` | `int` | — | Screen position of the window |
| `opacity` | `real` | `1.0` | Whole-window opacity |
| `show()` / `hide()` / `close()` | methods | — | Show, hide, or request close |
| `raise()` / `requestActivate()` | methods | — | Bring to front / ask for keyboard focus |

### Attached `Screen` information

`Screen.width`, `Screen.height`, `Screen.devicePixelRatio` (attached to a window or item via `import QtQuick.Window` in older code; available via `QtQuick`) let you adapt to the physical display when needed — e.g. clamping an initial window size to the available screen.

### What changes when the window resizes

| Property | Changes automatically? | Notes |
|---|---|---|
| `Window.width` / `Window.height` | Yes | The user drag or code assignment updates them |
| `Window.contentItem.width` / `.height` | Yes | Equals the content area (window size) |
| Direct content root with `anchors.fill: parent` | Yes | Its `parent` is the window's `contentItem` |
| Any binding that reads `root.width`/`root.height` | Yes | Bindings re-evaluate automatically |
| Fixed-width/height items | No | They keep their size unless you bind them |

---

## 3. Signals, methods and handlers

| Signal / handler | When it fires |
|---|---|
| `widthChanged()` / `heightChanged()` | The window was resized (user drag, maximize, or code) |
| `minimumWidthChanged()` / `maximumWidthChanged()` (and height) | Size constraints changed |
| `visibilityChanged()` → `onVisibilityChanged` | Windowed / maximized / full-screen state changed |
| `activeChanged()` → `onActiveChanged` | Window gained/lost focus |
| `visibleChanged()` → `onVisibleChanged` | Window shown or hidden |
| `closing(CloseEvent close)` → `onClosing` | The window is about to close (`close.accepted = false` vetoes it) |

In practice you rarely need `onWidthChanged`: bindings like `text: "Window: " + root.width + " × " + root.height` and anchors/layouts update on their own. Use the signals only for side effects:
- logging or analytics
- persisting the window geometry when it changes (debounced), or on close
- reacting to visibility (e.g. pausing a timer when minimized)

---

## 4. How the example is built

The example has one resizable window with a live read-out and a stretchable card:

```text
Window (id: root)
├── width: 960, height: 720; visible: true
├── minimumWidth: 520, minimumHeight: 440
├── maximumWidth: 1600, maximumHeight: 1100
└── Rectangle background (anchors.fill: parent)
└── ColumnLayout (anchors.fill: parent, margins: 24)
    ├── Header RowLayout
    │   ├── Label "Window resizing — drag an edge or use the buttons"
    │   └── Label "Window: W × H" (bound to root.width / root.height)
    ├── Label explanation
    ├── Stage Rectangle
    │   └── elastic Rectangle (anchors.fill + margins: 16)
    │       ├── gradient header strip (top + left + right anchors, height 42)
    │       ├── centered Label (anchors.centerIn, width capped at 460)
    │       └── fixed corner badge (bottom-right anchors, 190 × 34)
    ├── Controls RowLayout
    │   ├── Button "Compact 560 × 480"  → root.width/height = 560/480
    │   ├── Button "Wide 1150 × 760"    → root.width/height = 1150/760
    │   ├── Button "Maximize / Restore" → toggles root.visibility
    │   └── Label visibilityName
    └── Footer Label with min/max limits and the anchors note
```

Resize the window by dragging its border and watch:

- the header size read-out changes immediately
- the `elastic` card stretches/shrinks because it is anchored to all four sides
- the gradient strip stays 42 px tall while its width follows the card
- the corner badge stays 190 × 34 px, pinned to the bottom-right corner
- the centered label stays centered and wraps when the window gets narrow
- the window refuses to shrink below 520 × 440 or grow beyond 1600 × 1100

`visibilityName` is a read-only `string` binding that converts the enum `root.visibility` into human-readable text; the Maximize button toggles between `Window.Maximized` and `Window.Windowed`.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 01.Window_Resizing / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — the window itself and its content area.
// Goal  : show how a resizable Window and its content behave:
//           • width / height set the initial size
//           • minimumWidth / minimumHeight / maximumWidth / maximumHeight
//             constrain how far the user can drag the window edges
//           • the content root uses anchors.fill: parent, so it follows the
//             window automatically — no manual resize handling is needed
//           • changing the window size from code (buttons) or by dragging
//             updates bindings instantly (live width/height read-outs)
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    // Initial window size. The user (and the buttons below) can change it.
    width: 960
    height: 720
    visible: true

    // Size limits enforced by the platform window manager / user drag.
    minimumWidth: 520
    minimumHeight: 440
    maximumWidth: 1600
    maximumHeight: 1100

    title: qsTr("11.01 — Window Resizing")
    color: "#12141c"

    // Human-readable visibility state for the read-out.
    readonly property string visibilityName: {
        if (root.visibility === Window.Maximized) return "Maximized"
        if (root.visibility === Window.FullScreen) return "FullScreen"
        if (root.visibility === Window.Minimized) return "Minimized"
        return "Windowed"
    }

    // Background fills the window's content area; it resizes with the window.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // Main layout fills the content area and adds consistent outer margins.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 14

        // --------------------------------------------------------------------
        // HEADER — live read-out of the window size
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                Layout.fillWidth: true
                text: "Window resizing — drag an edge or use the buttons"
                color: "white"
                font.pixelSize: 24
                font.bold: true
                elide: Text.ElideRight
            }

            Label {
                text: "Window: " + root.width + " × " + root.height
                color: "#7aa2f7"
                font.pixelSize: 14
                font.bold: true
            }
        }

        Label {
            Layout.fillWidth: true
            text: "The window starts at 960 × 720 and can be resized between 520 × 440 and 1600 × 1100. Everything inside is anchored or laid out relative to the window, so it reflows as you drag — no resize event handler is required."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // STAGE — a card whose child fills it; both follow the window
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            // This inner "frame" fills the card with a margin. Because the card
            // fills the stage and the stage fills the window, this rectangle's
            // size is always (window content size - margins).
            Rectangle {
                id: elastic

                anchors.fill: parent
                anchors.margins: 16
                radius: 12
                color: "#181b26"
                border.color: "#2f3547"
                border.width: 1

                // A gradient header strip: anchored left/right/top, fixed height.
                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 12
                    height: 42
                    radius: 8
                    color: "#202433"

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 14
                        text: "My width follows the window (left + right anchors); height stays 42 px"
                        color: "#7aa2f7"
                        font.pixelSize: 13
                    }
                }

                // Centered message: only anchors.centerIn, so it stays centered
                // at every window size. Text wraps when the space gets narrow.
                Label {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 64, 460)
                    horizontalAlignment: Text.AlignHCenter
                    text: "This card is anchored to all four sides of the stage.\nResize the window and watch it stretch and shrink."
                    color: "#c0caf5"
                    font.pixelSize: 16
                    wrapMode: Text.WordWrap
                }

                // Fixed-size corner badge: anchored to the bottom-right corner,
                // its width/height never change with the window.
                Rectangle {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 12
                    width: 190
                    height: 34
                    radius: 8
                    color: "#202433"
                    border.color: "#2f3547"

                    Label {
                        anchors.centerIn: parent
                        text: "card: " + Math.round(elastic.width)
                              + " × " + Math.round(elastic.height)
                        color: "#5fd39a"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CONTROLS — resize the window from code and observe the constraints
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                text: "Compact 560 × 480"
                onClicked: {
                    root.width = 560
                    root.height = 480
                }
            }

            Button {
                text: "Wide 1150 × 760"
                onClicked: {
                    root.width = 1150
                    root.height = 760
                }
            }

            // Toggle between windowed and maximized states.
            Button {
                text: root.visibility === Window.Maximized
                      ? "Restore window"
                      : "Maximize"
                onClicked: {
                    root.visibility = root.visibility === Window.Maximized
                            ? Window.Windowed
                            : Window.Maximized
                }
            }

            Item { Layout.fillWidth: true }

            Label {
                text: root.visibilityName
                color: "#7c86a8"
                font.pixelSize: 12
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — constraints and why the content follows automatically
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Limits: min " + root.minimumWidth + " × " + root.minimumHeight
                  + "  ·  max " + root.maximumWidth + " × " + root.maximumHeight
                  + "  ·  content root anchors.fill: parent"
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `Window { id: root; width: 960; height: 720; visible: true }` | Creates and shows the initial window |
| `minimumWidth: 520` / `minimumHeight: 440` | Prevents the user from shrinking the window below a usable size |
| `maximumWidth: 1600` / `maximumHeight: 1100` | Caps how large the window can get |
| `readonly property string visibilityName: { … }` | Maps `Window.Maximized` / `FullScreen` / `Minimized` / `Windowed` to text for the read-out |
| `Rectangle { anchors.fill: parent; color: "#12141c" }` | Background fills the window's content area; parent is `Window.contentItem` |
| `ColumnLayout { anchors.fill: parent; anchors.margins: 24 }` | Root layout fills the window with a 24 px margin on all sides |
| `Label { text: "Window: " + root.width + " × " + root.height }` | Binding — updates automatically whenever the window resizes |
| `Rectangle { id: elastic; anchors.fill: parent; anchors.margins: 16 }` | Nested stretchable card; its size equals stage size minus margins |
| `Rectangle { anchors.top/left/right …; height: 42 }` | Flexible width (left+right anchors), fixed height |
| `Label { anchors.centerIn: parent; width: Math.min(parent.width - 64, 460); wrapMode: Text.WordWrap }` | Centered and wraps in narrow windows instead of overflowing |
| `Rectangle { anchors.right/bottom; width: 190; height: 34 }` | Fixed-size badge pinned to the bottom-right corner |
| `Button { text: "Compact 560 × 480"; onClicked: { root.width = 560; root.height = 480 } }` | Programmatic resize through `width`/`height` |
| `root.visibility = root.visibility === Window.Maximized ? Window.Windowed : Window.Maximized` | Toggles maximize/restore from code |
| `text: root.visibilityName` | Displays the current window state |
| Footer `Label` with `root.minimumWidth` / `root.maximumWidth` | Shows where the limits come from |

---

## 7. Common mistakes

- ❌ **Not giving the content root a geometry.** A child with no anchors/layout size stays at its default 0×0 or fixed size when the window grows; use `anchors.fill: parent` or a root layout with `anchors.fill: parent`.
- ❌ **Forgetting `minimumWidth`/`minimumHeight`.** Without sensible minimums the user can shrink the window until text clips, layouts collapse, and buttons disappear. Pick minimums from your content's real minimum usable size.
- ❌ **Binding `Window.width` to an expression the user's drag overwrites.** A resize by the user assigns `width`, replacing the binding. Use initial literal sizes (or restore your preferred size on demand), not a binding that fights the window manager.
- ❌ **Manual `onWidthChanged` layout code.** It duplicates what anchors/layouts already do and is easy to get wrong; describe relationships geometrically instead.
- ❌ **Assuming the window size includes the OS title bar/frame.** `width`/`height` are the content area size on typical platforms; the outer frame adds a title bar. Use `Screen`/window geometry if you need screen-fitting math.
- ❌ **Using `minimumWidth` > `maximumWidth` (or equivalent height).** The constraints conflict; keep `minimum <= maximum`.
- ❌ **Setting only `flags: Qt.FramelessWindowHint` to make a fixed window.** Frameless windows remove chrome (including close/minimize buttons) and stay resizable unless you also fix min/max; use `minimumWidth: width; maximumWidth: width` for a fixed-size window.
- ❌ **Hard-coding pixel positions for text and controls.** Use layouts/anchors and `elide`/`wrapMode` so they adapt when the window changes size or the display scale changes.
- ❌ **Forgetting `visible: true` (or `show()`).** A `Window` is hidden by default — the app runs but nothing appears.
- ❌ **Trying to anchor or lay out a `Window` inside another `Window`.** A `Window` is top-level; anchors apply to items *inside* it, not to the window itself.

---

## 8. Exercise

1. Add a "Full screen" toggle button that switches `root.visibility` between `Window.FullScreen` and `Window.Windowed`.
2. Show `root.contentItem.width + " × " + root.contentItem.height` in the header and confirm it matches `root.width × root.height`.
3. Raise the minimum size to 640 × 520 and test at that size: does the layout still fit? Which part overflows, and what would you adjust?
4. Make a fixed-size copy of the window by setting `minimumWidth: width; maximumWidth: width` (and height) — verify the OS no longer resizes it.
5. Add an `onClosing` handler that asks for confirmation (`close.accepted = false` unless confirmed) — the hook is ready for "unsaved changes".
6. **Stretch:** add a `Timer` that logs `width`/`height` to the console every second while the window is resized — observe how many resizes happen during one drag, and why persisting geometry should be debounced.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Are Qt Quick `Window`s resizable by default?** | Yes; the user can drag the edges. Use `minimumWidth/Height` and `maximumWidth/Height` to constrain it. |
| **How do I make a fixed-size window?** | Set `minimumWidth: width; maximumWidth: width` and the same for height (or use platform flags like `Qt.Dialog`/`Qt.MSWindowsFixedSizeDialogHint` where supported). |
| **How do I make the content follow the window?** | Root item/background: `anchors.fill: parent`; inner sections: anchors or layouts with `Layout.fillWidth`/`Layout.fillHeight`. |
| **Why is `parent` of my root item not the `Window`?** | Direct children of a `Window` are parented to its `contentItem` (an `Item`); `anchors.fill: parent` fills the window content area. |
| **How do I react to a resize in code?** | Use bindings on `width`/`height`/`Math`; for side effects use `onWidthChanged`/`onHeightChanged`. Avoid manual layout there. |
| **How do I start maximized or full screen?** | Set `visibility: Window.Maximized` / `Window.FullScreen` (or assign `root.visibility` at runtime). |
| **Do I need to handle HiDPI scaling?** | Qt 6 scales by default and coordinates are device-independent pixels. Test with `QT_SCALE_FACTOR=1.5`/`2` and avoid fixed pixel-perfect designs. |
| **What if the user resizes a window whose `width` was bound?** | The resize assigns `width`, overwriting the binding. Use literals for initial size; don't bind `Window.width` to something the user must be able to change. |
| **How do I center a window on screen?** | Compute `x`/`y` from `Screen.width`/`Screen.height` and the window size before showing (or rely on the window manager). |
| **Where do window size limits usually come from?** | From the content: the minimum sizes of your layouts plus margins — set them so controls never clip or overlap. |

---

**Previous:** [Chapter 10 — Navigation Between Pages](../../10.Navigation_Between_Pages/README.md)  
**Next:** [02 — Anchors and Parent Sizing](../02.Anchors_and_Parent_Sizing/README.md)
