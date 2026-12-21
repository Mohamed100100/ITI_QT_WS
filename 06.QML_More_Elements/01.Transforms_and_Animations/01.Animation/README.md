# 01 — Animation

> **Goal:** animate item properties over time with explicit Qt Quick animations — `NumberAnimation`, `RotationAnimation` and `PropertyAnimation` — and control them with `running`, `loops`, `duration` and `easing`.

**The one-sentence version:**

> Declare an animation on a property (or with explicit `target`/`property`), set `from`, `to`, `duration` and `running`; `loops: Animation.Infinite` repeats it until you stop it, and you restore the original values yourself after stopping.

This topic is part of [chapter 06 — QML More Elements](../../README.md) — second topic in the [Transforms and Animations group](../README.md).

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

An **explicit animation** changes a property smoothly from one value to another over a duration. You declare it, decide when it runs (with `running` or `start()`/`stop()`), and the QML animation system updates the property on every frame.

The example uses three common animation types on the same box:

| Animation | Property | What it shows |
|---|---|---|
| `NumberAnimation on x` | `x` | Specialised numeric animation that slides the box left ↔ right |
| `RotationAnimation on rotation` | `rotation` | Specialised angle animation that spins the box continuously |
| `PropertyAnimation on scale` | `scale` | Generic animation that works on any property; here it pulses the size |

All three are declarations in the **`on <property>` form**:

```qml
NumberAnimation on x {
    from: 48
    to: 640
    duration: 2400
    loops: Animation.Infinite
    easing.type: Easing.InOutQuad
    running: root.running
}
```

The alternative **explicit form** names `target` and `property` and is typically created when you want to start/stop it yourself:

```qml
NumberAnimation {
    id: moveAnimation
    target: movingBox
    property: "x"
    from: 48
    to: 640
    duration: 2400
}
// later: moveAnimation.start() / moveAnimation.stop()
```

### The lifecycle of a declarative animation

1. The animation object exists as soon as the item is created.
2. While `running` is `false`, it does nothing (the property keeps its normal value).
3. When `running` becomes `true`, it captures `from` (or the current value if `from` is omitted), then interpolates towards `to` over `duration`.
4. With `loops: Animation.Infinite`, it restarts from `from` after reaching `to` until `running` becomes `false`.
5. When stopped, the property stays at its current value. That is why the Reset button explicitly restores `x`, `rotation` and `scale` after setting `running` to `false`.

### Explicit vs `Behavior`

This topic is about animations **you control**: they run only while `root.running` is true. The next topic, `Behavior`, runs an animation automatically whenever a property changes, without a `running` flag. Use explicit animations when the motion is an event of its own (start/stop/pause, one-shot, coordinated); use `Behavior` when a property should always transition smoothly.

The reference lesson `13.Animation/01.Animation` follows the same pattern: a `running` boolean property, `NumberAnimation on x` and `RotationAnimation on rotation` bound to it, and Start/Stop/Reset buttons. Note that the reference also has a commented/extra `PropertyAnimation on x`; here we avoid animating the same property twice and instead animate `scale` with `PropertyAnimation` so all three types are demonstrated cleanly.

---

## 2. Key properties and API

### Properties of animations (`Animation` / `PropertyAnimation`)

| Property | Type | Default | Meaning |
|---|---|---|---|
| `running` | `bool` | `false` | Whether the animation is currently active; you can bind it to a condition or call `start()`/`stop()` |
| `duration` | `int` | `250` ms | Length of one cycle from `from` to `to` |
| `from` | `var` (typed by animation) | current value | Starting value |
| `to` | `var` (typed by animation) | — | Ending value (required in practice for a meaningful animation) |
| `loops` | `int` | `1` | Number of cycles; `Animation.Infinite` repeats forever |
| `easing.type` | enum | `Easing.Linear` | Curve used to interpolate, e.g. `Easing.InOutQuad`, `Easing.OutCubic`, `Easing.OutBack` |
| `paused` | `bool` | `false` | Pauses/resumes a running animation without stopping it |
| `alwaysRunToEnd` | `bool` | `false` | If true, stopping lets the current cycle finish before stopping |

### Animation types in the example

| Type | Extra properties | Notes |
|---|---|---|
| `NumberAnimation` | numeric `from` / `to` | Optimised for `real`/`int` properties such as `x`, `y`, `width`, `opacity` |
| `RotationAnimation` | `direction` (`RotationAnimation.Clockwise`, `Counterclockwise`, `Shortest`, `Numerical`) | Handles rotation angles and continuous spinning |
| `PropertyAnimation` | `target`, `property`, `properties` (in explicit form) | Generic animation for any property; also supports the `on <property>` declarative form |
| `ColorAnimation` | colour `from` / `to` | Specialised for `color` properties (next-next topic) |

### Properties/state in `Main.qml`

| Member | Type | Initial | Purpose |
|---|---|---|---|
| `running` | `bool` | `false` | Single switch bound to all three animations' `running` property |
| `startAnimation()` | function | — | Sets `running = true` |
| `stopAnimation()` | function | — | Sets `running = false` |
| `resetAnimation()` | function | — | Stops, resets `x = 48`, `rotation = 0`, `scale = 1.0` |

The movement's `to` value is computed from the stage width:

```qml
to: Math.max(48, stage.width - movingBox.width - 48)
```

so the box stops before the right edge even when the window is resized to its minimum width.

---

## 3. Signals, methods and handlers

### Animation signals and methods

Every animation (including `NumberAnimation`, `RotationAnimation` and `PropertyAnimation`) inherits from `Animation`:

| Member | Kind | When to use it |
|---|---|---|
| `started()` → `onStarted` | signal | Log / react when the animation begins |
| `stopped()` → `onStopped` | signal | React when it is stopped (including `running = false`) |
| `finished()` → `onFinished` | signal | Run only when a finite animation completes its loops |
| `runningChanged()` → `onRunningChanged` | signal | Observe start/stop state |
| `start()` | method | Start an explicit (non-`on`-property) animation |
| `stop()` | method | Stop immediately at the current value |
| `restart()` | method | Stop and start again from the beginning |
| `pause()` / `resume()` | methods | Temporarily suspend and continue |
| `complete()` | method | Jump immediately to the end value |

### How the example controls them

```qml
property bool running: false

function startAnimation() {
    root.running = true     // all three animations start
}

function stopAnimation() {
    root.running = false    // all three pause where they are
}

function resetAnimation() {
    root.running = false    // stop first
    movingBox.x = 48        // then restore values
    movingBox.rotation = 0
    movingBox.scale = 1.0
}
```

The buttons' enabled state mirrors `root.running`:

```qml
Button {
    text: "Start animation"
    enabled: !root.running
    onClicked: root.startAnimation()
}
```

### `start()`/`stop()` vs `running`

Because the animations use the `on <property>` form attached to `movingBox`, they are controlled with the `running` property. If you need to trigger a one-shot animation from a click, an explicit animation id (`NumberAnimation { id: moveAnimation; target: movingBox; property: "x" }`) and `moveAnimation.start()` is often clearer. Both are shown in the README so you can recognise either style in real code.

---

## 4. How the example is built

### Project structure

```text
06.QML_More_Elements/
└── 01.Transforms_and_Animations/
    └── 01.Animation/
        ├── README.md
        └── example/
            ├── CMakeLists.txt   # Quick + QuickControls2 + QuickLayouts
            ├── main.cpp
            └── Main.qml         # animated box + start/stop/reset controls
```

### Layout of `Main.qml`

1. **Window and `running` state** — `property bool running: false` plus three small functions (`startAnimation`, `stopAnimation`, `resetAnimation`).
2. **Header** — title and explanation of the three animations.
3. **Stage card** (`id: stage`, `clip: true`) — card background and caption; contains `movingBox`.
4. **`movingBox`** — 96×96 rounded accent-blue rectangle with a centred label and three attached animations:
   - `NumberAnimation on x` (movement),
   - `RotationAnimation on rotation` (spin),
   - `PropertyAnimation on scale` (pulse).
5. **Controls card** — Start / Stop / Reset buttons, a colour-coded status label (`● Running` / `■ Stopped`), and an explanatory footnote.

### Why `running` is the single source of truth

All three animations bind `running: root.running`. That means:

- one click starts all three in sync;
- one click stops all three wherever they are;
- the status label and button enabled states are simple bindings to the same boolean.

`resetAnimation()` sets `running` to `false` **before** resetting `x`, `rotation` and `scale`, so the animations cannot overwrite the restored values on the next frame.

### Initial values

`movingBox` starts at `x: 48`, `y: 190`, with `rotation` defaulting to `0` and `scale` defaulting to `1.0`. The `from` values of the animations match those defaults; when Start is pressed the animation moves from 48 to the right boundary, rotates 0 → 360° and scales 1.0 → 1.25 repeatedly.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml) below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 01.Animation
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Animation — explicit QML animation types driven by a running flag.
//
// Three animations affect the same box:
//   NumberAnimation on x          -> moves left/right
//   RotationAnimation on rotation -> spins it
//   PropertyAnimation on scale    -> pulses its size
// Start, Stop and Reset buttons toggle `root.running` and restore values.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, animations.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 920
    height: 580
    minimumWidth: 720
    minimumHeight: 500
    visible: true
    title: qsTr("06.01 — Animation")
    color: "#12141c"

    // Single switch that starts or stops all three animations.
    property bool running: false

    // Start all animations together.
    function startAnimation() {
        root.running = true
    }

    // Stop them wherever they currently are.
    function stopAnimation() {
        root.running = false
    }

    // Stop and restore the box's starting position, rotation and scale.
    function resetAnimation() {
        root.running = false
        movingBox.x = 48
        movingBox.rotation = 0
        movingBox.scale = 1.0
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "Animation — drive properties over time"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "NumberAnimation on x moves the box, RotationAnimation on rotation spins it, and PropertyAnimation on scale makes it pulse. All three bind their running property to root.running."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // Stage card: the animated box.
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
                text: "Explicit animations on x, rotation and scale"
                color: "#7c86a8"
                font.pixelSize: 12
            }

            Rectangle {
                id: movingBox
                y: 190
                x: 48
                width: 96
                height: 96
                radius: 20
                color: "#7aa2f7"
                border.color: "#bb9af7"
                border.width: 2

                Label {
                    anchors.centerIn: parent
                    text: "animate"
                    color: "#12141c"
                    font.pixelSize: 12
                    font.bold: true
                }

                // NumberAnimation is the specialised numeric property animation.
                NumberAnimation on x {
                    from: 48
                    to: Math.max(48, stage.width - movingBox.width - 48)
                    duration: 2400
                    loops: Animation.Infinite
                    easing.type: Easing.InOutQuad
                    running: root.running
                }

                // RotationAnimation handles angles and spin direction.
                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 2400
                    loops: Animation.Infinite
                    direction: RotationAnimation.Clockwise
                    running: root.running
                }

                // PropertyAnimation can animate any property by name/on syntax.
                PropertyAnimation on scale {
                    from: 1.0
                    to: 1.25
                    duration: 1200
                    loops: Animation.Infinite
                    easing.type: Easing.InOutSine
                    running: root.running
                }
            }
        }

        // Controls card: start / stop / reset + status.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 132
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Start animation"
                        enabled: !root.running
                        onClicked: root.startAnimation()
                    }

                    Button {
                        text: "Stop animation"
                        enabled: root.running
                        onClicked: root.stopAnimation()
                    }

                    Button {
                        text: "Reset animation"
                        onClicked: root.resetAnimation()
                    }

                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignRight
                        text: root.running ? "● Running" : "■ Stopped"
                        color: root.running ? "#5fd39a" : "#9aa5ce"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "loops: Animation.Infinite makes each animation repeat until running becomes false. Reset stops the animations and restores x, rotation and scale."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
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
| `import QtQuick` | `Window`, `Rectangle`, `NumberAnimation`, `RotationAnimation`, `PropertyAnimation`, `Easing`. |
| `import QtQuick.Controls` | `Label`, `Button`. |
| `import QtQuick.Layouts` | `ColumnLayout`, `RowLayout`, `Layout.*`. |
| `Window { id: root ... }` | Dark window titled `06.01 — Animation`. |

### Functions

| Function | What it does |
|---|---|
| `startAnimation()` | Sets `root.running = true`, starting all bound animations. |
| `stopAnimation()` | Sets `root.running = false`, leaving the box at its current pose. |
| `resetAnimation()` | Stops the animations and restores `movingBox.x = 48`, `rotation = 0`, `scale = 1.0`. |

### Stage and animated box

| Part | What it does |
|---|---|
| `Rectangle { id: stage ... clip: true }` | Card with clipping so the box never draws outside the stage. |
| `Rectangle { id: movingBox ... }` | The animated item; its `x`, `rotation` and `scale` are changed by the animations. |
| `NumberAnimation on x { from: 48; to: ...; duration: 2400; loops: Animation.Infinite; easing.type: Easing.InOutQuad; running: root.running }` | Moves the box back and forth across the stage. |
| `RotationAnimation on rotation { from: 0; to: 360; duration: 2400; loops: Animation.Infinite; direction: RotationAnimation.Clockwise; running: root.running }` | Spins the box a full turn per cycle. |
| `PropertyAnimation on scale { from: 1.0; to: 1.25; duration: 1200; loops: Animation.Infinite; easing.type: Easing.InOutSine; running: root.running }` | Pulses the box size twice per movement cycle. |
| Inner `Label` | Text "animate" inside the box; rotated and scaled with its parent. |

### Controls card

| Part | What it does |
|---|---|
| Start `Button` | Disabled while running; `onClicked` calls `root.startAnimation()`. |
| Stop `Button` | Disabled while stopped; `onClicked` calls `root.stopAnimation()`. |
| Reset `Button` | Always enabled; `onClicked` calls `root.resetAnimation()`. |
| Status `Label` | `root.running ? "● Running" : "■ Stopped"`, coloured green or grey. |
| Footnote `Label` | Explains `loops: Animation.Infinite` and why Reset stops first. |

### CMake and `main.cpp`

| Part | What it does |
|---|---|
| `find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)` | Finds the modules needed by the example. |
| `qt_add_qml_module(... URI AnimationExample ...)` | Registers `Main.qml` in the module `AnimationExample`. |
| `engine.loadFromModule("AnimationExample", "Main")` | Loads `Main.qml` from `main.cpp`. |

---

## 7. Common mistakes

- ❌ **Forgetting `running` or never stopping.** `loops: Animation.Infinite` keeps running forever; without a stop condition the animation never ends.
- ❌ **Resetting a property while its animation is still running.** Set `running = false` first, then restore the original value.
- ❌ **Animating the same property with two animations.** For example `PropertyAnimation on x` plus `NumberAnimation on x` fight over `x`; animate one property with one animation (or use `SequentialAnimation`/`ParallelAnimation` deliberately later).
- ❌ **Expecting `stop()` to revert the property.** `stop()` leaves the property at its current value; restore the starting values yourself.
- ❌ **Using `duration` in seconds.** `duration` is in **milliseconds** (`2000` = 2 seconds).
- ❌ **Omitting `from` when restarting after a stop.** Without `from`, the animation starts from the current value; with `from`, every loop restarts from the declared start. Know which behaviour you want.
- ❌ **Using `PropertyAnimation` with `on x` and also giving it `target`/`property`.** In the `on <property>` form the target is implicit; only the explicit form uses `target` and `property`.
- ❌ **Assuming a finite animation started with `start()` runs again automatically.** A one-shot animation must be started again (or use `loops > 1` / `running`).

---

## 8. Exercise

1. **Change the timing:** set all three `duration` values to `800` ms and observe how the relative speeds change.
2. **Use explicit animations:** create `NumberAnimation { id: moveAnim; target: movingBox; property: "x"; ... }` at window level and start/stop it from the buttons instead of the `on x` form.
3. **Pause and resume:** add a "Pause" button that toggles `paused` on a single animation or uses `pause()` / `resume()` on explicit animations.
4. **Add a one-shot animation:** add a "Jump" button that starts a 300 ms `NumberAnimation` on `movingBox.y` to the stage bottom and back; disable it while `root.running` is true.
5. **Show a finished signal:** attach `onFinished: console.log("cycle finished")` to a non-looping animation and verify it does not fire every loop for `Animation.Infinite` (only `loops` completion ends it).
6. **Easing comparison:** add a `ComboBox` with `Easing.Linear`, `Easing.InOutQuad`, `Easing.OutBack`, and bind each animation's `easing.type` to the selected value.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between `NumberAnimation` and `PropertyAnimation`?** | `PropertyAnimation` is generic and works on any property; `NumberAnimation` is a specialised numeric animation. Both can be used with `on <property>` or explicit `target`/`property`. |
| **What is `RotationAnimation` for?** | Animating angles; it adds `direction` for choosing clockwise/counterclockwise/shortest rotation. |
| **How do I loop forever?** | `loops: Animation.Infinite`. |
| **How do I stop an animation?** | Set its `running` property to `false`, or call `stop()` on an explicit animation. The property stays at its current value. |
| **Why restore `x`/`rotation`/`scale` manually?** | Stopping does not reset values; the Reset function sets `running = false` and then assigns the original values. |
| **What does `from`/`to` do?** | They define the start and end values of one animation cycle. If `from` is omitted, the animation uses the current value. |
| **How do I pause instead of stop?** | Bind/set `paused: true` or call `pause()`/`resume()` on explicit animations. |
| **Do animations block the UI?** | No — they are driven by the QML animation engine asynchronously; click handlers keep working. |
| **Why is `PropertyAnimation on scale` not conflicting with the other two?** | Each animates a different property (`x`, `rotation`, `scale`) on the same box. |

---

**Previous:** [00 — Transforms](../00.Transforms/README.md)  
**Next:** [02 — Behavior](../02.Behavior/README.md)
