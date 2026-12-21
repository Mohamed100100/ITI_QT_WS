# 06 — Refactoring and Shared Components

> **Goal:** spot repeated UI blocks, extract them into shared components with a small API, and let the screen stay focused on data and state decisions.

**The one-sentence version:**

> When the same UI block is copied in several places, extract it into one component file with properties for what varies and a signal for what it reports; the screen then instantiates that shared component and owns only the data and selection state.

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

The final step of organizing QML is **refactoring**: noticing that the same block of QML is repeated and turning it into a shared component.

### The smell: copy-pasted UI blocks

A typical first draft of the example screen repeats the product card markup for every product: the same `Rectangle`, border, radius, badge, name, price, note, `MouseArea`, hover handling and selection styling — six times across two sections. Each copy is a place where:

- a style fix must be applied six times (and one is always forgotten),
- a behavior change (e.g. clicking while a loading state is active) must be repeated,
- a bug fix must be found in every copy,
- the screen file becomes mostly visual markup instead of data and decisions.

The section headings have the same problem — each section repeats the heading `ColumnLayout` with title, subtitle, accent underline, and hard-coded colors.

### The refactoring: extract one component per repeated block

**Before** (repeated for every product in every section):

```qml
Rectangle {
    Layout.fillWidth: true
    radius: 14
    color: "#1c1f2b"
    border.color: selected ? accent : "#2f3547"
    border.width: selected ? 2 : 1
    implicitHeight: content.implicitHeight + 32

    MouseArea { anchors.fill: parent; hoverEnabled: true; onClicked: ... }

    ColumnLayout {
        anchors.margins: 16
        // badge row, name Label, price Label, note Label ...
    }
}
```

**After** (`components/ProductCard.qml`, instantiated with data):

```qml
ProductCard {
    Layout.fillWidth: true
    name: "Espresso Blend"
    price: "$12.50"
    badge: "PICK"
    note: "Medium roast · 500 g"
    accent: "#5fd39a"
    selected: root.lastChoice === "Espresso Blend"
    onChosen: root.lastChoice = "Espresso Blend"
}
```

And the section heading becomes `SectionTitle { text: "Today's picks"; subtitle: "..."; accent: "#5fd39a" }`.

The screen file shrinks to data and composition: two `SectionTitle`s, two `RowLayout`s of `ProductCard`s, and the screen state `lastChoice` that drives `selected` and the footer status.

### What stays in the shared component vs the screen

| Concern | Lives in | Why |
|---|---|---|
| Card layout, colors, radius, hover, badge styling | `ProductCard.qml` | Same for every product; not a per-instance decision |
| Product data (`name`, `price`, `note`, `badge`) | `Main.qml` (passed as properties) | Different per instance |
| Which card is selected (`lastChoice`) | `Main.qml` | Screen-level state shared by all cards and the footer |
| Selected visual style (thicker accent border, dot color) | `ProductCard.qml`, driven by `selected` input | Component owns how "selected" looks; screen owns whether it is selected |
| Click reporting (`chosen()`) | `ProductCard.qml` emits; `Main.qml` handles | One-way data flow: child reports intent, parent changes state |
| Price/badge formatting | Data passed in (already formatted in this simple example) | Would move to C++/model formatters or properties if complex |

### When should you extract a shared component?

The **rule of three** is a good default: extract after the second or third copy, or as soon as you must fix a bug in two places. Extract earlier if:

- the block has real behavior (hover, click, validation, animations),
- the block is visually complex (many lines of layout/styling),
- more than one screen is likely to use it,
- the parent file has become hard to read because of repeated markup.

Do **not** extract too early: a one-off layout inside a screen can stay inline until its second use. Premature abstraction produces components with one-off parameters and indirection that make the code harder, not easier, to follow.

### How a good shared component is shaped

1. **Name by role**: `ProductCard`, `SectionTitle`, not `Card2`, `TitleThing`.
2. **Move everything that repeats** into the component; **parameterize what differs** via properties (`name`, `price`, `badge`, `note`, `accent`).
3. **Keep the component dumb about application state**: it does not know what "selected" means for the app, it only renders `selected: true/false` and emits `chosen()` on click.
4. **Expose only what callers need**: `badge` text, not the internal badge rectangle; `selected` bool, not the border color expression.
5. **Keep optional content optional**: `visible: root.badge.length > 0` and `visible: root.note.length > 0` let callers omit badge/note without extra boolean properties.
6. **Own visual state derived from inputs**: hover and selection dot colors are computed inside from `hoverArea.containsMouse` and `root.selected`; callers do not pass colors for every state.
7. **List the new files in `CMakeLists.txt` `QML_FILES`** with their `components/` paths, and import `"components"` in files that use them so `qml Main.qml` previews work.

### Refactoring mechanics in small steps

1. Copy the repeated block into `components/ProductCard.qml` with `id: root`.
2. Replace the varying literals with properties (same names as the data you pass).
3. Add the `chosen()` signal and replace the inline `onClicked: root.lastChoice = ...` with `onClicked: root.chosen()`.
4. Replace each copy in `Main.qml` with a `ProductCard { ... }` instance passing the data and handling `onChosen`.
5. Move `lastChoice` to `Main.qml` if it was duplicated; bind `selected` from it.
6. Run `qmllint`, build, and click every card to confirm selection styling and the footer still work after each step.
7. Repeat for `SectionTitle.qml` (even simpler: no signals, only text properties and an accent color).

The result is not just shorter code — the design intent is visible: a screen is data + composition, components are appearance + local interaction, and shared style changes happen once.

---

## 2. Key properties and API

### Shared component APIs

| Component | Property / signal | Type | Default | Purpose |
|---|---|---|---|---|
| `SectionTitle` | `text` | `string` | `"Section"` | Section heading |
| `SectionTitle` | `subtitle` | `string` | `""` | Optional secondary line; hidden when empty (`visible: subtitle.length > 0`) |
| `SectionTitle` | `accent` | `color` | `"#7aa2f7"` | Underline color |
| `ProductCard` | `name` | `string` | `"Product"` | Product name |
| `ProductCard` | `price` | `string` | `"$0.00"` | Formatted price |
| `ProductCard` | `note` | `string` | `""` | Optional description; hidden when empty |
| `ProductCard` | `badge` | `string` | `""` | Optional badge text; badge hidden when empty |
| `ProductCard` | `accent` | `color` | `"#7aa2f7"` | Badge background, price color, hover/selected dot |
| `ProductCard` | `selected` | `bool` | `false` | Highlight state, owned by the screen |
| `ProductCard` | `chosen()` | signal | — | Emitted on click; the card does not change `selected` itself |

### Screen ownership (`Main.qml`)

| Item | Role |
|---|---|
| `property string lastChoice: ""` | The only screen state: which product was clicked last |
| `selected: root.lastChoice === "<name>"` | One-way binding: each card highlights iff it is the current choice |
| `onChosen: root.lastChoice = "<name>"` | Signal handler: updates the single state property |
| Footer `Label` | Shows `lastChoice` or a hint; derived from the same state |
| `SectionTitle` ×3 | Page header + one per section, same component with different text/accent |
| `ProductCard` ×6 | Three per section, same component with different data/accent |

### File registration and imports

| Mechanism | Where |
|---|---|
| `import "components"` | `Main.qml` — resolves `SectionTitle` and `ProductCard` in source previews |
| `components/SectionTitle.qml`, `components/ProductCard.qml` in `QML_FILES` | `CMakeLists.txt` — embeds and registers them in the module; generated `qmldir` exposes `SectionTitle` and `ProductCard` by base name |

---

## 3. Signals, methods and handlers

```qml
// components/ProductCard.qml — declares and emits the event
signal chosen()

MouseArea {
    id: hoverArea
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: root.chosen()
}
```

```qml
// Main.qml — screen decides what a click means
ProductCard {
    name: "Espresso Blend"
    price: "$12.50"
    badge: "PICK"
    accent: "#5fd39a"
    selected: root.lastChoice === "Espresso Blend"
    onChosen: root.lastChoice = "Espresso Blend"
}
```

- **The card never writes to `selected`.** If it did, it would overwrite the caller's `selected: root.lastChoice === ...` binding. Instead it emits `chosen()`, the screen updates `lastChoice`, and the binding re-evaluates for every card — the clicked card gets `selected: true`, the previously selected one flips back to `false`. This is topic 04's one-way data flow applied to shared components.
- **Hover is private state.** `hoverArea.containsMouse` is used only inside `ProductCard` to color the tiny dot (`root.selected || hoverArea.containsMouse ? root.accent : "#3a4258"`); callers never see or set it.
- **Empty optional fields.** `badge` is rendered conditionally via `visible: root.badge.length > 0`, `note` via `visible: root.note.length > 0`; the layout reflows automatically because the `RowLayout`/`ColumnLayout` ignores invisible children (chapter 11). `Filter Papers` has no badge and renders cleanly.
- **No signals on `SectionTitle`.** It is purely presentational — properties in, no events out.

---

## 4. How the example is built

### Project structure

```text
06.Refactoring_and_Shared_Components/
├── README.md
└── example/
    ├── CMakeLists.txt
    ├── main.cpp
    ├── Main.qml                        # screen: data + lastChoice state + composition
    └── components/
        ├── SectionTitle.qml            # extracted section heading
        └── ProductCard.qml             # extracted product card
```

### Refactoring diagram (before → after)

```text
BEFORE                                   AFTER
Main.qml                                 Main.qml
├── header markup (copy-pasted)          ├── SectionTitle { ... }        ← components/SectionTitle.qml
├── section 1 heading markup             ├── RowLayout
├── ProductCard markup (copy 1)          │   ├── ProductCard { ... }     ← components/ProductCard.qml
├── ProductCard markup (copy 2)          │   ├── ProductCard { ... }
├── ProductCard markup (copy 3)          │   └── ProductCard { ... }
├── section 2 heading markup             ├── SectionTitle { ... }
├── ProductCard markup (copy 4)          └── RowLayout with 3 ProductCards
├── ProductCard markup (copy 5)                  ...
├── ProductCard markup (copy 6)
└── lastChoice state + footer
```

### Composition diagram

```text
Main.qml (Window, lastChoice)
└── ColumnLayout (margins 24, spacing 18)
    ├── SectionTitle  "Refactoring — shared components"  accent #7aa2f7
    ├── SectionTitle  "Today's picks"                    accent #5fd39a
    ├── RowLayout
    │   ├── ProductCard "Espresso Blend"  PICK
    │   ├── ProductCard "Ceramic Pour-Over" PICK
    │   └── ProductCard "Filter Papers"   (no badge)
    ├── SectionTitle  "On sale"                          accent #e79ac4
    ├── RowLayout
    │   ├── ProductCard "Burr Grinder"   20% OFF
    │   ├── ProductCard "Travel Mug"     20% OFF
    │   └── ProductCard "Milk Frother"   SALE
    ├── Item (spacer)
    └── Label (footer: "Last chosen: ..." or hint)
```

### How each repeated block was refactored

| Repeated block | Extracted file | Varying data → API | Event → API | State kept by screen |
|---|---|---|---|---|
| Section heading (title + subtitle + underline) | `components/SectionTitle.qml` | `text`, `subtitle`, `accent` | none | — |
| Product card (frame, badge, name, price, note, hover, click) | `components/ProductCard.qml` | `name`, `price`, `note`, `badge`, `accent`, `selected` | `chosen()` | `lastChoice` → `selected` binding, `onChosen` assignment |

After extraction, `Main.qml` contains **no card styling or card click handling**; it contains 6 `ProductCard` instances with data, 3 `SectionTitle` instances, and one state property. `ProductCard.qml` contains **no reference to `Main`, `lastChoice` or any product name** — it is reusable in any screen or catalog.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 06.Refactoring_and_Shared_Components
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : refactoring and shared components.
// Goal  : show how repeated UI blocks become reusable components.
//
// The screen has two sections ("Today's picks" and "On sale"). Both sections
// reuse:
//   - components/SectionTitle.qml  → identical heading style everywhere
//   - components/ProductCard.qml   → identical card layout, badge and click API
//
// The screen keeps only the data and the small piece of state (`lastChoice`).
// Components receive data as properties and report clicks via signals.
// ============================================================================

// QtQuick: Window, Item, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Shared components from components/ (also needed for `qml Main.qml` previews).
import "components"

Window {
    id: root

    width: 960
    height: 680
    minimumWidth: 680
    minimumHeight: 540
    visible: true
    title: qsTr("12.06 — Refactoring and Shared Components")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Screen state: which product card was clicked last
    // ------------------------------------------------------------------------
    property string lastChoice: ""

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 18

        // ----------------------------------------------------------------
        // Page header (top margin simulated with a small spacer)
        // ----------------------------------------------------------------
        Item { Layout.preferredHeight: 2 }

        SectionTitle {
            Layout.fillWidth: true
            text: "Refactoring — shared components"
            subtitle: "Two sections, one SectionTitle and one ProductCard — no copy-pasted card blocks."
            accent: "#7aa2f7"
        }

        // ----------------------------------------------------------------
        // SECTION 1: Today's picks
        // ----------------------------------------------------------------
        SectionTitle {
            Layout.fillWidth: true
            text: "Today's picks"
            subtitle: "Repeated heading style comes from components/SectionTitle.qml"
            accent: "#5fd39a"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            ProductCard {
                Layout.fillWidth: true
                name: "Espresso Blend"
                price: "$12.50"
                badge: "PICK"
                note: "Medium roast · 500 g"
                accent: "#5fd39a"
                selected: root.lastChoice === "Espresso Blend"
                onChosen: root.lastChoice = "Espresso Blend"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Ceramic Pour-Over"
                price: "$26.00"
                badge: "PICK"
                note: "Matte white · size 02"
                accent: "#5fd39a"
                selected: root.lastChoice === "Ceramic Pour-Over"
                onChosen: root.lastChoice = "Ceramic Pour-Over"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Filter Papers"
                price: "$6.00"
                note: "100 sheets · unbleached"
                accent: "#5fd39a"
                selected: root.lastChoice === "Filter Papers"
                onChosen: root.lastChoice = "Filter Papers"
            }
        }

        // ----------------------------------------------------------------
        // SECTION 2: On sale — same ProductCard component, different data
        // ----------------------------------------------------------------
        SectionTitle {
            Layout.fillWidth: true
            text: "On sale"
            subtitle: "Same component, different properties and accent color"
            accent: "#e79ac4"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 16

            ProductCard {
                Layout.fillWidth: true
                name: "Burr Grinder"
                price: "$79.00"
                badge: "20% OFF"
                note: "Was $99 · stainless steel"
                accent: "#e79ac4"
                selected: root.lastChoice === "Burr Grinder"
                onChosen: root.lastChoice = "Burr Grinder"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Travel Mug"
                price: "$18.40"
                badge: "20% OFF"
                note: "Was $23 · 350 ml"
                accent: "#e79ac4"
                selected: root.lastChoice === "Travel Mug"
                onChosen: root.lastChoice = "Travel Mug"
            }

            ProductCard {
                Layout.fillWidth: true
                name: "Milk Frother"
                price: "$32.00"
                badge: "SALE"
                note: "Was $40 · battery powered"
                accent: "#e79ac4"
                selected: root.lastChoice === "Milk Frother"
                onChosen: root.lastChoice = "Milk Frother"
            }
        }

        Item { Layout.fillHeight: true }

        // ----------------------------------------------------------------
        // Footer status showing the signal result
        // ----------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: root.lastChoice.length > 0
                  ? "Last chosen: " + root.lastChoice
                  : "Click any product card — the shared ProductCard emits `chosen()` up to this screen."
            color: "#e79ac4"
            font.pixelSize: 13
            elide: Text.ElideRight
        }
    }
}
```

### `components/SectionTitle.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 06.Refactoring_and_Shared_Components
// example / components/SectionTitle.qml
// ----------------------------------------------------------------------------
// Extracted section heading.
//
// BEFORE (copy-pasted in every screen):
//     ColumnLayout {
//         Label { text: "Section"; color: "white"; font.pixelSize: 18; font.bold: true }
//         Label { text: "Subtitle"; color: "#9aa5ce"; font.pixelSize: 12 }
//         Rectangle { Layout.preferredWidth: 40; Layout.preferredHeight: 3; color: "..." }
//     }
//
// AFTER: one shared component with a small API (`text`, `subtitle`, `accent`).
// Changes to the heading style now happen in one place.
// ============================================================================

// QtQuick: Item, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Item {
    id: root

    // ------------------------------------------------------------------------
    // Public API
    // ------------------------------------------------------------------------
    property string text: "Section"
    property string subtitle: ""
    property color accent: "#7aa2f7"

    // Let the column decide the height; width is given by the parent layout.
    implicitHeight: column.implicitHeight

    ColumnLayout {
        id: column
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 3

        Label {
            Layout.fillWidth: true
            text: root.text
            color: "white"
            font.pixelSize: 18
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            visible: root.subtitle.length > 0
            text: root.subtitle
            color: "#9aa5ce"
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        // Small accent underline.
        Rectangle {
            Layout.preferredWidth: 44
            Layout.preferredHeight: 3
            radius: 2
            color: root.accent
        }
    }
}
```

### `components/ProductCard.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 06.Refactoring_and_Shared_Components
// example / components/ProductCard.qml
// ----------------------------------------------------------------------------
// Extracted product card shared by every section of the screen.
//
// BEFORE: each section repeated the same Rectangle + border + ColumnLayout +
//         price row + badge + click handling — four near-identical blocks.
// AFTER : one ProductCard used in every section with different properties,
//         emitting a single `chosen()` signal back to the screen.
//
// Public API:
//   properties : name, price, note, badge, accent, selected
//   signal     : chosen()
// ============================================================================

// QtQuick: Rectangle, MouseArea.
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
    property string name: "Product"
    property string price: "$0.00"
    property string note: ""
    property string badge: ""
    property color accent: "#7aa2f7"
    property bool selected: false

    // Emitted when the user clicks this card. The parent decides who is selected.
    signal chosen()

    // ------------------------------------------------------------------------
    // Styling: highlight the card when selected
    // ------------------------------------------------------------------------
    radius: 14
    color: "#1c1f2b"
    border.color: root.selected ? root.accent : "#2f3547"
    border.width: root.selected ? 2 : 1
    implicitHeight: content.implicitHeight + 32

    // Click + hover handling in one MouseArea.
    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.chosen()
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 16
        spacing: 6

        // Top row: badge (if any) + always-visible accent dot
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                visible: root.badge.length > 0
                Layout.preferredWidth: badgeLabel.implicitWidth + 14
                Layout.preferredHeight: 20
                radius: 10
                color: root.accent

                Label {
                    id: badgeLabel
                    anchors.centerIn: parent
                    text: root.badge
                    color: "#12141c"
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Item { Layout.fillWidth: true }

            // Tiny dot showing this card reacts to hover/selection.
            Rectangle {
                Layout.preferredWidth: 8
                Layout.preferredHeight: 8
                radius: 4
                color: root.selected || hoverArea.containsMouse
                       ? root.accent : "#3a4258"
            }
        }

        // Product name
        Label {
            Layout.fillWidth: true
            text: root.name
            color: "white"
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
        }

        // Price
        Label {
            Layout.fillWidth: true
            text: root.price
            color: root.accent
            font.pixelSize: 20
            font.bold: true
        }

        // Short description
        Label {
            Layout.fillWidth: true
            visible: root.note.length > 0
            text: root.note
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
```

---

## 6. Line by line

### `components/SectionTitle.qml`

- **Header comment** shows the "before" copy-pasted heading so the purpose of the extraction is self-documenting.
- **Root `Item { id: root }`** — transparent container; `implicitHeight: column.implicitHeight` so a parent layout sizes it from content.
- **Public API** — `property string text: "Section"`, `property string subtitle: ""`, `property color accent: "#7aa2f7"`.
- **Inner `ColumnLayout`** anchored left/right — `Label` for title (white, 18 px bold, `elide`), optional subtitle (`visible: root.subtitle.length > 0`, `#9aa5ce`, 12 px, `elide`), and a 44 × 3 rounded accent underline (`color: root.accent`).

### `components/ProductCard.qml`

- **Header comment** outlines the before/after and the public API.
- **Root `Rectangle { id: root }`** — `radius: 14`, `color: "#1c1f2b"`, dynamic border: `border.color: root.selected ? root.accent : "#2f3547"`, `border.width: root.selected ? 2 : 1`, `implicitHeight: content.implicitHeight + 32` (content-sized card).
- **Public API** — properties `name`, `price`, `note`, `badge`, `accent`, `selected`; signal `chosen()`.
- **`MouseArea { id: hoverArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.chosen() }`** — the only interaction; emits upward, changes nothing.
- **Inner `ColumnLayout { id: content }`** anchored left/right/top with 16 px margins, spacing 6:
  - **Badge row `RowLayout`** — badge `Rectangle` visible only if `root.badge.length > 0`, sized from `badgeLabel.implicitWidth + 14`, colored `root.accent`, label `#12141c` 10 px bold; a filler `Item { Layout.fillWidth: true }`; and a small status dot whose color follows `root.selected || hoverArea.containsMouse ? root.accent : "#3a4258"`.
  - **Name `Label`** — white 15 px bold, `elide`.
  - **Price `Label`** — `root.accent`, 20 px bold.
  - **Note `Label`** — visible only if `root.note.length > 0`, `#7c86a8`, 12 px, wrapped.

### `Main.qml`

- **`import "components"`** — resolves `SectionTitle` and `ProductCard` from the `components/` folder (source previews); they are also registered in the module by CMake.
- **`Window`** — 960 × 680, minimum 680 × 540, dark background, title.
- **`property string lastChoice: ""`** — the only screen state.
- **Root `ColumnLayout`** anchored fill with 24 px margins and spacing 18.
- **Three `SectionTitle`s** — page header (`accent: "#7aa2f7"`), "Today's picks" (`#5fd39a`), "On sale" (`#e79ac4`), each with its own subtitle.
- **Two `RowLayout`s** — each with three `ProductCard`s sharing the width (`Layout.fillWidth: true`, spacing 16). Each card receives its product data, `selected: root.lastChoice === "<name>"`, and `onChosen: root.lastChoice = "<name>"`.
- **`Item { Layout.fillHeight: true }`** — spacer pushing the footer to the bottom.
- **Footer `Label`** — shows `"Last chosen: " + root.lastChoice` or an explanatory hint if nothing has been chosen yet; color `#e79ac4`, `elide`.

---

## 7. Common mistakes

- ❌ **Copy-paste and fix only one copy.** The main reason to extract `ProductCard`/`SectionTitle` is so a style or behavior change happens once. If a third copy appears, extract instead of patching each one.
- ❌ **Extracting too early.** A block used once, with no behavior, is usually clearer inline. Wait for the second/third use or real complexity.
- ❌ **Over-parameterizing the component.** `ProductCard` exposes only the data that varies (`name`, `price`, `note`, `badge`, `accent`, `selected`) plus one signal. Do not add props for every internal color, margin or font size — that just moves the copy-paste into the call site.
- ❌ **Letting the component mutate application state.** `ProductCard` must not set `selected = true` on click; it emits `chosen()`, the screen changes `lastChoice`, and bindings update `selected`. Mutating `selected` inside the card would overwrite the caller's binding.
- ❌ **Putting screen state or product lookup inside the card.** The card does not know `lastChoice`, a store, or other cards; it renders its properties. Keep shared components presentational and generic.
- ❌ **Leaving repeated colors/sizes inline in the call sites.** Once the components are shared, the styling lives in the component (and ideally in a theme — topic 05); call sites pass data, not styling.
- ❌ **Forgetting `QML_FILES` entries for the new files.** A shared component in `components/` works in `qml Main.qml` preview via `import "components"` but fails in the built app if `components/ProductCard.qml` and `components/SectionTitle.qml` are missing from `qt_add_qml_module(... QML_FILES ...)`.
- ❌ **Duplicate base names when extracting.** Do not call the new file `components/Main.qml` or reuse a name already registered elsewhere in the module; `ProductCard.qml` and `SectionTitle.qml` are unique.
- ❌ **Forgetting conditional visibility for optional text.** Rendering an empty `Label` or an empty badge rectangle still occupies layout space; use `visible: text.length > 0` (the layout ignores invisible children).
- ❌ **Moving the component into `components/` before it is shared.** A card used only by one screen can live in that screen's folder; move it to `components/` when another screen needs it (topic 02).
- ❌ **Creating a generic `Card.qml` with 25 props instead of purposeful components.** Prefer `ProductCard` / `InfoCard` / `StatCard` with clear roles; a mega-card with `mode` flags is harder to use than two focused components.

---

## 8. Exercise

1. **Add a "Clear selection" button** to `Main.qml` that sets `root.lastChoice = ""`. All six cards un-highlight because their `selected` bindings re-evaluate. Explain why no card needs to be notified directly.
2. **Extract a section row component** `components/ProductSection.qml` with `title`, `subtitle`, `accent`, and a `model` array (or explicit children) that renders a `SectionTitle` + a `RowLayout` of `ProductCard`s. Refactor `Main.qml` to use two `ProductSection` instances. Compare the resulting line counts and APIs.
3. **Make the badge optional without a badge string** (e.g. add `property bool showBadge: badge.length > 0`) and confirm both `Filter Papers` (no badge) and `Espresso Blend` (`"PICK"`) still render correctly.
4. **Apply the theme (topic 05):** add a minimal `Theme.qml` with the palette/spacing tokens used here and replace the literal colors in `SectionTitle.qml`, `ProductCard.qml`, and `Main.qml`. Verify no raw hex colors remain in the components.
5. **Write the "before" screenshot in your head:** imagine adding a `wishlist` heart button to every card. With the shared `ProductCard` you add it once and emit a new `wishlisted()` signal; with six copies you would have to edit six blocks. Which approach is less error-prone?
6. **Test reuse on a second screen:** create `components/WishlistScreen.qml` (or a small `Window`/`Rectangle`) that uses two `ProductCard`s with different data to prove the component has no dependency on `Main.qml`.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **When should I extract a shared component?** | On the second or third repetition, or as soon as you must fix a bug in two places or the copied block has real complexity/behavior. Avoid extracting a single simple one-off first. |
| **What belongs in the component's API?** | Only what varies per use (`name`, `price`, `note`, `badge`, `accent`, `selected`) plus events callers need (`chosen()`). Keep layout/styling private. |
| **Who owns "selected"?** | The screen. It stores `lastChoice` and passes `selected` down as a boolean binding; cards emit `chosen()` and never change `selected` themselves. |
| **Why not let the card set its own `selected` flag?** | Selection is shared across sibling cards (only one can be selected) and shown in a footer; storing it in the card would duplicate state and require cards to talk to each other. One state owner avoids that. |
| **Where do shared components live?** | `components/` for pieces used by more than one screen; a component used by only one screen can start next to that screen and move to `components/` when reused. |
| **Do I still need `import "components"` in `Main.qml`?** | Yes for `qml Main.qml` previews from the source tree. In the CMake build the types are in the same module, so it is harmless there. |
| **What must I do in `CMakeLists.txt` after extracting?** | Add `components/SectionTitle.qml` and `components/ProductCard.qml` to `QML_FILES` (with their relative paths) so they are embedded and registered. |
| **How do I keep the card's API small if I need many variations?** | First check if the variation is just data (`name`, `price`, `badge`). If truly different structures are needed, use a `default property alias` for extra content (see `ThemedCard` in topic 05) or create a dedicated component instead of adding many boolean flags. |
| **Should formatting (price currency, etc.) happen in the card?** | For simple display, passing an already formatted string (`price: "$12.50"`) keeps the component dumb. If formatting logic grows or is shared with C++/models, format before passing or expose a formatter function; do not hard-code product data in the component. |
| **What about `SectionTitle` having no signal?** | Not every component needs a signal; a purely presentational component with properties in and no events out is perfectly valid and simpler. |
| **How does refactoring relate to topics 01–05?** | Decomposition (01) splits big screens; folders/naming (02) tells you where shared files go; component API (03) defines what they expose; data flow (04) says how they communicate; theme (05) centralizes their styling; refactoring (06) is the ongoing habit that keeps all of it clean. |

---

**Previous:** [05 — Theme and Style System](../05.Theme_and_Style/README.md)  
**Next:** [Chapter 12 — QML Code Organization and Design Structure](../README.md)
