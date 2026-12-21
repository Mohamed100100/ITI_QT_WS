# 00 — Transforms

> **Goal:** change how an item is drawn — position it around a pivot, rotate it, scale it, and combine transforms in a list — while understanding how `rotation`, `scale`, `transformOrigin` and the `transform` list differ.

**The one-sentence version:**

> `rotation`, `scale` and `transformOrigin` are the convenient per-Item transform properties; `transform: [ Rotation {}, Scale {}, Translate {} ]` gives explicit per-transform origins and full control — both change what you see, not the item's layout geometry.

This topic is part of [chapter 06 — QML More Elements](../../README.md) — first topic in the [Transforms and Animations group](../README.md).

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

A **transform** changes how an item is drawn without changing its `x`, `y`, `width`, `height` or its place in a layout. Qt Quick offers two equivalent ways to transform an `Item`.

### 1. Convenience properties on the item

Every `Item` has these built-in transform properties:

```qml
Rectangle {
    rotation: 30           // degrees, positive = clockwise
    scale: 1.25            // 1.0 = original size, 2.0 = doubled
    transformOrigin: Item.Center  // pivot for rotation and scale
}
```

`transformOrigin` accepts an enum from `Item`:

`Item.TopLeft`, `Item.Top`, `Item.TopRight`, `Item.Left`, `Item.Center` (default), `Item.Right`, `Item.BottomLeft`, `Item.Bottom`, `Item.BottomRight`.

The properties are applied in a fixed order around that single shared origin.

### 2. The `transform` list

When you want more control — different origins for different transforms, or translations — use the `transform` list:

```qml
Rectangle {
    transform: [
        Rotation { origin.x: 0; origin.y: 0; angle: 30 },
        Scale    { origin.x: 0; origin.y: 0; xScale: 1.25; yScale: 1.25 },
        Translate { x: 10; y: 0 }
    ]
}
```

Each transform object (`Rotation`, `Scale`, `Translate`) has its own `origin` (`origin.x`, `origin.y`) and is applied in list order. The list is arbitrary: you can add several rotations, non-uniform scales (`xScale` ≠ `yScale`), or translations.

### Direct properties vs `transform` list

| Feature | `rotation` / `scale` / `transformOrigin` | `transform: [ ... ]` |
|---|---|---|
| Pivot | One shared `transformOrigin` | Each transform has its own `origin.x` / `origin.y` |
| Rotation | `rotation` (degrees) | `Rotation { angle; axis; origin.x; origin.y }` |
| Scaling | `scale` (uniform) | `Scale { xScale; yScale; origin.x; origin.y }` (can be non-uniform) |
| Translation | use `x` / `y` | `Translate { x; y }` |
| Order | fixed by Qt Quick | order of items in the list |
| Typical use | simple rotate/scale around a corner or centre | combined or custom-origin effects |

### Transforms do not change layout geometry

`width`, `height`, `x` and `y` stay as declared; only the painted result moves/scales/rotates. A layout allocates space using the item's untransformed geometry, so a scaled-up box can overlap its neighbours and a rotated box can extend outside its parent unless the parent clips or leaves room. The example sets `clip: true` on the stage so rotated boxes never draw over the controls card.

The reference repo's `13.Animation/00.Transforms` shows the same starting point: clicking boxes changes `x`, `rotation` and `scale` directly. Here we add the `transform` list comparison and controls for `transformOrigin`.

---

## 2. Key properties and API

### `Item` transform properties

| Property | Type | Default | Meaning |
|---|---|---|---|
| `rotation` | `real` | `0` | Rotation angle in degrees around `transformOrigin`; positive values rotate clockwise |
| `scale` | `real` | `1.0` | Uniform scale factor around `transformOrigin`; `0.5` halves, `2.0` doubles |
| `transformOrigin` | enum (`Item.*`) | `Item.Center` | Pivot point for `rotation` and `scale`; one of the nine anchor points on the item's bounding box |
| `transform` | list of transform objects | `[]` | Ordered list of `Rotation`, `Scale`, `Translate` (and custom `Transform` subclasses) |

### Transform objects in the `transform` list

| Type | Key properties | Meaning |
|---|---|---|
| `Rotation` | `angle` (degrees), `axis` (`axis.x/y/z`, default z), `origin.x`, `origin.y` | Rotates around its own origin and axis |
| `Scale` | `xScale`, `yScale`, `origin.x`, `origin.y` | Scales around its own origin; `xScale`/`yScale` can differ |
| `Translate` | `x`, `y` | Moves the painted item by the given offset without changing `Item.x`/`y` |

### Values and state in the example

| Member in `Main.qml` | Type | Initial | Purpose |
|---|---|---|---|
| `rotationValue` | `real` | `0` | Shared angle fed to both boxes (direct `rotation` and `Rotation.angle`) |
| `scaleValue` | `real` | `1.0` | Shared scale fed to both boxes |
| `originIndex` | `int` | `0` | Index into the `ComboBox` model (`Center`, `TopLeft`, `BottomRight`) for the blue box |
| `resetTransforms()` | function | — | Restores both sliders, the combo box and the three state properties |

The blue box binds `rotation: root.rotationValue`, `scale: root.scaleValue` and `transformOrigin:` chosen from `originIndex` with a chained ternary. The green box binds `Rotation.angle` to `rotationValue` and both `Scale.xScale` / `Scale.yScale` to `scaleValue`, with each transform's `origin.x`/`origin.y` set to `0` (top-left).

---

## 3. Signals, methods and handlers

### Transforms have no start/stop — they are properties

There is no `start()` or `stop()` for transforms. You change properties and the item repaints; if you want motion, animate those properties (covered in the next topics). The example reacts to **controls** changing the shared state:

```qml
Slider {
    id: rotationSlider
    from: -180
    to: 180
    value: 0
    onValueChanged: root.rotationValue = value
}

ComboBox {
    id: originCombo
    model: ["Center", "TopLeft", "BottomRight"]
    onActivated: function(index) {
        root.originIndex = index
    }
}

Button {
    text: "Rotate +15°"
    onClicked: rotationSlider.value = Math.max(-180, Math.min(180, rotationSlider.value + 15))
}
```

### Useful change signals

| Property | Change signal | Handler | When it runs |
|---|---|---|---|
| `rotation` | `rotationChanged()` | `onRotationChanged` | Any rotation change |
| `scale` | `scaleChanged()` | `onScaleChanged` | Any scale change |
| `transformOrigin` | `transformOriginChanged()` | `onTransformOriginChanged` | Pivot changes |
| `transform` | `transformChanged()` | `onTransformChanged` | List replaced/changed |

### Mouse interaction alternative

For direct manipulation, a `MouseArea` can update properties on click or drag:

```qml
MouseArea {
    anchors.fill: parent
    onClicked: {
        target.rotation += 15
        target.scale += 0.1
    }
}
```

The example uses sliders and buttons because they make the exact numeric values visible, which is more useful when comparing the two transform styles. The `onValueChanged` handlers fire for both slider dragging and button-driven changes; `ComboBox.onActivated` fires when the user picks an origin.

---

## 4. How the example is built

### Project structure

```text
06.QML_More_Elements/
└── 01.Transforms_and_Animations/
    └── 00.Transforms/
        ├── README.md
        └── example/
            ├── CMakeLists.txt   # Quick + QuickControls2 + QuickLayouts
            ├── main.cpp
            └── Main.qml         # stage with two boxes + controls card
```

### Layout of `Main.qml`

1. **Window and shared state** — `rotationValue`, `scaleValue`, `originIndex`, plus `resetTransforms()`.
2. **Header** — title and explanation of the two approaches.
3. **Stage card** (`id: stage`) — fills the left side; includes a vertical and horizontal centre guide, a caption label, and two 120×120 rounded boxes:
   - `directBox` in accent blue: binds `rotation`, `scale` and `transformOrigin`.
   - `listBox` in green: declares `transform: [ Rotation { ... }, Scale { ... } ]` with origin `(0, 0)` for both.
4. **Controls card** — rotation slider (`-180` to `180`), scale slider (`0.5` to `1.6`), `transformOrigin` combo box, "Rotate +15°" and "Scale +0.1×" buttons, and "Reset transforms".

### Position of the two boxes

Both boxes are placed vertically centred and offset horizontally from the stage's centre:

```qml
y: parent.height / 2 - height / 2
x: parent.width / 2 - width / 2 - 130   // blue box
x: parent.width / 2 - width / 2 + 130   // green box
```

Using `x`/`y` here (instead of anchors) avoids conflicts between `anchors.centerIn` and offsets, and keeps the layout predictable while the boxes rotate and scale. The stage has `clip: true` so a box rotated beyond the card edge is trimmed instead of drawing over the controls card.

### Why compare two boxes with the same slider values?

When `rotation` is `90°` and `scale` is `1.5`:

- the blue box pivots around its `transformOrigin` (default `Center`);
- the green box pivots around `(0, 0)`, its own top-left corner.

Changing the combo box only affects the blue box, making it obvious that `transformOrigin` is a property of the item, while each object in `transform: [...]` carries its own origin. That contrast is the main lesson of this topic.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml) below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 00.Transforms
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Transforms — how Item transforms work without animation.
//
// The blue box uses the convenience properties rotation, scale and
// transformOrigin. The green box uses the generic transform list with a
// Rotation and a Scale object, both pivoting around the top-left corner.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, Label, transforms.
import QtQuick

// QtQuick.Controls: Label, Button, Slider, ComboBox.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 960
    height: 620
    minimumWidth: 780
    minimumHeight: 560
    visible: true
    title: qsTr("06.00 — Transforms")
    color: "#12141c"

    // State driven by the controls below. Both boxes read these values.
    property real rotationValue: 0
    property real scaleValue: 1.0
    property int originIndex: 0

    // Restore every control and transform to its starting value.
    function resetTransforms() {
        rotationSlider.value = 0
        scaleSlider.value = 1.0
        originCombo.currentIndex = 0
        root.rotationValue = 0
        root.scaleValue = 1.0
        root.originIndex = 0
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "Transforms — rotate, scale and pivot points"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Changes here are instant. The blue box uses Item properties (rotation, scale, transformOrigin); the green box uses a transform list with Rotation and Scale objects."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Stage card: two boxes side by side for comparison.
            Rectangle {
                id: stage
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                clip: true

                // Faint centre guides so the pivot point is easy to imagine.
                Rectangle {
                    anchors.centerIn: parent
                    width: 1
                    height: parent.height - 48
                    color: "#2f3547"
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 48
                    height: 1
                    color: "#2f3547"
                }

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "Stage — direct Item properties (blue) vs transform list (green)"
                    color: "#7c86a8"
                    font.pixelSize: 12
                }

                // Blue box: direct properties on the Item.
                Rectangle {
                    id: directBox
                    width: 120
                    height: 120
                    radius: 16
                    color: "#7aa2f7"
                    y: parent.height / 2 - height / 2
                    x: parent.width / 2 - width / 2 - 130

                    // Direct convenience properties.
                    rotation: root.rotationValue
                    scale: root.scaleValue

                    // Pivot point for rotation and scale.
                    transformOrigin: root.originIndex === 0 ? Item.Center
                                   : root.originIndex === 1 ? Item.TopLeft
                                   : Item.BottomRight

                    Label {
                        anchors.centerIn: parent
                        text: "rotation\nscale\norigin"
                        horizontalAlignment: Text.AlignHCenter
                        color: "#12141c"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }

                // Green box: generic transform list around its top-left corner.
                Rectangle {
                    id: listBox
                    width: 120
                    height: 120
                    radius: 16
                    color: "#5fd39a"
                    y: parent.height / 2 - height / 2
                    x: parent.width / 2 - width / 2 + 130

                    transform: [
                        Rotation {
                            origin.x: 0
                            origin.y: 0
                            angle: root.rotationValue
                        },
                        Scale {
                            origin.x: 0
                            origin.y: 0
                            xScale: root.scaleValue
                            yScale: root.scaleValue
                        }
                    ]

                    Label {
                        anchors.centerIn: parent
                        text: "transform:\n[Rotation,\nScale]"
                        horizontalAlignment: Text.AlignHCenter
                        color: "#12141c"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }

            // Controls card: sliders, origin selector and reset.
            Rectangle {
                Layout.preferredWidth: 320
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
                        text: "Controls"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        text: "Rotation: " + Math.round(root.rotationValue) + "°"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    Slider {
                        id: rotationSlider
                        Layout.fillWidth: true
                        from: -180
                        to: 180
                        stepSize: 1
                        value: 0
                        onValueChanged: root.rotationValue = value
                    }

                    Label {
                        text: "Scale: " + root.scaleValue.toFixed(2) + "×"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    Slider {
                        id: scaleSlider
                        Layout.fillWidth: true
                        from: 0.5
                        to: 1.6
                        stepSize: 0.05
                        value: 1.0
                        onValueChanged: root.scaleValue = value
                    }

                    Label {
                        Layout.topMargin: 4
                        text: "transformOrigin (blue box)"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    ComboBox {
                        id: originCombo
                        Layout.fillWidth: true
                        model: ["Center", "TopLeft", "BottomRight"]
                        currentIndex: 0
                        onActivated: function(index) {
                            root.originIndex = index
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Button {
                            Layout.fillWidth: true
                            text: "Rotate +15°"
                            onClicked: rotationSlider.value = Math.max(-180, Math.min(180, rotationSlider.value + 15))
                        }

                        Button {
                            Layout.fillWidth: true
                            text: "Scale +0.1×"
                            onClicked: scaleSlider.value = Math.min(1.6, scaleSlider.value + 0.1)
                        }
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Reset transforms"
                        onClicked: root.resetTransforms()
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        text: "The convenience properties use transformOrigin; the transform list objects define their own origin."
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
| `import QtQuick` | `Window`, `Rectangle`, `Label` and the `Rotation` / `Scale` transform objects. |
| `import QtQuick.Controls` | `Button`, `Slider`, `ComboBox` (and `Label` from Controls). |
| `import QtQuick.Layouts` | `ColumnLayout`, `RowLayout`, `Layout.*`. |
| `Window { id: root ... }` | Dark window titled `06.00 — Transforms`. |

### State and reset

| Part | What it does |
|---|---|
| `property real rotationValue: 0` | Angle in degrees used by both boxes. |
| `property real scaleValue: 1.0` | Scale factor used by both boxes. |
| `property int originIndex: 0` | Which `transformOrigin` the blue box should use. |
| `resetTransforms()` | Sets both sliders to their defaults, resets the combo box index, and resets the three state properties so every binding recomputes to the initial appearance. |

### Stage and direct-property box

| Part | What it does |
|---|---|
| `Rectangle { id: stage ... clip: true }` | Card background with clipping; the centre guide lines and caption live inside it. |
| `Rectangle { id: directBox ... }` | Blue 120×120 box. |
| `rotation: root.rotationValue` | Direct rotation property. |
| `scale: root.scaleValue` | Direct uniform scale property. |
| `transformOrigin: root.originIndex === 0 ? Item.Center : ...` | Picks one of three pivots from the combo box. |
| Inner `Label` | Centred text naming the three properties; it transforms with the box. |

### Stage and transform-list box

| Part | What it does |
|---|---|
| `Rectangle { id: listBox ... }` | Green 120×120 box placed symmetrically to the right. |
| `transform: [ Rotation { ... }, Scale { ... } ]` | Declares two transform objects in a list. |
| `Rotation { origin.x: 0; origin.y: 0; angle: root.rotationValue }` | Rotates around the box's top-left corner by the shared angle. |
| `Scale { origin.x: 0; origin.y: 0; xScale: root.scaleValue; yScale: root.scaleValue }` | Scales uniformly around the same top-left corner. |
| Inner `Label` | Centred text describing the `transform` list. |

### Controls card

| Control | What it does |
|---|---|
| Rotation `Slider` (`id: rotationSlider`) | Range `-180..180`, step `1`; `onValueChanged` copies `value` into `root.rotationValue`. |
| Scale `Slider` (`id: scaleSlider`) | Range `0.5..1.6`, step `0.05`; `onValueChanged` copies `value` into `root.scaleValue`. |
| `ComboBox` (`id: originCombo`) | Model `["Center", "TopLeft", "BottomRight"]`; `onActivated` stores the selected index in `root.originIndex`. |
| "Rotate +15°" `Button` | Adjusts `rotationSlider.value` within the slider's limits; the slider's `onValueChanged` updates the state. |
| "Scale +0.1×" `Button` | Adjusts `scaleSlider.value` within the slider's limits. |
| "Reset transforms" `Button` | Calls `root.resetTransforms()`. |
| Explanation `Label` | Reminds that the convenience properties use `transformOrigin`, while transform objects define their own origin. |

### CMake and `main.cpp`

| Part | What it does |
|---|---|
| `find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)` | Finds the modules used by this example (no dialogs needed). |
| `qt_add_qml_module(... URI TransformsExample ...)` | Registers `Main.qml` in the module `TransformsExample`. |
| `engine.loadFromModule("TransformsExample", "Main")` | Loads `Main.qml` in the built app. |

---

## 7. Common mistakes

- ❌ **Expecting `scale` or `rotation` to change layout space.** Siblings and layouts still see the original `width`/`height`; leave margins or enable clipping when an item grows.
- ❌ **Forgetting the pivot.** `scale` and `rotation` default to `Item.Center`; if you expected top-left behaviour, set `transformOrigin` explicitly or use a transform object with `origin`.
- ❌ **Setting both `rotation`/`scale` and a `transform` list that also rotates/scales.** The item gets transformed twice; pick one mechanism or account for the combined result.
- ❌ **Assuming `transform` objects share `transformOrigin`.** `transformOrigin` belongs to the item's convenience properties; each object in the `transform` list has its own `origin.x`/`origin.y`.
- ❌ **Forgetting list order.** Transforms in `transform: [ ... ]` are applied in order; rotating then scaling around different origins can produce very different results from scaling then rotating.
- ❌ **Using `x`/`y` anchors and transform origins interchangeably.** `x`/`y` move the item's layout position; `Translate` only changes the painted offset.
- ❌ **Clipping/overlap surprises with rotation.** A rotated box extends beyond its untransformed bounding box; use `clip: true` on the container or add padding.

---

## 8. Exercise

1. **Add a `Translate` transform:** append `Translate { x: 20; y: 0 }` to the green box's `transform` list and observe that its `Item.x` stays unchanged while the painted box moves right.
2. **Test list order:** swap the `Rotation` and `Scale` entries in the list and compare the result at `rotation = 90°`, `scale = 1.5`, origin `(0,0)`.
3. **Non-uniform scale:** replace the blue box's `scale` with a `Scale { xScale: 1.5; yScale: 0.75 }` transform and add a second scale slider for `yScale`.
4. **Rotate around a custom point:** change the green box's transform origins to `(60, 60)` (its centre) and verify it now pivots like the blue box's default `Item.Center`.
5. **Add an `onClicked` handler:** give each box a `MouseArea` that increments its rotation/scale directly, as in the reference `13.Animation/00.Transforms` example.
6. **Add a third axis:** set `Rotation.axis { x: 0; y: 1; z: 0 }` for an axis rotation and observe the 3D tilt (remember Qt Quick Items are still 2D unless using 3D transforms/effects).

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between `scale` and `Scale`?** | `scale` is a uniform convenience property using `transformOrigin`; `Scale` is a transform object in the `transform` list with independent `xScale`/`yScale` and its own origin. |
| **What is the default `transformOrigin`?** | `Item.Center`. |
| **Does `rotation` affect layout?** | Only visually; `x`/`y`/`width`/`height` and layout allocation stay unchanged. |
| **How do I rotate around the top-left corner?** | Set `transformOrigin: Item.TopLeft`, or use `Rotation { origin.x: 0; origin.y: 0; angle: ... }`. |
| **Can I combine multiple transforms?** | Yes — put them in the `transform` list; they apply in order. |
| **What does the `axis` property do?** | It picks the rotation axis (`x`, `y`, or `z`; default z) for a `Rotation` transform. |
| **Why do the boxes sit at explicit `x`/`y` offsets?** | To keep the two comparisons centred without anchor conflicts; their stage positions are independent of the transform pivots. |
| **Do transforms animate automatically?** | No — changing the property updates immediately; animations are a separate topic (`Behavior` or explicit animations). |
| **Where is `Translate` useful?** | Shifting the painted result without changing layout position, or combining an offset with rotation/scaling in a transform list. |

---

**Previous:** [01 — MessageDialog](../../00.Dialogs/01.Messagedialog/README.md)  
**Next:** [01 — Animation](../01.Animation/README.md)
