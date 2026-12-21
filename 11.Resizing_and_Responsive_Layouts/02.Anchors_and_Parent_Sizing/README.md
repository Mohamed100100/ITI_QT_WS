# 02 — Anchors and Parent Sizing

> **Goal:** size and position children relative to their parent or siblings using anchors — flexible edges follow, fixed edges stay put.

**The one-sentence version:**

> Anchors tie an item's edges or center to its parent or a sibling; anchor opposite edges (`left` + `right`, `top` + `bottom`, or `fill`) to make a dimension follow the parent, and leave an edge unanchored to keep that dimension fixed.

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

**Anchors** are Qt Quick's way to express relative geometry declaratively. Instead of computing `x`, `y`, `width` and `height` yourself, you declare which edges of an item are tied to which edges of its parent or of a sibling:

```qml
Rectangle {
    id: panel
    anchors.fill: parent                 // all four edges → width & height follow parent
    anchors.margins: 16

    Rectangle {                          // header: width follows parent, height fixed
        id: header
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12
        height: 56
    }

    Rectangle {                          // sidebar: height follows parent, width fixed
        anchors.top: header.bottom
        anchors.topMargin: 10
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        width: 200
    }

    Rectangle {                          // main area: fills what is left
        anchors.top: header.bottom
        anchors.topMargin: 10
        anchors.left: sidebar.right
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
    }
}
```

### The one rule that explains anchors

| Anchors on an axis | Result for that dimension |
|---|---|
| Both opposite edges anchored, or `fill` | **Size follows** the parent/sibling distance (flexible) |
| Only one edge anchored | **Size is fixed** (use `width` or `height`, or implicit size) |
| Parent's `horizontalCenter`/`verticalCenter` or `centerIn` | Position is centered; size stays as defined (fixed or implicit) |
| Both edges + `margins` | Size = distance between anchors minus margins |

So "make a child related to its parent until the window edge" is just:

- **Width follows parent:** anchor `left` + `right` (or `centerIn` only for centering; or `fill` for both axes).
- **Height follows parent:** anchor `top` + `bottom`.
- **Both follow parent:** `anchors.fill: parent` (optionally with `anchors.margins`).

### Anchors vs Layouts — when to use which

| Use anchors when… | Use layouts when… |
|---|---|
| You have a few items with clear edge relationships (background, header, sidebar, centered card) | You have a row/column/grid of several siblings whose sizes should be distributed |
| You want a fixed-size overlay pinned to a corner | Items need preferred/minimum/maximum sizes and stretch factors |
| One item fills the parent and overlays are anchored inside it | Content should reflow when siblings are hidden or shown |

**Don't mix** anchors and `Layout.*` attached properties on the same item that is a child of a layout. A child of a `RowLayout`/`ColumnLayout`/`GridLayout` must be sized by the layout (`Layout.fillWidth`, `Layout.preferredWidth`, …); a child sized by anchors must not be in one of those layouts (or must be placed in an `Item` wrapper). Anchors and explicit `x`/`y` also conflict — don't mix them on the same axis.

### Anchor conflicts

Qt Quick reports conflicting anchors when you set both:
- `anchors.fill` and any other anchor on the same item
- `anchors.left` + `anchors.right` + `anchors.horizontalCenter` (over-constrained)
- `anchors.top` + `anchors.bottom` + `anchors.verticalCenter` (over-constrained)
- `anchors.centerIn` plus `anchors.horizontalCenter`/`verticalCenter` (or `fill`)
- anchors and `x`/`y` on the same axis (in a `Layout`, use `Layout.*` instead)

### Anchors and the parent chain

Anchors are always relative to the item's **parent** unless you anchor to a sibling's `id` (`anchors.left: sidebar.right`). Inside a `Window`, the `parent` of direct QML children is the window's `contentItem`, so `anchors.fill: parent` fills the window content area. Anchored children can draw outside their parent unless the parent sets `clip: true` — anchor math alone doesn't clip.

### Anchors vs `width: parent.width`

Writing `width: parent.width` (a binding) also follows the parent, but it ignores margins and sibling spacing, and can conflict with anchors/x. Prefer anchors for edge-to-edge layouts; use `width` bindings only for proportional sizing (`width: Math.min(parent.width * 0.8, 420)`) or aspect ratios (`height: width * 9 / 16`).

---

## 2. Key properties and API

### Anchor attached properties

| Property | Type | What it does |
|---|---|---|
| `anchors.fill` | `Item` | Anchor all four edges to the given item (usually `parent`) |
| `anchors.left` / `anchors.right` | `Item` | Anchor left/right edge to an item's left/right edge |
| `anchors.top` / `anchors.bottom` | `Item` | Anchor top/bottom edge to an item's top/bottom edge |
| `anchors.horizontalCenter` / `anchors.verticalCenter` | `Item` | Anchor the center lines to an item's center lines |
| `anchors.baseline` | `Item` | Align text baselines (for text items) |
| `anchors.centerIn` | `Item` | Shorthand for horizontalCenter + verticalCenter on the same item |
| `anchors.margins` | `real` | Margin on all anchored edges |
| `anchors.leftMargin` / `rightMargin` / `topMargin` / `bottomMargin` | `real` | Per-edge margins (override `margins` for that edge) |
| `anchors.alignWhenCentered` | `bool` | Snap centered items to whole pixels |

### Key geometry properties involved

| Property | Role |
|---|---|
| `parent` | The item anchors are relative to (for a `Window`'s direct children: the window's `contentItem`) |
| `width` / `height` | Explicit size; used for dimensions that do **not** have both opposite anchors |
| `implicitWidth` / `implicitHeight` | Natural/content size; used by layouts and positioners |
| `clip` | Set `true` on a parent to clip anchored children that overflow it |

### Choosing edges for a target behavior

| Desired behavior | Anchors to use |
|---|---|
| Fill parent with padding | `anchors.fill: parent; anchors.margins: 16` |
| Full-width header/footer with fixed height | `anchors.left/right: parent`, `height: 56` |
| Sidebar with fixed width, full available height | `anchors.top/bottom`, `width: 200` |
| Content that takes the space between siblings | `anchors.left: sidebar.right`, `anchors.top: header.bottom`, plus `right`/`bottom` to parent |
| Keep an item centered at any size | `anchors.centerIn: parent` |
| Pin a fixed-size badge to a corner | `anchors.right/bottom`, fixed `width`/`height` |
| Cap a proportional width | `width: Math.min(parent.width * 0.8, 480)` + center anchors |

---

## 3. Signals, methods and handlers

Anchors do not have their own signals or methods; they are declarative constraints. The useful observable events come from the item's geometry:

| Signal / handler | When it fires |
|---|---|
| `widthChanged()` / `heightChanged()` | The anchored size changed (e.g. parent resized) |
| `xChanged()` / `yChanged()` | The anchored position changed |
| `parentChanged()` | The item was reparented |
| Binding re-evaluation | Any binding that reads `mainArea.width`/`sidebar.height` updates automatically when anchors resize the item |

Because anchors are declarative, you should not need `onWidthChanged` handlers to "re-anchor" children — anchor the children directly and they follow. Use the signals only for side effects (logging, canvas drawing, analytics).

---

## 4. How the example is built

The example is a four-region app shell built entirely with anchors inside one resizable stage:

```text
Window (id: root, min 620 × 500)
└── stage Rectangle (anchors.fill: parent; margins: 24)
    ├── header Rectangle
    │     anchors.top + left + right, margins: 14, height: 60
    │     └── RowLayout: title (fillWidth, elide) + 2 preset buttons
    ├── sidebar Rectangle
    │     anchors.top: header.bottom (+12), left (+14), bottom: footer.top (+12)
    │     width: 200 (fixed)
    │     └── ColumnLayout: labels showing live width/height + explanation
    ├── mainArea Rectangle
    │     anchors.top: header.bottom (+12)
    │     anchors.left: sidebar.right (+12)
    │     anchors.right: parent.right (+14)
    │     anchors.bottom: footer.top (+12)
    │     ├── top Label (anchored left/right/top, centered text, wraps)
    │     ├── centeredCard Rectangle (anchors.centerIn: parent; 240 × 120 fixed)
    │     └── corner badge Rectangle (anchors.right/bottom + margins; 190 × 30 fixed)
    └── footer Rectangle
          anchors.left + right + bottom, margins: 14, height: 44
          └── Label read-out: stage size, header width, sidebar size, main size
```

How each sizing intent is expressed:

- **Header**: left + right anchors make its width follow the stage; `height: 60` keeps its height fixed. Its title label uses `Layout.fillWidth: true` + `elide` so it shrinks gracefully.
- **Sidebar**: top + bottom anchors make its height follow the space between header and footer; `width: 200` keeps its width fixed.
- **Main area**: four anchors tie it to the header, sidebar, footer and right edge — it gets exactly the remaining rectangle in both dimensions.
- **Centered card**: fixed 240 × 120, centered with `anchors.centerIn: parent`.
- **Corner badge**: fixed 190 × 30, pinned to the bottom-right with `anchors.margins: 12`.
- **Footer**: left + right + bottom with a fixed height.

The preset buttons ("Compact 680 × 560", "Wide 1150 × 760") let you watch all bindings update — the stage, header width, sidebar height and main area dimensions all recompute instantly.

> **Check the footer at compact width.** Even with the read-out using `elide`, the layout remains stable because every region is anchored to its neighbours rather than to absolute pixel positions.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 02.Anchors_and_Parent_Sizing
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — parent-relative sizing with anchors.
// Goal  : show how anchors make children follow their parent (and each other):
//           • anchors.fill: parent            → child fills its parent
//           • anchors.left + anchors.right    → width follows the parent
//           • anchors.top + anchors.bottom    → height follows the parent
//           • anchors.centerIn: parent        → stays centered at any size
//           • left/right/top/bottom between sibling anchors
//           • fixed width or height where the item should NOT stretch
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

    width: 1000
    height: 720
    visible: true
    minimumWidth: 620
    minimumHeight: 500
    title: qsTr("11.02 — Anchors and Parent Sizing")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // STAGE — fills the window content area minus a 24 px margin.
    // Resize the window and stage.width / stage.height change with it.
    // ------------------------------------------------------------------------
    Rectangle {
        id: stage

        anchors.fill: parent
        anchors.margins: 24
        radius: 14
        color: "#1c1f2b"
        border.color: "#2f3547"
        border.width: 1

        // --------------------------------------------------------------------
        // HEADER — pinned to the top, left and right of the stage.
        // Width follows the stage; height is fixed at 60 px.
        // --------------------------------------------------------------------
        Rectangle {
            id: header

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14
            height: 60
            radius: 10
            color: "#202433"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10

                Label {
                    Layout.fillWidth: true
                    text: "Header — anchored left + right, fixed height 60"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                    elide: Text.ElideRight
                }

                Button {
                    text: "Compact 680 × 560"
                    onClicked: {
                        root.width = 680
                        root.height = 560
                    }
                }

                Button {
                    text: "Wide 1150 × 760"
                    onClicked: {
                        root.width = 1150
                        root.height = 760
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // SIDEBAR — fixed 200 px width, height follows top/bottom anchors.
        // --------------------------------------------------------------------
        Rectangle {
            id: sidebar

            anchors.top: header.bottom
            anchors.topMargin: 12
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.bottom: footer.top
            anchors.bottomMargin: 12
            width: 200
            radius: 10
            color: "#1f2a44"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Label {
                    text: "Sidebar"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "width: " + Math.round(sidebar.width) + " px (fixed)"
                    color: "#7aa2f7"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "height: " + Math.round(sidebar.height)
                          + " px (follows top/bottom anchors)"
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "Anchoring both top and bottom makes the height track the space between the header and the footer."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }

        // --------------------------------------------------------------------
        // MAIN AREA — anchored between sidebar and right edge, header and footer.
        // Both width and height follow the available space.
        // --------------------------------------------------------------------
        Rectangle {
            id: mainArea

            anchors.top: header.bottom
            anchors.topMargin: 12
            anchors.left: sidebar.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.bottom: footer.top
            anchors.bottomMargin: 12
            radius: 10
            color: "#181b26"
            border.color: "#2f3547"
            border.width: 1

            // Title stretches across the main area's top.
            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 16
                text: "Main area — anchored on all four sides\n(size follows sidebar, header and footer)"
                color: "white"
                font.pixelSize: 17
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            // A fixed-size card that stays centered in the main area.
            Rectangle {
                id: centeredCard

                anchors.centerIn: parent
                width: 240
                height: 120
                radius: 12
                color: "#203a32"
                border.color: "#5fd39a"
                border.width: 1

                Label {
                    anchors.centerIn: parent
                    width: parent.width - 24
                    text: "Fixed 240 × 120\nanchors.centerIn: parent"
                    color: "#5fd39a"
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }

            // Fixed-size badge pinned to the bottom-right corner.
            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 12
                width: 190
                height: 30
                radius: 8
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    anchors.centerIn: parent
                    text: "main: " + Math.round(mainArea.width)
                          + " × " + Math.round(mainArea.height)
                    color: "#7aa2f7"
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — pinned to the bottom, left and right of the stage.
        // --------------------------------------------------------------------
        Rectangle {
            id: footer

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 14
            height: 44
            radius: 10
            color: "#202433"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: Text.AlignVCenter
                text: "stage: " + Math.round(stage.width) + " × " + Math.round(stage.height)
                      + "  ·  header width: " + Math.round(header.width)
                      + "  ·  sidebar: 200 fixed  ·  main: "
                      + Math.round(mainArea.width) + " × " + Math.round(mainArea.height)
                color: "#c0caf5"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `stage` with `anchors.fill: parent; anchors.margins: 24` | Fills the window content area with a 24 px margin; resizes with the window |
| `header` with `anchors.top/left/right: parent` + `anchors.margins: 14` + `height: 60` | Width follows stage; height fixed |
| `sidebar` with `anchors.top: header.bottom`, `anchors.bottom: footer.top` + `width: 200` | Height follows the vertical space between header and footer; width fixed |
| `sidebar` `anchors.left: parent.left; anchors.leftMargin: 14` | Pinned to the left edge with a margin |
| `mainArea` anchored to `sidebar.right`, `header.bottom`, `footer.top`, `parent.right` | Fills the exact remaining rectangle; both width and height follow the window |
| `centeredCard` with `anchors.centerIn: parent` + `width: 240; height: 120` | Fixed size, stays centered as mainArea resizes |
| Corner badge with `anchors.right/bottom: parent` + `anchors.margins: 12` + fixed size | Stays pinned to the bottom-right corner |
| `footer` with `anchors.left/right/bottom: parent` + `height: 44` | Full-width footer with fixed height |
| `RowLayout` inside header with `Layout.fillWidth: true` on title Label | Combines anchors (header box) with layouts (header contents) — but never on the same item |
| `Label { width: parent.width - 24 }` inside `centeredCard` | Fixed-size card, but its label width is bound to the card width — a binding inside an anchored item can follow its parent |
| Footer label `Math.round(stage.width) + " × " + ...` | Reads live anchor-computed sizes via bindings |
| `Button` preset `onClicked: { root.width = 680; root.height = 560 }` | Triggers a resize that propagates through every anchor |

---

## 7. Common mistakes

- ❌ **Over-constraining an axis.** Setting `anchors.fill` plus `anchors.top`, or `anchors.left` + `anchors.right` + `anchors.horizontalCenter`, produces anchor conflicts and runtime warnings. Keep at most two constraints per axis.
- ❌ **Mixing anchors with `x`/`y` or `width`/`height` on the same axis.** An item with `anchors.left` and `x: 10` conflicts. For dimensions with both edges anchored, don't also bind `width`/`height` on that axis.
- ❌ **Putting anchors on direct children of a `Layout`.** `RowLayout`/`ColumnLayout`/`GridLayout` control child geometry; use `Layout.*` attached properties instead (or wrap the anchored content in an `Item`).
- ❌ **Forgetting `width`/`height` on an item that only has one edge anchored.** One edge fixes position, not size; without a size the item is 0×0 or implicit-only.
- ❌ **Anchoring to a sibling by the wrong edge.** `anchors.left: sidebar.right` is right; anchoring `mainArea.left` to `sidebar.left` overlaps them.
- ❌ **Expecting anchored children to be clipped.** A fixed-size child anchored inside a smaller parent can draw outside it; set `clip: true` on the parent or cap the size.
- ❌ **Creating anchor binding loops.** Anchoring a parent's width to a child while the child's width is anchored to the parent loops. Let the parent size come from outside (window/layout), then anchor children to it.
- ❌ **Confusing `parent` with the `Window`.** Direct children of a `Window` have `parent === contentItem`; use window properties via the window's `id` (e.g. `root.width`), and `parent` for the content area.
- ❌ **Hard-coding absolute `x`/`y` for a resizable UI.** Use edges/centers relative to parent or siblings so everything tracks the window.
- ❌ **Using anchors for everything when a layout is clearer.** For rows/columns/grids of multiple resizing siblings, `RowLayout`/`ColumnLayout`/`GridLayout` is less error-prone than chains of anchors.

---

## 8. Exercise

1. Run the example and shrink it to its minimum width: check that the centered card never overlaps the corner badge. What is the minimum main-area width that still fits both? How would you encode that as `minimumWidth`?
2. Add a thin "hero" strip at the top of `mainArea` that spans the full main width and keeps a fixed height of 36 px (anchored left/right/top).
3. Change `sidebar.width` to a binding `Math.min(240, stage.width * 0.25)` and add a `minimumWidth`/`maximumWidth` equivalent using `Math.max(140, Math.min(240, stage.width * 0.25))` — observe how it adapts.
4. Add a small "top-right" chip anchored to `mainArea`'s top-right corner (fixed 80 × 24) and watch it stay pinned while resizing.
5. Remove the footer's `anchors.bottom` (keep `height: 44` and left/right/bottom margin?) — what happens to its position? Explain why one edge alone doesn't make it follow.
6. **Stretch:** convert the four anchored regions into a `ColumnLayout` + `RowLayout` structure (from topic 03) and compare: which approach was clearer for fixed sidebars, and which for distributing stretch?

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I make a child fill its parent?** | `anchors.fill: parent` (plus `anchors.margins` for padding). |
| **How do I make only the width follow the parent?** | Anchor `left` + `right`; set a fixed `height`. Similarly `top` + `bottom` for height only. |
| **How do I keep an item fixed size?** | Anchor only one side (or `centerIn`) and give explicit `width`/`height` — or don't anchor the stretchable axis. |
| **What's the difference between `anchors.fill` and `anchors.centerIn`?** | `fill` resizes the item to match all four edges; `centerIn` only centers the item's position and keeps its size. |
| **Can I anchor to a sibling?** | Yes — use the sibling's `id`, e.g. `anchors.left: sidebar.right`. Siblings share the same parent. |
| **Why do I get "Cannot specify left, right, and horizontalCenter anchors"?** | You over-constrained that axis. Remove one constraint: use either both edges, or one edge + center, not all three. |
| **Can I use anchors inside a `RowLayout`/`ColumnLayout`?** | No — layouts size their children. Use `Layout.*` properties on the child, or anchor inside a wrapper `Item` that is the layout child. |
| **Why is `anchors.fill: parent` inside my `Window` working if `parent` isn't the window?** | Direct QML children of a `Window` are parented to its `contentItem`, which fills the content area — so `parent` is the content area. |
| **How do I cap a flexible width?** | Use a width binding `Math.max(min, Math.min(max, parent.width * factor))` with center anchors, or wrap the item in a container. |
| **When should I prefer layouts over anchors?** | For rows/columns/grids of multiple siblings that share space or have min/preferred sizes; anchors are best for a few edge relationships and overlays. |

---

**Previous:** [01 — Window Resizing](../01.Window_Resizing/README.md)  
**Next:** [03 — Layouts: Fill and Stretch](../03.Layouts_Fill_and_Stretch/README.md)
