# 11 — Grouped Properties

> **Goal:** understand **grouped properties** — related sub-properties grouped under one name (like `border.*`, `font.*`, `anchors.*`) — and the **three syntaxes** for writing them.

**The one-sentence version:**

> A grouped property is a property that contains **sub-properties**; QML lets you set them with dot notation, a `{ … }` block, or an inline statement — all equivalent.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What a grouped property is](#1-what-a-grouped-property-is)
2. [Common grouped properties](#2-common-grouped-properties)
3. [The three syntaxes](#3-the-three-syntaxes)
4. [Example in this folder](#4-example-in-this-folder)
5. [Why grouped properties help](#5-why-grouped-properties-help)
6. [Bindings inside grouped properties](#6-bindings-inside-grouped-properties)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)

---

## 1. What a grouped property is

- Some QML properties are **objects / value types** that themselves contain several sub-properties.
- Instead of exposing `borderColor`, `borderWidth`, `fontFamily`, `fontBold`, … as flat names, QML groups them under **one property name**: `border`, `font`, `anchors`, `drag`.
- You then set the **sub-properties** through the group:

```qml
// ============================================================================
// 05.QML_Basic_Elements / 11.GroupedProperties / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Grouped properties — dot notation, block syntax, inline syntax.
// Goal  : style three rectangles with the grouped `border` property and a
//         caption with the grouped `font` property, showing that all three
//         syntaxes set the same sub-properties.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Row, Rectangle, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 720
    height: 440
    visible: true
    title: qsTr("05.11 — Grouped Properties")

    // Row lays the three styled rectangles side by side, centered.
    Row {
        anchors.centerIn: parent
        spacing: 24

        // --------------------------------------------------------------------
        // SYNTAX 1 — DOT NOTATION
        // Each sub-property is addressed as group.subProperty.
        // `border` is the group; `color` and `width` are its sub-properties.
        // --------------------------------------------------------------------
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"

            border.color: "dodgerblue"   // border -> color sub-property
            border.width: 6              // border -> width sub-property

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "dot notation"
            }
        }

        // --------------------------------------------------------------------
        // SYNTAX 2 — BLOCK SYNTAX
        // The group name followed by { ... } containing its sub-properties.
        // Equivalent to the dot-notation form above.
        // --------------------------------------------------------------------
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"

            border {
                color: "orange"
                width: 6
            }

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "block syntax"
            }
        }

        // --------------------------------------------------------------------
        // SYNTAX 3 — INLINE
        // Several sub-property assignments on one line, separated by `;`.
        // Mostly useful in compact examples; not recommended for production.
        // --------------------------------------------------------------------
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"
            border.color: "limegreen"; border.width: 6

            // `font` is also a grouped property; inline dot notation here:
            Text {
                anchors.centerIn: parent
                color: "white"
                text: "Hello, QML"
                font.family: "Sans Serif"; font.pixelSize: 16; font.bold: true
            }
        }
    }

    // Caption using the BLOCK syntax of the grouped `font` property and DOT
    // notation for the grouped `anchors` property.
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        color: "#555"
        text: "Three border syntaxes, same result — font block below"

        font {
            family: "Sans Serif"
            pixelSize: 14
            italic: true
        }
    }
}
```

- Grouped properties are **not a special object type** — `border` is just a property of type `Border`-like value on `Rectangle`; block syntax is syntactic sugar for setting its sub-properties.

---

## 2. Common grouped properties

| Group | Owner | Sub-properties |
|---|---|---|
| `border` | `Rectangle` | `color`, `width` |
| `font` | `Text`, `TextInput`, … | `family`, `pointSize`, `pixelSize`, `bold`, `weight`, `italic`, `underline`, `capitalization`, `letterSpacing`, … |
| `anchors` | every `Item` | `fill`, `centerIn`, `top`, `bottom`, `left`, `right`, `horizontalCenter`, `verticalCenter`, margins (`topMargin`, `leftMargin`, …) |
| `drag` | `MouseArea` | `target`, `axis`, `minimumX`, `maximumX`, `minimumY`, `maximumY`, `active`, `filterChildren` |
| `padding` / `leftPadding` / … | `Control` (Qt Quick Controls) | spacing inside controls |

The `border` and `font` groups are the classic examples from the reference material; `anchors` is the one you use in every file.

---

## 3. The three syntaxes

All three set the **same sub-properties**:

```qml
// Syntax 1 — dot notation (one line per sub-property)
Rectangle {
    border.color: "orange"
    border.width: 6
}

// Syntax 2 — block syntax (grouped property block)
Rectangle {
    border {
        color: "orange"
        width: 6
    }
}

// Syntax 3 — inline (multiple statements on one line, separated by ;)
Rectangle {
    border.color: "orange"; border.width: 6
}
```

And for the `font` group:

```qml
// Syntax 1 — dot notation
Text {
    text: "Hello"
    font.family: "Helvetica"
    font.pointSize: 13
    font.bold: true
}

// Syntax 2 — block syntax
Text {
    text: "Hello"
    font {
        family: "Helvetica"
        pointSize: 13
        bold: true
    }
}

// Syntax 3 — inline
Text {
    text: "Hello"
    font.family: "Helvetica"; font.pointSize: 13; font.bold: true
}
```

```text
border.width: 6            border {             →  the same Border sub-properties
border.color: "orange"       color: "orange"       (border.color, border.width)
                             width: 6
                           }
      dot notation             block syntax              inline
```

---

## 4. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
import QtQuick

Window {
    width: 720
    height: 440
    visible: true
    title: qsTr("05.11 — Grouped Properties")

    Row {
        anchors.centerIn: parent
        spacing: 24

        // Syntax 1 — dot notation
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"
            border.color: "dodgerblue"
            border.width: 6

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "dot notation"
            }
        }

        // Syntax 2 — block syntax
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"

            border {
                color: "orange"
                width: 6
            }

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "block syntax"
            }
        }

        // Syntax 3 — inline on one line
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"
            border.color: "limegreen"; border.width: 6

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "Hello, QML"
                font.family: "Sans Serif"; font.pixelSize: 16; font.bold: true
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        color: "#555"
        text: "Three border syntaxes, same result — font block below"

        font {
            family: "Sans Serif"
            pixelSize: 14
            italic: true
        }
    }
}
```

### What to observe

| Item | Group | Syntax used |
|---|---|---|
| Left rectangle | `border` | Dot notation: `border.color`, `border.width` |
| Middle rectangle | `border` | Block syntax: `border { … }` |
| Right rectangle | `border` + `font` | Inline: `border.color: …; border.width: …` |
| Bottom caption | `font` | Block syntax: `font { … }` |
| All texts | `anchors` | Dot notation: `anchors.centerIn: parent` |

All three rectangles have a 6-pixel border in their own colour — the result is identical.

---

## 5. Why grouped properties help

- **Organization:** everything about a border lives next to each other, instead of being scattered among other properties.
- **Readability:** `border { color: "orange"; width: 6 }` reads like a small configuration block.
- **Equivalent semantics:** `border.color` is the real property path; `border { color: … }` is just shorthand for `border.color: …`, so **bindings and change handlers behave the same**.
- **Choice of style:** the repo's reference examples deliberately show all three; pick **one** style per file/project for consistency.

> **Style recommendation:** dot notation for one or two sub-properties (`anchors.fill: parent`), block syntax for three or more (`font { … }`), and avoid inline syntax in production code — it is mostly a teaching/demo form.

---

## 6. Bindings inside grouped properties

Because grouped sub-properties are ordinary properties, they can hold **bindings** (see [05 — Property Bindings](../05.PropertyBindings/README.md)) just like any other property — in either syntax:

```qml
Rectangle {
    id: box
    width: 160
    height: 100
    color: "white"

    // Dot notation
    border.color: mouse.containsMouse ? "dodgerblue" : "gray"
    border.width: mouse.containsMouse ? 6 : 2

    Text {
        anchors.centerIn: parent
        text: "Hover me"

        // Block syntax works too
        font {
            bold: mouse.containsMouse
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
    }
}
```

- Reactive: when `mouse.containsMouse` changes, the border and font re-evaluate automatically.
- Write the **same** binding — don't mix dot notation and a block for the same sub-property (see [§7](#7-common-mistakes)).

---

## 7. Common mistakes

- ❌ **Declaring the same group twice in a block** → QML reports a duplicate grouped-property error; merge all sub-properties into one block or use dot notation.
- ❌ **Mixing block syntax and dot notation for the same sub-property** → the second assignment overwrites the first (and breaks any binding on it); pick one form.
- ❌ **Assigning the group itself** (`border: "orange"`) → `border` is a group; assign its sub-property (`border.color: "orange"`) or use the block form.
- ❌ **Trying to set `anchors` as a value** (`anchors: parent`) → `anchors` is a read-only group; set `anchors.fill: parent` or `anchors { fill: parent }`.
- ❌ **Inline syntax without semicolons** → `border.color: "red" border.width: 6` on one line is a parse error; separate statements with `;` or put them on separate lines.
- ❌ **Assuming W3C `font: bold`** → QML has no CSS `font` shorthand; use `font.bold: true`, `font.pixelSize: …`.

---

## 8. Exercise

1. Write the same `font` configuration (`family`, `pointSize`, `bold`, `italic`) in all three syntaxes and verify they look identical.
2. Add a `MouseArea` with `hoverEnabled: true` and bind `border.width` to `containsMouse ? 8 : 2` using block syntax.
3. Set `anchors { top: parent.top; left: parent.left; margins: 20 }` on a `Rectangle` and compare with dot notation.
4. Put a `MouseArea` with `drag { target: box; axis: Drag.XAxis; minimumX: 0; maximumX: 300 }` and drag the box.

---

**Previous:** [10 — Image (3 ways)](../10.Image/README.md)  
**Back to:** [Chapter 05 — QML Basic Elements](../README.md)  
**Next chapter:** [06 — QML More Elements](../../06.QML_More_Elements/README.md)
