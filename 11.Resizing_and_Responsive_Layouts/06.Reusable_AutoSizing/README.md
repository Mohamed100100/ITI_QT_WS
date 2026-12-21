# 06 — Reusable Auto-Sizing Components

> **Goal:** package sizing rules inside reusable QML components: content-sized pills and layout-flexible cards that behave correctly wherever they are used.

**The one-sentence version:**

> A good reusable component exposes a natural size via `implicitWidth`/`implicitHeight` and lets its consumer decide whether to stretch it with `Layout.fillWidth`/`Layout.fillHeight`; content-sized components like `Pill` copy their implicit size to `width`/`height` so positioners like `Flow` use it too.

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

When you turn a UI pattern into a reusable `.qml` component, the hard part is **sizing**: the component must look right when placed in a `Flow`, in a `GridLayout`, in a `RowLayout`, or on its own. Two complementary patterns cover most cases:

### Pattern 1 — Content-sized component (`Pill.qml`)

A pill/tag/badge should be exactly as wide as its text plus padding, and never stretch to the parent's width:

```qml
Rectangle {
    id: pill
    property string text: ""
    property color accent: "#7aa2f7"

    implicitWidth: label.implicitWidth + 24
    implicitHeight: 30
    width: implicitWidth     // for positioners (Flow/Row) that use width/height
    height: implicitHeight

    radius: height / 2
    color: "#202433"
    border.color: pill.accent

    Label {
        id: label
        anchors.centerIn: parent
        text: pill.text
        color: pill.accent
    }
}
```

- **`implicitWidth`/`implicitHeight`** declare the natural content-driven size. Layouts use `implicitWidth`/`implicitHeight` as the preferred size when no `Layout.preferred*` is set.
- **`width: implicitWidth; height: implicitHeight`** make it work in positioners (`Row`, `Column`, `Flow`), which read `width`/`height` rather than implicit sizes. It is still not parent-relative — it's content-relative.
- In a `Layout`, its default `Layout.fillWidth: false` keeps it at that natural size.

### Pattern 2 — Layout-flexible component (`FlexCard.qml`)

A card should have a sensible natural size but accept stretching from its consumer:

```qml
Rectangle {
    id: card
    property string title: "Card title"
    property string body: "Card body"
    property string footer: ""

    implicitWidth: 240
    implicitHeight: 150

    // inner layout anchors to the card's own edges — follows whatever size the parent assigns
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        // ...
    }
}
```

Usage decides the behavior:

```qml
// natural size (preferred only)
FlexCard { title: "A" }

// flexible — fills its grid cell
FlexCard { Layout.fillWidth: true; Layout.fillHeight: true; title: "B" }
```

Inside the card, the inner `ColumnLayout` uses `anchors.fill: parent` (not `width: parent.width`) and the text labels use `Layout.fillWidth: true` with `elide`/`wrapMode`, so the content adapts to whatever size the consumer gives the card.

### Content-sized vs flexible vs fixed — summary

| Component style | Implicit size | Stretch behavior | Typical examples |
|---|---|---|---|
| **Content-sized** | From content (`label.implicitWidth + padding`) | Never stretches; `Flow` wraps them | Pill, chip, tag, badge |
| **Flexible** | Sensible default, overridable | Consumer adds `Layout.fillWidth/Height: true` | Card, panel, form section |
| **Fixed** | Constant explicit size | Never stretches; optionally centered/pinned | Icon button, avatar, logo, toolbar |

### Component API design rules for sizing

1. **Expose the natural size on the root** (`implicitWidth`, `implicitHeight`) rather than hard-coding `width`/`height` when it can be derived.
2. **Use `implicitWidth` when content drives size**, even if you also set `width: implicitWidth` for positioners. A bare fixed `width` would prevent content from adapting when the consumer overrides it.
3. **Let the consumer own `Layout.fillWidth`/`fillHeight`.** Do not set `Layout.fillWidth: true` inside a reusable component — you would force it to stretch in every usage. If a component needs a say (e.g. minimum size), expose properties or set `Layout.minimumWidth` defaults in the consumer.
4. **Anchor the internal layout to the root** (`anchors.fill: parent`, with margins) so the component works at any size assigned by its parent layout.
5. **Make text shrink gracefully** (`elide` for single lines, `wrapMode` for paragraphs) so the component's minimum usable width stays small.
6. **Document sizing in comments** at the top of the component (as `Pill.qml` and `FlexCard.qml` do).

**When to use this pattern:** any time a card, button, badge, list row or chip is used in more than one place or in more than one container. It separates "what I look like" from "how much space I get".

---

## 2. Key properties and API

### Properties every reusable sized component should know

| Property | Where it lives | Why it matters |
|---|---|---|
| `implicitWidth` / `implicitHeight` | Component root | Natural/preferred size used by layouts and positioners |
| `width` / `height` | Component root | Positioners read these; setting `width: implicitWidth` makes content-sized components work in `Flow`/`Row`/`Column` |
| `Layout.fillWidth` / `Layout.fillHeight` | Set by the **consumer** on the component instance | Decides whether this instance stretches in its parent layout |
| `Layout.preferredWidth` / `preferredHeight` | Consumer (or component's implicit size) | Starting size before stretch |
| `Layout.minimumWidth` / `minimumHeight` | Consumer (often needed on cards) | Smallest usable size |
| `Layout.maximumWidth` / `maximumHeight` | Consumer (often needed on cards) | Cap for very wide windows |
| `anchors.fill: parent` + margins | Internal layout inside the component | Makes inner content follow the size assigned to the root |

### Sizing-related properties used in the example

| File | Property | Purpose |
|---|---|---|
| `Pill.qml` | `implicitWidth: label.implicitWidth + 24` | Width follows the text plus 12 px horizontal padding on each side |
| `Pill.qml` | `implicitHeight: 30` | Fixed pill height |
| `Pill.qml` | `width: implicitWidth; height: implicitHeight` | Positioner-friendly (`Flow` reads width/height) |
| `Pill.qml` | `radius: height / 2` | Capsule ends follow height |
| `Pill.qml` | `property color accent` | Public API for border/text color |
| `FlexCard.qml` | `implicitWidth: 240; implicitHeight: 150` | Natural size when the consumer doesn't stretch it |
| `FlexCard.qml` | `Layout.fillWidth/Height` (not set here — set by consumer in `Main.qml`) | Consumer controls stretch |
| `FlexCard.qml` | inner `ColumnLayout { anchors.fill: parent; anchors.margins: 14 }` | Content follows the card's assigned size |
| `FlexCard.qml` | title/footer `fillWidth + elide`; body `fillWidth + wrapMode` | Text shrinks without forcing a large minimum width |
| `FlexCard.qml` | accent dot `preferred/maximumWidth: 10` | Fixed decorative element inside a flexible card |
| `Main.qml` | `compact: root.width < 760` | Responsive 1↔2 column grid |
| `Main.qml` | `Flow { Layout.fillWidth: true }` of `Pill`s | Content-sized pills wrap automatically |
| `Main.qml` | `FlexCard { Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumWidth: 180; Layout.minimumHeight: 104 }` | Flexible cards fill grid cells and have minimums |
| `Main.qml` | `GridLayout { columns: root.compact ? 1 : 2; rowSpacing/columnSpacing: 12 }` | Responsive card grid |

---

## 3. Signals, methods and handlers

The components themselves have no custom signals; they are declarative and reactive. Useful existing signals during sizing work:

| Signal / handler | When it fires |
|---|---|
| `implicitWidthChanged()` / `implicitHeightChanged()` | The component's content changed and its natural size changed (e.g. Pill text changes); layouts recalculate |
| `widthChanged()` / `heightChanged()` | The size assigned by the parent layout/positioner changed |
| `Label.implicitWidthChanged()` | The label text/font changed; Pill's `implicitWidth` binding re-evaluates |
| `Flow` reflow | Automatic when widths or `Flow.width` change |
| `GridLayout.columnsChanged()` | Compact ↔ wide switch changes the grid columns |

A good reusable component needs no sizing handlers — its `implicitWidth`/`implicitHeight` bindings and inner `anchors.fill` are enough. If you ever need to know when your component got resized (e.g. to load a higher-res image), connect to `widthChanged`/`heightChanged`.

---

## 4. How the example is built

The example shows two reusable components in one responsive window:

```text
Main.qml (Window, 1000 × 760, min 440 × 600)
├── compact: root.width < 760
└── ColumnLayout (anchors.fill, margins & spacing depend on compact)
    ├── Header title (elide) + explanation (wrap)
    ├── Section 1 — "Content-sized — Pill.qml"
    │   ├── Section label + explanation
    │   └── Flow (Layout.fillWidth) with 7 Pills:
    │       QML, Qt 6, Layouts, Anchors, implicitWidth, Responsive, Flow wrapping
    ├── Section 2 — "Flexible — FlexCard.qml"
    │   ├── Section label + explanation
    │   └── GridLayout (fillWidth + fillHeight, columns: compact ? 1 : 2)
    │       ├── FlexCard "Content-sized"   (fillWidth/Height, min 180 × 104)
    │       ├── FlexCard "Layout-flexible" (fillWidth/Height, min 180 × 104)
    │       ├── FlexCard "Text that shrinks well" (fillWidth/Height, min 180 × 104)
    │       └── FlexCard "Responsive grid" (fillWidth/Height, min 180 × 104)
    └── Footer live read-out + tip
```

`Pill.qml` (content-sized):

```text
Rectangle (radius: height / 2, dark fill, accent border)
├── property string text, property color accent
├── implicitWidth: label.implicitWidth + 24
├── implicitHeight: 30
├── width: implicitWidth, height: implicitHeight
└── Label (id: label, anchors.centerIn: parent, text: pill.text, color: pill.accent)
```

`FlexCard.qml` (layout-flexible):

```text
Rectangle (radius: 12, dark card, 1 px border)
├── properties: title, body, footer, accent
├── implicitWidth: 240, implicitHeight: 150
└── ColumnLayout (anchors.fill, margins: 14, spacing: 6)
    ├── RowLayout (fillWidth)
    │   ├── title Label (fillWidth, elide, bold white)
    │   └── accent dot Rectangle — fixed 10 × 10
    ├── body Label (fillWidth, wrapMode: WordWrap)
    ├── Item { Layout.fillHeight: true }  ← pushes footer to the bottom
    └── footer Label (fillWidth, elide, accent color)
```

What to watch:

- **Resize narrow (< 760 px)** — margins/spacing shrink, the grid becomes 1 column, each card takes the full width, pills wrap into more rows. Each pill stays exactly `text width + 24` px; no pill stretches.
- **Resize wide** — the grid becomes 2 columns with 4 cards (2 rows), cards fill their cells (thanks to `Layout.fillWidth`/`fillHeight` set in `Main.qml`), and pills stay in a single row until they need to wrap.
- **Footer** shows `Window W × H`, `compact (1 column)` / `wide (2 columns)`, the first card's actual size, and the grid's columns.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Pill.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 06.Reusable_AutoSizing
// example / Pill.qml
// ----------------------------------------------------------------------------
// Reusable, CONTENT-SIZED component.
//
// A pill should be as big as its text plus padding — never tied to the parent's
// width. We express that with implicitWidth / implicitHeight:
//   • implicitWidth  = label's natural width + horizontal padding
//   • implicitHeight = fixed 30 px
//   • width / height copy the implicit size so the pill also works in
//     positioners like Flow (which use width/height rather than implicit size)
//
// If this component is placed inside a Layout, set Layout.fillWidth: false
// (the default) and the layout will use its implicit size as the preferred size.
// ============================================================================

import QtQuick

import QtQuick.Controls

Rectangle {
    id: pill

    // Public API: the text to show and the accent/border/text color.
    property string text: ""
    property color accent: "#7aa2f7"

    // Natural (content-driven) size.
    implicitWidth: label.implicitWidth + 24
    implicitHeight: 30

    // In a positioner (Flow/Row/Column) the item's width/height are used,
    // so keep them equal to the implicit size. This is a size derived from
    // the content, NOT from the parent.
    width: implicitWidth
    height: implicitHeight

    radius: height / 2
    color: "#202433"
    border.color: pill.accent
    border.width: 1

    Label {
        id: label
        anchors.centerIn: parent
        text: pill.text
        color: pill.accent
        font.pixelSize: 12
        font.bold: true
    }
}
```

### `FlexCard.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 06.Reusable_AutoSizing
// example / FlexCard.qml
// ----------------------------------------------------------------------------
// Reusable, FLEXIBLE component.
//
// The card gives its consumer a sensible natural size via implicitWidth /
// implicitHeight (240 × 150). The consumer decides whether it stretches:
//   FlexCard { Layout.fillWidth: true; Layout.fillHeight: true }
// stretches with its grid cell; without those attached properties the layout
// uses the implicit size as the preferred size.
//
// Inside, a ColumnLayout anchors to the card's edges, so the title, body and
// footer follow whatever size the parent layout assigns to the card. Long text
// elides (title/footer) or wraps (body) instead of overflowing.
// ============================================================================

import QtQuick

import QtQuick.Controls

import QtQuick.Layouts

Rectangle {
    id: card

    // Public API: title, body text, footer line and accent color.
    property string title: "Card title"
    property string body: "Card body text"
    property string footer: ""
    property color accent: "#7aa2f7"

    // Natural (preferred) size when the parent layout has room to spare.
    implicitWidth: 240
    implicitHeight: 150

    radius: 12
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    // The inner layout fills the card, so it follows the size assigned by
    // the parent layout (or by width/height if used outside a layout).
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 6

        // Title row: flexible text (elides) + fixed small accent dot.
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Label {
                Layout.fillWidth: true
                text: card.title
                color: "white"
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
            }

            // Fixed 10 × 10 dot: fillWidth/fillHeight false + max size.
            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 10
                Layout.maximumWidth: 10
                Layout.preferredHeight: 10
                Layout.maximumHeight: 10
                Layout.alignment: Qt.AlignVCenter
                radius: 5
                color: card.accent
            }
        }

        // Body paragraph: takes the card width, wraps when narrow.
        Label {
            Layout.fillWidth: true
            text: card.body
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        // Push the footer to the bottom of the card.
        Item { Layout.fillHeight: true }

        // Footer line: flexible width with elide.
        Label {
            Layout.fillWidth: true
            text: card.footer
            color: card.accent
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }
}
```

### `Main.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 06.Reusable_AutoSizing
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — reusable components that size themselves correctly.
// Goal  : show two complementary patterns for custom QML components:
//           1. Pill.qml     → content-sized: implicitWidth/implicitHeight from
//                             its Label; never stretches; wraps in a Flow
//           2. FlexCard.qml → flexible: gives a natural implicit size but
//                             accepts Layout.fillWidth/fillHeight from its user
//         Main.qml places both in responsive containers (Flow + GridLayout)
//         and shows a compact/wide breakpoint (1 or 2 grid columns).
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, GridLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 1000
    height: 760
    visible: true
    minimumWidth: 440
    minimumHeight: 600
    title: qsTr("11.06 — Reusable Auto-Sizing Components")
    color: "#12141c"

    // Compact breakpoint: one grid column and smaller margins below 760 px.
    readonly property bool compact: root.width < 760

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.compact ? 12 : 20
        spacing: root.compact ? 10 : 14

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Reusable components — content-sized vs layout-flexible"
            color: "white"
            font.pixelSize: root.compact ? 19 : 23
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "A good reusable component exposes its natural size (implicitWidth / implicitHeight) and lets the consumer decide whether to stretch it with Layout.fillWidth / Layout.fillHeight. Text inside elides or wraps instead of overflowing."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // 1 · CONTENT-SIZED PILLS — Pill.qml
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "1 · Content-sized — Pill.qml (width = text + padding, never stretches)"
            color: "white"
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Pill.qml sets implicitWidth from its Label and copies it to width/height. Flow places the pills left to right and wraps them onto new lines when the window gets narrow; each pill keeps its own size."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        // Flow is not a Layout: it uses each child's width/height and wraps.
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Pill { text: "QML"; accent: "#7aa2f7" }
            Pill { text: "Qt 6"; accent: "#5fd39a" }
            Pill { text: "Layouts"; accent: "#b79cff" }
            Pill { text: "Anchors"; accent: "#e79ac4" }
            Pill { text: "implicitWidth"; accent: "#7aa2f7" }
            Pill { text: "Responsive"; accent: "#5fd39a" }
            Pill { text: "Flow wrapping"; accent: "#b79cff" }
        }

        // --------------------------------------------------------------------
        // 2 · FLEXIBLE CARDS — FlexCard.qml
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "2 · Flexible — FlexCard.qml (implicit 240 × 150, fills its grid cell)"
            color: "white"
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Each FlexCard has a natural implicit size, but here the GridLayout is told to fill the available space. Cards stretch with their cells; titles/footers elide and body text wraps. The grid uses 2 columns on wide windows and 1 column when compact."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        GridLayout {
            id: cardGrid

            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: root.compact ? 1 : 2
            rowSpacing: 12
            columnSpacing: 12

            FlexCard {
                id: firstCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Content-sized"
                body: "Pill.qml derives its width from its Label's implicitWidth. It ignores the parent width, so it stays compact and predictable — ideal for tags, chips and badges."
                footer: "implicitWidth: label.implicitWidth + 24"
                accent: "#7aa2f7"
            }

            FlexCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Layout-flexible"
                body: "FlexCard.qml provides a preferred implicit size (240 × 150) and anchors its inner ColumnLayout to its own edges. The user of the component decides with Layout.fillWidth / fillHeight whether it grows."
                footer: "Layout.fillWidth: true · Layout.fillHeight: true"
                accent: "#5fd39a"
            }

            FlexCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Text that shrinks well"
                body: "Single-line titles use elide: Text.ElideRight; paragraphs use wrapMode: Text.WordWrap. Both prevent text from forcing a minimum width larger than the available cell."
                footer: "elide vs wrapMode"
                accent: "#b79cff"
            }

            FlexCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Responsive grid"
                body: "The grid switches between 1 and 2 columns based on the window width. Because cards fill their cells, they automatically resize with the window and with each other."
                footer: "columns: root.compact ? 1 : 2"
                accent: "#e79ac4"
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — live read-out
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Window " + root.width + " × " + root.height
                  + "  ·  " + (root.compact ? "compact (1 column)" : "wide (2 columns)")
                  + "  ·  first card: " + Math.round(firstCard.width) + " × "
                  + Math.round(firstCard.height)
                  + "  ·  grid columns: " + cardGrid.columns
            color: "#7c86a8"
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Tip: a fixed-size component sets implicit size (or Layout.preferredWidth/maximumWidth) and keeps fillWidth false; a flexible component exposes implicit size and lets the parent layout fill it."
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
| **Pill.qml** | |
| `implicitWidth: label.implicitWidth + 24` | Natural width = text width + 24 px padding; re-evaluates when text/font changes |
| `implicitHeight: 30` | Fixed natural height |
| `width: implicitWidth; height: implicitHeight` | Makes the pill usable in positioners (`Flow`), which use `width`/`height` |
| `radius: height / 2` | Fully rounded ends |
| `property string text` / `property color accent` | Public API of the component |
| `Label { id: label; anchors.centerIn: parent; text: pill.text }` | Centered content that drives the implicit width |
| **FlexCard.qml** | |
| `property string title / body / footer; property color accent` | Public API of the card |
| `implicitWidth: 240; implicitHeight: 150` | Natural size used when the consumer does not fill |
| `ColumnLayout { anchors.fill: parent; anchors.margins: 14 }` | Internal layout follows whatever size the parent layout assigns to the card |
| Title row `RowLayout { Layout.fillWidth: true }` + title `Label { Layout.fillWidth: true; elide: Text.ElideRight }` | Title shrinks with ellipsis; dot stays fixed |
| Accent dot `Rectangle { Layout.fillWidth: false; Layout.preferredWidth/MaximumWidth: 10; preferred/maximumHeight: 10; radius: 5 }` | Fixed 10 × 10 decoration |
| Body `Label { Layout.fillWidth: true; wrapMode: Text.WordWrap }` | Paragraph wraps to card width |
| `Item { Layout.fillHeight: true }` | Spacer pushes the footer to the bottom of the card |
| Footer `Label { Layout.fillWidth: true; elide: Text.ElideRight }` | Single-line footer that shrinks gracefully |
| **Main.qml** | |
| `readonly property bool compact: root.width < 760` | Breakpoint driving margins, spacing, and grid columns |
| `anchors.margins: root.compact ? 12 : 20` / `spacing: root.compact ? 10 : 14` | Compact spacing |
| `Flow { Layout.fillWidth: true; spacing: 8 }` + 7 `Pill`s | Pills arranged left-to-right, wrapping onto new rows |
| `GridLayout { Layout.fillWidth: true; Layout.fillHeight: true; columns: root.compact ? 1 : 2; rowSpacing/columnSpacing: 12 }` | Responsive card grid |
| `FlexCard { Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumWidth: 180; Layout.minimumHeight: 104 }` | Consumer opt-in to stretch: cards share grid cells; minimums keep them usable |
| Footer `Math.round(firstCard.width) + " × " + Math.round(firstCard.height)` | Live proof the cards resize with the grid |


---

## 7. Common mistakes

- ❌ **Setting `Layout.fillWidth: true` inside the reusable component.** It forces every usage to stretch. Put `Layout.fill*` at the **usage site** (in `Main.qml`), not in `FlexCard.qml`.
- ❌ **Using `width: 240` instead of `implicitWidth: 240` for a reusable card.** A hard `width` competes with layouts and stops the consumer from resizing it; declare `implicitWidth`/`implicitHeight` and let the layout assign the actual size.
- ❌ **Forgetting `width: implicitWidth` in a content-sized component used in `Flow`/`Row`/`Column`.** Positioners don't read `implicitWidth`; without copying it to `width`, a `Pill` can end up 0 px wide.
- ❌ **Anchoring the internal layout's size to the wrong thing.** Use `anchors.fill: parent` inside the component root so the content follows the size the consumer assigns to the component.
- ❌ **Declaring `property alias text: label.text` and also a `text` property.** Avoid duplicate API; for a custom component either expose `property string text` and bind `Label.text: pill.text`, or `property alias text: label.text` (see [07 — QML Custom Elements](../../07.QML_CustomElements/README.md)).
- ❌ **Hard-coding colors/font sizes inside the component without a property.** Expose `accent`/`title`/`body`/`footer` properties so the component is truly reusable.
- ❌ **Not providing `Layout.minimumWidth`/`minimumHeight` at the usage site.** Cards can shrink below readable size in compact windows; set minimums (the example uses 180 × 104).
- ❌ **Forgetting to register the component in `QML_FILES` (CMake).** If `Pill.qml`/`FlexCard.qml` are missing from `qt_add_qml_module(... QML_FILES ...)`, the CMake build fails to find the types even if `qml Main.qml` works from the folder.
- ❌ **Relying on implicit widths for text that should wrap.** A wrapping label needs `Layout.fillWidth: true` (or a bounded `width`) to know its wrap width; otherwise it lays out as one long line.
- ❌ **Putting `elide` on a label without a bounded width.** Elide only happens when the label is narrower than its content — pair it with `Layout.fillWidth: true` in a layout (or a fixed `width`).
- ❌ **Using `anchors` on the component instance inside a layout.** `FlexCard { anchors.fill: parent }` inside a `GridLayout` conflicts; use `Layout.fillWidth`/`fillHeight` on the instance instead.
- ❌ **Ignoring `required` properties or index qualification in repeated delegates.** In `Repeater`/`ListView` delegates, declare `required property int index` and access it via the delegate `id`.

---

## 8. Exercise

1. Give `Pill.qml` a `property bool selected: false` that changes its fill/background color, and use two selected pills in `Main.qml`.
2. Change `Pill.qml` to also support a small icon or a close "×" label; keep its implicit width derived from both labels + padding.
3. Add a `property int maxWidth: 420` to `FlexCard` and use it to elide the body text or clamp the card's preferred width. Test how it interacts with `Layout.fillWidth`.
4. Make the grid `columns` go 1 → 2 → 3 at 760/1100 px and add `Layout.maximumWidth` to avoid overly wide cards.
5. Use a `Repeater` with a `ListModel` of card data (`title`, `body`, `footer`, `accent`) to generate the four `FlexCard`s instead of listing them by hand. Remember `delegate: FlexCard { required property ... }` for the model roles.
6. **Stretch:** extract the "section heading + description" pattern into a third reusable component (`SectionHeader.qml`) with a `title` and `description`, register it in `QML_FILES`, and use it for sections 1 and 2. Decide whether it should be content-sized or layout-flexible and justify the choice.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between `width` and `implicitWidth`?** | `width` is the actual assigned size (often set by a layout or positioner); `implicitWidth` is the natural/content size the component would like (used by layouts as preferred size). |
| **Why set `width: implicitWidth` in `Pill.qml`?** | Positioners (`Flow`, `Row`, `Column`) use `width`/`height`, not implicit sizes. Copying implicit → width/height keeps content-sized behavior there. |
| **Should a reusable component set `Layout.fillWidth` internally?** | No — let the consumer decide on each usage. The component only provides its natural size and minimum sensible content. |
| **Where do `elide` and `wrapMode` belong?** | Inside the component on its labels, so text shrinks gracefully wherever the component is used; the consumer provides a bounded width by filling/constraining the component. |
| **How do I make a card stretch in a grid?** | On the `FlexCard` instance: `Layout.fillWidth: true; Layout.fillHeight: true` (plus minimums). The grid then sizes the card and the card's inner `anchors.fill` layout follows. |
| **Why does my component have zero height in a `RowLayout`?** | It likely has no `implicitHeight`/`Layout.preferredHeight` and no children contributing height. Give it an `implicitHeight` or content-derived implicit height. |
| **How do I override the natural size from outside?** | Set `Layout.preferredWidth`/`preferredHeight` on the instance (layout case), or `width`/`height` (non-layout case). `implicitWidth` remains the fallback. |
| **Can a component be both content-sized and flexible?** | Yes — that's `FlexCard`: it declares a natural `implicitWidth`/`implicitHeight` and the consumer opts into stretching via `Layout.fill*`. |
| **Why list `Pill.qml` and `FlexCard.qml` in `QML_FILES` in CMake?** | They are types in the same QML module; CMake embeds them so the built executable can resolve `Pill {}`/`FlexCard {}` without filesystem deployment. |
| **Should the inner layout use `width: parent.width` or `anchors.fill: parent`?** | `anchors.fill: parent` with margins; it follows both dimensions and doesn't overwrite a binding on `width`/`height`. |
| **How do I check sizing quickly?** | Run `qml Main.qml` from the example folder and resize, or print actual sizes in a footer like the example (`firstCard.width × height`). |


---

**Previous:** [05 — Responsive Breakpoints](../05.Responsive_Breakpoints/README.md)  
**Next:** [Chapter 11 — Resizing and Responsive Layouts](../README.md)
