# 03 — ColorAnimation

> **Goal:** animate a `color` property smoothly between two colours with `ColorAnimation`, using either an explicit target/property animation or an attached `ColorAnimation on color`, and restart it cleanly with a new target.

**The one-sentence version:**

> `ColorAnimation` interpolates a colour property from `from` to `to` over `duration`; name `target` and `property: "color"` in the explicit form, or use `ColorAnimation on color` attached to the item.

This topic is part of [chapter 06 — QML More Elements](../../README.md) — fourth topic in the [Transforms and Animations group](../README.md).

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

`ColorAnimation` is the specialised `PropertyAnimation` for `color` properties. It blends each colour channel from a starting colour to an ending colour across `duration` milliseconds.

### Two ways to write it

**1. Explicit animation (used in the example):**

```qml
ColorAnimation {
    id: colorAnimation
    target: swatch
    property: "color"
    duration: 900
    easing.type: Easing.InOutQuad

    onFinished: root.status = "Finished → " + root.targetName
}
```

Here the animation is a separate object: it names the `target` item and the `property` string (`"color"`), and you decide when to run it. `from` and `to` can be declared statically or assigned right before `start()` as the example does.

**2. Attached form (`on color`):**

```qml
Rectangle {
    id: swatch
    color: "#7aa2f7"

    ColorAnimation on color {
        from: "#7aa2f7"
        to: "#5fd39a"
        duration: 900
    }
}
```

The attached form belongs to the item whose `color` it animates and starts automatically when created (or when `running` becomes true). It is concise for a fixed one-time transition, while the explicit form is better when you repeatedly change the target colour.

### Animating from the current colour

In the example each palette button calls:

```qml
function animateTo(nextColor, name) {
    root.targetName = name
    colorAnimation.stop()
    colorAnimation.from = swatch.color   // current colour, even mid-transition
    colorAnimation.to = nextColor
    colorAnimation.start()
    root.status = "Animating to " + name + " …"
}
```

Setting `from` to `swatch.color` makes each new transition begin exactly where the previous one stopped, so clicking buttons quickly produces a smooth chain rather than snapping back to a fixed starting colour. `colorAnimation.stop()` first guarantees the animation is in a known state before restarting.

The reference lesson `13.Animation/03.ColorAnimation` declares a `ColorAnimation` with `property: "color"`, `target: rectId`, `from: "white"`, `to: "black"` and starts it from a click. This example keeps the same explicit structure and adds a palette of targets and `onFinished` feedback.

---

## 2. Key properties and API

### `ColorAnimation` properties

| Property | Type | Default | Meaning |
|---|---|---|---|
| `target` | `Item` / `Object` | — | Item whose colour property is animated (explicit form) |
| `property` | `string` | — | Name of the colour property to animate, usually `"color"` (explicit form) |
| `from` | `color` | current value | Starting colour; can be assigned before `start()` |
| `to` | `color` | — | Target colour |
| `duration` | `int` | `250` ms | Transition length |
| `easing.type` | enum | `Easing.Linear` | Interpolation curve, e.g. `Easing.InOutQuad` |
| `running` | `bool` | `false` | Whether the animation is active |
| `loops` | `int` | `1` | Number of repetitions; `Animation.Infinite` repeats forever |

`ColorAnimation` inherits from `PropertyAnimation` and `Animation`, so it also supports `alwaysRunToEnd`, `paused`, and the animation signals/methods listed below.

### The attached syntax

| Syntax | Meaning |
|---|---|
| `ColorAnimation on color { ... }` | Attached to the parent item's `color` property; no `target` or `property` needed |
| `ColorAnimation { target: swatch; property: "color" ... }` | Standalone animation object; can be started/stopped and targeted dynamically |

### State and palette in `Main.qml`

| Member | Type | Purpose |
|---|---|---|
| `status` | `string` | Text feedback under the swatch; updated in `animateTo()` and `onFinished` |
| `targetName` | `string` | Label shown on the swatch for the colour being animated to |
| `animateTo(nextColor, name)` | function | Stops the animation, sets `from` to the current `swatch.color`, sets `to`, starts and updates status |
| Palette buttons | `Button`s | Call `animateTo()` with accent blue, success green, amber and pink |
| `swatch` | `Rectangle` | The animated target; starts at `"#7aa2f7"` |

### Why `from` comes from `swatch.color`

The swatch's colour is controlled by the animation while it runs. Reading `swatch.color` after `stop()` gives the colour currently on screen, whether the previous animation had finished or was interrupted halfway. Assigning that to `colorAnimation.from` before setting `to` and starting produces a seamless transition from wherever the swatch currently is.

---

## 3. Signals, methods and handlers

### Animation members inherited from `Animation`

| Member | Kind | Meaning for `ColorAnimation` |
|---|---|---|
| `started()` → `onStarted` | signal | The colour transition began |
| `stopped()` → `onStopped` | signal | The transition was stopped before finishing |
| `finished()` → `onFinished` | signal | The transition completed all loops |
| `runningChanged()` → `onRunningChanged` | signal | `running` changed (start/stop) |
| `start()` | method | Begin interpolating from `from` to `to` |
| `stop()` | method | Stop at the current colour |
| `restart()` | method | Stop and start again from `from` |
| `pause()` / `resume()` | methods | Temporarily suspend/resume |
| `complete()` | method | Jump immediately to the `to` colour |

### The example's trigger and completion handler

```qml
ColorAnimation {
    id: colorAnimation
    target: swatch
    property: "color"
    duration: 900
    easing.type: Easing.InOutQuad
    onFinished: root.status = "Finished → " + root.targetName
}

Button {
    text: "Success green (#5fd39a)"
    onClicked: root.animateTo("#5fd39a", "Success green")
}
```

`onFinished` runs only when the animation completes its full run — if another colour button is clicked mid-transition, `animateTo()` calls `stop()`, sets new `from`/`to`, and starts again, so the status is updated to the new "Animating to …" message from the function rather than from the interrupted animation.

### Why the explicit animation is at window level

The `ColorAnimation` object is declared directly under the `Window`, alongside the swatch id it targets. It can still reference `swatch` because ids are visible throughout the QML component file. Keeping it at window level also makes it obvious that the animation is a reusable, controllable object rather than a property decoration. Remember to call `stop()` before reassigning `from` and `to` if a previous run may still be active; `start()` alone while running can be unpredictable depending on state.

### Property change signal

Assigning the swatch's `color` from the animation emits `colorChanged` on the `Rectangle` every frame. Avoid putting expensive or state-changing logic in `onColorChanged`; use the animation's `onFinished` handler for end-of-transition work instead.

---

## 4. How the example is built

### Project structure

```text
06.QML_More_Elements/
└── 01.Transforms_and_Animations/
    └── 03.ColorAnimation/
        ├── README.md
        └── example/
            ├── CMakeLists.txt   # Quick + QuickControls2 + QuickLayouts
            ├── main.cpp
            └── Main.qml         # swatch + explicit ColorAnimation + palette buttons
```

### Layout of `Main.qml`

1. **Window and state** — `status` and `targetName` strings plus `animateTo(nextColor, name)`.
2. **Header** — title and explanation of `ColorAnimation`.
3. **Left preview card** — "Animated swatch" label, a large `Rectangle { id: swatch }` whose `color` is the animation target, and the `status` label under it.
4. **Right controls card** — four palette buttons (accent blue, success green, amber, pink) and a note explaining the explicit `target` / `property` configuration.
5. **`ColorAnimation` object** — declared at window level with `target: swatch`, `property: "color"`, `duration: 900`, easing and an `onFinished` handler.

### How a colour change flows

```text
Palette Button clicked
        │
        ▼
root.animateTo("#5fd39a", "Success green")
        │
        ├── colorAnimation.stop()
        ├── colorAnimation.from = swatch.color   (wherever the swatch is now)
        ├── colorAnimation.to   = "#5fd39a"
        ├── colorAnimation.start()
        └── root.status = "Animating to Success green …"
        │
        ▼
every frame: ColorAnimation updates swatch.color
        │
        ▼
onFinished → root.status = "Finished → Success green"
```

The swatch's colour is never bound to a separate `root.selectedColor` property here — the animation itself is the single writer of `swatch.color`. That avoids a common conflict where a binding and an animation both try to control the same property.

### Colours and contrast

The swatch label uses dark text (`#12141c`) so it stays readable on all four palette colours (blue, green, amber, pink) and on the initial accent blue. The animation interpolates through intermediate blended colours; because all destinations are light/medium brightness, the dark label remains legible throughout.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml) below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 03.ColorAnimation
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : ColorAnimation — animate a colour property between two values.
//
// One explicit ColorAnimation names its target and property. Each button
// changes the target colour, copies the current swatch colour into `from`,
// sets `to`, and restarts the animation.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, ColorAnimation.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 880
    height: 560
    minimumWidth: 680
    minimumHeight: 480
    visible: true
    title: qsTr("06.03 — ColorAnimation")
    color: "#12141c"

    // Feedback text shown under the swatch.
    property string status: "Idle — pick a palette colour"
    property string targetName: "Accent blue"

    // Stop any running animation, start from the current colour, animate to
    // the requested target colour.
    function animateTo(nextColor, name) {
        root.targetName = name
        colorAnimation.stop()
        colorAnimation.from = swatch.color
        colorAnimation.to = nextColor
        colorAnimation.start()
        root.status = "Animating to " + name + " …"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "ColorAnimation — interpolate a color property"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "ColorAnimation blends from one colour to another over its duration. Here one explicit animation targets the swatch's color property and is restarted with a new target on every click."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Preview card: the animated swatch.
            Rectangle {
                Layout.fillWidth: true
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
                        text: "Animated swatch"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    // The swatch's `color` property is the animation target.
                    Rectangle {
                        id: swatch
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 12
                        color: "#7aa2f7"
                        border.color: "#2f3547"
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: root.targetName
                            color: "#12141c"
                            font.pixelSize: 16
                            font.bold: true
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.status
                        color: "#e79ac4"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // Controls card: choose a target colour.
            Rectangle {
                Layout.preferredWidth: 300
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 10

                    Label {
                        Layout.fillWidth: true
                        text: "Choose the target colour"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Accent blue (#7aa2f7)"
                        onClicked: root.animateTo("#7aa2f7", "Accent blue")
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Success green (#5fd39a)"
                        onClicked: root.animateTo("#5fd39a", "Success green")
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Amber (#ffd166)"
                        onClicked: root.animateTo("#ffd166", "Amber")
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Pink (#e79ac4)"
                        onClicked: root.animateTo("#e79ac4", "Pink")
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        text: "The animation declares target: swatch and property: \"color\". animateTo() sets from/to and restarts it from the current colour."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }

    // Explicit ColorAnimation: it is not attached to a property, so it names
    // its target and property. from/to are assigned in animateTo().
    ColorAnimation {
        id: colorAnimation
        target: swatch
        property: "color"
        duration: 900
        easing.type: Easing.InOutQuad
        onFinished: root.status = "Finished → " + root.targetName
    }
}
```

---

## 6. Line by line

### Imports and window

| Part | What it does |
|---|---|
| `import QtQuick` | `Window`, `Rectangle`, `ColorAnimation`, `Easing`. |
| `import QtQuick.Controls` | `Label`, `Button`. |
| `import QtQuick.Layouts` | `ColumnLayout`, `RowLayout`, `Layout.*`. |
| `Window { id: root ... }` | Dark window titled `06.03 — ColorAnimation`. |

### State and function

| Part | What it does |
|---|---|
| `property string status: "Idle — pick a palette colour"` | Feedback shown under the swatch. |
| `property string targetName: "Accent blue"` | Label shown inside the swatch for the current target. |
| `animateTo(nextColor, name)` | Updates `targetName`, stops the animation, copies the current `swatch.color` into `colorAnimation.from`, sets `to`, calls `start()` and updates `status`. |

### Swatch card

| Part | What it does |
|---|---|
| Preview card `Rectangle` | Dark surface card with border and rounded corners. |
| `Rectangle { id: swatch ... }` | The animated rectangle; initial `color: "#7aa2f7"`. Its `color` is written by the `ColorAnimation`. |
| Label inside swatch | Shows `root.targetName` in dark text centred on the swatch. |
| Status `Label` | Shows `root.status`, so users see animation start and finish feedback. |

### Controls card

| Part | What it does |
|---|---|
| Heading `Label` | "Choose the target colour". |
| Four palette `Button`s | Each calls `root.animateTo(hexColor, humanName)` with a different target colour and name. |
| Explanation `Label` | Reminds the reader that the animation declares `target: swatch` and `property: "color"`. |

### `ColorAnimation` block

| Part | What it does |
|---|---|
| `ColorAnimation { id: colorAnimation }` | Explicit animation object at window scope. |
| `target: swatch` | Names the rectangle whose colour is animated. |
| `property: "color"` | Names the colour property on that target (required in explicit form). |
| `duration: 900` | Each transition takes 900 ms. |
| `easing.type: Easing.InOutQuad` | Eases in and out for a smooth start and finish. |
| `onFinished` | Updates `root.status` with the final target name when the animation completes. |

### CMake and `main.cpp`

| Part | What it does |
|---|---|
| `find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)` | Finds the modules needed by the example. |
| `qt_add_qml_module(... URI ColorAnimationExample ...)` | Registers `Main.qml` in the module `ColorAnimationExample`. |
| `engine.loadFromModule("ColorAnimationExample", "Main")` | Loads `Main.qml` from `main.cpp`. |

---

## 7. Common mistakes

- ❌ **Omitting `target` or `property` in the explicit form.** An unattached `ColorAnimation` needs both; the attached form `ColorAnimation on color` supplies them implicitly.
- ❌ **Animating a property that is also bound elsewhere.** If `color: root.selectedColor` is a binding and the animation writes `color`, they conflict; let the animation own the colour property or animate a dedicated swatch.
- ❌ **Not stopping before changing `from`/`to` and restarting.** Call `stop()` first (or use `restart()`) so the new transition starts from a predictable state — the example reads the current `swatch.color` into `from`.
- ❌ **Hard-coding `from` to the initial colour every time.** Clicking another palette button mid-transition would snap back to that fixed start; copy the current colour instead for smooth chaining.
- ❌ **Using `NumberAnimation` for a `color` property.** Use `ColorAnimation`; `NumberAnimation` is for numeric properties.
- ❌ **Putting `onFinished` logic on every interrupted animation.** `onFinished` fires when a run completes; if you stop and restart, the interrupted run does not complete. Set intermediate status in `animateTo()` and final status in `onFinished`.
- ❌ **Confusing `duration` units.** Milliseconds — `900` is 0.9 seconds.
- ❌ **Using `property: "colour"` or the wrong name.** The property string must match the target's actual property name, usually `"color"`.

---

## 8. Exercise

1. **Add another palette colour:** add a violet button (`"#bb9af7"`) calling `root.animateTo("#bb9af7", "Violet")`.
2. **Try the attached form:** create a second small rectangle with `ColorAnimation on color { from: "#7aa2f7"; to: "#5fd39a"; duration: 900; loops: Animation.Infinite }` and compare its automatic behaviour with the explicit animation.
3. **Add a duration slider:** add a `Slider` from `200` to `2000`; update `colorAnimation.duration` in `animateTo()` (or bind it) and observe the speed change.
4. **Add Stop/Resume:** add a "Stop" button calling `colorAnimation.stop()` and a "Restart" button calling `colorAnimation.start()` (after the previous target remains set).
5. **Animate a border and background together:** add a `ColorAnimation` with a `property` list or a second `PropertyAnimation` for `border.color`, so the swatch's fill and border transition together.
6. **Show progress via `running`:** display `colorAnimation.running ? "Animating…" : "Idle"` and verify it toggles as transitions start and finish.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What does `ColorAnimation` do?** | Interpolates a colour property from `from` to `to` over `duration` milliseconds. |
| **What is the difference between the attached and explicit forms?** | `ColorAnimation on color { ... }` attaches directly to the item's `color`; an explicit `ColorAnimation { target: ...; property: "color" }` has an id and can be started/stopped or retargeted from code. |
| **How do I start the explicit animation?** | Call `colorAnimation.start()` (or `restart()`) after setting `from`/`to`. |
| **Why does `animateTo()` read `swatch.color`?** | So a new transition starts from the currently displayed colour, even if the previous transition was interrupted. |
| **When does `onFinished` fire?** | When the animation completes its full run (all loops). Stopping early does not emit `finished`. |
| **Can `from` be omitted?** | Yes — in many cases it defaults to the current property value, but reading `swatch.color` explicitly makes the chaining behaviour clear in this example. |
| **What easing should I use?** | `Easing.Linear` is the default; `Easing.InOutQuad` gives a gentle start and end. Any `Easing.*` curve works. |
| **Can I animate alpha?** | Yes — colours include an alpha channel (`"#80ff0000"` or `Qt.rgba(...)`), and `ColorAnimation` interpolates it. |
| **Does the animation affect layout?** | No — only the `color` property (painting) changes. |

---

**Previous:** [02 — Behavior](../02.Behavior/README.md)  
**Next:** [07 — QML Custom Elements](../../../07.QML_CustomElements/README.md)
