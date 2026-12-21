# 05 — Theme and Style System

> **Goal:** centralize the design tokens (colors, spacing, radii, typography) in one QML singleton so every screen and component uses semantic names and the app can be restyled from one file.

**The one-sentence version:**

> Put every design token in a `Theme.qml` singleton (`pragma Singleton`, `QtObject`, semantic `readonly property` names) and have components read `Theme.accent`, `Theme.spacingMedium`, etc. — never raw hex colors or magic numbers.

This topic is part of [chapter 12 — QML Code Organization and Design Structure](../README.md).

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

A consistent UI is not built by copying the same hex colors into every file. It is built by naming the design decisions once and reusing those names everywhere. Those named values are called **design tokens**:

```text
Theme.qml (singleton)
├── colors      → bg, surface, surfaceRaised, border, textPrimary, textSecondary,
│                 textMuted, accent, accentHover, accentPressed, success
├── spacing     → spacingSmall (8), spacingMedium (16), spacingLarge (24)
├── radii       → radiusSmall (8), radiusMedium (14)
└── typography  → fontSmall (12), fontMedium (14), fontLarge (22)
```

Components write semantic bindings:

```qml
Rectangle {
    radius: Theme.radiusMedium
    color: Theme.surfaceRaised
    border.color: Theme.border
}
```

instead of:

```qml
// ❌ Scattered literals — every file invents its own palette
Rectangle {
    radius: 14
    color: "#1c1f2b"
    border.color: "#2f3547"
}
```

When the palette or spacing changes, you edit `Theme.qml` once and every binding updates. New components automatically match the existing screens because they read the same tokens.

### Why a QML singleton?

`Theme.qml` starts with `pragma Singleton` and its root is a non-visual `QtObject`:

```qml
pragma Singleton
import QtQuick

QtObject {
    readonly property color bg: "#12141c"
    // ...
}
```

- **One instance for the whole application.** Accessing `Theme.accent` from any file returns the same value; nothing is instantiated in the visual tree.
- **No plumbing.** Screens do not need to pass a theme object down through five levels; every component reads the singleton directly.
- **Value types are preserved.** `color` tokens are real color values (can be used in `gradient`, `border.color`, etc.), `int` tokens are numbers usable in arithmetic.
- **Easy to extend later.** A future light/dark switch can make the properties writable (or expose `Theme.mode` and rebind tokens) and all bindings update automatically — because components bound to `Theme.<token>` rather than copying values.

### Registering the singleton

Two places must know that `Theme.qml` is a singleton:

1. **CMake** — before `qt_add_qml_module(...)`:
   ```cmake
   set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
   qt_add_qml_module(appThemeAndStyleExample
       URI ThemeAndStyleExample
       VERSION 1.0
       QML_FILES
           Main.qml
           Theme.qml
           ThemedCard.qml
           ThemedButton.qml
   )
   ```
   The `set_source_files_properties` call **must come before** `qt_add_qml_module`; otherwise the generated `qmldir` registers `Theme.qml` as a regular type and `Theme.accent` resolves to `undefined`. The generated build `qmldir` should contain `singleton Theme 1.0 Theme.qml`.

2. **Source-tree preview (`qml Main.qml`)** — the plain `qml` tool does not run CMake, so this folder includes a tiny `qmldir` file:
   ```text
   singleton Theme 1.0 Theme.qml
   ```
   `Main.qml` also has `import "."` so the directory (and its `qmldir`) is loaded explicitly; components in the same folder resolve the singleton through the directory's `qmldir`. The `qmldir` is a preview helper only — it is not listed in `QML_FILES` (CMake generates the build `qmldir` from the `QT_QML_SINGLETON_TYPE` property).

### How components consume the theme

Components never define their own copy of the palette; they import the theme implicitly (same module / same directory) and bind to tokens:

- `ThemedCard.qml`: `color: Theme.surfaceRaised`, `border.color: Theme.border`, `radius: Theme.radiusMedium`, `anchors.margins: Theme.spacingLarge`, label colors `Theme.textPrimary` / `Theme.textSecondary`, font sizes `Theme.fontMedium` / `Theme.fontSmall`.
- `ThemedButton.qml`: `primary` variant chooses between accent colors and surface colors; all hover/pressed states use `Theme.accentHover`, `Theme.accentPressed`, `Theme.surfaceRaised`.
- `Main.qml`: window `color: Theme.bg`, header typography, spacing, and swatch previews all read the same tokens.

**Contrast with topic 01/02 examples:** those files contain literal hex colors (`#12141c`, `#7aa2f7`, ...) repeated across files because each example is intentionally minimal. In a real app, those literals would be moved into `Theme.qml` exactly like this topic shows.

### Naming tokens semantically

Use names that describe **role**, not appearance:

| Good token name | Avoid | Why |
|---|---|---|
| `accent`, `accentHover`, `accentPressed` | `blue`, `blueLight`, `blueDark` | If the brand changes to green, the name still makes sense |
| `textPrimary`, `textSecondary`, `textMuted` | `white`, `greyText` | Describes hierarchy; works in light and dark themes |
| `surface`, `surfaceRaised`, `bg`, `border` | `darkBg`, `cardColor` | Describes UI layers, not a specific palette |
| `spacingSmall/Medium/Large`, `radiusSmall/Medium`, `fontSmall/Medium/Large` | magic numbers everywhere | A small scale keeps the UI visually consistent |

### When to add to the theme (and when not to)

Add tokens for values that appear in **more than one place** or that express a design decision (brand color, standard spacing step, corner radius). Do not turn every one-off pixel offset into a token; a theme with 200 tokens is as hard to use as raw literals. A good starting size is the one in this example: ~11 colors, 3 spacings, 2 radii, 3 font sizes.

---

## 2. Key properties and API

### Tokens defined in `Theme.qml`

| Category | Token | Type | Value | Used for |
|---|---|---|---|---|
| Color | `bg` | `color` | `#12141c` | Window background |
| Color | `surface` | `color` | `#171a24` | Panels / secondary button background |
| Color | `surfaceRaised` | `color` | `#1c1f2b` | Cards, hovered secondary button |
| Color | `border` | `color` | `#2f3547` | Outlines, dividers |
| Color | `textPrimary` | `color` | `#ffffff` | Headings, values |
| Color | `textSecondary` | `color` | `#9aa5ce` | Body text |
| Color | `textMuted` | `color` | `#7c86a8` | Hints / captions |
| Color | `accent` | `color` | `#7aa2f7` | Primary buttons, highlights |
| Color | `accentHover` | `color` | `#93b4fa` | Hover state of accent controls |
| Color | `accentPressed` | `color` | `#5d85e0` | Pressed state of accent controls |
| Color | `success` | `color` | `#5fd39a` | Positive status text |
| Spacing | `spacingSmall` | `int` | `8` | Gaps between small items |
| Spacing | `spacingMedium` | `int` | `16` | Row spacing, button padding |
| Spacing | `spacingLarge` | `int` | `24` | Outer margins, card padding |
| Radius | `radiusSmall` | `int` | `8` | Buttons, swatches |
| Radius | `radiusMedium` | `int` | `14` | Cards |
| Typography | `fontSmall` | `int` | `12` | Body/caption text |
| Typography | `fontMedium` | `int` | `14` | Buttons, card titles |
| Typography | `fontLarge` | `int` | `22` | Screen title |

### Theme API and registration

| Mechanism | Where | Purpose |
|---|---|---|
| `pragma Singleton` | Top of `Theme.qml` | Marks the file as a singleton type |
| `QtObject` root | `Theme.qml` | Non-visual object holding only properties |
| `readonly property color/int ...` | `Theme.qml` | Design tokens; read-only so components cannot accidentally overwrite them |
| `set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)` | `CMakeLists.txt` **before** `qt_add_qml_module` | Registers the singleton in the generated module `qmldir` |
| `singleton Theme 1.0 Theme.qml` | `example/qmldir` | Preview helper so `qml Main.qml` resolves `Theme` from the source folder |
| `import "."` | `Main.qml` | Loads the folder's `qmldir` during preview |
| `property bool primary: true` | `ThemedButton.qml` | Component variant input; selects accent vs quiet token set |

### Reusable themed components

| Component | API | Tokens it reads |
|---|---|---|
| `ThemedCard` | `title`, `body`, default `content` alias (children go into the card's column) | `radiusMedium`, `surfaceRaised`, `border`, `spacingLarge`, `spacingSmall`, `textPrimary`, `textSecondary`, `fontMedium`, `fontSmall`, `accent` |
| `ThemedButton` | inherits `Button` (`text`, `clicked`, ...) + `primary` | `radiusSmall`, `spacingMedium`, `fontMedium`, `textPrimary`, `textSecondary`, `accent`, `accentHover`, `accentPressed`, `surface`, `surfaceRaised`, `border` |

---

## 3. Signals, methods and handlers

The theme singleton itself has **no signals or methods** — it is a pure set of `readonly property` values. The interaction happens through normal QML bindings and the controls' own signals:

- **Bindings react to tokens automatically.** `color: Theme.accent` inside a component updates if `Theme.accent` ever changes. In this example tokens are `readonly` constants, so they never change at runtime; the binding still documents the dependency and enables a future dynamic theme. If you later make tokens writable (e.g. a light/dark toggle), every binding across the app updates in one frame — no screen needs to broadcast a signal.

- **Button states use bindings, not handlers.** `ThemedButton` styles its background with nested ternaries:
  ```qml
  color: root.primary
         ? (root.down ? Theme.accentPressed
                      : root.hovered ? Theme.accentHover : Theme.accent)
         : (root.down ? Theme.surfaceRaised
                      : root.hovered ? Theme.surfaceRaised : Theme.surface)
  ```
  `down` and `hovered` are built-in `Button` properties; QML re-evaluates the color binding when they change. No `onPressed`/`onHoveredChanged` handler is needed.

- **The `contentItem` uses `root.text`.** `ThemedButton` inherits `Button`, which already exposes `text`, `clicked()` and state properties; the component only styles `contentItem` and `background`. Callers connect `onClicked` exactly as with a normal `Button`:
  ```qml
  ThemedButton {
      text: "Primary action"
      onClicked: root.actionCount += 1
  }
  ```

- **Screen state in `Main.qml`.** `property int actionCount: 0` is updated by the primary button's `onClicked` and reset to `0` by the secondary button; the live-state card displays a binding to `actionCount`. The theme tokens stay untouched — styling and state remain separate concerns.

If you later add a theme switcher, make the tokens writable (or provide two sets switched by a `property int mode`), and the same bindings update all components without header changes.

---

## 4. How the example is built

### Project structure

```text
05.Theme_and_Style/
├── README.md
└── example/
    ├── CMakeLists.txt     # QT_QML_SINGLETON_TYPE property BEFORE qt_add_qml_module
    ├── main.cpp
    ├── qmldir             # preview helper: singleton Theme 1.0 Theme.qml (not in QML_FILES)
    ├── Main.qml           # window, swatches, cards + buttons; uses Theme.* everywhere
    ├── Theme.qml          # pragma Singleton, QtObject, all tokens
    ├── ThemedCard.qml     # reusable card, tokens only
    └── ThemedButton.qml   # reusable primary/secondary button, tokens only
```

### Token flow diagram

```text
Theme.qml (singleton)
   │ Theme.bg / surface / accent / spacingMedium / radiusMedium / ...
   ├── Main.qml          → window color, margins, typography, swatches
   ├── ThemedCard.qml    → background, border, radius, padding, title/body colors
   └── ThemedButton.qml  → label + background colors, radius, padding, font
```

### How the CMake and preview pieces fit together

1. In `CMakeLists.txt`:
   - `set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)` comes before `qt_add_qml_module(...)`.
   - `qt_add_qml_module` lists `Main.qml`, `Theme.qml`, `ThemedCard.qml`, `ThemedButton.qml` in `QML_FILES`.
   - The generated `qmldir` in the build folder contains `singleton Theme 1.0 Theme.qml`, so the compiled app resolves `Theme` from the same module.
2. In the source folder for `qml Main.qml`:
   - `qmldir` contains `singleton Theme 1.0 Theme.qml`.
   - `Main.qml` has `import "."`; its sibling components (`ThemedCard`, `ThemedButton`) are in the same folder and their `Theme.*` references resolve through the folder's `qmldir`.
3. The single `Main.qml` demonstrates tokens on the window, on the swatch row, and inside both themed components. Changing a token in `Theme.qml` restyles all of them at once.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Theme and style system.
// Goal  : every color, spacing, radius and font size comes from Theme.qml
//         (a QML singleton). Components read semantic token names, so the whole
//         application can be restyled by editing one file.
//
// Run : build with CMake (see example/CMakeLists.txt), or from this folder:
//         qml Main.qml
//       (the local `qmldir` file registers `singleton Theme 1.0 Theme.qml`).
// ============================================================================

// QtQuick: Window, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Own directory import: resolves the Theme singleton from the local qmldir
// when previewing with `qml Main.qml`. In the CMake build the types are in the
// same QML module, so this import is harmless there as well.
import "."

Window {
    id: root

    width: 900
    height: 620
    minimumWidth: 640
    minimumHeight: 500
    visible: true
    title: qsTr("12.05 — Theme and Style System")
    color: Theme.bg

    // Small piece of local state so the buttons do something visible.
    property int actionCount: 0

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingLarge
        spacing: Theme.spacingMedium

        // --------------------------------------------------------------------
        // Header using theme typography and colors
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Theme and Style — Theme.qml singleton"
            color: Theme.textPrimary
            font.pixelSize: Theme.fontLarge
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "No component below contains a raw color or spacing value. Edit Theme.qml once and every screen, card and button follows."
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSmall
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // Color token swatches (each one reads Theme.<token>)
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Repeater {
                model: [
                    { name: "accent", color: Theme.accent },
                    { name: "success", color: Theme.success },
                    { name: "surface", color: Theme.surface },
                    { name: "surfaceRaised", color: Theme.surfaceRaised },
                    { name: "border", color: Theme.border }
                ]

                delegate: ColumnLayout {
                    id: swatch

                    required property var modelData

                    Layout.fillWidth: true
                    spacing: 4

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: Theme.radiusSmall
                        color: swatch.modelData.color
                        border.color: Theme.border
                        border.width: 1
                    }

                    Label {
                        Layout.fillWidth: true
                        text: swatch.modelData.name
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Two reusable themed components
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.spacingMedium

            // Card with buttons added as default-property children.
            ThemedCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "ThemedCard + ThemedButton"
                body: "The card, its border, padding, radius and typography all come from Theme. The buttons below use the primary and secondary variants of the same component."

                RowLayout {
                    spacing: Theme.spacingSmall

                    ThemedButton {
                        text: "Primary action"
                        onClicked: root.actionCount += 1
                    }

                    ThemedButton {
                        text: "Secondary"
                        primary: false
                        onClicked: root.actionCount = 0
                    }
                }
            }

            // A second card proving the same tokens style a different content.
            ThemedCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "Live state"
                body: "state owned by Main.qml: actionCount = " + root.actionCount

                Label {
                    Layout.fillWidth: true
                    text: root.actionCount === 0
                          ? "Click the primary button to increment."
                          : "Primary button clicked " + root.actionCount + " time"
                            + (root.actionCount === 1 ? "" : "s") + "."
                    color: Theme.success
                    font.pixelSize: Theme.fontSmall
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
```

### `Theme.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / Theme.qml
// ----------------------------------------------------------------------------
// The THEME singleton: every design token used by the application in one file.
//
// `pragma Singleton` + `QtObject` means there is exactly ONE instance of this
// file, available by name (`Theme.bg`, `Theme.accent`, ...) from any QML file
// without instantiating anything.
//
// Why a singleton instead of scattered literals?
//   - one place to change the palette, spacing scale and corner radii
//   - no copy-pasted color strings across screens and components
//   - components read semantic names (Theme.surface, Theme.textPrimary)
//     instead of hard-coded hex values
//
// CMake note: because this file is a singleton, CMakeLists.txt contains
//   set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
// BEFORE qt_add_qml_module(...). For `qml Main.qml` previews the small qmldir
// file in this folder declares `singleton Theme 1.0 Theme.qml`.
// ============================================================================

pragma Singleton

// QtQuick: provides the QtObject type and basic QML value types.
import QtQuick

// Root object of the singleton: it has no visual appearance, only properties.
QtObject {
    // ------------------------------------------------------------------------
    // COLOR TOKENS — semantic names, not "blue1"/"blue2"
    // ------------------------------------------------------------------------
    readonly property color bg: "#12141c"            // window background
    readonly property color surface: "#171a24"       // panels / header
    readonly property color surfaceRaised: "#1c1f2b" // cards on top of panels
    readonly property color border: "#2f3547"        // subtle dividers and outlines

    readonly property color textPrimary: "#ffffff"   // headings and values
    readonly property color textSecondary: "#9aa5ce" // body text
    readonly property color textMuted: "#7c86a8"     // hints and captions

    readonly property color accent: "#7aa2f7"        // primary interactive color
    readonly property color accentHover: "#93b4fa"   // hover state
    readonly property color accentPressed: "#5d85e0" // pressed state
    readonly property color success: "#5fd39a"       // positive state

    // ------------------------------------------------------------------------
    // SPACING SCALE — use these instead of arbitrary numbers in margins
    // ------------------------------------------------------------------------
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 16
    readonly property int spacingLarge: 24

    // ------------------------------------------------------------------------
    // CORNER RADII
    // ------------------------------------------------------------------------
    readonly property int radiusSmall: 8
    readonly property int radiusMedium: 14

    // ------------------------------------------------------------------------
    // TYPOGRAPHY
    // ------------------------------------------------------------------------
    readonly property int fontSmall: 12
    readonly property int fontMedium: 14
    readonly property int fontLarge: 22
}
```

### `ThemedCard.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / ThemedCard.qml
// ----------------------------------------------------------------------------
// A reusable card styled ONLY with Theme tokens. There is not a single hex
// color or magic spacing number in this file — change Theme.qml and every
// ThemedCard in the application updates at the same time.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    // ------------------------------------------------------------------------
    // Public API
    // ------------------------------------------------------------------------
    property string title: "Card"
    property string body: "Card body text"

    // Default property alias: children declared inside a ThemedCard are placed
    // in the card's content column automatically (extra buttons, labels, ...).
    default property alias content: contentColumn.data

    // ------------------------------------------------------------------------
    // Styling from the Theme singleton
    // ------------------------------------------------------------------------
    radius: Theme.radiusMedium
    color: Theme.surfaceRaised
    border.color: Theme.border
    border.width: 1

    // Height follows the content plus padding.
    implicitHeight: contentColumn.implicitHeight + Theme.spacingLarge * 2

    ColumnLayout {
        id: contentColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.spacingLarge
        spacing: Theme.spacingSmall

        // Title row with a small accent dot.
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Rectangle {
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: Theme.accent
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

        // Body text.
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

### `ThemedButton.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / ThemedButton.qml
// ----------------------------------------------------------------------------
// A reusable button styled ONLY with Theme tokens.
//
// Public API:
//   property bool primary : true  → accent button; false → quiet surface button
//   (text, enabled, clicked, ... come from the Qt Quick Controls Button root)
// ============================================================================

// QtQuick: Rectangle (background shape).
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

Button {
    id: root

    // False makes a quieter "secondary" button using surface/border tokens.
    property bool primary: true

    implicitHeight: 44
    leftPadding: Theme.spacingMedium
    rightPadding: Theme.spacingMedium

    // Custom label using theme typography and colors.
    contentItem: Label {
        text: root.text
        color: root.primary ? Theme.textPrimary : Theme.textSecondary
        font.pixelSize: Theme.fontMedium
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Custom background: rounded shape, colors from Theme.
    background: Rectangle {
        radius: Theme.radiusSmall
        color: root.primary
               ? (root.down ? Theme.accentPressed
                            : root.hovered ? Theme.accentHover : Theme.accent)
               : (root.down ? Theme.surfaceRaised
                            : root.hovered ? Theme.surfaceRaised : Theme.surface)
        border.color: root.primary ? Theme.accentHover : Theme.border
        border.width: 1
    }
}
```

### `qmldir`

```text
singleton Theme 1.0 Theme.qml
```

---

## 6. Line by line

### `Theme.qml`

- **`pragma Singleton`** — first statement in the file; must appear before imports.
- **`import QtQuick`** — provides `QtObject` and value types.
- **`QtObject { ... }`** — non-visual root; holds `readonly property color`, `readonly property int` tokens grouped by category: colors, spacing scale, corner radii, typography. Every property is `readonly` so components cannot modify the theme by accident.
- **Comment banner at the top** documents the CMake requirement and the preview `qmldir` so the setup is not mysterious.

### `ThemedCard.qml`

- **`Rectangle`** with `radius: Theme.radiusMedium`, `color: Theme.surfaceRaised`, `border.color: Theme.border`, `border.width: 1` — zero raw literals.
- **Public API** — `property string title`, `property string body`, and `default property alias content: contentColumn.data`.
  - The default property alias means any child declared inside a `ThemedCard` instance is added to `contentColumn`'s `data`, i.e., laid out under the title/body. In `Main.qml`, the first card gets a `RowLayout` with two buttons as its content.
- **`implicitHeight: contentColumn.implicitHeight + Theme.spacingLarge * 2`** — height follows content plus top/bottom padding from the token scale.
- **Inner `ColumnLayout`** — anchored left/right/top with `anchors.margins: Theme.spacingLarge` (24 px padding), `spacing: Theme.spacingSmall`.
- **Title row** — accent dot (`color: Theme.accent`) + `Label` using `Theme.textPrimary`, `Theme.fontMedium`, bold, `elide`.
- **Body `Label`** — `Theme.textSecondary`, `Theme.fontSmall`, `wrapMode: Text.WordWrap`.

### `ThemedButton.qml`

- **Root is `Button`** — inherits `text`, `enabled`, `down`, `hovered`, `clicked`.
- **`property bool primary: true`** — selects the visual variant; false gives a quiet surface button.
- **`implicitHeight: 44`, `leftPadding/rightPadding: Theme.spacingMedium`** — consistent control height and horizontal padding.
- **`contentItem: Label`** — `color: root.primary ? Theme.textPrimary : Theme.textSecondary`, `font.pixelSize: Theme.fontMedium`, bold, centered.
- **`background: Rectangle`** — `radius: Theme.radiusSmall`, color chosen from `Theme.accent` / `Theme.accentHover` / `Theme.accentPressed` (primary) or `Theme.surface` / `Theme.surfaceRaised` (secondary) based on `root.down` and `root.hovered`; border uses `Theme.accentHover` or `Theme.border`.

### `Main.qml`

- **`import "."`** — loads the directory's `qmldir` so `Theme` is available in source preview; in the CMake module the types are in the same module.
- **`Window { color: Theme.bg }`** — window background is a token.
- **Header labels** — `Theme.textPrimary`, `Theme.textSecondary`, `Theme.textMuted`, `Theme.fontLarge`, `Theme.fontSmall`.
- **Swatch `RowLayout` with `Repeater`** — array of `{ name, color: Theme.<token> }` objects; each delegate (`id: swatch`, `required property var modelData`) renders a rounded rectangle and token name. This makes the palette inspectable at runtime.
- **Two `ThemedCard`s** — the first declares a `RowLayout` with two `ThemedButton`s as default-property content (`Primary action` increments `root.actionCount`, `Secondary` resets it); the second shows `actionCount` live in its body and status label, demonstrating that theme and application state stay independent.
- **`property int actionCount: 0`** — small screen state; not part of the theme.

### `qmldir`

- **`singleton Theme 1.0 Theme.qml`** — one-line declaration used only by the `qml` runtime for source preview. CMake generates its own build `qmldir` from the `QT_QML_SINGLETON_TYPE` property; this file is not in `QML_FILES`.

### `CMakeLists.txt` order matters

`set_source_files_properties(Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)` appears **before** `qt_add_qml_module(...)`. If it is placed after, the generated module treats `Theme.qml` as a normal type, the singleton registration is missing, and runtime color assignments fail with `Unable to assign [undefined] to QColor`.

---

## 7. Common mistakes

- ❌ **Scattering hex colors and magic numbers across files.** Every literal in a component is a future inconsistency. Add a semantic token to `Theme.qml` and bind to it.
- ❌ **Naming tokens by appearance** (`blueButton`, `greyText`) instead of role (`accent`, `textSecondary`). Rename before the names spread across the codebase.
- ❌ **Forgetting `pragma Singleton`** in `Theme.qml` — `Theme.accent` then tries to use the type as a value and fails, or the file behaves like a component.
- ❌ **Forgetting `set_source_files_properties(... QT_QML_SINGLETON_TYPE TRUE)`** in CMake, or placing it **after** `qt_add_qml_module`. The generated `qmldir` must contain `singleton Theme 1.0 Theme.qml`; check the build folder output if `Theme.accent` is `undefined`.
- ❌ **Previewing with `qml Main.qml` without the helper `qmldir`.** The plain `qml` tool does not run CMake, so without `singleton Theme 1.0 Theme.qml` in the folder, `Theme` is unresolved during preview.
- ❌ **Using `set_context_property` / registering the theme from C++ unnecessarily** when a QML singleton suffices. A singleton is simpler and typed; C++ registration is for C++-backed singletons.
- ❌ **Making tokens writable when they should be constant.** `readonly property` prevents components from accidentally assigning `Theme.accent = ...`; only make tokens writable if you actually implement runtime theme switching.
- ❌ **Putting application state in `Theme.qml`.** The theme holds design decisions (colors, spacing), not `actionCount` or selected tabs; state belongs to the screen (topic 04).
- ❌ **Over-theming.** Turning every 1 px offset, margin or one-off color into a token creates a huge unreadable theme. Tokenize values that repeat or encode a design rule.
- ❌ **Components reading `Theme` for their entire structure.** The theme gives values; layout decisions (which card goes where) still belong to the screen/component itself.
- ❌ **Mixing light and dark literals in one component.** If a component needs both variants, express them as tokens (`surface`, `textPrimary`) and switch token values, not inline colors.
- ❌ **Forgetting imports in files that use QML types.** `ThemedCard`/`ThemedButton` still need `import QtQuick`, `QtQuick.Controls`, `QtQuick.Layouts` for their types; the singleton only supplies values.

---

## 8. Exercise

1. **Add a `themed` value to `ThemedCard`:** `property color accent: Theme.accent` and use it for the title dot, then pass `accent: Theme.success` from one card in `Main.qml`. Verify it stays a token-driven component.
2. **Add a `Theme` token for control height** (`readonly property int controlHeight: 44`) and replace the literal `44` in `ThemedButton`.
3. **Create a `ThemedBadge.qml`** component (small rounded label) that uses `Theme.radiusSmall`, `Theme.accent`, `Theme.textPrimary`, `Theme.fontSmall`, and place one in `Main.qml` or inside a `ThemedCard`.
4. **Simulate a light theme:** temporarily change `Theme.bg` to a light color and `Theme.textPrimary` to a dark color, then run the app. Any leftover literal color in a component will show up as a visible bug — fix it by adding a token.
5. **Experiment with runtime switching (optional):** remove `readonly` from the tokens you want to vary, add `property bool dark: true` and `property color bg: dark ? "#12141c" : "#f5f6fa"`, etc., and wire a `Switch` in `Main.qml`. Observe all `Theme.*` bindings update with no screen changes.
6. **Break the CMake order on purpose:** move `set_source_files_properties(...)` after `qt_add_qml_module(...)`, rebuild, inspect the build `qmldir`, and observe the missing `singleton` line.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Where should colors and spacing be defined?** | In one theme singleton (`Theme.qml`) as semantic tokens: colors by role, spacing/radius/typography as small scales. Components bind to `Theme.<token>`. |
| **Why `pragma Singleton` + `QtObject`?** | The theme is one shared non-visual object accessible by name from every QML file without instantiating it or passing it through the tree. |
| **Why must the CMake property come first?** | `qt_add_qml_module` generates the module `qmldir` when it runs; `QT_QML_SINGLETON_TYPE` must already be set on the source file so the generated `qmldir` declares it as `singleton`. |
| **What is the `qmldir` file in `example/` for?** | It is a preview helper for `qml Main.qml`, which bypasses CMake. The real build uses CMake's generated `qmldir`; the helper is not listed in `QML_FILES`. |
| **Why `import "."` in `Main.qml`?** | It explicitly imports the example folder, making its `qmldir` (and thus `Theme` in preview mode) visible. In the CMake build the same-module types resolve anyway. |
| **Should tokens be `readonly`?** | Yes for a static theme — it prevents components from overwriting the palette. Make specific tokens writable only when implementing runtime theme switching. |
| **Can a component define its own colors?** | Only if the value is genuinely local and single-use; otherwise add a semantic token. Reusable components (`ThemedCard`, `ThemedButton`) should contain zero raw colors. |
| **Do I need to import `Theme` explicitly in each file?** | In this example all files are in the same QML module/folder, so `Theme` resolves without an extra import. If you split the theme into a separate module/folder, import that module (or use a relative directory import for previews). |
| **How do I handle button hover/pressed states?** | Bind to the control's built-in `hovered`/`down` properties and select between tokens (`Theme.accent`, `Theme.accentHover`, `Theme.accentPressed`) — no handlers required. |
| **Should spacing scales be `int` or `real`?** | `int` in device-independent pixels is typical for spacing/radius/font sizes; use `real` if you need fractional values. Either works in bindings. |

---

**Previous:** [04 — Data Flow and Composition](../04.Data_Flow_and_Composition/README.md)  
**Next:** [06 — Refactoring and Shared Components](../06.Refactoring_and_Shared_Components/README.md)
