# 02 — Rectangle

> **Goal:** draw filled rectangular shapes with **color**, **rounded corners**, **borders**, and **gradients** — the basic "box" of every Qt Quick UI.

**The one-sentence version:**

> `Rectangle` is an `Item` that paints a rectangle — optionally rounded (`radius`), outlined (`border.*`), or filled with a `gradient`.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What `Rectangle` is](#1-what-rectangle-is)
2. [Example in this folder](#2-example-in-this-folder)
3. [Properties](#3-properties)
4. [Rounded corners and borders](#4-rounded-corners-and-borders)
5. [Gradients](#5-gradients)
6. [Anatomy diagram](#6-anatomy-diagram)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)

---

## 1. What `Rectangle` is

- A **visual `Item`** (it inherits `x`, `y`, `width`, `height`, `anchors`, `opacity`, `z`, `clip`, `visible`, … from `Item`).
- It paints a solid rectangle fill using `color`, plus an optional `gradient`, optional rounded corners via `radius`, and an optional `border`.
- If you don't set `width` / `height` it collapses to `0 × 0` (unless sized by anchors or a layout).
- In C++ it is the pre-written `QQuickRectangle` class, which draws through the scene graph (see [02 → QML vs Qt Quick](../../02.Frontend_Backend/README.md#3-qml-vs-qt-quick)).

---

## 2. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 05.QML_Basic_Elements / 02.Rectangle / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Rectangle — the basic painted box in Qt Quick.
// Goal  : show the four fundamental Rectangle styles side by side:
//           1. solid fill
//           2. rounded corners + border
//           3. circle (radius = half of the side)
//           4. gradient fill
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Rectangle, Row, Gradient, GradientStop, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 760
    height: 420
    visible: true
    title: qsTr("05.02 — Rectangle")

    // Row lays the four demo rectangles out horizontally with equal spacing
    // and centers the whole row inside the window.
    Row {
        anchors.centerIn: parent
        spacing: 24

        // ------------------------------------------------------------------
        // 1. Solid fill: the simplest Rectangle (width + height + color).
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            color: "tomato" // named color
        }

        // ------------------------------------------------------------------
        // 2. Rounded corners + border.
        //    - radius rounds all four corners.
        //    - antialiasing smooths the curves.
        //    - border.color / border.width are grouped sub-properties.
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            color: "#2a2f3a"      // hex #RRGGBB fill color
            radius: 24            // corner radius in pixels
            antialiasing: true    // smoother curved edges
            border.color: "dodgerblue"
            border.width: 6       // border is drawn inside the rectangle bounds
        }

        // ------------------------------------------------------------------
        // 3. Circle: when radius reaches half of the shorter side, the rounded
        //    corners meet and the rectangle becomes a circle (Qt clamps larger
        //    radius values automatically).
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            color: "orange"
            radius: width / 2     // 70 px => perfect circle
            antialiasing: true
        }

        // ------------------------------------------------------------------
        // 4. Gradient fill inside a rounded rectangle.
        //    A Gradient is a list of GradientStop objects; position is 0.0..1.0.
        //    When gradient is set, color is ignored for the fill.
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            radius: 16
            antialiasing: true

            // orientation defaults to Gradient.Vertical (top -> bottom).
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#7aa2f7" } // top color
                GradientStop { position: 1.0; color: "#bb9af7" } // bottom color
            }
        }
    }

    // Caption describing the four styles.
    // anchors.* is a grouped property using dot notation.
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        color: "#555"
        text: qsTr("solid  ·  rounded + border  ·  circle  ·  gradient")
    }
}
```

### What each one shows

| # | Rectangle | Concept |
|---|---|---|
| 1 | `tomato` fill | The simplest rectangle: only `width`, `height`, `color` |
| 2 | `radius: 24` + `border` | Rounded corners; `border.color` and `border.width` (a **grouped property**, see [11](../11.GroupedProperties/README.md)) |
| 3 | `radius: width / 2` | A **circle**: when `radius` reaches half the shorter side, the corners meet |
| 4 | `gradient: Gradient { … }` | A vertical gradient from blue to violet |

---

## 3. Properties

| Property | Type | Description |
|---|---|---|
| `color` | `color` | Fill color. Default is white; `"transparent"` means only the border/gradient (if any) shows |
| `radius` | `real` | Corner radius in pixels (`0` = square corners) |
| `antialiasing` | `bool` | Smooths rounded corners; enable it whenever `radius > 0` |
| `border.color` | `color` | Border color (grouped property) |
| `border.width` | `int` | Border thickness in pixels (grouped property) |
| `gradient` | `Gradient` | Linear gradient fill; **overrides `color`** when set |
| `clip` | `bool` | Clips children to the rectangle bounds (inherited from `Item`) |

### Color formats

| Format | Example |
|---|---|
| Named color | `"red"`, `"dodgerblue"`, `"transparent"` |
| Hex RGB / RGBA | `"#ff6a00"`, `"#80ff6a00"` |
| Qt function | `Qt.rgba(1, 0, 0, 1)`, `Qt.hsla(0.6, 0.8, 0.5, 1)` |

---

## 4. Rounded corners and borders

```qml
Rectangle {
    width: 200
    height: 120
    radius: 20
    antialiasing: true
    color: "white"
    border.color: "dodgerblue"
    border.width: 4
}
```

- **One `radius`** applies to all four corners (there is no per-corner radius on `Rectangle`).
- If `radius` is **larger than half** of the shorter side, Qt clamps it — `radius: 100` on a `100 × 100` rectangle gives a circle, not an error.
- `border.width` is drawn **inside** the rectangle's bounds, so the outer size stays `width × height`.
- Set `antialiasing: true` to avoid jagged edges on curved corners.

---

## 5. Gradients

`gradient` takes a `Gradient` object containing one or more `GradientStop` children:

```qml
Rectangle {
    width: 200
    height: 120
    gradient: Gradient {
        orientation: Gradient.Vertical   // default — Vertical; use Gradient.Horizontal for left→right
        GradientStop { position: 0.0; color: "#7aa2f7" }
        GradientStop { position: 0.5; color: "#bb9af7" }
        GradientStop { position: 1.0; color: "#f7768e" }
    }
}
```

| Part | Meaning |
|---|---|
| `orientation` | `Gradient.Vertical` (top → bottom, default) or `Gradient.Horizontal` (left → right) |
| `GradientStop.position` | Location along the gradient, `0.0` to `1.0` |
| `GradientStop.color` | Color at that position |

> When `gradient` is set, `color` is ignored for the fill.

---

## 6. Anatomy diagram

```text
Rectangle  (width × height)
┌──────────────────────────────────┐
│ ███████████ border.width ████████ │ ← border drawn inside the bounds
│ ██  ╭──────────────────────╮  ██ │
│ ██  │                      │  ██ │  radius curves the corners
│ ██  │   color  /  gradient │  ██ │
│ ██  │                      │  ██ │
│ ██  ╰──────────────────────╯  ██ │
│ ██████████████████████████████████ │
└──────────────────────────────────┘
      radius:  width / 2  →  a circle
```

---

## 7. Common mistakes

- ❌ **No `width` / `height`** → nothing is visible (the rectangle is `0 × 0`), even if `color` is set.
- ❌ **Expecting `radius` to round the border only** → `radius` rounds the whole rectangle; children are not clipped to the rounded shape unless you clip them yourself.
- ❌ **Setting `border.width` without `border.color`** → the border uses the default color; always set both if you want a specific look.
- ❌ **Setting `color` and `gradient` and expecting a mix** → `gradient` wins.
- ❌ **Forgetting `antialiasing: true`** → rounded corners look pixelated.
- ❌ **Animating or binding `radius` without `antialiasing`** → visible jagged edges during the animation.

---

## 8. Exercise

1. Make a `200 × 200` rectangle with `radius: 100`, then change it to `radius: 1000` — confirm it still becomes a circle.
2. Add a **horizontal** gradient with three stops.
3. Bind `radius` to a `Slider` (or a property) and watch the square turn into a circle.

---

**Previous:** [01 — Window](../01.Window/README.md)  
**Next:** [03 — Text](../03.Text/README.md)
