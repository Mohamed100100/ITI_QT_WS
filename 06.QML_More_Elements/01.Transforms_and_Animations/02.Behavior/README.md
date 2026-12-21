# 02 — Behavior

> **Goal:** animate property changes automatically by attaching `Behavior on <property>` blocks to an item, so movement, color and scale transitions happen without manually starting animations.

**The one-sentence version:**

> `Behavior on <property> { NumberAnimation { ... } }` runs its animation automatically whenever that property changes — from a click, a button or a binding — with no `start()`, `stop()` or `running` flag.

This topic is part of [chapter 06 — QML More Elements](../../README.md) — third topic in the [Transforms and Animations group](../README.md).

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

A **`Behavior`** is an implicit animation attached to a property. Instead of creating an animation and starting it yourself, you tell Qt Quick: *"whenever this property changes, animate the change with this animation."*

```qml
Rectangle {
    id: movingTile

    Behavior on x {
        NumberAnimation {
            duration: 420
            easing.type: Easing.OutCubic
        }
    }
}
```

Now any code that changes `movingTile.x` — a button, a mouse click, a slider, or a binding updating because `root.targetX` changed — moves the tile smoothly from the old `x` to the new `x` over 420 ms.

### How `Behavior` differs from explicit animations

| | Explicit animation (previous topic) | `Behavior` (this topic) |
|---|---|---|
| Trigger | You set `running` or call `start()` | Any change to the decorated property |
| Start/stop control | `running`, `start()`, `stop()`, `pause()` | No direct start/stop; disable with `enabled: false` |
| Target property | Named in `on <property>` or `target`/`property` | The property named in `Behavior on <property>` |
| Good for | One-off effects, sequences, controlled motion | Consistent smooth transitions for state changes |

### Behavior in the example

The tile in `Main.qml` declares four behaviors:

```qml
Behavior on x { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }
Behavior on color { ColorAnimation { duration: 500 } }
Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
```

- **Click the stage** → `moveTo()` updates `root.targetX` / `root.targetY`; the tile's `x`/`y` bindings update and the two `Behavior`s glide the tile to the new target.
- **Click "Switch to green"** → toggles `root.highlight`; the tile's `color` binding changes and `Behavior on color` cross-fades it.
- **Click "Enlarge tile"** → toggles `root.enlarged`; `Behavior on scale` animates the scale change.

No animation id or `running` property is involved: `Behavior` is entirely declarative.

### One `Behavior` per property

Each property can have only one `Behavior`. If you attach two `Behavior on x` blocks to the same item, they conflict. To run multiple things when a property changes, animate other properties as well or combine nested `SequentialAnimation`/`ParallelAnimation` inside that single behavior.

The reference lesson `13.Animation/02.Behavior` demonstrates the same mechanism with a `Behavior on x` containing a `NumberAnimation`, and a `MouseArea` click assigning `containedRectId.x = mouse.x`.

---

## 2. Key properties and API

### `Behavior` properties

| Property | Type | Default | Meaning |
|---|---|---|---|
| `enabled` | `bool` | `true` | Turns the implicit animation on or off; when `false`, changes apply instantly |
| `animation` (default child) | `Animation` | — | The animation used for changes; usually written as a child object such as `NumberAnimation { ... }` or `ColorAnimation { ... }` |

The property being decorated is written in the syntax itself: `Behavior on x`, `Behavior on y`, `Behavior on color`, `Behavior on scale`, `Behavior on opacity`, `Behavior on rotation`, and so on.

### Which animation should go inside?

| Property type | Typical animation inside the `Behavior` |
|---|---|
| Numeric properties (`x`, `y`, `width`, `height`, `scale`, `opacity`, `rotation`) | `NumberAnimation` (or `PropertyAnimation`) |
| `color` | `ColorAnimation` |
| Other value types | `PropertyAnimation` or a type-specific animation |

### State in `Main.qml`

| Member | Type | Initial | Purpose |
|---|---|---|---|
| `targetX` / `targetY` | `real` | `40` | Target top-left position of the tile; `x`/`y` are bound to these |
| `highlight` | `bool` | `false` | Toggles the tile colour between accent blue and green |
| `enlarged` | `bool` | `false` | Toggles the tile scale between `1.0` and `1.25` |
| `moveTo(centerX, centerY)` | function | — | Converts a click point to a clamped top-left position and writes `targetX`/`targetY` |

### The tile bindings

```qml
Rectangle {
    id: movingTile

    x: root.targetX
    y: root.targetY
    color: root.highlight ? "#5fd39a" : "#7aa2f7"
    scale: root.enlarged ? 1.25 : 1.0

    // Behaviors here...
}
```

All four animated properties are **bindings** to root state. When the state changes, the binding produces a new value, and that change is exactly what `Behavior` intercepts and animates.

---

## 3. Signals, methods and handlers

### Behavior has no start/stop signals of its own

`Behavior` is not an animation you trigger; it listens to changes of the decorated property. The relevant member is `enabled` (with `enabledChanged`), and the underlying property's change signal (for example `xChanged`) is what triggers the behavior.

### User input handling in the example

The stage uses a `MouseArea` on top of the tile to receive clicks and convert the click position to a target:

```qml
MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: function(mouse) {
        root.moveTo(mouse.x, mouse.y)
    }
}
```

`moveTo()` clamps the target so the whole tile stays inside the stage:

```qml
function moveTo(centerX, centerY) {
    root.targetX = Math.max(16, Math.min(stage.width - movingTile.width - 16,
                                          centerX - movingTile.width / 2))
    root.targetY = Math.max(16, Math.min(stage.height - movingTile.height - 16,
                                          centerY - movingTile.height / 2))
}
```

Then the buttons toggle the other state:

```qml
Button {
    text: root.highlight ? "Switch to blue" : "Switch to green"
    onClicked: root.highlight = !root.highlight
}

Button {
    text: root.enlarged ? "Shrink tile" : "Enlarge tile"
    onClicked: root.enlarged = !root.enlarged
}
```

### Temporarily disabling a Behavior

Set `enabled` on the behavior to bypass animation:

```qml
Behavior on x {
    enabled: !root.instantMode
    NumberAnimation { duration: 420 }
}
```

When `enabled` is `false`, `x` jumps immediately to its new value; re-enabling animates future changes again. This is useful for reset buttons: if you want "Reset" to snap instantly while clicks stay animated, bind the behavior's `enabled` to a temporary flag or assign the value while disabled.

### Built-in and custom signals

When the tile's properties change, their standard change signals fire (`onXChanged`, `onYChanged`, `onColorChanged`, `onScaleChanged`). `Behavior` runs between the property's change and the next frame — it does not replace the change signal; it simply animates the painted value while the logical property already has its new value. Keep side effects in property/state handlers, not inside animation code.

---

## 4. How the example is built

### Project structure

```text
06.QML_More_Elements/
└── 01.Transforms_and_Animations/
    └── 02.Behavior/
        ├── README.md
        └── example/
            ├── CMakeLists.txt   # Quick + QuickControls2 + QuickLayouts
            ├── main.cpp
            └── Main.qml         # clickable stage + tile with four Behaviors
```

### Layout of `Main.qml`

1. **Window and state** — `targetX`, `targetY`, `highlight`, `enlarged`, and the helper `moveTo()`.
2. **Header** — title and explanation that no animation is started manually.
3. **Stage card** (`id: stage`) — dark card with clipping, a caption label, the `movingTile` with four `Behavior` blocks, and a `MouseArea` declared last so it sits on top.
4. **Controls card** — current target coordinates, three buttons (toggle colour, toggle scale, reset), and an explanation of which animation type each Behavior uses.

### Why the tile's positions are bindings

The tile does not assign `x` directly in the click handler. Instead:

- `MouseArea.onClicked` → `root.moveTo(...)` → updates `root.targetX` / `targetY`;
- `movingTile.x` and `movingTile.y` are bound to `root.targetX` / `targetY`;
- when those bindings re-evaluate, the new values trigger `Behavior on x` / `Behavior on y`.

This is the standard Qt Quick pattern: **state lives in the parent, child properties are bindings, Behavior animates the resulting property changes**. It also means the Reset button only has to set state back to its defaults and the tile glides home.

### Why `MouseArea` is declared after the tile

QML siblings are stacked in declaration order: later siblings draw on top and receive mouse events first. Declaring the `MouseArea` after `movingTile` inside the stage makes it cover the whole stage, including the tile, so clicking the tile itself also moves it. The tile has no mouse handlers that could swallow the click.

### Clamping inside the stage

The tile is 96×96 and clamping uses `16` px padding around the stage edges, so even the enlarged `scale: 1.25` tile stays comfortably inside the visible card. Scaling does not change `width`, so the clamp uses the unscaled `movingTile.width` — remember transforms do not affect layout geometry.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml) below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 02.Behavior
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Behavior — implicit animation whenever a property changes.
//
// Each Behavior on <property> wraps an animation that QML runs automatically
// every time that property is assigned or its binding produces a new value.
// Click the stage to move the tile; the buttons change its color and scale.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, MouseArea.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 900
    height: 600
    minimumWidth: 700
    minimumHeight: 520
    visible: true
    title: qsTr("06.02 — Behavior")
    color: "#12141c"

    // Target position of the tile. The stage click updates these values.
    property real targetX: 40
    property real targetY: 40

    // State toggled by the buttons.
    property bool highlight: false
    property bool enlarged: false

    // Move the tile centre towards a point, clamping it inside the stage.
    function moveTo(centerX, centerY) {
        root.targetX = Math.max(16, Math.min(stage.width - movingTile.width - 16,
                                              centerX - movingTile.width / 2))
        root.targetY = Math.max(16, Math.min(stage.height - movingTile.height - 16,
                                              centerY - movingTile.height / 2))
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "Behavior — animate implicitly on change"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "No animation is started by hand here. Every assignment to x, y, color or scale is animated because the tile declares a Behavior on each property."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Stage card: click anywhere to move the tile.
            Rectangle {
                id: stage
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                clip: true

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "Click anywhere in the stage — the tile glides there"
                    color: "#7c86a8"
                    font.pixelSize: 12
                }

                // The tile with one Behavior per animated property.
                Rectangle {
                    id: movingTile
                    width: 96
                    height: 96
                    radius: 18
                    x: root.targetX
                    y: root.targetY
                    color: root.highlight ? "#5fd39a" : "#7aa2f7"
                    scale: root.enlarged ? 1.25 : 1.0

                    // Implicit horizontal movement animation.
                    Behavior on x {
                        NumberAnimation {
                            duration: 420
                            easing.type: Easing.OutCubic
                        }
                    }

                    // Implicit vertical movement animation.
                    Behavior on y {
                        NumberAnimation {
                            duration: 420
                            easing.type: Easing.OutCubic
                        }
                    }

                    // Implicit color transition.
                    Behavior on color {
                        ColorAnimation {
                            duration: 500
                        }
                    }

                    // Implicit scale transition.
                    Behavior on scale {
                        NumberAnimation {
                            duration: 260
                            easing.type: Easing.OutBack
                        }
                    }

                    Label {
                        anchors.centerIn: parent
                        text: "tile"
                        color: "#12141c"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                // MouseArea declared last sits on top and receives every click.
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(mouse) {
                        root.moveTo(mouse.x, mouse.y)
                    }
                }
            }

            // Controls card: toggle color/scale and reset.
            Rectangle {
                Layout.preferredWidth: 290
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        text: "Try each Behavior"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Target: (" + Math.round(root.targetX) + ", "
                              + Math.round(root.targetY) + ")"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    Button {
                        Layout.fillWidth: true
                        text: root.highlight ? "Switch to blue" : "Switch to green"
                        onClicked: root.highlight = !root.highlight
                    }

                    Button {
                        Layout.fillWidth: true
                        text: root.enlarged ? "Shrink tile" : "Enlarge tile"
                        onClicked: root.enlarged = !root.enlarged
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Reset tile"
                        onClicked: {
                            root.highlight = false
                            root.enlarged = false
                            root.targetX = 40
                            root.targetY = 40
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        text: "Behavior on x and y use NumberAnimation, Behavior on color uses ColorAnimation, and Behavior on scale uses NumberAnimation."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
```

---

## 6. Line by line

### Imports and window

| Part | What it does |
|---|---|
| `import QtQuick` | `Window`, `Rectangle`, `MouseArea`, `NumberAnimation`, `ColorAnimation`. |
| `import QtQuick.Controls` | `Label`, `Button`. |
| `import QtQuick.Layouts` | `ColumnLayout`, `RowLayout`, `Layout.*`. |
| `Window { id: root ... }` | Dark window titled `06.02 — Behavior`. |

### State and helper

| Part | What it does |
|---|---|
| `property real targetX: 40` / `targetY: 40` | Target position; the tile's `x`/`y` bind to these. |
| `property bool highlight: false` | Selects between accent blue and success green. |
| `property bool enlarged: false` | Selects between scale `1.0` and `1.25`. |
| `moveTo(centerX, centerY)` | Converts a click centre to clamped top-left coordinates and stores them in `targetX`/`targetY`. |

### Stage and tile

| Part | What it does |
|---|---|
| `Rectangle { id: stage ... clip: true }` | Clips the tile inside the card. |
| Caption `Label` | Instruction text at the top-left of the stage. |
| `Rectangle { id: movingTile ... }` | 96×96 rounded tile. `x`, `y`, `color` and `scale` are bindings to root state. |
| `Behavior on x { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }` | Animates horizontal movements. |
| `Behavior on y { ... }` | Animates vertical movements. |
| `Behavior on color { ColorAnimation { duration: 500 } }` | Cross-fades the colour change. |
| `Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack } }` | Animates growing/shrinking. |
| `MouseArea { anchors.fill: parent; onClicked: function(mouse) { root.moveTo(mouse.x, mouse.y) } }` | Captures clicks on the whole stage and passes the local pointer coordinates to `moveTo()`. |

### Controls card

| Part | What it does |
|---|---|
| Target `Label` | Shows the current clamped `targetX`/`targetY`. |
| "Switch to..." `Button` | Toggles `root.highlight`; the colour binding triggers `Behavior on color`. |
| "Enlarge/Shrink" `Button` | Toggles `root.enlarged`; the scale binding triggers `Behavior on scale`. |
| "Reset tile" `Button` | Restores `highlight = false`, `enlarged = false`, `targetX = 40`, `targetY = 40`; the tile animates back to its starting corner. |
| Explanation `Label` | Summarises which animation is inside each Behavior. |

### CMake and `main.cpp`

| Part | What it does |
|---|---|
| `find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)` | Finds the modules needed by the example. |
| `qt_add_qml_module(... URI BehaviorExample ...)` | Registers `Main.qml` in the module `BehaviorExample`. |
| `engine.loadFromModule("BehaviorExample", "Main")` | Loads `Main.qml` from `main.cpp`. |

---

## 7. Common mistakes

- ❌ **Attaching two `Behavior on x` blocks to the same item.** One property supports one behavior; combine animations inside a single `SequentialAnimation`/`ParallelAnimation` if needed.
- ❌ **Expecting `Behavior` to animate the initial value.** It reacts to *changes* after creation; setting initial values does not animate.
- ❌ **Putting the `Behavior` in the wrong item.** `Behavior on x` must be a child of the item whose `x` changes (`movingTile`); placing it on the parent does nothing for the child.
- ❌ **Using `NumberAnimation` inside `Behavior on color`.** Use `ColorAnimation` (or `PropertyAnimation`) for colour properties.
- ❌ **Assigning the animated property and also animating it explicitly.** An explicit animation plus a `Behavior` on the same property fight over the value; choose one.
- ❌ **Trying to call `start()` on a `Behavior`.** It has no start method; it runs whenever the property changes. Use an explicit animation if you need manual control.
- ❌ **Forgetting that bindings are what trigger it.** If you assign `x` once directly, `Behavior` animates that change; if you want state-driven motion, keep the binding to the parent state.
- ❌ **Assuming transforms affect clamping/geometry.** `scale` changes the painted size only; clamping uses `width`/`height`.

---

## 8. Exercise

1. **Add `Behavior on rotation`:** add a "Rotate 15°" button that increments a `rotation` state property, then bind `movingTile.rotation` to it and wrap the change in `Behavior on rotation { NumberAnimation { duration: 300 } }`.
2. **Instant reset:** add a `property bool instant: false`; bind each Behavior's `enabled: !root.instant`, set `instant = true` in the Reset handler, reset the state, then set `instant = false` — verify the reset snaps while clicks still animate.
3. **Click-to-colour:** make every stage click also toggle `root.highlight`; observe that `Behavior on color` and the position behaviors run together.
4. **Animate opacity:** add a "Hide/Show" button toggling `visible`/`opacity` state; note that `visible` is boolean and does not animate with `NumberAnimation`, while `opacity` does.
5. **Compare with explicit animation:** disable one Behavior and write an explicit `NumberAnimation` started from the click handler instead; compare which approach is simpler for a one-off animation.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is `Behavior on x`?** | A declaration that Qt Quick should animate every change of the item's `x` property using the animation inside the block. |
| **When does the animation run?** | Whenever the property changes — from a binding update, a JavaScript assignment, or user interaction. |
| **Do I need `start()` or `running`?** | No; `Behavior` is implicit. Use explicit animations if you need manual start/stop control. |
| **How do I turn it off temporarily?** | Set `enabled: false` on the Behavior; changes then apply instantly. |
| **Can I use `ColorAnimation` inside a Behavior?** | Yes — `Behavior on color { ColorAnimation { duration: 500 } }` is the standard pattern for colour transitions. |
| **Why is the MouseArea declared last in the stage?** | Later siblings are on top, so it captures clicks across the whole stage including over the tile. |
| **Why does the tile move even though I only change `targetX`?** | Its `x` is bound to `root.targetX`; changing the state updates the binding, and `Behavior on x` animates that property change. |
| **Why doesn't the tile immediately teleport?** | The logical `x` value changes immediately, but the behavior interpolates the painted value over its duration. |
| **Can I animate multiple properties in one Behavior?** | No — one Behavior per property; use a nested `ParallelAnimation` inside the Behavior if one property's change should coordinate several animations on other properties. |

---

**Previous:** [01 — Animation](../01.Animation/README.md)  
**Next:** [03 — ColorAnimation](../03.ColorAnimation/README.md)
