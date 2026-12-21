# 02 — Layouts

> **Goal:** understand QML **layouts** — `RowLayout`, `ColumnLayout`, and `GridLayout` — and the attached `Layout.*` properties that let a layout **arrange and resize** its children.

**The one-sentence version:**

> A layout does what a positioner does **plus resizing**: `Layout.fillWidth`, `Layout.fillHeight`, preferred/minimum/maximum sizes, and alignment tell the layout how each child should adapt when space changes.

This topic is part of [chapter 08 — Positioners, Layouts and Model/View](../README.md).

---

## Table of contents

1. [What a layout is](#1-what-a-layout-is)
2. [Import and the three core layouts](#2-import-and-the-three-core-layouts)
3. [The Layout attached properties](#3-the-layout-attached-properties)
4. [How the example is built](#4-how-the-example-is-built)
5. [Example in this folder](#5-example-in-this-folder)
6. [Line by line](#6-line-by-line)
7. [How layouts decide sizes](#7-how-layouts-decide-sizes)
8. [GridLayout cells and spans](#8-gridlayout-cells-and-spans)
9. [Layouts vs positioners](#9-layouts-vs-positioners)
10. [Common mistakes](#10-common-mistakes)
11. [Exercise](#11-exercise)
12. [Quick Q&A](#12-quick-qa)

---

## 1. What a layout is

A **layout** is a container that arranges its children **and controls their size**. It is the tool for responsive QML: when the window resizes, the layout redistributes the available width/height according to the `Layout.*` properties on its children.

```qml
import QtQuick
import QtQuick.Layouts

RowLayout {
    width: 500
    spacing: 8

    Rectangle {
        Layout.preferredWidth: 120
        Layout.fillHeight: true
        color: "tomato"
    }

    Rectangle {
        Layout.fillWidth: true          // takes all remaining width
        Layout.fillHeight: true
        color: "steelblue"
    }
}
```

```text
RowLayout (500 px)
┌──────────────┐  ┌──────────────────────────────────┐
│ fixed 120 px │  │ Layout.fillWidth → remaining 372 │
└──────────────┘  └──────────────────────────────────┘
```

The key difference from a positioner:

| | Positioner (`Row`) | Layout (`RowLayout`) |
|---|---|---|
| Places children | ✅ | ✅ |
| Reads child's `width` / `height` | ✅ (uses them as-is) | uses `Layout.*` / implicit sizes |
| Stretches children to fill space | ❌ | ✅ with `Layout.fillWidth` / `fillHeight` |
| Min/max constraints | ❌ | ✅ |
| Alignment within a cell | basic | `Layout.alignment` |
| Responsive to window resize | ❌ | ✅ |

Layouts are slightly heavier than positioners because they run a sizing algorithm, but they are the right tool for real application screens.

---

## 2. Import and the three core layouts

Layouts live in a separate QML module:

```qml
import QtQuick
import QtQuick.Layouts
```

| Layout | Direction | Typical use |
|---|---|---|
| **`RowLayout`** | Horizontal; children can stretch horizontally | Toolbars, button rows, side-by-side cards, header with a stretchy title |
| **`ColumnLayout`** | Vertical; children can stretch vertically | Page structure: header / content / footer, forms, stacked panels |
| **`GridLayout`** | Rows × columns with cell placement, spans, and per-cell sizing | Forms, dashboards, keypads, responsive card grids |

> `StackLayout` and `FormLayout` are additional layouts in the same module, but this topic focuses on the three core layouts you will use most: `RowLayout`, `ColumnLayout`, and `GridLayout`.

---

## 3. The Layout attached properties

The layout reads special **attached properties** written on its direct children. They are called attached because they are accessed as `Layout.something` on an item that is inside a layout.

### Size

| Property | Meaning |
|---|---|
| `Layout.fillWidth: true` | Let this child grow horizontally to use available space |
| `Layout.fillHeight: true` | Let this child grow vertically to use available space |
| `Layout.preferredWidth` / `Layout.preferredHeight` | The size the child would like to have |
| `Layout.minimumWidth` / `Layout.minimumHeight` | Lower bound when shrinking |
| `Layout.maximumWidth` / `Layout.maximumHeight` | Upper bound when growing |
| `Layout.implicitWidth` / `Layout.implicitHeight` | Read-only natural size used by the layout when no explicit hint is set |

### Placement and spacing

| Property | Meaning |
|---|---|
| `Layout.alignment` | Align the child inside its cell, e.g. `Qt.AlignRight`, `Qt.AlignVCenter` |
| `Layout.margins` | Margin around the child inside its cell |
| `Layout.leftMargin` / `rightMargin` / `topMargin` / `bottomMargin` | Per-side margins |
| `Layout.row` / `Layout.column` | Explicit cell in a `GridLayout` |
| `Layout.rowSpan` / `Layout.columnSpan` | Make a child span multiple rows/columns in a `GridLayout` |

### Rules of thumb

- **Without `Layout.fillWidth` / `fillHeight`, a child keeps its preferred/implicit size** in that direction.
- **A layout is the boss for the dimensions it controls.** If a child is managed by a layout, setting raw `width` / `height` can be ignored or overridden; use `Layout.preferredWidth` / `preferredHeight` instead.
- **`Layout.fillWidth` on a nested layout** lets that whole sub-layout grow inside its parent layout.
- **Set constraints when stretching must stop**, e.g. `Layout.maximumWidth: 220`.

---

## 4. How the example is built

The example window is one big `ColumnLayout` with three demo cards:

```text
Window
└── ColumnLayout (fills the window, margins 24)
    ├── Text (title)
    ├── Text (explanation)
    ├── Card 1: RowLayout
    │   ├── Rectangle: preferredWidth 120 (fixed)
    │   ├── Rectangle: Layout.fillWidth (stretch)
    │   └── Rectangle: fillWidth + min 90 / max 220 (bounded stretch)
    ├── Card 2: GridLayout (columns: 3)
    │   ├── 3 normal cells
    │   ├── one cell with columnSpan: 2
    │   └── one cell with columnSpan: 3
    └── Card 3: ColumnLayout (fills remaining height)
        ├── Rectangle: preferredHeight 40 (fixed header)
        ├── Rectangle: Layout.fillHeight (flexible content)
        └── Rectangle: preferredHeight 34 (fixed footer)
```

Every card itself is a child of the outer `ColumnLayout` with `Layout.fillWidth: true`; the third card also has `Layout.fillHeight: true`, so it absorbs the remaining vertical space when the window is resized.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#6-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 08.Positioners_Layouts_ModelView / 02.Layouts / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Layouts — RowLayout, ColumnLayout, GridLayout.
// Goal  : show that layouts both arrange AND resize children. The attached
//         Layout.* properties decide which children stretch, which stay fixed,
//         and how the whole layout adapts when the window is resized.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick provides the basic items (Window, Rectangle, Text).
import QtQuick

// QtQuick.Layouts adds RowLayout, ColumnLayout, GridLayout and Layout.*.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    width: 1000
    height: 720
    visible: true
    title: qsTr("08.02 — Layouts")

    // Dark background.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // The root layout fills the window. Resize the window to see children
    // stretch according to their Layout.* properties.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADING
        // --------------------------------------------------------------------
        Text {
            Layout.fillWidth: true
            text: "Layouts — arrange AND resize"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Text {
            Layout.fillWidth: true
            text: "Layout.* properties tell the layout which children may grow, which stay fixed, and what their minimum / maximum size is."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — RowLayout: fixed + stretch + min/max
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 160
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "RowLayout — fixed widths, stretch, and constraints"
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    // Fixed: preferredWidth asks for 120 px, no fillWidth.
                    Rectangle {
                        Layout.preferredWidth: 120
                        Layout.preferredHeight: 56
                        radius: 8
                        color: "#e05d44"

                        Text {
                            anchors.centerIn: parent
                            text: "fixed\n120 px"
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }

                    // Stretch: fillWidth takes all remaining horizontal space.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        radius: 8
                        color: "#4f8cff"

                        Text {
                            anchors.centerIn: parent
                            text: "Layout.fillWidth: true\ntakes the remaining space"
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }

                    // Bounded stretch: grows, but never beyond maximumWidth.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 90
                        Layout.maximumWidth: 220
                        Layout.preferredHeight: 56
                        radius: 8
                        color: "#37b26c"

                        Text {
                            anchors.centerIn: parent
                            text: "fillWidth\nmin 90 / max 220"
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 2 — GridLayout: cells, spans, row/column spacing
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 230
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "GridLayout — 3 columns, row/column spans"
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    rowSpacing: 8
                    columnSpacing: 8

                    // Row 0: three normal cells.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#e05d44"
                        Text {
                            anchors.centerIn: parent
                            text: "(0,0)"
                            color: "white"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#4f8cff"
                        Text {
                            anchors.centerIn: parent
                            text: "(0,1)"
                            color: "white"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#37b26c"
                        Text {
                            anchors.centerIn: parent
                            text: "(0,2)"
                            color: "white"
                        }
                    }

                    // Row 1: first item spans two columns.
                    Rectangle {
                        Layout.columnSpan: 2
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#bb9af7"
                        Text {
                            anchors.centerIn: parent
                            text: "Layout.columnSpan: 2"
                            color: "white"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#e0af68"
                        Text {
                            anchors.centerIn: parent
                            text: "(1,2)"
                            color: "white"
                        }
                    }

                    // Row 2: one item spans the full three-column width.
                    Rectangle {
                        Layout.columnSpan: 3
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#2ac3de"
                        Text {
                            anchors.centerIn: parent
                            text: "Layout.columnSpan: 3 — full row"
                            color: "#10121a"
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 3 — ColumnLayout: fixed header/footer, flexible content
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                Text {
                    text: "ColumnLayout — header and footer fixed, content fills"
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                // Fixed-height header.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    radius: 8
                    color: "#2f3547"

                    Text {
                        anchors.centerIn: parent
                        text: "header — Layout.preferredHeight: 40"
                        color: "white"
                        font.pixelSize: 12
                    }
                }

                // Flexible middle: takes all vertical space left over.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#4f8cff"

                    Text {
                        anchors.centerIn: parent
                        text: "content — Layout.fillHeight: true"
                        color: "white"
                        font.pixelSize: 14
                    }
                }

                // Fixed-height footer.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 8
                    color: "#2f3547"

                    Text {
                        anchors.centerIn: parent
                        text: "footer — Layout.preferredHeight: 34"
                        color: "white"
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `import QtQuick.Layouts` | Brings `RowLayout`, `ColumnLayout`, `GridLayout`, and `Layout.*` into scope |
| `ColumnLayout { anchors.fill: parent; anchors.margins: 24 }` | Root layout; it fills the window and is the parent layout for everything below |
| `Text { Layout.fillWidth: true }` | The heading takes the full layout width and wraps if needed |
| `Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 160 }` | Card 1: stretches horizontally, fixed height |
| `RowLayout { Layout.fillWidth: true; spacing: 8 }` | The nested row layout also stretches to fill the card |
| `Layout.preferredWidth: 120` | First child stays 120 px wide (no fillWidth) |
| `Layout.fillWidth: true` | Second child takes all remaining horizontal space |
| `Layout.minimumWidth: 90` / `Layout.maximumWidth: 220` | Third child may stretch, but only within these bounds |
| `GridLayout { columns: 3; rowSpacing: 8; columnSpacing: 8 }` | Card 2: three-column grid with explicit spacing |
| `Layout.columnSpan: 2` / `3` | A grid child occupies two or three columns |
| `ColumnLayout` in Card 3 with `Layout.fillHeight: true` on its middle child | Header/footer stay fixed while content fills the remaining height |
| `Layout.preferredHeight: 40` / `34` | Header and footer have a fixed preferred height |

---

## 7. How layouts decide sizes

For each child, the layout asks a sequence of questions:

```text
1. Does the child set Layout.fillWidth / fillHeight?
   → yes: it is a candidate to grow in that direction.

2. What is its preferred size?
   → Layout.preferredWidth / Height, or its implicit size if not set.

3. How far may it grow or shrink?
   → Layout.minimumWidth / maximumWidth
     Layout.minimumHeight / maximumHeight

4. How should it sit inside its cell?
   → Layout.alignment
```

Then the layout distributes the available space:

- Fixed children (no fill) keep their preferred/implicit size.
- Children with fill share the leftover space, respecting min/max limits.
- If space is too small, the layout shrinks children toward their minimum sizes (or clips if necessary).

A useful mental model:

```text
available space = sum(fixed sizes) + sum(stretched sizes)
stretched sizes = leftover space split between fill children (within min/max)
```

### Implicit sizes matter

A child's implicit size is its natural content size. For example, a `Text` has an implicit width/height based on its string and font. A `Rectangle` has no content, so its implicit size is usually 0 unless you set `Layout.preferredWidth` / `preferredHeight` or give it explicit `width` / `height`.

```qml
Rectangle {
    // In a layout, this is the reliable way to give the child a base size:
    Layout.preferredWidth: 120
    Layout.preferredHeight: 60
}
```

---

## 8. GridLayout cells and spans

`GridLayout` places children in cells. By default it fills row by row:

```qml
GridLayout {
    columns: 3

    Rectangle { }   // row 0, column 0
    Rectangle { }   // row 0, column 1
    Rectangle { }   // row 0, column 2
    Rectangle { }   // row 1, column 0
}
```

You can control placement explicitly:

```qml
Rectangle {
    Layout.row: 1
    Layout.column: 0
    Layout.columnSpan: 2      // occupies columns 0 and 1
    Layout.rowSpan: 1
}
```

In the example, `Layout.columnSpan: 2` creates a wide cell on the second row, and `Layout.columnSpan: 3` creates a full-width cell on the third row. `columnSpan` / `rowSpan` are what make `GridLayout` much more powerful than the plain `Grid` positioner for responsive forms.

---

## 9. Layouts vs positioners

| | Positioners (`Row`, `Column`, `Grid`, `Flow`) | Layouts (`RowLayout`, `ColumnLayout`, `GridLayout`) |
|---|---|---|
| Import | `QtQuick` | `QtQuick.Layouts` |
| Arrange | ✅ | ✅ |
| Resize / stretch | ❌ | ✅ (`Layout.fillWidth`, `Layout.fillHeight`) |
| Min/max constraints | ❌ | ✅ |
| Alignment | basic | `Layout.alignment` |
| Spans | ❌ | ✅ in `GridLayout` |
| Responsive | ❌ (except `Flow` wrapping) | ✅ |
| Weight | lighter | slightly heavier |
| Use | fixed-size groups | responsive forms, dashboards, page structure |

The full comparison and decision guide is in the [chapter index](../README.md#2-the-difference). If you need positioning only, see [01 — Positioners](../01.Positioners/README.md).

---

## 10. Common mistakes

- ❌ **Forgetting `import QtQuick.Layouts`.** Without it, `RowLayout` and `Layout.*` are unknown.
- ❌ **Expecting `Layout.fillWidth` to work outside a layout.** `Layout.*` properties only have meaning on direct children of a layout.
- ❌ **Setting `width` / `height` on a child and expecting it to win.** A layout controls the dimensions it manages; use `Layout.preferredWidth` / `preferredHeight`.
- ❌ **Forgetting `Layout.fillWidth` on the layout itself.** A nested `RowLayout` inside a `ColumnLayout` will not grow horizontally unless it has `Layout.fillWidth: true`.
- ❌ **Using `anchors` on children of a layout.** Layouts position children; anchors fight the layout. Anchor the layout itself to the parent instead.
- ❌ **Unbounded stretch.** If two children both `fillWidth` without max limits, one can become tiny when the window shrinks; add `Layout.minimumWidth` where needed.
- ❌ **Confusing `Grid` and `GridLayout`.** `Grid` = fixed-size children; `GridLayout` = resizable cells with `Layout.*`.
- ❌ **Giving a layout no size.** A layout with no width/height (and no anchors/parent layout) has nothing to distribute; anchor it or let its parent layout size it.

---

## 11. Exercise

1. In Card 1, remove `Layout.maximumWidth: 220` from the third rectangle. Resize the window and observe how it competes with the stretchy middle rectangle.
2. Change the first rectangle from `Layout.preferredWidth: 120` to `Layout.fillWidth: true` with `Layout.preferredWidth: 120`. Compare the result.
3. In Card 2, change `Layout.columnSpan: 2` to `Layout.rowSpan: 2` and see how the grid reflows.
4. Add a fourth row to Card 2 with a single `Layout.columnSpan: 3` item containing a long `Text` with `Layout.fillWidth: true` and `wrapMode: Text.WordWrap`.
5. In Card 3, remove `Layout.fillHeight: true` from the content rectangle. Notice how the card no longer distributes the leftover height.
6. **Stretch challenge:** nest a `RowLayout` inside the content area with three `Layout.fillWidth: true` cards, then resize the window and observe the equal distribution.

---

## 12. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between `Row` and `RowLayout`?** | `Row` only positions fixed-size children; `RowLayout` also resizes them according to `Layout.*` properties. |
| **Why does my child ignore `width`?** | It is inside a layout, and the layout is managing that dimension. Use `Layout.preferredWidth` / `preferredHeight` or stop using the layout. |
| **How do I make one child take all remaining space?** | Set `Layout.fillWidth: true` (and/or `Layout.fillHeight: true`) on that child. |
| **How do I keep a child fixed while others stretch?** | Do not set `fillWidth` on it; give it `Layout.preferredWidth` (or `preferredHeight`) and optionally min/max limits. |
| **Can layouts be nested?** | Yes. A nested layout needs `Layout.fillWidth` / `Layout.fillHeight` when it should grow inside its parent layout. |
| **How do I align a child inside its cell?** | `Layout.alignment: Qt.AlignRight \| Qt.AlignVCenter` (or another combination). |
| **Can a `GridLayout` item span cells?** | Yes — `Layout.columnSpan` and `Layout.rowSpan`. |
| **Are layouts slower than positioners?** | Slightly, because they run a sizing algorithm. For small fixed groups, positioners are lighter; for responsive screens, layouts are worth it. |
| **Can I use a `ListView` inside a layout?** | Yes. Give the view `Layout.fillWidth: true` / `Layout.fillHeight: true` so it receives a real size to scroll in. |

---

**Previous:** [01 — Positioners](../01.Positioners/README.md)  
**Next:** [03 — Model/View](../03.ModelView/README.md)
