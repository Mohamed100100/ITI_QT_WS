# 03 — Layouts: Fill and Stretch

> **Goal:** build resizable app shells with RowLayout / ColumnLayout, using Layout.fillWidth/Height, preferred sizes and stretch factors to decide what grows.

**The one-sentence version:**

> In `QtQuick.Layouts`, `Layout.fillWidth` / `Layout.fillHeight` make an item grow into available space, `Layout.preferredWidth` / `preferredHeight` give its natural (or fixed) size, and `Layout.horizontalStretchFactor` / `verticalStretchFactor` decide how extra space is shared between flexible siblings.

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

Qt Quick **Layouts** (`import QtQuick.Layouts`) are the resize-aware way to arrange multiple siblings. The three core types are:

- `RowLayout` — arranges children horizontally, shares width, aligns to tallest/available height
- `ColumnLayout` — arranges children vertically, shares height, fills width
- `GridLayout` — arranges children in rows and columns with `columns`/`rows`, spans and spacing

Unlike positioners (`Row`, `Column`, `Grid`), layouts:

- give children the **available** width/height (via anchors/fill on the layout itself)
- respect **minimum / preferred / maximum** sizes
- can **stretch** selected children while keeping others fixed
- reflow when children are shown/hidden or the window resizes

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    width: 900; height: 600; visible: true

    ColumnLayout {
        anchors.fill: parent          // the layout fills the window content area
        spacing: 10

        Rectangle {                   // fixed-height header, full width
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            color: "#202433"
        }

        RowLayout {                   // middle row fills remaining height
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            Rectangle {               // fixed-width sidebar
                Layout.fillWidth: false
                Layout.preferredWidth: 200
                Layout.fillHeight: true
                color: "#1f2a44"
            }

            Rectangle {               // flexible content
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#1c1f2b"
            }
        }
    }
}
```

### How the layout algorithm thinks

For each layout direction, Qt Quick Layouts works with three sizes per child:

| | Default | Set with |
|---|---|---|
| **Minimum** | 0 (or implicit) | `Layout.minimumWidth` / `minimumHeight` |
| **Preferred** | implicit size (`implicitWidth`/`implicitHeight`, often 0 for a plain `Rectangle`) | `Layout.preferredWidth` / `preferredHeight`, or set implicit size |
| **Maximum** | `Number.POSITIVE_INFINITY` | `Layout.maximumWidth` / `maximumHeight` |

Then:

1. Each child gets at least its minimum size and at most its maximum.
2. Children with `Layout.fillWidth: false` (and no height fill in a Column) stay at their **preferred** size (clamped to available space).
3. Remaining space goes to children with `Layout.fillWidth: true` (or `fillHeight: true`), up to their maximum.
4. If several children share the extra space, `Layout.horizontalStretchFactor` (default 1? see note) weights the distribution: a factor of 2 gets twice as much extra space as a factor of 1.

> **Note:** `Layout.horizontalStretchFactor` / `Layout.verticalStretchFactor` are available in Qt 6.5+ (we use Qt 6.10). When you set stretch factors, set them explicitly on every flexible sibling so the ratio is unambiguous.

### One item = one sizing system

A child of a layout is sized by the layout. Use `Layout.*` attached properties on it — **not** `anchors`, and not `width`/`height` (which the layout overwrites). If you need anchors inside a layout child, put an `Item`/`Rectangle` as the layout child and anchor things inside it.

### `visible: false` frees space automatically

Layouts ignore invisible children (`visible: false`) when arranging and sizing. This is why toggling a sidebar or inspector in the example instantly gives its space to the content card — no manual width math. Note: `opacity: 0` still occupies space; use `visible: false` to remove it from the layout.

### Layouts vs anchors vs positioners (resize cheat-sheet)

| Tool | Resizes children with parent? | Best for |
|---|---|---|
| `Row` / `Column` / `Grid` / `Flow` (positioners) | No (they position at implicit/fixed sizes) | Fixed-size chips, toolbars, simple icon rows — or wrapping with `Flow` |
| Anchors | Yes, when opposite edges are anchored | A few edge relationships, overlays, pinned corners, full-fill backgrounds |
| `RowLayout` / `ColumnLayout` / `GridLayout` | **Yes**, with fill/min/preferred/max/stretch | App shells, forms, dashboards, panels that share available space |

---

## 2. Key properties and API

### Layout attached properties (set on layout **children**)

| Property | Type | Default | What it does |
|---|---|---|---|
| `Layout.fillWidth` | `bool` | `false` | Allow the child to grow horizontally into available space in a `RowLayout`/`GridLayout` |
| `Layout.fillHeight` | `bool` | `false` | Allow the child to grow vertically into available space in a `ColumnLayout`/`GridLayout` |
| `Layout.preferredWidth` / `preferredHeight` | `real` | `-1` (use implicit) | Natural width/height; for a fixed dimension, use this (or implicit) without `fill` |
| `Layout.minimumWidth` / `minimumHeight` | `real` | `0` (or implicit) | Smallest size the child may shrink to |
| `Layout.maximumWidth` / `maximumHeight` | `real` | `Infinity` | Largest size the child may grow to |
| `Layout.horizontalStretchFactor` | `int` | `0` (behaves like 1 if all 0) | Weight for distributing extra width between `fillWidth` siblings (Qt 6.5+) |
| `Layout.verticalStretchFactor` | `int` | `0` | Weight for distributing extra height between `fillHeight` siblings (Qt 6.5+) |
| `Layout.alignment` | flags | `0` (fill cell) | Position within the assigned cell when not filling, e.g. `Qt.AlignTop`, `Qt.AlignRight`, `Qt.AlignVCenter`, `Qt.AlignHCenter` |
| `Layout.margins` | `real` | `0` | Space around the child inside its cell (plus `leftMargin`/`rightMargin`/`topMargin`/`bottomMargin`) |
| `Layout.rowSpan` / `columnSpan` | `int` | `1` | Span multiple rows/columns in a `GridLayout` |
| `Layout.preferredWidth` as max? | — | — | To make an item truly fixed, pair `Layout.preferredWidth: X` with `Layout.maximumWidth: X` (and `fillWidth: false`); or give it `implicitWidth: X` |

### Layout container properties

| Layout | Properties |
|---|---|
| `RowLayout` | `spacing`, `layoutDirection`; fills its own size via anchors or `Layout.*` when nested |
| `ColumnLayout` | `spacing` |
| `GridLayout` | `columns`, `rows`, `rowSpacing`, `columnSpacing`, `flow` |
| All layouts | Attached `Layout.*` properties on the layout itself work when the layout is inside another layout (e.g. a nested `ColumnLayout` with `Layout.fillWidth: true`) |

### Fixed vs flexible in layouts

| You want… | Set on the child |
|---|---|
| Full-width header with fixed height | `Layout.fillWidth: true`, `Layout.preferredHeight: 62` (no `fillHeight`) |
| Fixed-width sidebar, full height | `Layout.fillWidth: false`, `Layout.preferredWidth: 200`, `Layout.minimumWidth: 150`, `Layout.fillHeight: true` |
| Flexible content card | `Layout.fillWidth: true`, `Layout.fillHeight: true`, `Layout.minimumWidth: 260` |
| Two flexible panels sharing width | both `Layout.fillWidth: true`; set `Layout.horizontalStretchFactor` (e.g. 2 and 1) |
| Fixed-size button in a row | `Layout.fillWidth: false` (or just omit `fillWidth`); the button's implicit size is its preferred size |
| Spacer that pushes items apart | `Item { Layout.fillWidth: true }` (or `Layout.fillHeight: true` in a column) |
| Capped-width column | `Layout.fillWidth: true`, `Layout.maximumWidth: 560`, centered/aligned |

---

## 3. Signals, methods and handlers

Layouts are reactive: there are almost no layout-specific signals to connect. The layout recalculates automatically when:

- the layout or window is resized
- a child's `visible`, `implicitWidth`, `Layout.preferredWidth`, `Layout.fillWidth`, `Layout.maximumWidth`, etc. changes
- children are added or removed

Useful signals you may observe on children or the layout:

| Signal / handler | When it fires |
|---|---|
| `widthChanged()` / `heightChanged()` on a layout or child | Its computed geometry changed after a relayout |
| `visibleChanged()` on a child | Toggling visibility removes/adds it to layout space |
| `CheckBox.toggled()` / `onClicked` in the example | Drives the `visible`/stretch properties that make the layout reflow |
| `Component.onCompleted` | Layout first computes sizes after components complete; don't read final geometry earlier than needed |

Avoid writing manual relayout code in `onWidthChanged` — just change the declarative inputs (`visible`, `Layout.fillWidth`, `Layout.horizontalStretchFactor`) and let the layout respond.

---

## 4. How the example is built

The example is a classic app shell demonstrating every major layout knob at once:

```text
Window (id: root, 1120 × 780, min 760 × 560)
└── ColumnLayout (anchors.fill, margins: 18, spacing: 12)
    ├── Header Rectangle (fillWidth, preferredHeight: 62)
    │     └── RowLayout: title Label (fillWidth, elide) + "Window: W × H" Label
    ├── Controls RowLayout
    │     ├── CheckBox "Sidebar"               → sidebar.visible
    │     ├── CheckBox "Inspector"             → inspector.visible
    │     ├── CheckBox "Left panel ×2 stretch" → leftPanel horizontalStretchFactor
    │     └── spacer + hint Label
    ├── Middle RowLayout (fillWidth, fillHeight)
    │     ├── Sidebar Rectangle (fillWidth: false, preferredWidth: 200,
    │     │         min: 150, max: 200, fillHeight: true)
    │     │     └── ColumnLayout: title, attached-property notes, live size
    │     ├── Content Rectangle (fillWidth: true, fillHeight: true, minWidth: 260)
    │     │     └── ColumnLayout (anchors.fill, margins: 14)
    │     │         ├── title Label + live-size Label
    │     │         ├── RowLayout (fillWidth, fillHeight)
    │     │         │     ├── Left panel  (fillWidth/Height, stretch 2 or 1, minWidth 120)
    │     │         │     └── Right panel (fillWidth/Height, stretch 1, minWidth 120)
    │     │         └── Bottom banner Rectangle (fillWidth, preferredHeight: 38)
    │     └── Inspector Rectangle (fillWidth: false, preferredWidth: 220,
    │               min: 160, max: 220, fillHeight: true)
    └── Footer Label: live read-out of content/left/right/sidebar/inspector sizes
```

Things to try while running it:

1. **Drag the window narrower/wider** — the header and footer track width; the middle row gets the remaining height; the sidebar and inspector keep their fixed widths while the content card absorbs the difference.
2. **Uncheck "Sidebar"** — `visible: false` removes the sidebar from the `RowLayout`; the content card immediately widens by 200 px + gap.
3. **Uncheck "Inspector"** — same effect on the right side; the two flexible panels share the extra width.
4. **Uncheck "Left panel ×2 stretch"** — both panels have stretch factor 1; the left panel shrinks from its larger share to equal with the right panel.
5. **Look at the bottom banner** — its width follows the content card (`fillWidth: true`) but its height stays 38 px (`preferredHeight: 38`, no `fillHeight`).

The nested `ColumnLayout` inside the content card shows that layouts compose: outer layouts size the card, the inner layout arranges the card's children.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 03.Layouts_Fill_and_Stretch
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — RowLayout / ColumnLayout with fill, preferred sizes and
//         stretch factors.
// Goal  : build a classic "app shell" that reflows as the window resizes:
//           • root ColumnLayout fills the window
//           • header card: Layout.fillWidth (full width), fixed preferredHeight
//           • middle RowLayout: Layout.fillHeight (fills remaining height)
//             ├─ sidebar:  Layout.preferredWidth: 200, fillWidth: false
//             ├─ content:  Layout.fillWidth: true, fillHeight: true
//             │    ├─ left/right panels: fillWidth + horizontalStretchFactor
//             │    └─ bottom banner: fixed preferredHeight
//             └─ inspector: Layout.preferredWidth: 220, fillWidth: false
//           • hiding a panel (visible: false) removes it from the layout, so
//             its neighbours automatically get the freed space
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: CheckBox, Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* attached properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 1120
    height: 780
    visible: true
    minimumWidth: 760
    minimumHeight: 560
    title: qsTr("11.03 — Layouts: Fill and Stretch")
    color: "#12141c"

    // The root layout fills the window automatically (no manual resize code).
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        // --------------------------------------------------------------------
        // HEADER — full width, fixed height.
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 62
            radius: 12
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                Label {
                    Layout.fillWidth: true
                    text: "Layouts — fill, preferred size and stretch"
                    color: "white"
                    font.pixelSize: 20
                    font.bold: true
                    elide: Text.ElideRight
                }

                Label {
                    text: "Window: " + root.width + " × " + root.height
                    color: "#7aa2f7"
                    font.pixelSize: 13
                    font.bold: true
                }
            }
        }

        // --------------------------------------------------------------------
        // CONTROLS — toggle panels and stretch without changing layout code.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            CheckBox {
                id: showSidebar
                text: "Sidebar"
                checked: true
            }

            CheckBox {
                id: showInspector
                text: "Inspector"
                checked: true
            }

            CheckBox {
                id: stretch2x
                text: "Left panel ×2 stretch"
                checked: true
            }

            Item { Layout.fillWidth: true }

            Label {
                visible: root.width >= 900
                text: "Hide a panel — the remaining items take its space."
                color: "#7c86a8"
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }

        // --------------------------------------------------------------------
        // MIDDLE ROW — takes all height left by the header and footer.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // ================================================================
            // SIDEBAR — fixed preferred width, fills the row height.
            // ================================================================
            Rectangle {
                id: sidebar
                visible: showSidebar.checked

                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.preferredWidth: 200
                Layout.minimumWidth: 150
                Layout.maximumWidth: 200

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
                        text: "Layout.preferredWidth: 200\nLayout.fillWidth: false\nLayout.fillHeight: true"
                        color: "#7aa2f7"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Actual: " + Math.round(sidebar.width) + " × "
                              + Math.round(sidebar.height)
                        color: "#5fd39a"
                        font.pixelSize: 13
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Width is fixed; height follows the row. Uncheck 'Sidebar' above: the content card expands into the freed space."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // ================================================================
            // CONTENT — flexible in both directions; contains its own layout.
            // ================================================================
            Rectangle {
                id: contentCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 260

                radius: 12
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        text: "Content — Layout.fillWidth: true · Layout.fillHeight: true"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Actual size: " + Math.round(contentCard.width) + " × "
                              + Math.round(contentCard.height)
                              + " — it takes every pixel left by the fixed sidebar, the inspector and the bottom banner."
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    // Two flexible panels sharing the content width by stretch factor.
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 12

                        Rectangle {
                            id: leftPanel

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumWidth: 120
                            Layout.horizontalStretchFactor: stretch2x.checked ? 2 : 1

                            radius: 10
                            color: "#203a32"
                            border.color: "#5fd39a"
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                Label {
                                    text: "Left panel"
                                    color: "white"
                                    font.pixelSize: 15
                                    font.bold: true
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "Layout.fillWidth: true\nLayout.fillHeight: true\nstretch factor: "
                                          + (stretch2x.checked ? "2" : "1")
                                    color: "#5fd39a"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "width: " + Math.round(leftPanel.width)
                                          + " · height: " + Math.round(leftPanel.height)
                                    color: "#c0caf5"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }

                        Rectangle {
                            id: rightPanel

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumWidth: 120
                            Layout.horizontalStretchFactor: 1

                            radius: 10
                            color: "#2d2a4a"
                            border.color: "#b79cff"
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                Label {
                                    text: "Right panel"
                                    color: "white"
                                    font.pixelSize: 15
                                    font.bold: true
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "Layout.fillWidth: true\nLayout.fillHeight: true\nstretch factor: 1"
                                    color: "#b79cff"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "width: " + Math.round(rightPanel.width)
                                          + " · height: " + Math.round(rightPanel.height)
                                    color: "#c0caf5"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }
                    }

                    // Fixed-height banner inside the flexible card.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        radius: 8
                        color: "#202433"

                        Label {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: Text.AlignVCenter
                            text: "Bottom banner — Layout.fillWidth: true + Layout.preferredHeight: 38 (height stays fixed)"
                            color: "#c0caf5"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // ================================================================
            // INSPECTOR — fixed preferred width, fills the row height.
            // ================================================================
            Rectangle {
                id: inspector
                visible: showInspector.checked

                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.preferredWidth: 220
                Layout.minimumWidth: 160
                Layout.maximumWidth: 220

                radius: 12
                color: "#3a2735"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    Label {
                        text: "Inspector"
                        color: "white"
                        font.pixelSize: 17
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Layout.preferredWidth: 220\nLayout.fillWidth: false\nLayout.fillHeight: true"
                        color: "#e79ac4"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Actual: " + Math.round(inspector.width) + " × "
                              + Math.round(inspector.height)
                        color: "#5fd39a"
                        font.pixelSize: 13
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "A fixed side panel: width stays 220 px while the window grows; height follows fillHeight."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — live read-out of the layout results.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "content: " + Math.round(contentCard.width) + " × "
                  + Math.round(contentCard.height)
                  + "  ·  left: " + Math.round(leftPanel.width)
                  + "  ·  right: " + Math.round(rightPanel.width)
                  + "  ·  sidebar: " + (sidebar.visible ? Math.round(sidebar.width) + " px" : "hidden")
                  + "  ·  inspector: " + (inspector.visible ? Math.round(inspector.width) + " px" : "hidden")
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
| `ColumnLayout { anchors.fill: parent; anchors.margins: 18 }` | Root layout fills the window content area; margins create outer padding |
| `Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 62 }` | Header: full width, fixed height |
| Header inner `RowLayout { anchors.fill: parent; anchors.leftMargin/rightMargin: 16 }` | Anchored **inside** the header (which is a layout child) — the layout sizes the header, anchors arrange inside it |
| Title `Label { Layout.fillWidth: true; elide: Text.ElideRight }` | Title takes remaining header width and elides when tight |
| `CheckBox { id: showSidebar; checked: true }` + `sidebar.visible: showSidebar.checked` | Toggling a panel's visibility makes the layout ignore it and reflow |
| `RowLayout { Layout.fillWidth: true; Layout.fillHeight: true }` | Middle row takes all remaining vertical space |
| Sidebar `Layout.fillWidth: false; Layout.preferredWidth: 200; Layout.minimumWidth: 150; Layout.maximumWidth: 200; Layout.fillHeight: true` | Fixed 200 px sidebar (between 150 and 200), height follows the row |
| Content card `Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumWidth: 260` | Flexible card in both directions; cannot shrink below its 260 px minimum width |
| Content inner `ColumnLayout { anchors.fill: parent; anchors.margins: 14 }` | Layout inside a layout child; anchors fill the card |
| Left panel `Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumWidth: 120; Layout.horizontalStretchFactor: stretch2x.checked ? 2 : 1` | Flexible panel whose share of the width depends on the checkbox |
| Right panel `Layout.fillWidth: true; Layout.fillHeight: true; Layout.minimumWidth: 120; Layout.horizontalStretchFactor: 1` | Second flexible panel with weight 1 |
| Bottom banner `Layout.fillWidth: true; Layout.preferredHeight: 38` | Full-width fixed-height element inside the flexible card |
| Inspector `Layout.fillWidth: false; Layout.preferredWidth: 220; Layout.minimumWidth: 160; Layout.maximumWidth: 220; Layout.fillHeight: true` | Fixed-width right panel, full height |
| `Item { Layout.fillWidth: true }` (controls row, header) | Spacer that absorbs free space, pushing the remaining labels/controls to the right |
| `Label { text: ... Math.round(contentCard.width) ... }` | Live read-outs prove the computed sizes update with resizing/toggles |

---

## 7. Common mistakes

- ❌ **Forgetting `import QtQuick.Layouts`.** `RowLayout`/`ColumnLayout`/`GridLayout` and `Layout.*` live in Qt Quick Layouts, not `QtQuick` or `QtQuick.Controls`.
- ❌ **Using `width`/`height` or `anchors` on a layout child.** The layout owns its child's geometry; use `Layout.preferredWidth`/`preferredHeight`/`fillWidth`/`fillHeight` instead. (Anchor *inside* a layout child, not on the layout child itself.)
- ❌ **Expecting `Layout.preferredWidth` alone to grow.** Without `Layout.fillWidth: true`, the item stays at its preferred width even if space is available.
- ❌ **Forgetting to fill the root layout.** A `ColumnLayout { anchors.fill: parent }` (or sized by a parent layout) is required; otherwise it has zero/auto size and won't follow the window.
- ❌ **Using positioners (`Row`/`Column`) when you want resizing.** Positioners place children at fixed/implicit sizes and do not distribute extra space like layouts do.
- ❌ **Using `opacity: 0` to hide a panel.** It still occupies layout space; use `visible: false` to remove it from the layout.
- ❌ **Setting `Layout.maximumWidth` smaller than `minimumWidth` (or preferred) and wondering why sizing breaks.** Keep `minimum <= preferred <= maximum`.
- ❌ **Using `Layout.horizontalStretchFactor` without `Layout.fillWidth: true`.** Stretch factors only distribute *extra* space among fill items; a non-filling item stays preferred-sized.
- ❌ **Expecting stretch factors to be pixel-exact ratios in every situation.** Preferred size, minimum sizes and rounding all interact; treat stretch as weights and check at several window sizes.
- ❌ **Deeply nesting layouts for simple things.** Each layout has a cost; flat layouts plus a few anchors are easier to reason about and faster. In big lists, use views (`ListView`) instead of hundreds of layout children.
- ❌ **Binding a child's `Layout.preferredWidth` to the parent layout's `width`.** It can create a binding loop/layout warning; use `fillWidth` + `maximumWidth` instead.
- ❌ **Forgetting `elide`/`wrapMode` on labels inside flexible cells.** Text can otherwise force larger implicit/minimum widths or overflow when the window shrinks.

---

## 8. Exercise

1. Add a `Slider` (range 150–260) that controls the sidebar's `Layout.preferredWidth` (and update the sidebar's `Layout.maximumWidth` to match so the fixed width changes smoothly). Watch the content card resize as you drag it.
2. Add a third flexible panel inside the content row with `Layout.fillWidth: true` and `Layout.horizontalStretchFactor: 1` — check how the space splits with 2:1:1.
3. Bind the content row to switch from horizontal panels to a vertical `ColumnLayout` when the window is narrow (hint: look at topic 05's breakpoints; you might use two `RowLayout`/`ColumnLayout` containers and toggle `visible`, or a `GridLayout` with dynamic `columns`).
4. Add a `Layout.maximumWidth: 520` to a centered form column inside the content card and check it stops growing once the window is wide.
5. Give the header a `Layout.minimumHeight` and test shrinking the window height — identify which child limits the usable minimum window height.
6. **Stretch:** rebuild the example shell using embedded `SplitView` (from QtQuick.Controls) for the sidebar/content/inspector so the user can drag the separators — compare with fixed `preferredWidth` panels.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What does `Layout.fillWidth: true` do?** | Allows the child to grow into available horizontal space (up to `Layout.maximumWidth`). Without it, the child stays at its preferred/implicit size. |
| **How do I make a fixed-width sidebar in a `RowLayout`?** | `Layout.fillWidth: false; Layout.preferredWidth: 200` (optionally `Layout.maximumWidth: 200` and a `Layout.minimumWidth`). |
| **How do I make a child fill the whole remaining window?** | `Layout.fillWidth: true; Layout.fillHeight: true` inside a layout that itself fills the window (`anchors.fill: parent`). |
| **What is the difference between `Layout.preferredWidth` and `width`?** | `width` is the item's actual geometry (overwritten by layouts); `Layout.preferredWidth` tells the layout the natural size it should start from. Set preferred/implicit, not width/height, inside layouts. |
| **How do two fill items split the space?** | By `Layout.horizontalStretchFactor` (default behaves as 1 if all unset). Factor 2 gets twice the extra space of factor 1. |
| **What is the default stretch factor?** | If none are set, extra space is shared according to the layout algorithm (effectively equal weights among fill items). Set factors explicitly when you need a specific ratio. |
| **Why did my hidden item still take space?** | `opacity: 0` doesn't remove it from layout; use `visible: false` (layouts ignore invisible children). |
| **Can I mix anchors and layouts on the same item?** | No — if the item is a layout child, size it with `Layout.*`; anchor its *children* instead. |
| **When should I use a positioner instead?** | For fixed/implicit-size children where you don't want resizing/distribution (e.g. chips in a toolbar), or `Flow` for wrapping content. |
| **Can layouts be nested?** | Yes — e.g. a `RowLayout` with `Layout.fillWidth: true; Layout.fillHeight: true` as a child of a `ColumnLayout`. Keep nesting shallow for readability/performance. |

---

**Previous:** [02 — Anchors and Parent Sizing](../02.Anchors_and_Parent_Sizing/README.md)  
**Next:** [04 — Fixed vs Flexible Sizing](../04.Fixed_vs_Flexible/README.md)
