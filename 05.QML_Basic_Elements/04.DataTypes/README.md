# 04 — QML Data Types

> **Goal:** know the **types every QML property can have**, how to declare them, how to construct value types, and how QML's `var` / JavaScript values fit in.

**The one-sentence version:**

> Every QML property has a **declared type** — a primitive (`int`, `real`, `string`, `url`, …), a **value type** (`color`, `point`, `size`, `rect`, `font`, …), or a dynamic `var` — and you pick the one that matches the data.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [Where types are used](#1-where-types-are-used)
2. [Primitive types](#2-primitive-types)
3. [Value types](#3-value-types)
4. [Constructing value types](#4-constructing-value-types)
5. [`var` and JavaScript values](#5-var-and-javascript-values)
6. [Type conversion](#6-type-conversion)
7. [Example in this folder](#7-example-in-this-folder)
8. [Common mistakes](#8-common-mistakes)
9. [Exercise](#9-exercise)

---

## 1. Where types are used

Types appear in **property declarations** (and function parameters / return values):

```qml
// ============================================================================
// 05.QML_Basic_Elements / 04.DataTypes / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : QML data types.
// Goal  : declare one property of every common QML type (primitives, value
//         types, and JavaScript `var`), then display and log their values.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Rectangle, Column, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 720
    height: 600
    visible: true
    title: qsTr("05.04 — Data Types")

    // ========================================================================
    // BASIC (PRIMITIVE) TYPES
    // Syntax: property <type> <name>: <initial value>
    // ========================================================================

    // Boolean: true / false.
    property bool   isReady: true

    // Integer: whole number.
    property int    counter: 42

    // Double: double-precision floating point.
    property double ratio: 3.14159

    // Real: alias of `double` in QML (same underlying type).
    property real   opacityValue: 0.75

    // String: text.
    property string appName: "QML Data Types"

    // URL: a link / file path; relative paths resolve against the QML file.
    property url    homepage: "https://github.com/anaskhamees/Qt6_QML"

    // ========================================================================
    // VALUE TYPES
    // Structured values; constructed with literals or Qt.* helper functions.
    // ========================================================================

    // Color: named, "#RRGGBB", "#AARRGGBB", or Qt.rgba()/Qt.hsla().
    property color  accent: "#ff6a00"

    // Date: holds both date and time (JavaScript Date object).
    property date   today: new Date()

    // Point: x, y components -> Qt.point(x, y).
    property point  corner: Qt.point(10, 20)

    // Size: width, height components -> Qt.size(width, height).
    property size   cardSize: Qt.size(300, 120)

    // Rect: x, y, width, height -> Qt.rect(x, y, width, height).
    property rect   frame: Qt.rect(8, 8, 120, 60)

    // Font: grouped typography value built from a JS object via Qt.font().
    property font   titleFont: Qt.font({ family: "Sans Serif", pointSize: 20, bold: true })

    // ========================================================================
    // JAVASCRIPT / DYNAMIC TYPE
    // ========================================================================

    // var can hold any JavaScript value. The object literal is wrapped in
    // parentheses so QML parses it as an expression, not a binding block.
    property var    config: ({ build: "Qt 6", items: [1, 2, 3] })

    // Dark background so the white/coloured text is readable.
    Rectangle {
        anchors.fill: parent
        color: "#181a20"
    }

    // Column stacks one Text line per property, centered in the window.
    Column {
        anchors.centerIn: parent
        spacing: 10
        width: parent.width - 80

        // String concatenation ("..." + value) triggers QML's implicit
        // conversion of the property value to a displayable string.
        // `font: titleFont` reuses the font value declared above.
        Text { text: "bool: " + isReady; font: titleFont; color: "white" }

        // Multiple values on one line: int, double and real.
        Text { text: "int: " + counter + "    double: " + ratio + "    real: " + opacityValue; color: "#c0caf5" }

        // String value.
        Text { text: "string: " + appName; color: "#c0caf5" }

        // URL value, painted blue like a link.
        Text { text: "url: " + homepage; color: "#7aa2f7" }

        // Color value: its text is painted with the very color it describes.
        Text { text: "color: " + accent; color: accent }

        // Date value formatted for display with a Qt global-object helper.
        Text { text: "date: " + Qt.formatDateTime(today, "yyyy-MM-dd HH:mm:ss"); color: "#c0caf5" }

        // Point value: read its x and y sub-properties.
        Text { text: "point: (" + corner.x + ", " + corner.y + ")"; color: "#c0caf5" }

        // Size value: read its width and height sub-properties.
        Text { text: "size: " + cardSize.width + " × " + cardSize.height; color: "#c0caf5" }

        // Rect value: read x, y, width and height.
        Text { text: "rect: " + frame.width + " × " + frame.height + " at (" + frame.x + ", " + frame.y + ")"; color: "#c0caf5" }

        // Font value: read family, pointSize and bold.
        Text { text: "font: " + titleFont.family + " " + titleFont.pointSize + "pt, bold=" + titleFont.bold; color: "#c0caf5" }

        // var value: JSON.stringify turns the JS object into readable text.
        Text { text: "var: " + JSON.stringify(config); color: "#9ece6a" }
    }

    // Log the raw values once the tree is ready — inspect them in the console.
    Component.onCompleted: {
        console.log("int:", counter, "| double:", ratio, "| real:", opacityValue)
        console.log("string:", appName, "| url:", homepage)
        console.log("color:", accent, "| date:", today)
        console.log("point:", corner.x, corner.y, "| size:", cardSize.width, cardSize.height)
        console.log("rect:", frame.x, frame.y, frame.width, frame.height)
        console.log("font:", titleFont.family, titleFont.pointSize, titleFont.bold)
        console.log("var:", JSON.stringify(config))
    }
}
```

| Modifier | Meaning |
|---|---|
| `property <type> <name>: <value>` | Mutable property with an initial value |
| `readonly property <type> <name>: <value>` | Can be read and bound, but **cannot be assigned** from JavaScript after creation |
| `required property <type> <name>` | Must be supplied by whoever instantiates the component (Qt 6) |
| `property alias <name>: <object>.<property>` | Exposes another object's property through this one |

---

## 2. Primitive types

| Type | Holds | Example |
|---|---|---|
| `bool` | `true` / `false` | `property bool isReady: true` |
| `int` | Whole number | `property int counter: 42` |
| `double` | Double-precision floating point | `property double ratio: 3.14159` |
| `real` | Floating point (**alias of `double`** in QML) | `property real opacityValue: 0.75` |
| `string` | Text | `property string appName: "QML Data Types"` |
| `url` | A URL / file path (resolved relative to the QML file) | `property url homepage: "https://example.com"` |
| `color` | RGBA color (a value type, usable anywhere a color is expected) | `property color accent: "#ff6a00"` |
| `date` | Date **and** time (JavaScript `Date` object) | `property date today: new Date()` |
| `var` | Any JavaScript value — the escape hatch | `property var config: ({ build: "Qt 6" })` |
| `list<Type>` | Ordered list of objects/values of one type | `property list<Item> items` |

> **`real` and `double` are the same type** in QML. `real` exists for readability; `double` is the underlying type.

### Colors

| Form | Example |
|---|---|
| Named | `"red"`, `"dodgerblue"`, `"transparent"` |
| Hex `#RRGGBB` | `"#ff6a00"` |
| Hex `#AARRGGBB` | `"#80ff6a00"` (alpha first) |
| Qt function | `Qt.rgba(1, 0, 0, 1)`, `Qt.hsla(0.6, 0.8, 0.5, 1)`, `Qt.lighter("red", 1.2)` |

---

## 3. Value types

Value types are structured values passed **by value** (copied when assigned or bound):

| Type | Components | Construct with |
|---|---|---|
| `color` | r, g, b, a | Literal or `Qt.rgba()`, `Qt.hsla()` |
| `font` | family, pointSize/pixelSize, bold, italic, … | `Qt.font({ family: "Sans Serif", pointSize: 20, bold: true })` |
| `point` | x, y | `Qt.point(10, 20)` |
| `size` | width, height | `Qt.size(300, 120)` |
| `rect` | x, y, width, height | `Qt.rect(8, 8, 120, 60)` |
| `vector2d` | x, y | `Qt.vector2d(1, 0)` |
| `vector3d` | x, y, z | `Qt.vector3d(1, 2, 3)` |
| `vector4d` | x, y, z, w | `Qt.vector4d(1, 2, 3, 4)` |
| `quaternion` | scalar, x, y, z | `Qt.quaternion(1, 0, 0, 0)` |
| `matrix4x4` | 4 × 4 matrix | `Qt.matrix4x4()` |
| `gradient` | list of `GradientStop` | `Gradient { GradientStop { … } }` |

You can read their components like properties:

```qml
property point corner: Qt.point(10, 20)
Text { text: "(" + corner.x + ", " + corner.y + ")" }   // → "(10, 20)"
```

---

## 4. Constructing value types

```qml
property color   accent:   "#ff6a00"
property color   overlay:  Qt.rgba(1, 0, 0, 0.5)
property font    titleFont: Qt.font({ family: "Sans Serif", pointSize: 20, bold: true })
property point   corner:   Qt.point(10, 20)
property size    cardSize: Qt.size(300, 120)
property rect    frame:    Qt.rect(8, 8, 120, 60)
```

- QML has **no `{ ... }` object literal** as a property type; `Qt.font({ ... })`, `Qt.size(...)`, etc. convert plain JavaScript objects into the proper value type.
- On the C++ side, a value type shows up as `QColor`, `QFont`, `QPointF`, `QSizeF`, `QRectF`, `QVector2D`, …

---

## 5. `var` and JavaScript values

`var` accepts **anything** JavaScript supports:

```qml
property var    anyValue: 10            // can later hold a string, array, object, item…
property var    numbers:  [1, 2, 3]     // array
property var    config:   ({ build: "Qt 6", items: [1, 2, 3] })  // object literal — wrap in ( )
property list<Item> childrenItems: []   // typed list of Items
```

> **Why the parentheses in `({ ... })`?** In QML a `{ ... }` block after `:` is parsed as a **binding block / object body**; wrapping the object literal in parentheses makes it a JavaScript expression.

| Use `var` when | Prefer a typed property when |
|---|---|
| The shape of the data is dynamic (JSON, mixed arrays) | The value is known: numbers, strings, colors, sizes |
| Passing data through generic JS functions | You want **compiler/type checking** and faster compiled bindings |

`typeof value` in JavaScript tells you what a dynamic value currently holds:

```qml
console.log(typeof anyValue)   // "number"
console.log(Array.isArray(numbers))  // true
```

---

## 6. Type conversion

QML is fairly forgiving when types are compatible, but conversions are not magic:

| From → To | Behaviour |
|---|---|
| `int` → `double` / `real` | Implicit widening |
| `double` → `int` | Truncates when assigned to an `int` property |
| Number/other → `string` | `"" + value`, `value.toString()` |
| `string` → number | `Number(text)`, `parseInt(text)`, `parseFloat(text)` |
| `Date` → `string` | `Qt.formatDate(...)`, `Qt.formatDateTime(...)`, `toLocaleString()` |
| `string` → `color` | `"#ff6a00"` works when assigned to a `color` property |
| `url` from string | Relative paths resolve against the QML file's location — use `Qt.resolvedUrl("...")` to see the resolved absolute URL |

```qml
property int    a: 3.9                          // becomes 3
property string s: "count = " + counter        // "count = 42"
property int    parsed: parseInt("123")         // 123
```

---

## 7. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml). It declares one property of each common type and displays the values:


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
import QtQuick

Window {
    width: 720
    height: 600
    visible: true
    title: qsTr("05.04 — Data Types")

    // Basic types
    property bool   isReady: true
    property int    counter: 42
    property double ratio: 3.14159
    property real   opacityValue: 0.75
    property string appName: "QML Data Types"
    property url    homepage: "https://github.com/anaskhamees/Qt6_QML"

    // Value types
    property color  accent: "#ff6a00"
    property date   today: new Date()
    property point  corner: Qt.point(10, 20)
    property size   cardSize: Qt.size(300, 120)
    property rect   frame: Qt.rect(8, 8, 120, 60)
    property font   titleFont: Qt.font({ family: "Sans Serif", pointSize: 20, bold: true })

    // JavaScript / dynamic types
    property var    config: ({ build: "Qt 6", items: [1, 2, 3] })

    Rectangle {
        anchors.fill: parent
        color: "#181a20"
    }

    Column {
        anchors.centerIn: parent
        spacing: 10
        width: parent.width - 80

        Text { text: "bool: " + isReady; font: titleFont; color: "white" }
        Text { text: "int: " + counter + "    double: " + ratio + "    real: " + opacityValue; color: "#c0caf5" }
        Text { text: "string: " + appName; color: "#c0caf5" }
        Text { text: "url: " + homepage; color: "#7aa2f7" }
        Text { text: "color: " + accent; color: accent }
        Text { text: "date: " + Qt.formatDateTime(today, "yyyy-MM-dd HH:mm:ss"); color: "#c0caf5" }
        Text { text: "point: (" + corner.x + ", " + corner.y + ")"; color: "#c0caf5" }
        Text { text: "size: " + cardSize.width + " × " + cardSize.height; color: "#c0caf5" }
        Text { text: "rect: " + frame.width + " × " + frame.height + " at (" + frame.x + ", " + frame.y + ")"; color: "#c0caf5" }
        Text { text: "font: " + titleFont.family + " " + titleFont.pointSize + "pt, bold=" + titleFont.bold; color: "#c0caf5" }
        Text { text: "var: " + JSON.stringify(config); color: "#9ece6a" }
    }

    Component.onCompleted: {
        console.log("int:", counter, "| double:", ratio, "| real:", opacityValue)
        console.log("string:", appName, "| url:", homepage)
        console.log("color:", accent, "| date:", today)
        console.log("point:", corner.x, corner.y, "| size:", cardSize.width, cardSize.height)
        console.log("rect:", frame.x, frame.y, frame.width, frame.height)
        console.log("font:", titleFont.family, titleFont.pointSize, titleFont.bold)
        console.log("var:", JSON.stringify(config))
    }
}
```

### What to look for

- Each property is declared with its **type** (`bool`, `int`, `double`, `real`, `string`, `url`, `color`, `date`, `point`, `size`, `rect`, `font`, `var`).
- Value types are built with the **`Qt.*` helper functions** (`Qt.point`, `Qt.size`, `Qt.rect`, `Qt.font`) or literals (`"#ff6a00"`).
- Reading sub-properties (`corner.x`, `cardSize.width`, `frame.height`, `titleFont.bold`) accesses the value-type components.
- `config` is a plain JavaScript object, so it is inspected with `JSON.stringify` / dot access.

---

## 8. Common mistakes

- ❌ **`property int a, b`** → QML declares one property per statement: `property int a: 0` and `property int b: 0`.
- ❌ **Expecting `real` and `double` to differ** → they are aliases.
- ❌ **Using `string` for files/URLs** → a `url` property resolves relative paths correctly and keeps URL semantics; use `url` for image sources, files, links.
- ❌ **Missing parentheses around an object literal** → `property var cfg: { a: 1 }` is parsed as a binding block, not an object; write `({ a: 1 })`.
- ❌ **Using `property date x: Qt.formatDate(...)`** → that returns a **string**. Use `new Date()` or a JS Date value for a `date` property.
- ❌ **Declaring `property time` / `property datetime`** → QML has a single `date` type that holds both date and time.
- ❌ **Overusing `var`** → you lose the compiler's type knowledge (and compiled-binding speed); prefer concrete types where possible.
- ❌ **Assuming `var` changes trigger bindings for nested members** → assigning a new value to the `var` property notifies; mutating `config.items[0]` in place does not.

---

## 9. Exercise

1. Add a `property color overlay: Qt.rgba(0, 0, 1, 0.4)` and paint a `Rectangle` with it.
2. Add a `property vector3d position: Qt.vector3d(1, 2, 3)` and print its `x`, `y`, `z`.
3. Convert the `string` `"123"` with `Number()` and add `1`; print the result and its `typeof`.
4. Change `config` to a `var` holding an array and log `Array.isArray(config)`.

---

**Previous:** [03 — Text](../03.Text/README.md)  
**Next:** [05 — Property Bindings](../05.PropertyBindings/README.md)
