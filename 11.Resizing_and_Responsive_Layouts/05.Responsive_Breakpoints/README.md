# 05 — Responsive Breakpoints

> **Goal:** change the layout structure at width thresholds (compact / medium / wide) instead of only stretching the same arrangement.

**The one-sentence version:**

> Compute a breakpoint from the window width (e.g. `width < 680 ? 0 : width < 1040 ? 1 : 2`), bind layout inputs to it — columns, sidebar visibility, margins, font sizes — and let `GridLayout.columns`, `Flow`, `visible` and `elide`/`wrapMode` reflow the UI automatically.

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

Pure stretching works down to a point: below some width, a three-column dashboard is unreadable, a sidebar steals too much of the content, and text starts clipping. **Responsive design** changes the *structure* at thresholds called **breakpoints**:

| Breakpoint | Window width in the example | Layout |
|---|---|---|
| **Compact** | `< 680 px` | 1 card column, sidebar hidden, smaller margins (12 px), smaller title (19 px) |
| **Medium** | `680 – 1039 px` | 2 card columns, sidebar hidden, margins 16 px |
| **Wide** | `>= 1040 px` | Sidebar visible (220 px), 3 card columns, margins 20 px |

The idea is to compute the state **once** as a read-only property and bind every responsive decision to it:

```qml
Window {
    id: root
    readonly property int breakpoint: root.width < 680 ? 0
                                      : root.width < 1040 ? 1 : 2
    readonly property int columns: root.breakpoint === 0 ? 1
                                   : root.breakpoint === 1 ? 2 : 3

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.breakpoint === 0 ? 12
                         : root.breakpoint === 1 ? 16 : 20

        RowLayout {
            Layout.fillWidth: true
            Rectangle { visible: root.breakpoint === 2; Layout.preferredWidth: 220 }   // sidebar
            ColumnLayout {
                Layout.fillWidth: true
                GridLayout { columns: root.columns }   // 1 / 2 / 3 card columns
            }
        }
    }
}
```

### The four main responsive techniques

1. **Toggle `visible` on whole panels** — `visible: false` removes an item from a layout, so the remaining content automatically gets its space (no width arithmetic).
2. **Change a `GridLayout`'s `columns`** — the same cards reflow from 1 → 2 → 3 columns.
3. **Use `Flow` for chips/tags** — a positioner that wraps items onto new lines automatically, without breakpoints at all.
4. **Scale typography/margins slightly** — bind `font.pixelSize` and `anchors.margins` to the breakpoint so compact mode is comfortable.

### Breakpoints vs pure flexibility

| Approach | What it does | Keep it for |
|---|---|---|
| **Fill/stretch** (topic 03/04) | The same layout stretches/shrinks continuously | Everything inside a breakpoint |
| **Anchors** (topic 02) | Edge relationships follow the parent | Regions inside a page |
| **Breakpoints** (this topic) | Switches layout structure at thresholds | Sidebar show/hide, column count, row→column, navigation style |
| **Flow** | Wraps children based on available width, no thresholds needed | Chips, tags, button groups |
| **`Screen` / device info** | Adapts to the physical screen/orientation | Mobile/desktop variants, orientation-specific layouts |

### Choosing thresholds

- Pick thresholds from the **content** ("three 240 px cards + gaps + margins ≈ 1040 px"), not from a device name. Use `root.width`/`height` of the content root rather than `Screen.width` so the layout also works inside a resizable sub-window.
- Keep the number of breakpoints small — 2–3 is usually enough. Every extra breakpoint doubles the layout cases you must test.
- Make thresholds monotonic and test the exact boundary widths (±1 px): resizing should never flicker or leave an empty gap.
- Consider using a `readonly property string breakpointName` or an enum-like numeric property so QML code and the UI (badge/status) share one source of truth.

---

## 2. Key properties and API

### Properties and patterns used

| Item | Property / pattern | Purpose |
|---|---|---|
| root `Window` | `readonly property int breakpoint` | 0 / 1 / 2 computed from `root.width` |
| root `Window` | `readonly property string breakpointName` | Human-readable name for the badge/status |
| root `Window` | `readonly property int columns` | 1 / 2 / 3, bound to `GridLayout.columns` |
| `ColumnLayout` | `anchors.margins` bound to breakpoint | Tighter outer padding on compact |
| `Label` | `font.pixelSize` bound to breakpoint | Smaller title on compact |
| Sidebar `Rectangle` | `visible: root.breakpoint === 2` | Removes sidebar from layout at compact/medium; content takes its width |
| `GridLayout` | `columns: root.columns` | Cards reflow 1 / 2 / 3 per row |
| `GridLayout` child | `Layout.fillWidth: true; Layout.fillHeight: true` | Cards stretch to fill their cell |
| `GridLayout` child | `Layout.minimumWidth: 120; Layout.minimumHeight: 56` | Cells stay usable at every breakpoint |
| `Flow` | `Layout.fillWidth: true; spacing: 8` | Chips wrap automatically based on width |
| Chip `Rectangle` | `width: chipLabel.implicitWidth + 22; height: 28` | Content-sized chip (see [06 — Reusable Auto-Sizing](../06.Reusable_AutoSizing/README.md)) |
| Header title | `Layout.fillWidth: true; elide: Text.ElideRight` | Title shrinks before the badge does |
| Badge `Rectangle` | `implicitWidth: breakpointBadge.implicitWidth + 22` | Content-sized badge, never stretches |
| Status line | `Label { Layout.fillWidth: true; elide: Text.ElideRight }` | Live summary of breakpoint/columns/sidebar |
| Body card | `RowLayout { Layout.fillWidth: true; Layout.fillHeight: true }` | Remaining height goes to the card grid at every size |

### Responsive inputs at a glance

| Decision | Compact | Medium | Wide |
|---|---|---|---|
| `breakpoint` | `0` | `1` | `2` |
| `columns` | `1` | `2` | `3` |
| Sidebar `visible` | `false` | `false` | `true` |
| Outer margins | `12` | `16` | `20` |
| Column spacing | `10` | `14` | `14` |
| Title font size | `19` | `24` | `24` |

You can also express breakpoints with `states`/`PropertyChanges` or a `State`-driven layout; a computed read-only property plus bindings is often simpler to read because every consumer sees the same numeric value.

### Alternative: `AdaptivePage` / `QtQuick.Layouts` helpers

Qt Quick Controls doesn't ship an adaptive grid, but the community/Qt Design Studio pattern is the same: compute columns from width, bind `GridLayout.columns`, and toggle panels. Qt 6.10 also offers `Layout.horizontalStretchFactor` etc. — use them for distributing space *within* a breakpoint, and breakpoints for changing the structure *between* them.

---

## 3. Signals, methods and handlers

There are no special breakpoint signals — the QML binding system handles reactivity:

| Signal / handler | When it fires |
|---|---|
| `widthChanged()` / `heightChanged()` on the root item | The window was resized; the `breakpoint` binding re-evaluates and everything bound to it updates |
| `breakpoint` property-change signal | Implicitly notified when the computed value changes; bind expressions update |
| `GridLayout.columnsChanged()` | The column count changed (1 ↔ 2 ↔ 3) |
| `Flow` child reflow | Automatic; `Flow` positions children into rows as width changes |
| `visibleChanged()` on the sidebar | When the sidebar is hidden/shown by the breakpoint |

The example has no manual handlers for resizing — all layout changes emerge from the three bindings `breakpoint`, `breakpointName`, and `columns`.

---

## 4. How the example is built

The example is a small responsive dashboard that changes structure at two thresholds:

```text
Window (id: root, 1100 × 760, min 420 × 600)
├── breakpoint: root.width < 680 ? 0 : root.width < 1040 ? 1 : 2
├── breakpointName: compact / medium / wide
├── columns: 1 / 2 / 3
└── ColumnLayout (anchors.fill, margins & spacing depend on breakpoint)
    ├── Header RowLayout
    │   ├── title Label (fillWidth, elide, font size depends on breakpoint)
    │   └── badge Rectangle (content-sized) → "wide · 1100px"
    ├── explanation Label (fillWidth, wrapMode)
    ├── Flow (fillWidth) with 6 chips: QML, Layouts, Anchors, Responsive, Breakpoints, Fill & stretch
    ├── Body RowLayout (fillWidth + fillHeight)
    │   ├── sidebar Rectangle — visible only when breakpoint === 2, 220 px wide
    │   │   └── ColumnLayout with explanation labels + spacer
    │   └── content ColumnLayout (fillWidth + fillHeight)
    │       ├── "Cards — N column(s) at this width" label
    │       ├── explanation label
    │       └── GridLayout (columns: root.columns) with Repeater model: 4
    │           └── tile Rectangle (fillWidth + fillHeight, min 120 × 56)
    │               └── labels: card number, live cell width × height, tag line
    └── Footer Label — breakpoint, columns, sidebar state, window size
```

Resize the window across the thresholds:

- **At 500 px** — `compact`, 1 column, sidebar hidden, margins 12, title 19 px, chips wrap onto several rows.
- **At 800 px** — `medium`, 2 columns, sidebar hidden, margins 16, title 24 px.
- **At 1100 px** — `wide`, sidebar visible at 220 px (fixed), 3 columns for the grid, margins 20.

Each tile shows its computed `cell: W × H` so you can watch the grid reflow. The badge at the top right is content-sized (`implicitWidth` from its label) and never stretches, while the title elides if the window gets very narrow.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 05.Responsive_Breakpoints
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — responsive breakpoints (compact / medium / wide).
// Goal  : change the layout as the window crosses width thresholds:
//           • < 680 px        → "compact": 1 card column, sidebar hidden,
//                                smaller margins and title
//           • 680 .. 1039 px  → "medium": 2 card columns, sidebar hidden
//           • >= 1040 px      → "wide": sidebar shown + 3 card columns
//           Also shows:
//           • Flow wrapping chips when the width gets tight
//           • GridLayout.columns driven by the current breakpoint
//           • elide (single line) and wrapMode (paragraph) for shrinking text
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

    width: 1100
    height: 760
    visible: true
    minimumWidth: 420
    minimumHeight: 600
    title: qsTr("11.05 — Responsive Breakpoints")
    color: "#12141c"

    // Breakpoint: 0 = compact, 1 = medium, 2 = wide.
    // Every responsive decision below binds to this single property.
    readonly property int breakpoint: root.width < 680 ? 0
                                      : root.width < 1040 ? 1 : 2

    // Human-readable breakpoint name for the badge and status line.
    readonly property string breakpointName: root.breakpoint === 0 ? "compact"
                                            : root.breakpoint === 1 ? "medium" : "wide"

    // Card columns per breakpoint (1 / 2 / 3).
    readonly property int columns: root.breakpoint === 0 ? 1
                                   : root.breakpoint === 1 ? 2 : 3

    ColumnLayout {
        anchors.fill: parent

        // Margins and spacing also shrink a little on compact screens.
        anchors.margins: root.breakpoint === 0 ? 12
                         : root.breakpoint === 1 ? 16 : 20
        spacing: root.breakpoint === 0 ? 10 : 14

        // --------------------------------------------------------------------
        // HEADER — flexible title (elides) + fixed content-sized badge.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: "Responsive breakpoints — resize the window"
                color: "white"
                font.pixelSize: root.breakpoint === 0 ? 19 : 24
                font.bold: true
                elide: Text.ElideRight
            }

            Rectangle {
                Layout.fillWidth: false
                implicitWidth: breakpointBadge.implicitWidth + 22
                implicitHeight: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: breakpointBadge
                    anchors.centerIn: parent
                    text: root.breakpointName + " · " + root.width + "px"
                    color: "#7aa2f7"
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }

        // --------------------------------------------------------------------
        // EXPLANATION — wraps on narrow windows.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Breakpoints: compact < 680 px (1 column, sidebar hidden)  ·  medium 680–1039 px (2 columns)  ·  wide ≥ 1040 px (sidebar + 3 columns). Drag the window edge to cross the thresholds."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // FLOW — chips wrap onto as many rows as needed automatically.
        // --------------------------------------------------------------------
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                width: chip1.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip1
                    anchors.centerIn: parent
                    text: "QML"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip2.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip2
                    anchors.centerIn: parent
                    text: "Layouts"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip3.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip3
                    anchors.centerIn: parent
                    text: "Anchors"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip4.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip4
                    anchors.centerIn: parent
                    text: "Responsive"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip5.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip5
                    anchors.centerIn: parent
                    text: "Breakpoints"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip6.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip6
                    anchors.centerIn: parent
                    text: "Fill & stretch"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }
        }

        // --------------------------------------------------------------------
        // BODY ROW — sidebar appears only on wide screens; content always fills.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Sidebar: visible only at the wide breakpoint. Because `visible`
            // is false on narrower widths, RowLayout ignores it and the content
            // column gets all the width — no manual width arithmetic needed.
            Rectangle {
                id: sidebar

                visible: root.breakpoint === 2
                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.preferredWidth: 220
                Layout.maximumWidth: 220
                Layout.minimumWidth: 180

                radius: 12
                color: "#1f2a44"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    Label {
                        text: "Sidebar"
                        color: "white"
                        font.pixelSize: 17
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Shown only at the wide breakpoint (window ≥ 1040 px)."
                        color: "#7aa2f7"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Fixed width 220 px · fills the body height."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "At medium and compact widths this item is invisible, so the cards below automatically get the extra space."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // Content column: always flexible in both directions.
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Label {
                    Layout.fillWidth: true
                    text: "Cards — " + root.columns + " column(s) at this width"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                    elide: Text.ElideRight
                }

                Label {
                    Layout.fillWidth: true
                    text: "GridLayout.columns is bound to the breakpoint. Each card uses Layout.fillWidth so the cards share whatever width the content column has."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                // The grid reflows when `columns` changes (1 / 2 / 3).
                GridLayout {
                    id: cardsGrid

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: root.columns
                    rowSpacing: 10
                    columnSpacing: 10

                    Repeater {
                        model: 4

                        delegate: Rectangle {
                            id: tile

                            required property int index

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumWidth: 120
                            Layout.minimumHeight: 56

                            radius: 10
                            color: tile.index % 3 === 0 ? "#203a32"
                                   : tile.index % 3 === 1 ? "#2d2a4a" : "#3a2735"
                            border.color: "#2f3547"
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Label {
                                    Layout.fillWidth: true
                                    text: "Card " + (tile.index + 1)
                                    color: "white"
                                    font.pixelSize: 15
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "cell: " + Math.round(tile.width) + " × "
                                          + Math.round(tile.height)
                                    color: "#c0caf5"
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: tile.index % 3 === 0 ? "Fluid width"
                                          : tile.index % 3 === 1 ? "Fills the cell"
                                          : "Reflows on resize"
                                    color: "#9aa5ce"
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — live summary of the responsive state.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "breakpoint: " + root.breakpointName
                  + "  ·  columns: " + root.columns
                  + "  ·  sidebar: " + (sidebar.visible ? "shown (220 px)" : "hidden")
                  + "  ·  window: " + root.width + " × " + root.height
            color: "#7c86a8"
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `readonly property int breakpoint: root.width < 680 ? 0 : root.width < 1040 ? 1 : 2` | Single source of truth for the responsive state; re-evaluates on width changes |
| `readonly property string breakpointName` | Maps `0/1/2` to `"compact"/"medium"/"wide"` for the badge and footer |
| `readonly property int columns: root.breakpoint === 0 ? 1 : root.breakpoint === 1 ? 2 : 3` | Card column count per breakpoint |
| `anchors.margins: root.breakpoint === 0 ? 12 : root.breakpoint === 1 ? 16 : 20` | Outer padding adapts to width |
| `spacing: root.breakpoint === 0 ? 10 : 14` | Tighter vertical spacing on compact |
| Title `Label { font.pixelSize: root.breakpoint === 0 ? 19 : 24 }` | Slightly smaller heading on compact |
| Badge `Rectangle { Layout.fillWidth: false; implicitWidth: breakpointBadge.implicitWidth + 22; implicitHeight: 28 }` | Content-sized badge (follows its text, not the parent) |
| `Flow { Layout.fillWidth: true; spacing: 8 }` with 6 chip `Rectangle`s | Chips wrap automatically; each chip width = its label's `implicitWidth + 22` |
| Sidebar `Rectangle { visible: root.breakpoint === 2; preferredWidth: 220; maximumWidth: 220; minimumWidth: 180 }` | Hidden at compact/medium (layout ignores invisible children), fixed 220 px at wide |
| Content `ColumnLayout { Layout.fillWidth: true; Layout.fillHeight: true }` | Takes all width not used by the sidebar (or all width when hidden) |
| `GridLayout { Layout.fillWidth: true; Layout.fillHeight: true; columns: root.columns; rowSpacing/columnSpacing: 10 }` | Grid reflows when `columns` changes; fills remaining card space |
| `Repeater { model: 4; delegate: Rectangle { id: tile; required property int index; Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumWidth: 120; Layout.minimumHeight: 56 } }` | Four equal cards sharing rows/columns; each has a `required property int index` and uses `tile.index` |
| Tile labels `text: "cell: " + Math.round(tile.width) + " × " + Math.round(tile.height)` | Live read-out proving the grid recalculated |
| Footer `Label { Layout.fillWidth: true; elide: Text.ElideRight }` | Live summary of breakpoint, columns, sidebar state, window size |
| `ColumnLayout` inside tile with `Item { Layout.fillHeight: true }` | Pushes labels to the top of each tile |


---

## 7. Common mistakes

- ❌ **Basing breakpoints on `Screen.width` only.** A window can be resized on a large screen; use the window/content width for layout breakpoints, and `Screen` only for device-level decisions.
- ❌ **Using only `width` bindings for layout changes.** You can switch a width, but structure changes (hide sidebar, change columns) are clearer and less bug-prone as breakpoint-controlled properties.
- ❌ **Too many breakpoints / magic numbers scattered in the file.** Compute `breakpoint` and `columns` once at the root and bind everywhere; document the threshold values.
- ❌ **Not testing the exact boundary widths.** Bugs often appear at `679`/`680` and `1039`/`1040` px; check ±1 px around each threshold.
- ❌ **Hiding a panel with `opacity: 0` or `x` off-screen.** It still takes space in the layout. Use `visible: false` so siblings reclaim the space.
- ❌ **Forgetting `Layout.minimumWidth`/`minimumHeight` on grid cells.** At compact widths, cells can collapse to unusable sizes; set minimums and a `minimumWidth`/`minimumHeight` on the window.
- ❌ **Letting the window shrink below what a breakpoint supports.** Set `Window.minimumWidth`/`minimumHeight` to the smallest usable layout (the example uses 420 × 600).
- ❌ **Assuming `GridLayout` children fill their cells automatically.** Cards need `Layout.fillWidth: true; Layout.fillHeight: true` to share the grid's extra space; otherwise they sit at their preferred/implicit size.
- ❌ **Using `Repeater` delegates with unqualified `index`.** Declare `required property int index` and qualify it with the delegate's `id` (as in `tile.index`) to keep qmllint happy and avoid shadowing.
- ❌ **Hard-coding chip widths.** Content-sized pills (`width: label.implicitWidth + 22`) adapt to text changes; `Flow` handles wrapping.
- ❌ **Changing font sizes aggressively.** A small difference (19 vs 24) is enough; huge jumps cause layout shifts and clipping.
- ❌ **Forgetting `elide`/`wrapMode` on text in responsive headers.** Long titles otherwise force a large minimum width or overlap the badge.
- ❌ **Duplicating layout trees for desktop and mobile by hand when breakpoints can adjust rows/columns/visibility.** Prefer one tree with breakpoint-driven properties unless the layouts genuinely differ in structure.
- ❌ **Treating `Flow` as a Layout.** `Flow` is a positioner and uses children's `width`/`height` (not `Layout.*`); wrap it in an `Item` or give it `Layout.fillWidth` on the `Flow` itself when it is a layout child (as in the example).

---

## 8. Exercise

1. Move the medium threshold from 1040 to 900 and the compact threshold from 680 to 600, then test at 599/600 and 899/900 px.
2. Add a fourth breakpoint behavior: below 520 px, hide the explanatory paragraph (`visible: root.width >= 520`) and reduce chip size (`height: 24`).
3. Bind the badge's text/color to the breakpoint (e.g. green for wide, blue for medium, pink for compact).
4. Add a "list vs grid" toggle: at compact, show cards as full-width rows (`columns: 1`, `preferredHeight: 72`); at wide, make them grid tiles. Compare with simply binding `columns`.
5. Replace the `Flow` of chips with a `RowLayout` that has `Layout.fillWidth` on each chip and observe how chips squish instead of wrapping — explain why `Flow` is better for variable-length tags.
6. **Stretch:** add an orientation-aware layout: when `root.height > root.width` (portrait), put the sidebar above the content as a horizontal bar instead of beside it. Keep the same breakpoint properties and verify it works in all combinations.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is a breakpoint?** | A width/height threshold at which the layout changes structure (columns, panel visibility, spacing). |
| **Should I use `Screen.width` or the window's `width`?** | The window/content width for layout breakpoints; `Screen` only for device-level choices. |
| **How do I switch a grid from 1 to 3 columns?** | Bind `GridLayout.columns` to a computed property; children still need `Layout.fillWidth`/`fillHeight` to share the space. |
| **How do I show/hide a sidebar?** | Bind `visible` to the breakpoint; layouts ignore invisible children and give their space to the rest. |
| **Why does hiding the sidebar not resize the content?** | If the content doesn't have `Layout.fillWidth: true` (or its parent isn't a layout), it won't take the freed space. |
| **Can I wrap items without breakpoints?** | Yes — `Flow` wraps chips/buttons automatically based on available width. |
| **How many breakpoints do I need?** | Usually 2–3 (mobile/small, tablet/medium, desktop/wide). Derive them from content sizes, not device names. |
| **What about height/orientation breakpoints?** | The same idea: compute a `compactHeight` or `layoutMode` property from `width`/`height` and bind visibility/rows/columns to it. |
| **Do I need `State`/`Transition` for responsive layouts?** | Not required; computed readonly properties + bindings are simpler and work everywhere. Use states if you also animate the change. |
| **Where should `minimumWidth`/`minimumHeight` come from?** | The smallest layout you support (e.g. compact single-column with all fixed elements fitting). |
| **Why did my `Repeater` tile ignore `fillWidth`?** | The parent must be a layout (`GridLayout`/`RowLayout`/`ColumnLayout`) and the delegate must be a direct child; `Repeater` inserts its items as children of that layout. |


---

**Previous:** [04 — Fixed vs Flexible Sizing](../04.Fixed_vs_Flexible/README.md)  
**Next:** [06 — Reusable Auto-Sizing Components](../06.Reusable_AutoSizing/README.md)
