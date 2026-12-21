# 04 — Fixed vs Flexible Sizing

> **Goal:** decide for every element whether it follows the parent (flexible) or keeps its own size (fixed) — and cap content width so wide windows stay readable.

**The one-sentence version:**

> Make an element flexible only when it should absorb extra space (`Layout.fillWidth` / `Layout.fillHeight` or opposite anchors); everything else declares an implicit or preferred size with `maximumWidth`/`maximumHeight` and keeps `fillWidth`/`fillHeight` false, so it never stretches.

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

Resizable UIs are not "everything stretches". Every element needs a deliberate choice on each axis:

| Choice | Meaning | How to express it |
|---|---|---|
| **Flexible** | Uses the extra space the parent gives it | `Layout.fillWidth: true` / `Layout.fillHeight: true` (in a layout), or two opposite anchors (`left`+`right`, `top`+`bottom`, `fill`) |
| **Fixed** | Keeps its own size no matter how big the window is | `Layout.fillWidth: false` + `Layout.preferredWidth`/`Layout.maximumWidth` (or `implicitWidth`), or one anchor / `centerIn` + explicit `width`/`height` |
| **Capped** | Grows up to a limit, then stops | `Layout.fillWidth: true` + `Layout.maximumWidth: 560`, or a width binding `Math.min(parent.width, 560)` + `anchors.horizontalCenter` |

The example mixes all three in one screen:

- **Flexible** — header title (`fillWidth` + `elide`), the main profile card (`fillWidth` + `fillHeight`), the paragraph text (`fillWidth` + `wrapMode`), and form fields (`fillWidth`).
- **Fixed** — the `v1.0 · fixed` badge (84 × 30), the Reset and Follow buttons (92 / 96 px wide), the three 110 × 66 tiles, and the 60 × 60 avatar.
- **Capped** — the profile form column: it follows the card width up to 560 px, then stays centered in the extra space instead of stretching forever.

```qml
// Fixed: preferred size + maximum size + no fill
Rectangle {
    Layout.fillWidth: false
    Layout.preferredWidth: 84
    Layout.maximumWidth: 84
    Layout.preferredHeight: 30
    Layout.maximumHeight: 30
}

// Flexible: fills remaining space
ColumnLayout {
    Layout.fillWidth: true
    Layout.fillHeight: true
}

// Capped: centered, min(parent width, 560)
ColumnLayout {
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    width: Math.min(parent.width, 560)
}
```

### Why a fixed item needs `maximum` too

`Layout.preferredWidth` is only the *starting* size the layout prefers. If something else can push the item larger (another binding, or `Layout.fillWidth: true` which defaults or gets inherited in a mistaken edit), it can still grow. Pairing `Layout.preferredWidth: X` with `Layout.maximumWidth: X` and `Layout.fillWidth: false` makes the intent airtight. A fixed `width` works too outside layouts, but inside layouts the layout owns geometry — use `Layout.*`.

### Text is its own sizing problem

A `Label`'s implicit width is its full single-line text width. In a narrow window that can force the layout's minimum width larger than the screen:

- **Single-line labels** (titles, table cells, footers): `Layout.fillWidth: true` + `elide: Text.ElideRight` (or `Text.ElideMiddle` for paths) so they shrink with `…`.
- **Paragraphs**: `Layout.fillWidth: true` + `wrapMode: Text.WordWrap` so they grow taller as they get narrower.
- Do **not** put an unwrapped long `Label` inside a `RowLayout` next to a fixed button — it will push the button out of the window.

**When to use this pattern:** every screen. Decide fixed vs flexible per element, default to flexible for the main content area, and cap long-text columns on wide windows.

---

## 2. Key properties and API

### Layout fixed-size recipe

| Property | Value for fixed | Value for flexible | Value for capped |
|---|---|---|---|
| `Layout.fillWidth` | `false` | `true` | `true` |
| `Layout.fillHeight` | `false` | `true` | `false` (usually) |
| `Layout.preferredWidth` / `Height` | desired size | natural size | natural size |
| `Layout.minimumWidth` / `Height` | same as preferred (optional) | smallest usable | smallest usable |
| `Layout.maximumWidth` / `Height` | same as preferred | unlimited (default) | cap (e.g. `560`) |

### Anchors equivalent (outside layouts)

| Intent | Anchors / properties |
|---|---|
| Fixed size, pinned to top-left | no anchors, or one edge; `width`/`height` explicit |
| Fixed size, centered | `anchors.centerIn: parent`; `width`/`height` explicit |
| Flexible width, fixed height | `anchors.left` + `anchors.right`; `height` explicit |
| Flexible height, fixed width | `anchors.top` + `anchors.bottom`; `width` explicit |
| Both flexible | `anchors.fill: parent` |
| Capped & centered | `anchors.horizontalCenter: parent.horizontalCenter` + `width: Math.min(parent.width, maxWidth)` |

### Text sizing properties

| Property | Use it for | Effect |
|---|---|---|
| `elide: Text.ElideRight` | Single-line labels in flexible rows | Adds `…` at the end when width is too small; the label no longer forces a large minimum width |
| `wrapMode: Text.WordWrap` | Paragraphs | Wraps onto multiple lines and grows taller when narrow |
| `maximumLineCount` | Limiting wrapped text | Combined with `elide: Text.ElideRight`, keeps a paragraph to N lines |
| `Layout.fillWidth: true` | Any text that should follow the parent width | Required for elide/wrap to receive the constrained width |
| `font.pixelSize` bound to a breakpoint | Headings on small windows | Slightly smaller titles on compact layouts |

---

## 3. Signals, methods and handlers

Geometry properties are reactive — bindings and layouts react to size changes automatically. You rarely connect a handler; use signals for side effects:

| Signal / handler | When it fires |
|---|---|
| `widthChanged()` / `heightChanged()` | A flexible item's size changed after the window/layout changed |
| `Layout.maximumWidthChanged` etc. | Layout constraints changed |
| `CheckBox.toggled()` / `Button.onClicked` | User changes a constraint (e.g. toggling a mode) |
| `Label.onElidedChanged` | Text became elided or un-elided; useful to show a tooltip for truncated text |

The example uses **no** sizing signal handlers: the form's width follows the card via `Math.min(parent.width, 560)`, and labels elide/wrap automatically.

---

## 4. How the example is built

The example is a profile-style page that deliberately mixes fixed, flexible and capped elements:

```text
Window (id: root, 1000 × 760, min 560 × 640)
└── ColumnLayout (anchors.fill, margins: 20)
    ├── Header RowLayout
    │   ├── title Label (fillWidth, elide)
    │   ├── badge Rectangle — fixed 84 × 30
    │   └── Reset Button — fixed width 92
    ├── Fixed tiles RowLayout
    │   ├── tile 110 × 66 × 3 (fixed, maximumWidth/Height set)
    │   ├── spacer Item (fillWidth)  ← absorbs leftover width
    │   └── "extra space →" Label (fixed content size)
    ├── profileCard Rectangle (fillWidth + fillHeight — flexible main card)
    │   └── ColumnLayout (anchors.fill, margins: 16)
    │       ├── Profile RowLayout
    │       │   ├── avatar Rectangle — fixed 60 × 60
    │       │   ├── text ColumnLayout (fillWidth)
    │       │   │   ├── name Label (fillWidth, elide)
    │       │   │   └── bio Label (fillWidth, wrapMode: WordWrap)
    │       │   └── Follow Button — fixed width 96, aligned top
    │       ├── divider Rectangle (fillWidth, height 1)
    │       ├── form host Item (fillWidth + fillHeight)
    │       │   └── formColumn ColumnLayout
    │       │         anchors.top/bottom, horizontalCenter, width = min(parent.width, 560)
    │       │         ├── heading (fillWidth, elide)
    │       │         ├── name/email labels + TextFields (fillWidth)
    │       │         ├── actions RowLayout: Public profile CheckBox + spacer + Cancel/Save buttons
    │       │         └── live size read-out
    │       └── (form pushes content using Item { fillHeight })
    └── Footer rule-of-thumb Label (fillWidth, wrapMode)
```

What to watch when you resize:

1. **Wide window (1000 px)** — the profile card fills almost the whole window; the form column stops at 560 px and stays centered; tiles, avatar, badge and buttons keep their exact sizes; the spacer after the tiles takes all extra width.
2. **Narrow window (560 px)** — the form shrinks with the card (`min(560, card width)`), text fields narrow, the bio wraps to more lines, the title and form heading elide, while fixed items remain fixed.

The read-out shows `card: … · form: … (max 560) · avatar: 60 fixed · button: 96 fixed` so you can confirm each rule numerically.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 04.Fixed_vs_Flexible / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — deliberately mixing fixed-size items and flexible items.
// Goal  : decide for every element whether it follows the parent or stays fixed:
//           • fixed-size: tiles, avatar, version badge, action button
//             (implicit size / preferred size + maximum size, fillWidth: false)
//           • flexible: header title, bio, form fields, main card
//             (Layout.fillWidth / Layout.fillHeight / anchors)
//           • capped width: a form column that fills up to 560 px, then stays
//             centered in the remaining space — readable on very wide windows
//           • text that shrinks well: elide for single-line titles, wrapMode
//             for paragraphs
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Button, CheckBox, Label, TextField.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* attached properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 1000
    height: 760
    visible: true
    minimumWidth: 560
    minimumHeight: 640
    title: qsTr("11.04 — Fixed vs Flexible Sizing")
    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        // --------------------------------------------------------------------
        // HEADER — title is flexible (elides), badge and button are fixed size.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: "Fixed vs flexible — each element chooses one"
                color: "white"
                font.pixelSize: 22
                font.bold: true
                elide: Text.ElideRight
            }

            // Fixed-size version badge: never stretches, keeps 84 × 30.
            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 84
                Layout.maximumWidth: 84
                Layout.preferredHeight: 30
                Layout.maximumHeight: 30
                radius: 15
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    anchors.centerIn: parent
                    text: "v1.0 · fixed"
                    color: "#9aa5ce"
                    font.pixelSize: 11
                }
            }

            // Fixed-width button: width stays 92 px; height is the control's
            // implicit height, which does not grow with the window.
            Button {
                Layout.fillWidth: false
                Layout.preferredWidth: 92
                Layout.maximumWidth: 92
                text: "Reset"
                onClicked: {
                    root.width = 1000
                    root.height = 760
                    nameField.text = ""
                    emailField.text = ""
                }
            }
        }

        // --------------------------------------------------------------------
        // FIXED TILES — three 110 × 66 tiles that keep their size; the spacer
        // takes all the remaining width so the tiles never stretch.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 110
                Layout.maximumWidth: 110
                Layout.preferredHeight: 66
                Layout.maximumHeight: 66
                radius: 10
                color: "#1f2a44"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2

                    Label {
                        text: "Fixed tile"
                        color: "#9aa5ce"
                        font.pixelSize: 11
                    }

                    Label {
                        text: "110 × 66"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 110
                Layout.maximumWidth: 110
                Layout.preferredHeight: 66
                Layout.maximumHeight: 66
                radius: 10
                color: "#203a32"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2

                    Label {
                        text: "Fixed tile"
                        color: "#9aa5ce"
                        font.pixelSize: 11
                    }

                    Label {
                        text: "110 × 66"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: false
                Layout.fillHeight: false
                Layout.preferredWidth: 110
                Layout.maximumWidth: 110
                Layout.preferredHeight: 66
                Layout.maximumHeight: 66
                radius: 10
                color: "#3a2735"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 2

                    Label {
                        text: "Fixed tile"
                        color: "#9aa5ce"
                        font.pixelSize: 11
                    }

                    Label {
                        text: "110 × 66"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }

            // Spacer with fillWidth: true absorbs all leftover width.
            Item { Layout.fillWidth: true }

            Label {
                Layout.fillWidth: false
                text: "extra space →"
                color: "#7c86a8"
                font.pixelSize: 12
            }
        }

        // --------------------------------------------------------------------
        // MAIN CARD — flexible in both directions (fills the rest of the window).
        // --------------------------------------------------------------------
        Rectangle {
            id: profileCard

            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // ------------------------------------------------------------
                // PROFILE ROW — fixed avatar, flexible text, fixed button.
                // ------------------------------------------------------------
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    // Fixed 60 × 60 avatar circle.
                    Rectangle {
                        Layout.fillWidth: false
                        Layout.fillHeight: false
                        Layout.preferredWidth: 60
                        Layout.maximumWidth: 60
                        Layout.preferredHeight: 60
                        Layout.maximumHeight: 60
                        radius: 30
                        color: "#2d2a4a"
                        border.color: "#b79cff"

                        Label {
                            anchors.centerIn: parent
                            text: "AC"
                            color: "#b79cff"
                            font.pixelSize: 18
                            font.bold: true
                        }
                    }

                    // Flexible text column: takes all width left by avatar and button.
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        Label {
                            Layout.fillWidth: true
                            text: "Alex Carter — Product Designer"
                            color: "white"
                            font.pixelSize: 17
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "This paragraph wraps to whatever width is left between the fixed avatar and the fixed Follow button. Drag the window narrower and watch the text reflow instead of pushing the button off-screen."
                            color: "#9aa5ce"
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                    }

                    // Fixed-width action button, top-aligned with the avatar.
                    Button {
                        Layout.fillWidth: false
                        Layout.preferredWidth: 96
                        Layout.maximumWidth: 96
                        Layout.alignment: Qt.AlignTop
                        text: "Follow"
                    }
                }

                // Divider fills the card width.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // CAPPED FORM — fills the card up to 560 px, then centers
                // itself in the remaining space instead of stretching forever.
                // ------------------------------------------------------------
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ColumnLayout {
                        id: formColumn

                        // Anchored top/bottom + explicit centered width capped
                        // at 560 px. Math.min keeps it inside narrow windows.
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, 560)
                        spacing: 10

                        Label {
                            Layout.fillWidth: true
                            text: "Profile form — centered, width capped at 560 px"
                            color: "white"
                            font.pixelSize: 15
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "Display name"
                            color: "#9aa5ce"
                            font.pixelSize: 12
                        }

                        TextField {
                            id: nameField
                            Layout.fillWidth: true
                            placeholderText: "Type a name…"
                            color: "white"
                            placeholderTextColor: "#7c86a8"
                            background: Rectangle {
                                color: "#202433"
                                radius: 8
                                border.color: nameField.activeFocus ? "#7aa2f7" : "#2f3547"
                                border.width: 1
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "Email address"
                            color: "#9aa5ce"
                            font.pixelSize: 12
                        }

                        TextField {
                            id: emailField
                            Layout.fillWidth: true
                            placeholderText: "name@example.com"
                            color: "white"
                            placeholderTextColor: "#7c86a8"
                            background: Rectangle {
                                color: "#202433"
                                radius: 8
                                border.color: emailField.activeFocus ? "#7aa2f7" : "#2f3547"
                                border.width: 1
                            }
                        }

                        // Bottom action row: flexible checkbox + fixed buttons.
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            CheckBox {
                                text: "Public profile"
                                checked: true
                                palette.windowText: "white"
                                palette.text: "white"
                            }

                            Item { Layout.fillWidth: true }

                            Button {
                                Layout.fillWidth: false
                                text: "Cancel"
                                onClicked: {
                                    nameField.text = ""
                                    emailField.text = ""
                                }
                            }

                            Button {
                                Layout.fillWidth: false
                                text: "Save"
                                highlighted: true
                            }
                        }

                        // Live sizes: card fills the window, form is capped at 560.
                        Label {
                            Layout.fillWidth: true
                            text: "card: " + Math.round(profileCard.width) + " × "
                                  + Math.round(profileCard.height)
                                  + "  ·  form: " + Math.round(formColumn.width)
                                  + " (max 560)  ·  avatar: 60 fixed  ·  button: 96 fixed"
                            color: "#7aa2f7"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }

                        Item { Layout.fillHeight: true }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — the rule of thumb.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Rule: make an item flexible only when it should use the extra space; everything else should declare its fixed implicit / preferred size and keep fillWidth/fillHeight false."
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
| `ColumnLayout { anchors.fill: parent; anchors.margins: 20 }` | Root layout fills the window and gives all children the available space |
| Header title `Label { Layout.fillWidth: true; elide: Text.ElideRight }` | Flexible width; shrinks with `…` rather than pushing the badge off-screen |
| Badge `Rectangle { Layout.fillWidth: false; preferredWidth: 84; maximumWidth: 84; preferredHeight: 30; maximumHeight: 30 }` | Fixed 84 × 30 — both preferred and maximum set, no fill |
| Reset `Button { Layout.fillWidth: false; Layout.preferredWidth: 92; Layout.maximumWidth: 92 }` | Fixed-width button; height stays its natural implicit height |
| Tiles ×3 with fixed preferred + maximum sizes | Fixed 110 × 66 tiles — never stretch |
| `Item { Layout.fillWidth: true }` after the tiles | Spacer that absorbs all leftover width so tiles stay left-aligned |
| `profileCard { Layout.fillWidth: true; Layout.fillHeight: true }` | Flexible main card: takes all remaining width and height of the window |
| Avatar `Rectangle { preferredWidth: 60; maximumWidth: 60; preferredHeight: 60; maximumHeight: 60; radius: 30 }` | Fixed 60 × 60 circle |
| Text column `ColumnLayout { Layout.fillWidth: true }` | Flexible: takes the width left by the avatar and the Follow button |
| Name `Label { fillWidth; elide: Text.ElideRight }` | Single-line text that shrinks gracefully |
| Bio `Label { fillWidth; wrapMode: Text.WordWrap }` | Paragraph text that wraps to whatever width is left |
| Follow `Button { fillWidth: false; preferredWidth: 96; maximumWidth: 96; Layout.alignment: Qt.AlignTop }` | Fixed-width button, top-aligned in the row |
| Divider `Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1 }` | Full-width one-pixel line, fixed height |
| Form host `Item { Layout.fillWidth: true; Layout.fillHeight: true }` | Flexible host that fills the rest of the card |
| `formColumn`: `anchors.top/bottom`, `horizontalCenter`, `width: Math.min(parent.width, 560)` | Capped width: follows card width up to 560 px, then centered; anchors vertically to the host |
| TextFields `{ Layout.fillWidth: true }` | Fields follow the form width; custom focus border via `nameField.activeFocus` binding |
| Actions `RowLayout`: CheckBox + spacer + Cancel + Save | Checkbox content-sized; spacer pushes buttons right; buttons keep their implicit width (`fillWidth` default false) |
| `Text { ... Math.round(formColumn.width) ... }` read-out | Live proof that the form caps at 560 on wide windows and shrinks when narrow |
| Footer `Label { fillWidth; wrapMode: Text.WordWrap }` | Wraps across the bottom at any width |


---

## 7. Common mistakes

- ❌ **Forgetting `Layout.maximumWidth`/`maximumHeight` on fixed layout items.** `preferredWidth` alone is only a preference; pair it with `maximum` (and `fillWidth: false`) for a guaranteed fixed size.
- ❌ **Setting `width`/`height` on a layout child and expecting a fixed size.** The layout overrides `width`/`height`; use `Layout.preferredWidth`/`preferredHeight` + `Layout.maximumWidth`/`maximumHeight`.
- ❌ **Making everything `fillWidth: true`.** Then buttons and badges stretch to huge widths. Decide per element; default to fixed for controls and icons, flexible for the main content container.
- ❌ **Leaving a long single-line `Label` unwrapped/un-elided next to a fixed item.** Its implicit width becomes the layout's minimum width and pushes fixed siblings out of the window. Add `fillWidth` + `elide` (or `wrapMode`).
- ❌ **Giving a fixed-size element an unbounded `Layout.minimumWidth` larger than the window's minimum width.** This forces the window to stay wider than you intended; use sensible minimums or let text elide/wrap.
- ❌ **Putting a flexible spacer in the wrong place.** Use `Item { Layout.fillWidth: true }` after the fixed group to push remaining items right, or before to pull them left.
- ❌ **Expecting a capped column to shrink below its minimum.** `width: Math.min(parent.width, 560)` shrinks with the parent, but its children (e.g. buttons in a row) can still impose a minimum — test at the smallest window size.
- ❌ **Mixing anchors with layout properties on a child of a layout.** The form host is an `Item` (a layout child sized by the outer `ColumnLayout`), and the `formColumn` inside it uses anchors — anchors are on the inner item, which is fine.
- ❌ **Forgetting `fillHeight` on the card that should fill remaining height.** Without it the card collapses to content height and the window has empty space below.
- ❌ **Using `opacity: 0` or off-screen positioning to hide a fixed item.** Hidden items still occupy layout space unless `visible: false` (layouts ignore invisible children).
- ❌ **Hard-coding pixel sizes for responsive text.** Use `elide`/`wrapMode` and font sizes that fit the smallest supported window width.

---

## 8. Exercise

1. Change the Follow button to `Layout.fillWidth: true; Layout.maximumWidth: 240; Layout.fillHeight: false` and see how it behaves at 560 px and 1000 px. Why did it stay left/right of the text column?
2. Make the three fixed tiles wrap into a `Flow` instead of a `RowLayout` so they move onto a second line when the window is very narrow (hint: topic 05 and 06 use `Flow`).
3. Add a fourth tile whose width is `Layout.preferredWidth: 160` **without** `Layout.maximumWidth` and `Layout.fillWidth: true` — compare with the fixed tiles. What is the difference?
4. Change `Math.min(parent.width, 560)` to `Math.min(parent.width, root.width < 700 ? 360 : 560)` and confirm the form caps earlier on narrow setups.
5. Add `maximumLineCount: 3` + `elide: Text.ElideRight` to the bio label and confirm long text is truncated with `…` after three lines.
6. **Stretch:** replace the form's `TextFields` with a two-column `GridLayout` (labels + fields) that switches to one column below 700 px — reuse the breakpoint idea from [05 — Responsive Breakpoints](../05.Responsive_Breakpoints/README.md).

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I make something fixed size inside a layout?** | `Layout.fillWidth: false` (default), `Layout.preferredWidth: X`, `Layout.maximumWidth: X`; same for height. Or set `implicitWidth`/`implicitHeight` if the component sizes itself. |
| **Why use both `preferred` and `maximum`?** | `preferred` is what the layout starts with; `maximum` guarantees it can't grow beyond X even if other constraints/bindings change. |
| **What's the difference between `implicitWidth` and `Layout.preferredWidth`?** | `implicitWidth` is the component's natural/content width (used by layouts as preferred). `Layout.preferredWidth` overrides the preferred width for this layout only. |
| **How do I make a full-width form that doesn't get too wide on desktop?** | Wrap it in a centered column with `width: Math.min(parent.width, 560)` (or `fillWidth: true` + `maximumWidth: 560` + centered alignment). |
| **Why does my button push off-screen when the window narrows?** | A sibling `Label` likely lacks `fillWidth: true` + `elide`/`wrapMode`, so its implicit width forces a wide minimum. |
| **Why doesn't `Layout.fillWidth: true` work on my foo?** | Check that its parent is a `RowLayout`/`ColumnLayout`/`GridLayout` and you imported `QtQuick.Layouts`. A plain `Item` parent ignores `Layout.*`. |
| **How do I push fixed items to opposite ends?** | Add `Item { Layout.fillWidth: true }` (or `fillHeight: true` in a column) between them as a spacer. |
| **Should a `CheckBox`/`Button` have `fillWidth`?** | Normally no — controls have sensible implicit sizes. Set `fillWidth: true` only when you want a full-width button (common on mobile). |
| **What happens to a `TextField` with `fillWidth: true`?** | It grows to the assigned width and stays one line; pair with a wrapping container and sensible maximum in very wide windows. |
| **Do fixed items still respond to parent resizing?** | Their size stays fixed; their position follows the layout/anchors (e.g. centered or pushed by spacers). |


---

**Previous:** [03 — Layouts: Fill and Stretch](../03.Layouts_Fill_and_Stretch/README.md)  
**Next:** [05 — Responsive Breakpoints](../05.Responsive_Breakpoints/README.md)
