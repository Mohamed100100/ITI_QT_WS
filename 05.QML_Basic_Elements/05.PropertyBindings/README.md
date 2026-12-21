# 05 — Property Bindings

> **Goal:** understand **reactive bindings** — how QML keeps a property in sync with an expression automatically, when a binding is broken, and how to re-create one.

**The one-sentence version:**

> Writing `property: expression` creates a **binding**: Qt records which properties the expression reads and re-evaluates it automatically whenever any of them changes.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What a binding is](#1-what-a-binding-is)
2. [How a binding works](#2-how-a-binding-works)
3. [Binding patterns](#3-binding-patterns)
4. [Example in this folder](#4-example-in-this-folder)
5. [Binding vs assignment](#5-binding-vs-assignment)
6. [Explicit bindings: `Binding` and `Qt.binding()`](#6-explicit-bindings-binding-and-qtbinding)
7. [Binding loops](#7-binding-loops)
8. [Common mistakes](#8-common-mistakes)
9. [Exercise](#9-exercise)

---

## 1. What a binding is

In QML, a property can be assigned:

- a **constant value** — `width: 100`
- or a **JavaScript expression** — `width: parent.width / 2`

When the right-hand side is an expression, QML creates a **binding**. The engine:

1. Evaluates the expression once.
2. Remembers every property the expression **depends on**.
3. Registers a listener on those dependencies.
4. When any dependency emits its change signal, the expression is re-evaluated and the property is updated.

You never write "on change, recompute width" — the dependency tracking is automatic.

---

## 2. How a binding works

```text
property real scaleFactor: 1.0        readonly property int baseSize: 100
              │                                      │
              │  slider.value → scaleFactor          │
              └──────────────────┬───────────────────┘
                                 ▼
                 Rectangle.width = baseSize * scaleFactor
                                 │
                  scaleFactorChanged  →  re-evaluate
                  baseSizeChanged     →  re-evaluate
                                 │
                                 ▼
                         rectangle resized + repainted
```

Two properties feed one expression; changing **either** updates the rectangle, with no manual code.

---

## 3. Binding patterns

| Pattern | Example | Notes |
|---|---|---|
| **Direct** | `width: otherRect.width` | Copies the value and follows it |
| **Expression** | `width: parent.width - 40` | Multiple dependencies allowed |
| **With variables** | `width: parent.width - offsetX` | Dependencies can be any property in scope |
| **Custom property** | `property int doubled: count * 2` | Bindings work on your own properties too |
| **Function call** | `property int result: calculate(value)` | Re-evaluates when `value` changes; the function must be pure / read only tracked properties |
| **Conditional** | `color: active ? "green" : "red"` | Re-evaluates when `active` changes |
| **String template** | `text: "Width: " + width` | Re-evaluates whenever `width` changes |
| **Explicit** | `Binding { target: r; property: "width"; value: … }` | See [§6](#6-explicit-bindings-binding-and-qtbinding) |

```qml
// ============================================================================
// 05.QML_Basic_Elements / 05.PropertyBindings / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Property bindings — reactive relationships between properties.
// Goal  : show that `width: baseSize * scaleFactor` re-evaluates automatically
//         whenever the slider changes `scaleFactor`, with no manual UI update.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Column, Rectangle, Text.
import QtQuick

// QtQuick.Controls provides Slider (the interactive input in this example).
import QtQuick.Controls

// Root OS window of the example.
Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.05 — Property Bindings")

    // ------------------------------------------------------------------------
    // SOURCE PROPERTY
    // scaleFactor is the only value the slider writes to. Everything visual is
    // derived from it through bindings below.
    // ------------------------------------------------------------------------
    property real scaleFactor: 1.0

    // readonly property: bound once and cannot be reassigned from JavaScript.
    // It is one of the two dependencies of the bar width binding.
    readonly property int baseSize: 100

    // Column stacks the label, the bar, the slider, and the readout vertically.
    // width: 320 gives the column a fixed width so children can centre in it.
    Column {
        anchors.centerIn: parent
        width: 320
        spacing: 22

        // Instructional label, centered horizontally inside the column width.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Move the slider — the bar follows automatically")
        }

        // --------------------------------------------------------------------
        // THE BINDING
        // width: baseSize * scaleFactor is NOT a one-time assignment: QML
        // records both dependencies and re-evaluates the expression whenever
        // either baseSize or scaleFactor changes.
        // --------------------------------------------------------------------
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: baseSize * scaleFactor
            height: 64
            radius: 10
            color: "#4f8cff"

            // A second binding: the text re-evaluates when scaleFactor changes.
            // toFixed(2) prints exactly two decimal places.
            Text {
                anchors.centerIn: parent
                color: "white"
                text: "width = 100 × " + scaleFactor.toFixed(2)
            }
        }

        // --------------------------------------------------------------------
        // INPUT
        // Slider writes its value into scaleFactor in onValueChanged.
        // The bar's width binding then does the rest automatically.
        // --------------------------------------------------------------------
        Slider {
            id: slider
            anchors.horizontalCenter: parent.horizontalCenter
            width: 320
            from: 0.5
            to: 2.0
            stepSize: 0.05
            value: 1.0
            onValueChanged: scaleFactor = value
        }

        // Readout: a third binding that depends on scaleFactor.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "scaleFactor = " + scaleFactor.toFixed(2)
        }
    }
}
```

---

## 4. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
import QtQuick
import QtQuick.Controls

Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.05 — Property Bindings")

    property real scaleFactor: 1.0
    readonly property int baseSize: 100

    Column {
        anchors.centerIn: parent
        width: 320
        spacing: 22

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Move the slider — the bar follows automatically")
        }

        // Binding: width is re-evaluated whenever baseSize or scaleFactor changes.
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: baseSize * scaleFactor
            height: 64
            radius: 10
            color: "#4f8cff"

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "width = 100 × " + scaleFactor.toFixed(2)
            }
        }

        Slider {
            id: slider
            anchors.horizontalCenter: parent.horizontalCenter
            width: 320
            from: 0.5
            to: 2.0
            stepSize: 0.05
            value: 1.0
            onValueChanged: scaleFactor = value
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "scaleFactor = " + scaleFactor.toFixed(2)
        }
    }
}
```

### How it flows

| Line | Role |
|---|---|
| `scaleFactor: 1.0` | The source property |
| `onValueChanged: scaleFactor = value` | Writes the slider's value into `scaleFactor` |
| `width: baseSize * scaleFactor` | **The binding** — depends on `baseSize` and `scaleFactor` |
| `text: "width = 100 × " + scaleFactor.toFixed(2)` | A second binding on the same source |
| `text: "scaleFactor = " + scaleFactor.toFixed(2)` | A third binding on the same source |

Drag the slider: both texts and the blue bar update with **no** explicit "update UI" code.

---

## 5. Binding vs assignment

This is the most important rule in QML:

> **An imperative JavaScript assignment `obj.prop = value` removes any existing binding on `prop`.**

```qml
Rectangle {
    id: bar
    width: parent.width / 2    // binding

    MouseArea {
        anchors.fill: parent
        onClicked: {
            bar.width = 300     // ⚠️ binding is replaced by the constant 300
        }
    }
}
```

After the click, resizing the window no longer changes `bar.width` — the binding is **gone**.

### Re-creating a binding

| Way | Code |
|---|---|
| Re-assign an expression (only in QML declaration) | `width: other.width / 2` |
| **`Qt.binding()`** from JavaScript | `bar.width = Qt.binding(() => parent.width / 2)` |
| **`Binding` element** | `Binding { target: bar; property: "width"; value: parent.width / 2 }` |

```qml
onClicked: {
    // restore a live binding from JavaScript
    bar.width = Qt.binding(() => parent.width / 2)
}
```

> In Qt 6, `Qt.binding(function() { return ... })` and the arrow form `Qt.binding(() => ...)` both work.

---

## 6. Explicit bindings: `Binding` and `Qt.binding()`

The `Binding` element is declarative and can be switched on/off with `when`:

```qml
Rectangle {
    id: bar
    width: 100

    Binding {
        target: bar
        property: "width"
        value: parent.width / 2
        when: followParent        // binding is applied only while true
    }
}
```

| Property | Meaning |
|---|---|
| `target` | Object that owns the property being bound |
| `property` | Name of the property (as a string) |
| `value` | Expression / value to bind |
| `when` | Optional guard; binding is active only while `true` |

**`Binding` vs `Qt.binding()`:**

| | `Binding` element | `Qt.binding()` |
|---|---|---|
| Declarative | ✅ | ❌ (used in JS) |
| Can be disabled with `when` | ✅ | ❌ |
| Typical use | Optional / conditional binding | Re-creating a binding after a JS assignment |

---

## 7. Binding loops

A **binding loop** happens when a property depends (directly or indirectly) on itself:

```qml
// ❌ loop: width depends on height, height depends on width
Rectangle {
    width: height * 2
    height: width / 2
}
```

QML detects the cycle and logs:

```text
QML Rectangle: Binding loop detected for property "width"
```

**Ways to avoid loops:**

- Use a **source property** (`baseSize`) and derive both values from it.
- Don't write to a property inside its own binding expression.
- If a property is a constant, assign it as a constant — not as an expression depending on its own result.
- Prefer `Item`'s `implicitWidth` / `implicitHeight` when sizing derived from children.

---

## 8. Common mistakes

- ❌ **Assigning a property from a handler and expecting the old binding to survive** → `obj.prop = x` **breaks** the binding. Use `Qt.binding()` or `Binding` to restore it.
- ❌ **Reading mutable state that is not a QML property** (e.g. a plain JS variable) inside a binding → changes are not tracked; bindings only react to QML properties with change signals.
- ❌ **Mutating an element of a `var` array/object in place** → the `var` property itself didn't change, so dependent bindings don't re-run; assign a new array/object instead.
- ❌ **Binding a property to a C++ property without a `NOTIFY` signal** → QML never hears about changes (covered later in C++/QML communication).
- ❌ **Circular bindings** → runtime warnings and undefined values.
- ❌ **Overusing `Qt.binding()`** → usually a sign that a declarative binding should be kept in the QML declaration; reach for it only after an imperative assignment.

---

## 9. Exercise

1. Add a `Rectangle` whose `height` is bound to the first rectangle's `width / 2`; drag the slider and watch both resize.
2. Add a button that does `bar.width = 300`, then resize the window — observe the binding is gone.
3. Restore the binding in that button with `Qt.binding(() => baseSize * scaleFactor)` and verify it reacts to the slider again.
4. Create a deliberate loop (`width: height * 2` and `height: width / 2`) and read the warning in the console.

---

**Previous:** [04 — Data Types](../04.DataTypes/README.md)  
**Next:** [06 — MouseArea](../06.MouseArea/README.md)
