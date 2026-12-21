# 03 — Text

> **Goal:** display strings in a Qt Quick UI and control their **color**, **font**, **alignment**, **wrapping**, **eliding**, and **rich-text** formatting.

**The one-sentence version:**

> `Text` is a read-only visual item that renders a string with a chosen font, color, and layout behaviour.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What `Text` is](#1-what-text-is)
2. [Example in this folder](#2-example-in-this-folder)
3. [Properties](#3-properties)
4. [The `font` grouped property](#4-the-font-grouped-property)
5. [Wrapping, eliding, and alignment](#5-wrapping-eliding-and-alignment)
6. [Rich text](#6-rich-text)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)

---

## 1. What `Text` is

- A visual `Item` that displays a **read-only** string (for editable input you need `TextInput` or `TextField`).
- It computes an **`implicitWidth` / `implicitHeight`** from its content and font, so it has a natural size when you don't set `width` / `height`.
- It is a pre-written C++ class (`QQuickText`) drawn through the scene graph, like `Rectangle`.
- Text color, size, and style are properties — styling is done with the grouped `font` property (see [11 — Grouped Properties](../11.GroupedProperties/README.md)).

---

## 2. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 05.QML_Basic_Elements / 03.Text / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Text — displaying read-only strings in QML.
// Goal  : demonstrate plain text, font styling (family / size / bold / italic /
//         underline), word wrapping, eliding, rich text, and alignment.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Column, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 700
    height: 460
    visible: true
    title: qsTr("05.03 — Text")

    // Column stacks the Text examples vertically, centered in the window.
    Column {
        anchors.centerIn: parent
        spacing: 20
        // Width of the column = window width minus 40 px on each side.
        // Several Text items below use this as their wrapping width.
        width: parent.width - 80

        // ------------------------------------------------------------------
        // 1. Plain text with a color and a pixel font size.
        //    Without width/height, Text sizes itself to the string (implicit).
        // ------------------------------------------------------------------
        Text {
            text: qsTr("Plain text")
            color: "#1a1a1a"
            font.pixelSize: 26
        }

        // ------------------------------------------------------------------
        // 2. Font styling with the BLOCK syntax of the grouped `font` property.
        //    family + pixelSize + bold + italic + underline.
        // ------------------------------------------------------------------
        Text {
            text: qsTr("Bold · italic · styled")
            color: "dodgerblue"
            font {
                family: "Sans Serif"
                pixelSize: 22
                bold: true
                italic: true
                underline: true
            }
        }

        // ------------------------------------------------------------------
        // 3. Word wrapping:
        //    wrapMode needs a bounded width, otherwise the text just grows.
        //    Column's width is used here (parent.width).
        // ------------------------------------------------------------------
        Text {
            width: parent.width
            text: qsTr("This long line wraps onto several lines because wrapMode is set to WordWrap and the width is limited.")
            wrapMode: Text.WordWrap
            color: "#444"
        }

        // ------------------------------------------------------------------
        // 4. Eliding:
        //    keeps a single line and adds "…" at the right when it overflows.
        //    Also requires an explicit width (260 px here).
        // ------------------------------------------------------------------
        Text {
            width: 260
            text: qsTr("This single long line is elided with an ellipsis instead of wrapping.")
            elide: Text.ElideRight
            color: "#444"
        }

        // ------------------------------------------------------------------
        // 5. Rich text:
        //    textFormat selects the parser. Text.RichText supports HTML tags
        //    such as <b>, <i>, and <font color="...">.
        // ------------------------------------------------------------------
        Text {
            width: parent.width
            text: "<b>Rich text</b> is enabled with <i>textFormat</i> and supports <font color='#c2185b'>HTML tags</font>."
            textFormat: Text.RichText
        }

        // ------------------------------------------------------------------
        // 6. Horizontal alignment inside the Text item.
        //    horizontalAlignment only matters when the item is wider than the
        //    text, so the width is bound to the Column's full width.
        // ------------------------------------------------------------------
        Text {
            width: parent.width
            text: qsTr("Centered horizontally")
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
```

### What each one shows

| Text item | Concept |
|---|---|
| 1 | Plain text with `color` and `font.pixelSize` |
| 2 | Font styling: family, size, bold, italic, underline (block syntax) |
| 3 | `wrapMode: Text.WordWrap` + a bounded `width` |
| 4 | `elide: Text.ElideRight` + a bounded `width` |
| 5 | `textFormat: Text.RichText` with HTML tags |
| 6 | `horizontalAlignment: Text.AlignHCenter` |

---

## 3. Properties

| Property | Type | Description |
|---|---|---|
| `text` | `string` | The string to display (usually wrapped in `qsTr()` for translation) |
| `color` | `color` | Text color |
| `font` | `font` | Grouped font value: `family`, `pointSize` / `pixelSize`, `bold`, `italic`, `underline`, `weight`, … |
| `horizontalAlignment` | enum | `Text.AlignLeft`, `Text.AlignRight`, `Text.AlignHCenter`, `Text.AlignJustify` |
| `verticalAlignment` | enum | `Text.AlignTop`, `Text.AlignVCenter`, `Text.AlignBottom` |
| `wrapMode` | enum | How text breaks when wider than `width` |
| `elide` | enum | How text is shortened when it doesn't fit: `Text.ElideLeft`, `Text.ElideRight`, `Text.ElideMiddle`, `Text.ElideNone` |
| `maximumLineCount` | `int` | Limits the number of displayed lines (pairs well with `elide`) |
| `textFormat` | enum | `Text.AutoText` (default), `Text.PlainText`, `Text.StyledText`, `Text.RichText`, `Text.MarkdownText` |
| `lineHeight` | `real` | Multiplier for line spacing |
| `opacity` | `real` | Fades the whole item (`0.0`–`1.0`) |

> Alignment only does something visible when the `Text` item is **wider/taller than its text** — set `width` (and/or `height`) when you align.

---

## 4. The `font` grouped property

`font` groups all typography settings. Three equivalent syntaxes:

```qml
// 1. Dot notation
Text {
    text: "Hello"
    font.family: "Helvetica"
    font.pointSize: 13
    font.bold: true
}

// 2. Block syntax
Text {
    text: "Hello"
    font {
        family: "Helvetica"
        pointSize: 13
        bold: true
    }
}

// 3. Inline
Text {
    text: "Hello"
    font.family: "Helvetica"; font.pointSize: 13; font.bold: true
}
```

| Sub-property | Description |
|---|---|
| `family` | Font family name, e.g. `"Helvetica"`, `"Sans Serif"` |
| `pointSize` | Size in **points** (device-independent, scaled by DPI) |
| `pixelSize` | Size in **pixels** (exact device pixels) |
| `bold` / `weight` | Bold flag or numeric weight |
| `italic` | Italic slant |
| `underline` | Underline |
| `capitalization` | `Font.MixedCase`, `Font.AllUppercase`, `Font.AllLowercase`, `Font.SmallCaps`, … |

> Use **either** `pointSize` **or** `pixelSize` for a given `Text`; setting both makes the last one win.

---

## 5. Wrapping, eliding, and alignment

```text
width: 260
┌─────────────────────────────────────┐
│ wrapMode: Text.WordWrap             │
│   "This long sentence wraps onto     │
│    the next line."                   │
│                                     │
│ elide: Text.ElideRight (1 line)      │
│   "This long sentence is elided…"   │
└─────────────────────────────────────┘
```

- **`wrapMode`**: `Text.NoWrap` (default), `Text.WordWrap` (break at word boundaries), `Text.WrapAnywhere`, `Text.Wrap`.
- **`elide`**: keeps one line and inserts `…` at the left, right, or middle — only works when `width` is set.
- **`maximumLineCount`**: with wrapping, cut the text after N lines; combine with `elide: Text.ElideRight`.
- **`horizontalAlignment` / `verticalAlignment`**: position the text inside the item's own `width` / `height`.

---

## 6. Rich text

By default `textFormat` is `Text.AutoText`, which auto-detects HTML-like tags. For predictable behaviour set it explicitly:

| `textFormat` | What it renders |
|---|---|
| `Text.PlainText` | Everything literally — tags shown as characters |
| `Text.StyledText` | A small HTML subset (`<b>`, `<i>`, `<font>`, `<br>`, …) |
| `Text.RichText` | HTML 4 subset with more layout support |
| `Text.MarkdownText` | Markdown syntax (`**bold**`, `# headings`, …) |

```qml
Text {
    text: "<b>Bold</b> and <i>italic</i> with <font color='#c2185b'>color</font>"
    textFormat: Text.RichText
}
```

---

## 7. Common mistakes

- ❌ **Setting `wrapMode` or `elide` without `width`** → there is nothing to wrap/elide against; the text just grows.
- ❌ **Expecting `horizontalAlignment` to move the item** → it only aligns text inside the item; use `anchors` or a layout to position the item itself.
- ❌ **Using `Text` for editable input** → use `TextInput` / `TextField` (from `QtQuick` / `QtQuick.Controls`).
- ❌ **Mixing `pointSize` and `pixelSize`** → one overrides the other; pick one.
- ❌ **Forgetting `textFormat` with markup** → auto-detection can render tags literally if the string isn't recognised as rich text.
- ❌ **Forgetting `qsTr()`** → strings stay untranslatable later.

---

## 8. Exercise

1. Bind one `Text`'s `text` to a `Rectangle`'s `width` and watch it update as the rectangle resizes.
2. Give a `Text` a fixed width of `200`, then compare `wrapMode: Text.WordWrap` with `elide: Text.ElideRight`.
3. Render the same string with `Text.PlainText`, `Text.StyledText`, and `Text.RichText` and compare the results.

---

**Previous:** [02 — Rectangle](../02.Rectangle/README.md)  
**Next:** [04 — Data Types](../04.DataTypes/README.md)
