# 09 — Item (as a Container)

> **Goal:** use `Item` — the invisible base type of all visual elements — as a **container** for positioning, grouping, clipping, and stacking child items.

**The one-sentence version:**

> `Item` is the **base visual type** with geometry, anchors, children, z-order, and clipping, but **no appearance of its own** — it is a container.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What `Item` is](#1-what-item-is)
2. [What `Item` provides](#2-what-item-provides)
3. [The parent/child coordinate system](#3-the-parentchild-coordinate-system)
4. [Example in this folder](#4-example-in-this-folder)
5. [`clip`: keeping children inside](#5-clip-keeping-children-inside)
6. [`Item` vs `Rectangle` vs `Window` vs `QtObject`](#6-item-vs-rectangle-vs-window-vs-qtobject)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)

---

## 1. What `Item` is

- The **base type of every visual QML type** — `Rectangle`, `Text`, `Image`, `MouseArea`, `Row`, `Column`, `Grid`, … all inherit `Item`'s properties.
- It has **no visual representation**: no color, no border, no radius, no text/image. By itself it draws nothing.
- Its job is **structure**: give a name (`id`), a position (`x`, `y`), a size (`width`, `height`), a coordinate frame, and a set of children.
- It is also the type used when a property needs to hold **any visual object** (e.g. `property Item content`).

```qml
// ============================================================================
// 05.QML_Basic_Elements / 09.Item / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Item as a container.
// Goal  : show that Item is invisible itself, positions its children in its
//         own coordinate system, can clip overflowing children, and exposes
//         its children list.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Item, Rectangle, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.09 — Item as a Container")

    // ------------------------------------------------------------------------
    // CONTAINER ITEM
    // Item has no color, border, or radius — it only provides geometry,
    // parenting, anchors, clipping and z-order for its children.
    // ------------------------------------------------------------------------
    Item {
        id: container
        anchors.centerIn: parent
        width: 400
        height: 250

        // clip: true cuts every child that extends beyond the Item's
        // 400 x 250 bounds. Try false to let the pink circle overflow.
        // Clipping is rectangular (Item has no rounded shape).
        clip: true

        // Background: a child Rectangle fills the container.
        // anchors.fill: parent = 400 x 250 (the Item's size).
        Rectangle {
            anchors.fill: parent
            color: "#1e1e2e"
            radius: 16
        }

        // --------------------------------------------------------------------
        // CHILDREN POSITIONED RELATIVE TO THE ITEM'S TOP-LEFT CORNER (0, 0).
        // They are not window coordinates; moving `container` moves them all.
        // --------------------------------------------------------------------
        Rectangle {
            x: 20
            y: 20
            width: 110
            height: 90
            radius: 8
            color: "#7aa2f7"
        }

        Rectangle {
            x: 150
            y: 20
            width: 110
            height: 90
            radius: 8
            color: "#9ece6a"
        }

        Rectangle {
            x: 20
            y: 130
            width: 110
            height: 90
            radius: 8
            color: "#e0af68"
        }

        // This circle extends past the Item's right/bottom edges
        // (x: 300 + width: 180 = 480 > 400), so clip: true cuts part of it.
        Rectangle {
            x: 300
            y: 100
            width: 180
            height: 180
            radius: width / 2
            color: "#f7768e"
        }

        // Text child inside the container, wrapped to 160 px.
        Text {
            x: 150
            y: 140
            width: 160
            wrapMode: Text.WordWrap
            color: "white"
            text: "Item is invisible itself — these children are positioned relative to it."
        }

        // Component.onCompleted: log how many visual children the Item has.
        // `children` lists background + 3 boxes + circle + text = 6.
        Component.onCompleted: console.log("container has", children.length, "children")
    }
}
```

---

## 2. What `Item` provides

| Group | Properties |
|---|---|
| **Geometry** | `x`, `y`, `width`, `height`, `implicitWidth`, `implicitHeight` |
| **Anchors** | `anchors.fill`, `anchors.centerIn`, `anchors.top` / `bottom` / `left` / `right`, margins, `horizontalCenter`, `verticalCenter` |
| **Hierarchy** | `parent`, `children`, `childrenRect`, `data`, `resources` |
| **Visibility** | `visible`, `opacity`, `clip` |
| **Stacking** | `z` (higher `z` draws on top) |
| **Transforms** | `scale`, `rotation`, `transformOrigin`, `transform` |
| **Input / focus** | `enabled`, `activeFocus`, `focus`, `Keys` attached handlers |
| **Coordinates** | `mapToItem()`, `mapFromItem()`, `mapToGlobal()`, `mapFromGlobal()` |

Everything in this table is inherited by `Rectangle`, `Text`, `Image`, `MouseArea`, etc. For example, `Rectangle`'s `anchors.fill: parent` and `z: 1` come from `Item`.

---

## 3. The parent/child coordinate system

A child's `x` and `y` are **relative to its visual parent**, not to the window.

```text
Window (0, 0)
└── Item container  x: 50, y: 50, width: 400, height: 250
    │   container's top-left is at window (50, 50)
    ├── Rectangle  x: 10, y: 20   → window position (60, 70)
    ├── Rectangle  x: 100, y: 100 → window position (150, 150)
    └── Text       x: 20, y: 20   → window position (70, 70)
```

- Moving the `Item` (`x`, `y`) moves **all** its children together.
- A child is clipped to the parent only when the parent has `clip: true`.
- `mapToItem(null, x, y)` (or `mapToItem(rootItem, x, y)`) converts a child's local point into window coordinates.

```qml
Component.onCompleted: {
    const p = child.mapToItem(null, 0, 0)
    console.log("child is at window position", p.x, p.y)
}
```

---

## 4. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
import QtQuick

Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.09 — Item as a Container")

    Item {
        id: container
        anchors.centerIn: parent
        width: 400
        height: 250

        // Item has no look of its own; children provide everything visible.
        clip: true // try false to let the pink circle overflow the container

        Rectangle {
            anchors.fill: parent
            color: "#1e1e2e"
            radius: 16
        }

        Rectangle { x: 20;  y: 20;  width: 110; height: 90; radius: 8; color: "#7aa2f7" }
        Rectangle { x: 150; y: 20;  width: 110; height: 90; radius: 8; color: "#9ece6a" }
        Rectangle { x: 20;  y: 130; width: 110; height: 90; radius: 8; color: "#e0af68" }

        // Bigger than the space left — clipped at the Item's bounds when clip: true.
        Rectangle {
            x: 300
            y: 100
            width: 180
            height: 180
            radius: width / 2
            color: "#f7768e"
        }

        Text {
            x: 150
            y: 140
            width: 160
            wrapMode: Text.WordWrap
            color: "white"
            text: "Item is invisible itself — these children are positioned relative to it."
        }

        Component.onCompleted: console.log("container has", children.length, "children")
    }
}
```

### What to observe

| Observation | Explanation |
|---|---|
| The `Item` itself is not visible | Everything you see is painted by the `Rectangle` / `Text` children |
| Children use small coordinates (`x: 20`, `y: 20`) | They are relative to the `Item` at `(0, 0)` of its own box |
| `anchors.fill: parent` on the background | `parent` is the `Item`; the background fills its `400 × 250` bounds |
| Pink circle cut at the right/bottom edge | `clip: true` clips children to the `Item`'s rectangle |
| `children.length` | Lists the visual children (background, 3 boxes, circle, text) |

Set `clip: false` (or remove the line) and run again — the pink circle now overflows the container bounds. Individual children can also set their own `clip: true`.

---

## 5. `clip`: keeping children inside

```text
clip: true                              clip: false (default)
┌─────────────────────┐                 ┌─────────────────────┐
│  Item bounds        │                 │  Item bounds        │
│   ┌───────────┐     │                 │   ┌───────────┐     │
│   │  child    │     │                 │   │  child    │     │
│   │        ┌──┼─────┼──────┐          │   │        ┌──┼─────┼──────┐
│   └────────┼──┘     │      │          │   └────────┼──┘     │      │
│            │part cut│      │          │            │ overflows visibly│
└────────────┴──────────────┘          └────────────┴──────────────┘
```

- `clip` is **`false` by default** — children can draw outside their parent's bounds.
- Clipping is **rectangular** (the item's `width × height`), even if the parent is a rounded `Rectangle`; round corners do not clip children.
- `clip: true` is useful for scroll-like containers and masks, but it disables some scene-graph optimisations, so use it only where needed.

---

## 6. `Item` vs `Rectangle` vs `Window` vs `QtObject`

| | `Item` | `Rectangle` | `Window` | `QtObject` |
|---|---|---|---|---|
| Visual? | ❌ invisible | ✅ painted | ✅ OS window | ❌ non-visual |
| Inherits `Item` | — | ✅ | ❌ | ❌ |
| Has `x`, `y`, `width`, `height` | ✅ | ✅ | ✅ (window geometry) | ❌ |
| Has `anchors` / `children` / `clip` | ✅ | ✅ | ❌ (has `contentItem`) | ❌ |
| Use for | Grouping, containers, base type | Drawing boxes | The root OS window | Holding pure data / logic |

---

## 7. Common mistakes

- ❌ **Leaving an `Item` without `width` / `height`** → it is `0 × 0`; children using `anchors.fill: parent` and `anchors.centerIn: parent` then have nothing to fill/center against.
- ❌ **Expecting `Item` to show a color** → `Item` has no `color`; wrap it in a `Rectangle` or add one as a child.
- ❌ **Assuming child coordinates are window coordinates** → they are relative to the parent; use `mapToItem()` to convert.
- ❌ **Expecting `clip: true` to follow rounded corners** → clipping is rectangular only.
- ❌ **Confusing `Item` with `QtObject`** → `QtObject` has no geometry/visuals and cannot parent visual children; `Item` is the visual container.
- ❌ **Using `parent` carelessly in reusable components** → `parent` is set when the component is instantiated; prefer `id`s or explicit properties for clarity.

---

## 8. Exercise

1. Move the `Item` from `anchors.centerIn: parent` to `x: 50; y: 50` and predict where the green rectangle appears on the window.
2. Toggle `clip` between `true` and `false` and watch the pink circle.
3. Add another nested `Item` inside the container at `x: 270; y: 20` and place a small `Rectangle` in it; verify the rectangle's window position with `mapToItem(null, 0, 0)`.
4. Change the pink circle's `z` to `-1` and see how stacking order changes.

---

**Previous:** [08 — Property Change Handlers](../08.PropertyChangeHandlers/README.md)  
**Next:** [10 — Image (3 ways)](../10.Image/README.md)
