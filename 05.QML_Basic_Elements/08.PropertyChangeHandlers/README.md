# 08 — Property Change Handlers

> **Goal:** react to property changes with **`on<Property>Changed`** handlers — the QML mechanism for running code whenever a property's value changes.

**The one-sentence version:**

> For every property `foo`, QML provides an automatically connected handler named **`onFooChanged`** that runs whenever `foo` changes.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What a property change handler is](#1-what-a-property-change-handler-is)
2. [Naming rule](#2-naming-rule)
3. [How a change propagates](#3-how-a-change-propagates)
4. [Example in this folder](#4-example-in-this-folder)
5. [Handlers vs bindings](#5-handlers-vs-bindings)
6. [Handlers on built-in properties](#6-handlers-on-built-in-properties)
7. [Avoiding loops and heavy work](#7-avoiding-loops-and-heavy-work)
8. [Common mistakes](#8-common-mistakes)
9. [Exercise](#9-exercise)

---

## 1. What a property change handler is

- Every QML property has a **NOTIFY signal** that the engine emits when the property's value changes.
- QML auto-generates a **signal handler** for it named `on<PropertyName>Changed`.
- Declaring that handler in an object **connects** it: no `connect()`, no `Connections` element needed.
- It runs **after** the property has changed, so reading the property inside the handler gives the **new value**.
- It only fires when the value **actually changes** (assigning the same value does not emit the signal).

---

## 2. Naming rule

```text
on + <PropertyName with first letter UPPERCASE> + Changed
```

| Property | Handler |
|---|---|
| `message` | `onMessageChanged` |
| `clicks` | `onClicksChanged` |
| `width` | `onWidthChanged` |
| `height` | `onHeightChanged` |
| `color` | `onColorChanged` |
| `radius` | `onRadiusChanged` |
| `text` | `onTextChanged` |
| `x` | `onXChanged` |

> The property name stays otherwise unchanged; only the **first letter is capitalised**. The handler is **case-sensitive** — `onmessageChanged` is not the same as `onMessageChanged`.

---

## 3. How a change propagates

```text
Button.onClicked
      │  message = "Updated at 12:34:56"
      ▼
message property value changes
      │
      ├──► onMessageChanged handler runs       (side effect: console.log)
      │
      └──► every binding that reads `message` re-evaluates
                └──► Text.text updates
```

A single assignment can drive **both** a change handler and any bindings that depend on the property.

---

## 4. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 05.QML_Basic_Elements / 08.PropertyChangeHandlers / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Property change handlers (on<PropertyName>Changed).
// Goal  : react to changes of the custom properties `clicks` and `message`
//         with onClicksChanged / onMessageChanged, while bindings update the UI.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Column, Text.
import QtQuick

// QtQuick.Controls provides Button.
import QtQuick.Controls

// Root OS window of the example.
Window {
    width: 520
    height: 300
    visible: true
    title: qsTr("05.08 — Property Change Handlers")

    // ------------------------------------------------------------------------
    // CUSTOM PROPERTIES
    // Each property automatically gets a NOTIFY signal and a change handler.
    // ------------------------------------------------------------------------
    property int clicks: 0
    property string message: "Hello, World!"

    // ------------------------------------------------------------------------
    // PROPERTY CHANGE HANDLERS
    // Naming rule: "on" + property name with a capital first letter + "Changed".
    // They run AFTER the value has changed, so reading the property gives the
    // new value. They are only invoked when the value actually changes.
    // ------------------------------------------------------------------------
    onClicksChanged: console.log("clicks changed to", clicks)
    onMessageChanged: console.log("message changed to", message)

    // Column stacks the message, click counter, and button.
    Column {
        anchors.centerIn: parent
        width: 360
        spacing: 14

        // Binding: updates automatically whenever `message` changes.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: message
            font.pixelSize: 20
        }

        // Binding: updates automatically whenever `clicks` changes.
        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "Clicks: " + clicks
            color: "#555"
        }

        // Button: onClicked performs assignments; those assignments emit the
        // change signals that trigger handlers and refresh bindings.
        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Change Message"
            onClicked: {
                // Changing clicks triggers onClicksChanged + the counter binding.
                clicks += 1

                // Changing message triggers onMessageChanged + the text binding.
                message = "Updated at " + new Date().toLocaleTimeString()
            }
        }
    }
}
```

### What happens on each click

| Step | Code | Effect |
|---|---|---|
| 1 | `clicks += 1` | `clicks` changes → `onClicksChanged` logs the new value; the `Text` bound to `"Clicks: " + clicks` updates |
| 2 | `message = "Updated at …"` | `message` changes → `onMessageChanged` logs; the `Text` bound to `message` updates |

The two `Text` items are **bindings**; the two `console.log` lines are **change handlers**. The same property change drives both.

---

## 5. Handlers vs bindings

| | Property binding (`prop: expression`) | Property change handler (`onPropChanged: { … }`) |
|---|---|---|
| **Purpose** | Keep a property **in sync** with a value | Run **side effects** when a property changes |
| **Returns** | A value assigned to the property | Nothing — a code block |
| **Dependencies** | Tracked automatically | You handle the notification |
| **Examples** | `width: parent.width / 2`, `text: count + " items"` | Logging, starting an animation, validation, playing a sound, pushing to history |

> **Rule of thumb:** if you want a value to update, use a **binding**. If you want something to *happen*, use a **change handler**.

### Getting the old value

The handler does not receive the old value automatically. Store it yourself if you need it:

```qml
property int previousValue: 0
property int value: 0

onValueChanged: {
    console.log("changed from", previousValue, "to", value)
    previousValue = value
}
```

---

## 6. Handlers on built-in properties

Any built-in property can be observed:

```qml
Rectangle {
    id: rect
    width: 100; height: 100; color: "blue"; radius: 0

    onWidthChanged:   console.log("Width is now", width)
    onHeightChanged:  console.log("Height is now", height)
    onColorChanged:   console.log("Color is now", color)
    onRadiusChanged:  console.log("Radius is now", radius)

    MouseArea {
        anchors.fill: parent
        onClicked: {
            rect.width += 20
            rect.height += 10
            rect.color = rect.color === "blue" ? "green" : "blue"
            rect.radius = rect.radius === 0 ? 25 : 0
        }
    }
}
```

Other frequently used handlers:

| Handler | Fires when |
|---|---|
| `Component.onCompleted` | The object and its children finished being created |
| `Component.onDestruction` | The object is about to be destroyed |
| `onVisibleChanged` | `visible` toggles |
| `onEnabledChanged` | `enabled` toggles |
| `onActiveFocusChanged` | The item gains or loses active focus |
| `onStatusChanged` (e.g. `Image`, `Loader`) | A status enum changes |

---

## 7. Avoiding loops and heavy work

```qml
// ⚠️ Dangerous: writing to the same property unconditionally
property int size: 0
onSizeChanged: size = size + 1      // → infinite recursion / stack overflow
```

Safe patterns:

- **Guard the assignment** so it only runs when the value really needs to change:
  ```qml
  onSizeChanged: if (size > 200) size = 200
  ```
- **Never write the same property unconditionally** inside its own handler.
- **Keep handlers short**: they run on the GUI thread; heavy loops/IO freeze the UI.
- **Defer** work that modifies the tree or other properties to the next event-loop turn with `Qt.callLater(() => …)` if you hit re-entrancy issues.
- If a change should trigger a visual effect, prefer **declarative animations** (`Behavior on x { … }`, `NumberAnimation`) over doing it by hand in the handler.

---

## 8. Common mistakes

- ❌ **Wrong capitalisation** (`onmessageChanged`) → silently never fires; the name must be `onMessageChanged`.
- ❌ **Using a handler where a binding belongs** → e.g. updating a `Text` manually in `onWidthChanged` instead of `text: width`. Declarative binding is simpler and safer.
- ❌ **Expecting a handler when assigning the same value** → `width = width` does not emit a change; only a real value change does.
- ❌ **Assuming a parameter holds the new value** → read the property itself (`width`, `message`, …).
- ❌ **Unconditional self-assignment inside the handler** → recursion / binding loop.
- ❌ **Heavy work in the handler** → blocks rendering and makes the UI stutter.

---

## 9. Exercise

1. Add an `onClicksChanged` handler that changes a `Rectangle`'s `color` when `clicks` reaches 5.
2. Add a `property int size: 100` and a handler that clamps `size` to a maximum of `200` — verify it doesn't loop forever.
3. Log the colour change of a `Rectangle` with `onColorChanged` and toggle the colour from a `MouseArea`.
4. Track the previous value of a property by saving it in a second property inside the handler.

---

**Previous:** [07 — Qt Global Object](../07.QtGlobalObject/README.md)  
**Next:** [09 — Item as Container](../09.Item/README.md)
