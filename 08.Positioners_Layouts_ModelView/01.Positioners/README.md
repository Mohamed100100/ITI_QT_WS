# 01 — Positioners

> **Goal:** understand QML **positioners** — `Row`, `Column`, `Grid`, and `Flow` — and the rule that they arrange children **without resizing them**.

**The one-sentence version:**

> A positioner places fixed-size children in a pattern (`Row` horizontally, `Column` vertically, `Grid` as a matrix, `Flow` with wrapping); the children keep their own `width` and `height`.

This topic is part of [chapter 08 — Positioners, Layouts and Model/View](../README.md).

---

## Table of contents

1. [What a positioner is](#1-what-a-positioner-is)
2. [The four positioners](#2-the-four-positioners)
3. [How the example is built](#3-how-the-example-is-built)
4. [Example in this folder](#4-example-in-this-folder)
5. [Line by line](#5-line-by-line)
6. [How positioners size themselves](#6-how-positioners-size-themselves)
7. [Repeater inside a positioner](#7-repeater-inside-a-positioner)
8. [Positioners vs layouts](#8-positioners-vs-layouts)
9. [Common mistakes](#9-common-mistakes)
10. [Exercise](#10-exercise)
11. [Quick Q&A](#11-quick-qa)

---

## 1. What a positioner is

A **positioner** is an invisible QML container whose only job is to set the `x` and `y` of its children automatically. It does **not** change their `width` or `height`.

```qml
Row {
    spacing: 8
    Rectangle { width: 50; height: 50; color: "red" }
    Rectangle { width: 80; height: 30; color: "green" }
    Rectangle { width: 50; height: 50; color: "blue" }
}
```

```text
Row (spacing 8)
┌──────┐  ┌──────────┐  ┌──────┐
│ 50×50│  │  80×30   │  │ 50×50│
└──────┘  └──────────┘  └──────┘
   ↑          ↑             ↑
   positioner only sets x; each child keeps its own size
```

Key consequences:

- **The child owns its size.** If a child is `50 × 50`, it stays `50 × 50` no matter how wide the positioner is.
- **The positioner owns the positions.** Setting `x` / `y` on a child of a positioner fights the positioner; let the positioner place it.
- **No automatic scrolling.** If children overflow, they are simply drawn outside (or clipped by an ancestor with `clip: true`).
- **No recycling.** Every declared child (or every `Repeater` delegate) is created immediately.
- **Positioners are lightweight** — ideal for small, fixed groups such as a toolbar, an icon row, a vertical menu, a small button grid, or a tag cloud.

Positioners live in **`QtQuick`**, so `import QtQuick` is enough.

---

## 2. The four positioners

| Positioner | Arrangement | Important properties | Typical use |
|---|---|---|---|
| **`Row`** | Children left-to-right | `spacing`, `layoutDirection` | Toolbars, icon rows, horizontal button groups |
| **`Column`** | Children top-to-bottom | `spacing` | Menus, vertical forms of fixed-size rows, sidebars |
| **`Grid`** | Matrix of rows × columns | `columns`, `rows`, `flow`, `spacing`, `columnSpacing`, `rowSpacing` | Button pads, small dashboards, keypads |
| **`Flow`** | Like `Row`, but wraps to the next line when the width runs out | `flow`, `spacing` | Tags/chips, responsive icon clouds, wrapping labels |

### `Row`

```qml
Row {
    spacing: 8
    Rectangle { width: 60; height: 60; color: "tomato" }
    Rectangle { width: 60; height: 60; color: "orange" }
}
```

- Places children from left to right (or right to left with `layoutDirection: Qt.RightToLeft`).
- `spacing` is the gap between children.

### `Column`

```qml
Column {
    spacing: 6
    Rectangle { width: 160; height: 30; color: "steelblue" }
    Rectangle { width: 160; height: 30; color: "seagreen" }
}
```

- Places children from top to bottom.
- Useful for stacking fixed-height rows.

### `Grid`

```qml
Grid {
    columns: 3
    spacing: 6
    Repeater {
        model: 9
        Rectangle { width: 44; height: 44; color: "gold" }
    }
}
```

- `columns` sets how many children fit per row; the next children go to the next row.
- `rows` can be used instead when you want to define the grid by row count.
- `flow: Grid.TopToBottom` changes the fill direction.
- `columnSpacing` / `rowSpacing` can override the general `spacing`.

### `Flow`

```qml
Flow {
    width: 300          // the wrapping boundary
    spacing: 6
    Repeater {
        model: ["Qt", "QML", "C++", "JavaScript", "Layouts", "Views"]
        Rectangle {
            width: label.implicitWidth + 16
            height: 28
            Text { id: label; anchors.centerIn: parent; text: modelData }
        }
    }
}
```

- `Flow` is the only positioner here whose output depends on its **own width**: children that do not fit wrap to the next line.
- Perfect for chips/tags where each child has a different width.
- It still does **not** resize the children — it only decides when to wrap.

---

## 3. How the example is built

The example window has four cards, each demonstrating one positioner:

```text
Window
└── Column (outer page stack)
    ├── Text (title)
    ├── Text (explanation)
    ├── Grid (outer 2×2 arrangement of the cards)
    │   ├── Card 1: Row    → four 52×52 squares
    │   ├── Card 2: Column → four 150×24 bars
    │   ├── Card 3: Grid   → nine 44×44 cells in 3 columns
    │   └── Card 4: Flow   → chips of different widths wrapping inside 410 px
    └── Text (takeaway)
```

Every visible demo child sets its own `width` and `height`:

| Card | Children | Child size |
|---|---|---|
| Row | 4 squares | `52 × 52` |
| Column | 4 bars | `150 × 24` |
| Grid | 9 cells | `44 × 44` |
| Flow | 10 chips | width from label, height `26` |

The outer `Grid` is also a positioner: it places the four `445 × 235` cards in two columns but never stretches them. That is why resizing the window does not make the cards bigger — the positioner only arranges them.

---

## 4. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#6-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 08.Positioners_Layouts_ModelView / 01.Positioners / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Positioners — Row, Column, Grid, Flow.
// Goal  : show that positioners arrange their children but NEVER resize them.
//         Every child below sets its own width/height; the positioner only
//         decides x/y positions (and wraps in the case of Flow).
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Rectangle, Text, Row, Column, Grid, Flow, Repeater.
import QtQuick

// Root OS window of the example.
Window {
    width: 960
    height: 680
    visible: true
    title: qsTr("08.01 — Positioners")

    // Dark background for the whole window.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // Outer Column is only used to stack the heading, the four demo cards,
    // and the footer. The real lesson is inside the cards.
    Column {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Heading.
        Text {
            width: parent.width
            text: "Positioners — arrange only, never resize"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        // One-line explanation of the golden rule.
        Text {
            width: parent.width
            text: "Each child sets its own width and height. Row, Column, Grid and Flow only decide where those fixed-size children go."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // FOUR DEMO CARDS
        // The outer Grid is itself a positioner: it places the four cards in
        // two columns, but it does not stretch them. Every card is 445 x 235.
        // --------------------------------------------------------------------
        Grid {
            columns: 2
            columnSpacing: 18
            rowSpacing: 18

            // ================================================================
            // 1. ROW — horizontal positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Row"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "Horizontal · children keep their own size"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Row places the four 52x52 children side by side.
                    // Repeater is not a positioner; it just creates children.
                    Row {
                        spacing: 8

                        Repeater {
                            model: 4

                            Rectangle {
                                width: 52
                                height: 52
                                radius: 8
                                // index comes from Repeater (0..3).
                                color: Qt.hsla(index / 4, 0.65, 0.6, 1.0)

                                Text {
                                    anchors.centerIn: parent
                                    text: index + 1
                                    color: "white"
                                    font.bold: true
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 8  ·  each child is 52 × 52"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }

            // ================================================================
            // 2. COLUMN — vertical positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Column"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "Vertical · children keep their own size"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Inner Column stacks four 150x24 bars vertically.
                    Column {
                        spacing: 6

                        Repeater {
                            model: 4

                            Rectangle {
                                width: 150
                                height: 24
                                radius: 6
                                color: Qt.hsla(0.55 + index / 12, 0.55, 0.62, 1.0)

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: 10
                                    text: "item " + (index + 1)
                                    color: "white"
                                    font.pixelSize: 12
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 6  ·  each child is 150 × 24"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }

            // ================================================================
            // 3. GRID — fixed matrix positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Grid"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "columns: 3 · children keep their own size"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Grid places nine 44x44 children in three columns.
                    // It does NOT make the children fill the available width.
                    Grid {
                        columns: 3
                        spacing: 6

                        Repeater {
                            model: 9

                            Rectangle {
                                width: 44
                                height: 44
                                radius: 6
                                color: Qt.hsla(index / 9, 0.65, 0.62, 1.0)

                                Text {
                                    anchors.centerIn: parent
                                    text: index + 1
                                    color: "white"
                                    font.pixelSize: 12
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 6  ·  each cell child is 44 × 44"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }

            // ================================================================
            // 4. FLOW — wrapping positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Flow"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "Like Row, but wraps when it runs out of width"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Flow is given a fixed width (410 px) so the wrapping is
                    // visible. Children keep their own width; Flow just moves
                    // them to the next line when they no longer fit.
                    Rectangle {
                        width: 410
                        height: 108
                        radius: 8
                        color: "#151822"

                        Flow {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Repeater {
                                model: [
                                    "Qt", "QML", "C++", "JavaScript",
                                    "Positioners", "Layouts", "Views",
                                    "Models", "Delegates", "Repeater"
                                ]

                                Rectangle {
                                    // Chip width follows its label's natural width.
                                    width: tag.implicitWidth + 18
                                    height: 26
                                    radius: 13
                                    color: Qt.hsla(index / 10, 0.6, 0.68, 1.0)

                                    Text {
                                        id: tag
                                        anchors.centerIn: parent
                                        text: modelData
                                        color: "#10121a"
                                        font.pixelSize: 12
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 6  ·  each chip has its own width"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // Footer: the key takeaway.
        Text {
            width: parent.width
            text: "No Layout.* properties here: positioners place fixed-size children; they never stretch them."
            color: "#7f8aa3"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
```

---

## 5. Line by line

| Construct | What it does |
|---|---|
| `Window { ... }` | The OS window; the demo content is inside it |
| `Column { anchors.fill: parent }` | Stacks the heading, cards, and footer; this is itself a positioner |
| `Grid { columns: 2; columnSpacing: 18; rowSpacing: 18 }` | Arranges the four demo cards in two columns |
| `Rectangle { width: 445; height: 235 }` | Each card sets its own fixed size — the outer `Grid` does not resize it |
| `Row { spacing: 8 }` | Places the four squares side by side |
| `Repeater { model: 4 }` | Creates four delegates; `index` is `0..3` |
| `Rectangle { width: 52; height: 52 }` | The child's size is explicit; `Row` only positions it |
| `Column { spacing: 6 }` | Stacks the four bars |
| `Grid { columns: 3; spacing: 6 }` | Places nine cells in three columns |
| `Flow { ... }` | Wraps chips when they no longer fit the fixed 410 px width |
| `width: tag.implicitWidth + 18` | Each chip has a content-dependent width; `Flow` wraps based on those widths |
| `Qt.hsla(...)` | Generates distinct colors from the delegate `index` |

---

## 6. How positioners size themselves

A positioner computes its own **implicit size** from the children it contains:

- `implicitWidth` = the width needed to lay out the children in the current arrangement.
- `implicitHeight` = the height needed for all rows/columns.

If you do not set `width` / `height` on the positioner, it takes its implicit size. If you do set them (for example `Flow { width: 300 }`), the positioner uses that size as the wrapping boundary, but it still does **not** resize the children.

```qml
Row {
    // No width/height set → Row becomes as wide/tall as its children need.
    spacing: 8
    Rectangle { width: 50; height: 50 }
    Rectangle { width: 80; height: 50 }
}

Flow {
    width: 300     // explicit width → wrapping boundary
    spacing: 6
    // children keep their own sizes; Flow just moves them to new lines
}
```

> **Do not expect `Row { width: 500 }` to spread its children across 500 px.** The children stay their original size and are packed from the left; use [layouts](../02.Layouts/README.md) for stretching.

---

## 7. Repeater inside a positioner

`Repeater` is not a visual item and it is not a positioner. It creates a delegate for every entry in a model and inserts those delegates into the surrounding positioner:

```qml
Row {
    spacing: 8
    Repeater {
        model: 4
        Rectangle { width: 52; height: 52; color: "steelblue" }
    }
}
```

- The `Row` positions the four rectangles created by the `Repeater`.
- `index` is available inside the delegate.
- For a JavaScript array, `modelData` is the current string/number.
- Unlike `ListView`, `Repeater` creates **all** delegates immediately; it has no scrolling or recycling. For large or dynamic data sets use [ListView/GridView](../03.ModelView/README.md) instead.

---

## 8. Positioners vs layouts

The short version:

| | Positioners | Layouts |
|---|---|---|
| Types | `Row`, `Column`, `Grid`, `Flow` | `RowLayout`, `ColumnLayout`, `GridLayout` |
| Import | `QtQuick` | `QtQuick.Layouts` |
| Arrange children | ✅ | ✅ |
| Resize/stretch children | ❌ | ✅ (`Layout.fillWidth`, …) |
| Responsive to window size | ❌ (except `Flow` wrapping) | ✅ |
| Best for | Small fixed-size groups | Responsive forms/dashboards |

The full comparison and decision guide is in the [chapter index](../README.md#2-the-difference). The next topic is [02 — Layouts](../02.Layouts/README.md).

---

## 9. Common mistakes

- ❌ **Expecting a positioner to stretch children.** `Row` does not make its children fill the row; use `RowLayout` and `Layout.fillWidth`.
- ❌ **Setting `x` / `y` on a child of a positioner.** The positioner overwrites those values; let it place the child.
- ❌ **Using `anchors.fill: parent` on a child of a positioner.** Anchors and positioners both control geometry; they conflict. Anchor inside the child's own subtree instead.
- ❌ **Forgetting explicit child sizes.** A child `Rectangle` with no `width`/`height` is 0×0 and will not be visible.
- ❌ **Using `Flow` without a width.** Without a width there is no wrapping boundary, so everything stays on one line (or the implicit width grows).
- ❌ **Using a positioner for a huge dynamic list.** Every child is created at once and there is no scrolling/recycling; use `ListView` / `GridView`.
- ❌ **Confusing `Grid` and `GridLayout`.** `Grid` positions fixed-size children; `GridLayout` resizes them using `Layout.*`.

---

## 10. Exercise

1. Change the Row card's children to `width: 80` and observe that the card still keeps its size — the children just occupy more horizontal space.
2. Add `layoutDirection: Qt.RightToLeft` to the Row and see the four squares reverse order.
3. Change the Grid's `columns` from `3` to `4` and then to `2`; watch the matrix reflow without any child resizing.
4. Reduce the Flow's width from `410` to `260`; more chips should wrap onto additional lines.
5. Replace the Flow's `Repeater` model with `["Alpha", "Beta", "Gamma", "Delta"]` and give each chip a different `height`.
6. **Stretch challenge:** replace the outer card `Grid` with a `GridLayout` and add `Layout.fillWidth: true` to the cards. Observe how the behavior changes from "fixed cards" to "cards that stretch".

---

## 11. Quick Q&A

| Question | Answer |
|---|---|
| **Do positioners resize their children?** | No. They only set child positions. The child's `width`/`height` are respected. |
| **Which positioner wraps automatically?** | `Flow` (and `Grid` when its `flow` direction is set appropriately, but `Flow` is the usual wrapping tool). |
| **How do I center a positioner in the window?** | Anchor the positioner itself (`anchors.centerIn: parent`); its children are positioned inside it. |
| **Can I mix `Repeater` with a positioner?** | Yes — `Repeater` creates the children, and the surrounding positioner arranges them. |
| **Why are my children invisible?** | They probably have no explicit `width`/`height`; a positioner does not give them a size. |
| **Can I use anchors on a child of a `Row`?** | Avoid it for geometry controlled by the positioner (`x`, `y`, `width`, `height`). Anchors inside the child's own subtree are fine. |
| **When should I use a positioner instead of a layout?** | For small, fixed-size groups where stretching/resizing is not needed: toolbars, icon rows, tag clouds, button pads. |

---

**Previous:** [08 — Positioners, Layouts and Model/View](../README.md)  
**Next:** [02 — Layouts](../02.Layouts/README.md)
