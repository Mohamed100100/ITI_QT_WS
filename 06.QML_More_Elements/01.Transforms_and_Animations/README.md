# Transforms and Animations

> **Goal:** learn how to change how items are painted (rotation, scale, pivot points and the `transform` list) and how to make those changes happen over time — with explicit animations, implicit `Behavior`s, and colour interpolation via `ColorAnimation`.

This is the second group of [chapter 06 — QML More Elements](../README.md). All four topics build directly on `Item` properties and the animation types in `QtQuick`; no extra CMake module is needed.

**The one-sentence version:**

> Transforms change an item's appearance immediately (`rotation`, `scale`, `transformOrigin`, or `transform: [ Rotation {}, Scale {}, Translate {} ]`); animations make those property changes happen over `duration` — either explicitly when you start them, implicitly with `Behavior on <property>`, or smoothly between colours with `ColorAnimation`.

---

## Topics in this group

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 00 | **Transforms** | [`00.Transforms`](00.Transforms/README.md) | `rotation`, `scale`, `transformOrigin`, and the generic `transform` list with `Rotation` / `Scale` / `Translate` objects and per-transform origins |
| 01 | **Animation** | [`01.Animation`](01.Animation/README.md) | Explicit animations: `NumberAnimation on x`, `RotationAnimation on rotation`, `PropertyAnimation on scale`, `running`, `loops: Animation.Infinite`, `duration`, `easing`, Start/Stop/Reset |
| 02 | **Behavior** | [`02.Behavior`](02.Behavior/README.md) | Implicit animations: `Behavior on x`, `on y`, `on color`, `on scale` run automatically whenever the property changes — no `start()` or `running` |
| 03 | **ColorAnimation** | [`03.ColorAnimation`](03.ColorAnimation/README.md) | `ColorAnimation` with explicit `target` and `property: "color"`, setting `from` to the current colour so repeated clicks chain smoothly, and `onFinished` feedback |

### Suggested reading order

1. [00.Transforms](00.Transforms/README.md) — what can be transformed and how pivots work.
2. [01.Animation](01.Animation/README.md) — animate those transformed properties explicitly.
3. [02.Behavior](02.Behavior/README.md) — let property changes animate themselves.
4. [03.ColorAnimation](03.ColorAnimation/README.md) — focus on colour interpolation and restarting cleanly.

---

## Shared idea: properties first, motion second

Transforms and animations are two layers on the same properties:

```text
Immediate change (Transforms)                Change over time (Animations)
──────────────────────────────               ─────────────────────────────
rotation: 45                                 NumberAnimation on rotation { ... }
scale: 1.25                                  PropertyAnimation on scale { ... }
transform: [ Rotation {}, Scale {} ]         Behavior on scale { NumberAnimation {} }
color: "#5fd39a"                             ColorAnimation { target: ...; property: "color" }
```

Two rules connect all four topics:

- **Transforms change painting, not geometry.** `x`, `y`, `width`, `height` and layout allocation stay as declared; a scaled or rotated item can overlap siblings or extend outside its parent unless you clip or leave room (`clip: true`).
- **Explicit vs implicit animation.** `NumberAnimation on x` with `running: root.running` is explicit: you decide when it runs and can stop/reset it. `Behavior on x { NumberAnimation { ... } }` is implicit: every change to `x` (from a click, a button, or a binding) is animated automatically. Use explicit animations for controlled one-off/start-stop motion and `Behavior` for consistent smooth transitions.

---

## Files in each example

Every topic folder has a `README.md` (full walkthrough, 9 sections) and an `example/` folder that is a standalone CMake project:

```text
06.QML_More_Elements/01.Transforms_and_Animations/
├── README.md                     ← this file
├── 00.Transforms/
│   ├── README.md
│   └── example/ (CMakeLists.txt, main.cpp, Main.qml)
├── 01.Animation/
│   ├── README.md
│   └── example/ (CMakeLists.txt, main.cpp, Main.qml)
├── 02.Behavior/
│   ├── README.md
│   └── example/ (CMakeLists.txt, main.cpp, Main.qml)
└── 03.ColorAnimation/
    ├── README.md
    └── example/ (CMakeLists.txt, main.cpp, Main.qml)
```

All four examples use the same CMake setup:

```cmake
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)
```

### How to run

Follow the detailed instructions in [chapter 06 → How to run the examples](../README.md#8-how-to-run-the-examples). Quick version:

```bash
cd 06.QML_More_Elements/01.Transforms_and_Animations/01.Animation/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=~/Qt/6.10.2/gcc_64
cmake --build build
./build/appAnimationExample
```

Or preview without building:

```bash
cd 06.QML_More_Elements/01.Transforms_and_Animations/01.Animation/example
qml Main.qml
```

---

## Common mistakes in this group

- ❌ **Expecting transforms to change layout size.** `scale` and `rotation` only change painting; use `clip: true` or reserve space for transformed items.
- ❌ **Animating the same property with two animations.** An explicit animation plus a `Behavior` (or two explicit animations) fight over the property; pick one mechanism per property.
- ❌ **Forgetting to stop before resetting.** `running = false` (or `stop()`) leaves a property at its current value; restore the starting values explicitly after stopping.
- ❌ **Attaching two `Behavior on x` blocks to one item.** One property supports one Behavior; combine animations inside it or animate other properties.
- ❌ **Using `NumberAnimation` for a colour.** Use `ColorAnimation` (or `Behavior on color { ColorAnimation { ... } }`).
- ❌ **Not naming `target` / `property` on a standalone `ColorAnimation`.** Explicit animations need both; only the `on color` attached form supplies them implicitly.
- ❌ **Using seconds for `duration`.** `duration` is in milliseconds (`900` = 0.9 s).

---

**Back to chapter:** [06 — QML More Elements](../README.md)  
**Previous group:** [Dialogs](../00.Dialogs/README.md)
