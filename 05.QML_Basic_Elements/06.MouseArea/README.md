# 06 — MouseArea

> **Goal:** make any visual item **clickable, hoverable, and draggable** by placing an invisible `MouseArea` over it and handling its mouse signals.

**The one-sentence version:**

> `MouseArea` is an **invisible `Item`** that receives mouse events inside its rectangle and emits signals like `clicked`, `pressed`, and `entered`.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What `MouseArea` is](#1-what-mousearea-is)
2. [Example in this folder](#2-example-in-this-folder)
3. [Signals](#3-signals)
4. [The mouse event object](#4-the-mouse-event-object)
5. [Properties](#5-properties)
6. [Making the whole item clickable](#6-making-the-whole-item-clickable)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)

---

## 1. What `MouseArea` is

- An **`Item`** subclass (so it has `x`, `y`, `width`, `height`, `anchors`, `enabled`, `visible`, `z`, …) with **no visual appearance**.
- It captures mouse input that happens **inside its bounds** — `pressed`, `released`, `clicked`, `doubleClicked`, `wheel`, hover, drag.
- It is normally declared **inside** the item it should make interactive and stretched over it with `anchors.fill: parent`.
- Because it is an `Item`, it follows the normal **z-order** rules: a `MouseArea` declared after (or above) another item sits on top and receives clicks first.

```qml
// ============================================================================
// 05.QML_Basic_Elements / 06.MouseArea / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : MouseArea — an invisible item that handles mouse input.
// Goal  : make a rounded rectangle react to left click, right click, double
//         click, hover enter/exit, and change the cursor shape while pressed.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Rectangle, Text, MouseArea into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.06 — MouseArea")

    // State properties updated by the MouseArea handlers.
    // Keeping state here (instead of overwriting visual properties) keeps the
    // color binding below intact (see 05 — Property Bindings).
    property bool active: false
    property string lastEvent: "No mouse event yet"

    // The clickable visual rectangle.
    Rectangle {
        anchors.centerIn: parent
        width: 380
        height: 260
        radius: 16

        // Binding: the fill color derives from `active`.
        // Toggling `active` in the handler updates this color automatically.
        color: active ? "#f7768e" : "#3b4261"
        border.color: "white"
        border.width: 2

        // Label inside the rectangle: instruction + last mouse event.
        Text {
            anchors.centerIn: parent
            width: parent.width - 48
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: "white"
            font.pixelSize: 18
            text: "Click, double-click, or right-click me\n\n" + lastEvent
        }

        // --------------------------------------------------------------------
        // MouseArea fills the rectangle and receives all mouse events.
        // It is declared last so it sits on top of the visual siblings.
        // --------------------------------------------------------------------
        MouseArea {
            id: mouseArea

            // Cover the whole parent rectangle (MouseArea is invisible).
            anchors.fill: parent

            // Receive hover events so onEntered / onExited work.
            hoverEnabled: true

            // Accept both left and right buttons (default is left only).
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            // Cursor shape over the area: closed hand while pressed, pointer else.
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor

            // Left click toggles `active`; right click resets it.
            // `mouse` is the MouseEvent; x / y are relative to the MouseArea.
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    active = false
                    lastEvent = "Right-click at " + mouse.x + ", " + mouse.y
                } else {
                    active = !active
                    lastEvent = "Left-click at " + mouse.x + ", " + mouse.y
                }
            }

            // Double click reports its position.
            onDoubleClicked: (mouse) => {
                lastEvent = "Double-click at " + mouse.x + ", " + mouse.y
            }

            // Hover enter / exit signals (enabled by hoverEnabled: true).
            onEntered: console.log("Mouse entered the rectangle")
            onExited: console.log("Mouse exited the rectangle")
        }
    }
}
```

---

## 2. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
import QtQuick

Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.06 — MouseArea")

    property bool active: false
    property string lastEvent: "No mouse event yet"

    Rectangle {
        anchors.centerIn: parent
        width: 380
        height: 260
        radius: 16
        color: active ? "#f7768e" : "#3b4261"
        border.color: "white"
        border.width: 2

        Text {
            anchors.centerIn: parent
            width: parent.width - 48
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            color: "white"
            font.pixelSize: 18
            text: "Click, double-click, or right-click me\n\n" + lastEvent
        }

        MouseArea {
            id: mouseArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.PointingHandCursor

            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    active = false
                    lastEvent = "Right-click at " + mouse.x + ", " + mouse.y
                } else {
                    active = !active
                    lastEvent = "Left-click at " + mouse.x + ", " + mouse.y
                }
            }

            onDoubleClicked: (mouse) => {
                lastEvent = "Double-click at " + mouse.x + ", " + mouse.y
            }

            onEntered: console.log("Mouse entered the rectangle")
            onExited: console.log("Mouse exited the rectangle")
        }
    }
}
```

### What each handler does

| Handler | Behaviour in the example |
|---|---|
| `onClicked: (mouse) => …` | Left click toggles the color; right click resets it; shows click coordinates |
| `onDoubleClicked: (mouse) => …` | Reports the double-click position |
| `onEntered` / `onExited` | Log hover enter/leave (needs `hoverEnabled: true`) |
| `acceptedButtons` | Enables both left and right buttons |
| `cursorShape` | Closed-hand while pressed, pointing-hand otherwise |

> `mouse.x` / `mouse.y` are coordinates **relative to the MouseArea's top-left corner**, not the window.

---

## 3. Signals

| Signal | When it fires |
|---|---|
| `clicked(mouse)` | A press followed by a release inside the area |
| `doubleClicked(mouse)` | Two clicks in quick succession |
| `pressed(mouse)` | A mouse button goes down inside the area |
| `released(mouse)` | A pressed button is released |
| `pressAndHold(mouse)` | Button held long enough to emit the long-press signal |
| `entered()` | Cursor enters the area — requires `hoverEnabled: true` |
| `exited()` | Cursor leaves the area — requires `hoverEnabled: true` |
| `positionChanged(mouse)` | Cursor moves inside the area (hover or while pressed) |
| `wheel(wheel)` | Mouse wheel rotates over the area — `wheel.angleDelta.y` |
| `canceled()` | The press was stolen / cancelled before release |

---

## 4. The mouse event object

The signal parameter (often named `mouse`) carries:

| Field | Meaning |
|---|---|
| `mouse.x`, `mouse.y` | Position relative to the `MouseArea` |
| `mouse.button` | The button that triggered this event (`Qt.LeftButton`, `Qt.RightButton`, `Qt.MiddleButton`) |
| `mouse.buttons` | Bitmask of **all** buttons currently held down |
| `mouse.modifiers` | Keyboard modifiers held: `Qt.ShiftModifier`, `Qt.ControlModifier`, `Qt.AltModifier`, … |
| `mouse.accepted` | Set to `false` to let the event propagate further |
| `mouse.accepted` (on wheel) | `wheel.accepted = false` to pass the wheel event on |

```qml
onClicked: (mouse) => {
    if (mouse.button === Qt.LeftButton && (mouse.modifiers & Qt.ControlModifier))
        console.log("Ctrl + left click at", mouse.x, mouse.y)
}
```

---

## 5. Properties

| Property | Type | Default | Purpose |
|---|---|---|---|
| `anchors.fill` | — | — | Common way to cover the parent item |
| `enabled` | `bool` | `true` | Set `false` to ignore all mouse events |
| `acceptedButtons` | bitmask | `Qt.LeftButton` | Which buttons produce `pressed` / `clicked` |
| `hoverEnabled` | `bool` | `false` | Enables `entered`, `exited`, and hover `positionChanged` |
| `pressed` | `bool` | `false` | True while a button is held (read-only) |
| `containsMouse` | `bool` | `false` | True while the cursor is over the area (read-only, needs hover) |
| `cursorShape` | enum | `Qt.ArrowCursor` | Cursor shown over the area: `Qt.PointingHandCursor`, `Qt.ClosedHandCursor`, `Qt.IBeamCursor`, … |
| `propagateComposedEvents` | `bool` | `false` | Lets `clicked`, `doubleClicked`, `pressAndHold` propagate to items underneath when not accepted |
| `preventStealing` | `bool` | `false` | Prevents another handler from taking over the press |
| `drag` | grouped | — | Drag configuration: `drag.target`, `drag.axis`, `drag.minimumX` / `maximumX`, `drag.active` |
| `z` | `real` | `0` | Stacking order; raise it if a sibling covers the area |

### Drag in one line

```qml
Rectangle {
    id: box
    width: 80; height: 80; color: "orange"

    MouseArea {
        anchors.fill: parent
        drag.target: box          // drag the Rectangle itself
        drag.axis: Drag.XAndYAxis
        drag.minimumX: 0
        drag.maximumX: parent.width - box.width
    }
}
```

---

## 6. Making the whole item clickable

```text
Rectangle (item to click)
├── Text           ← visual content (does NOT receive mouse events)
└── MouseArea      ← declared last → on top → receives the clicks
    anchors.fill: parent
```

- `MouseArea` **must be on top** of the visuals (declared after its siblings, or given a higher `z`) to receive the events.
- Clicking a `Text` does **not** make the parent clickable by itself — the `Text` doesn't handle mouse input; the `MouseArea` underneath/behind still needs to cover the area.
- If two `MouseArea`s overlap, the **topmost one** gets the click; enable `propagateComposedEvents` + `mouse.accepted = false` if it should pass through.
- Disable with `enabled: false` (e.g. while an animation runs) instead of hiding the area.

---

## 7. Common mistakes

- ❌ **Forgetting `anchors.fill: parent`** → the area is only its default `0 × 0` and nothing responds.
- ❌ **Declaring `MouseArea` before a covering sibling** → the sibling sits on top and blocks the clicks; declare it after or raise its `z`.
- ❌ **Expecting hover signals without `hoverEnabled: true`** → `entered` / `exited` never fire.
- ❌ **Expecting right-click with default settings** → add `Qt.RightButton` to `acceptedButtons`.
- ❌ **Using `mouse.button === Qt.LeftButton` as a "is left held" test** → `button` is the button of the event; use `mouse.buttons` for the held-state bitmask.
- ❌ **Hiding the visual state inside a binding and overwriting it in a handler** → e.g. `color: active ? … : …` is a binding; assigning `rect.color = "red"` in `onClicked` **breaks** that binding (see [05 — Property Bindings](../05.PropertyBindings/README.md#5-binding-vs-assignment)). Change the source property (`active`) instead.

---

## 8. Exercise

1. Add a second clickable `Rectangle` and make only the left button toggle its colour.
2. Make a rectangle draggable inside the window with `drag.target` and clamp it with `drag.minimumX` / `maximumX`.
3. Show a `Text` that follows the cursor while it is over the area (`onPositionChanged` + `hoverEnabled: true`).
4. Add `onWheel: (wheel) => …` to scale the rectangle with the mouse wheel.

---

**Previous:** [05 — Property Bindings](../05.PropertyBindings/README.md)  
**Next:** [07 — Qt Global Object](../07.QtGlobalObject/README.md)
