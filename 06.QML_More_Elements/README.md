# 06 — QML More Elements

> **Goal:** go beyond the basic elements and controls with two groups of practical Qt Quick features: **built-in dialogs** (`ColorDialog`, `MessageDialog`) and **transforms & animations** (transforms, explicit animations, implicit `Behavior`s and `ColorAnimation`).

This is chapter **06**, right after [05 — QML Basic Elements](../05.QML_Basic_Elements/README.md). It is organized as **two groups of folders**; each group has its own `README.md`, and every topic inside it is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> Standard dialogs are non-visual objects you `open()` and handle asynchronously in `onAccepted` / `onRejected`; transforms change how an item is painted (`rotation`, `scale`, `transformOrigin`, `transform`), and animations (`NumberAnimation`, `RotationAnimation`, `PropertyAnimation`, `ColorAnimation`, `Behavior on …`) make those property changes happen smoothly over time.

---

## Table of contents

| Group | # | Topic | Folder | What you learn |
|---|---|---|---|---|
| **Dialogs** | 00 | **ColorDialog** | [`00.Dialogs/00.ColorDialog`](00.Dialogs/00.ColorDialog/README.md) | Pick a colour with the native dialog: `selectedColor`, `open()`, `onAccepted`, `onRejected`, preselecting the current colour |
| **Dialogs** | 01 | **Messagedialog** | [`00.Dialogs/01.Messagedialog`](00.Dialogs/01.Messagedialog/README.md) | Message box with `text`, `informativeText`, `buttons: MessageDialog.Ok \| MessageDialog.Cancel`, `onAccepted`, `onRejected`, `onButtonClicked` |
| **Transforms & Animations** | 00 | **Transforms** | [`01.Transforms_and_Animations/00.Transforms`](01.Transforms_and_Animations/00.Transforms/README.md) | `rotation`, `scale`, `transformOrigin`, and the `transform` list with `Rotation` / `Scale` / `Translate` objects |
| **Transforms & Animations** | 01 | **Animation** | [`01.Transforms_and_Animations/01.Animation`](01.Transforms_and_Animations/01.Animation/README.md) | `NumberAnimation on x`, `RotationAnimation on rotation`, `PropertyAnimation on scale`, `running`, `loops`, `duration`, `easing`, Start/Stop/Reset |
| **Transforms & Animations** | 02 | **Behavior** | [`01.Transforms_and_Animations/02.Behavior`](01.Transforms_and_Animations/02.Behavior/README.md) | Implicit animations: `Behavior on x / y / color / scale` triggered automatically by property changes |
| **Transforms & Animations** | 03 | **ColorAnimation** | [`01.Transforms_and_Animations/03.ColorAnimation`](01.Transforms_and_Animations/03.ColorAnimation/README.md) | Animate a colour property with explicit `target` / `property: "color"`, smooth chaining from the current colour, `onFinished` |

### Group folders

| Group | Folder | Topics | What it covers |
|---|---|---|---|
| **Dialogs** | [`00.Dialogs`](00.Dialogs/README.md) | 2 | `QtQuick.Dialogs` — `ColorDialog`, `MessageDialog`; asynchronous `open()` + `accepted` / `rejected` |
| **Transforms & Animations** | [`01.Transforms_and_Animations`](01.Transforms_and_Animations/README.md) | 4 | `Item` transforms and the animation types in `QtQuick` — explicit, implicit and colour animations |

### Suggested reading order

1. [Dialog group](00.Dialogs/README.md) → [ColorDialog](00.Dialogs/00.ColorDialog/README.md) → [Messagedialog](00.Dialogs/01.Messagedialog/README.md)
2. [Transforms and Animations group](01.Transforms_and_Animations/README.md) → [Transforms](01.Transforms_and_Animations/00.Transforms/README.md) → [Animation](01.Transforms_and_Animations/01.Animation/README.md) → [Behavior](01.Transforms_and_Animations/02.Behavior/README.md) → [ColorAnimation](01.Transforms_and_Animations/03.ColorAnimation/README.md)

---

## 1. Why these elements matter

Chapter [05 — QML Basic Elements](../05.QML_Basic_Elements/README.md) covered the visual primitives (`Window`, `Rectangle`, `Text`, `Image`, `MouseArea`) and the language pieces that drive them. Real applications constantly need two more kinds of building blocks that the basics do not cover:

- **Asking the user for input or confirmation.** Instead of building a colour picker or a confirmation box from scratch, Qt Quick Dialogs provides ready-made platform-native dialogs. You declare one, call `open()`, and react when the user finishes.
- **Changing how things look over time.** A button that rotates on click, a card that slides into place, a tile that glows green when selected — all of these are built on `Item` transform properties and Qt Quick's animation types. Understanding the difference between transforms (immediate properties), explicit animations (controlled over time) and implicit `Behavior`s (automatic on change) is what makes motion predictable.

The chapter keeps those two areas separate as **two groups**, because they are independent: dialogs are about user input and standard windows; transforms/animations are about visual properties and timing. You can read either group on its own.

### The map of the chapter

```text
06.QML_More_Elements/
├── 00.Dialogs/                              ← QtQuick.Dialogs (needs QuickDialogs2)
│   ├── 00.ColorDialog/                      ColorDialog + selectedColor
│   └── 01.Messagedialog/                    MessageDialog + standard buttons
└── 01.Transforms_and_Animations/            ← QtQuick transforms + animations
    ├── 00.Transforms/                       rotation, scale, transformOrigin, transform list
    ├── 01.Animation/                        NumberAnimation, RotationAnimation, PropertyAnimation
    ├── 02.Behavior/                         implicit animation on property changes
    └── 03.ColorAnimation/                   ColorAnimation between colours
```

---

## 2. Dialogs group — standard dialogs in Qt Quick

`QtQuick.Dialogs` provides ready-made native dialogs. The two topics here are the most common ones:

| Dialog | Use it for | Key properties | Result |
|---|---|---|---|
| `ColorDialog` | Let the user pick a colour | `title`, `selectedColor` | Read `selectedColor` in `onAccepted` |
| `MessageDialog` | Ask a question / show a message | `title`, `text`, `informativeText`, `detailedText`, `buttons` | `onAccepted`, `onRejected`, `onButtonClicked(button, role)` |

The shared lifecycle is always the same:

```text
dialog.open()  ──►  dialog appears (non-blocking)  ──►  accepted() / rejected()
                                                         │
                                                         ├── onAccepted: commit the choice
                                                         └── onRejected: keep old state / cancel
```

Remember:

- Dialogs are **non-visual** objects — declare them at window level, not inside layouts.
- `open()` is **asynchronous** — do your work in the signal handlers, never immediately after `open()`.
- **Your window owns the state** (`selectedColor`, `status`, counters); the dialog only reports events.
- Import `QtQuick.Dialogs` in QML and link `Qt6::QuickDialogs2` in CMake (`find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts QuickDialogs2)`).

Full details: [Dialogs group overview](00.Dialogs/README.md) · [ColorDialog](00.Dialogs/00.ColorDialog/README.md) · [Messagedialog](00.Dialogs/01.Messagedialog/README.md).

---

## 3. Transforms and Animations group — motion in Qt Quick

Transforms and animations operate on the same properties:

```text
Immediate transforms                          Animations over time
──────────────────                            ────────────────────
rotation: 45                                  NumberAnimation on rotation { ... }
scale: 1.25                                   PropertyAnimation on scale { ... }
transformOrigin: Item.TopLeft                 Behavior on scale { NumberAnimation { ... } }
transform: [ Rotation {}, Scale {} ]          ColorAnimation { target: ...; property: "color" }
```

| Kind | You write | When it runs | Good for |
|---|---|---|---|
| **Transform** | `rotation`, `scale`, `transformOrigin`, `transform: [...]` | Immediately when the property changes | Static or user-driven pose changes |
| **Explicit animation** | `NumberAnimation on x`, `RotationAnimation on rotation`, `PropertyAnimation on scale`, or an animation with `target`/`property` + `start()`/`stop()` | While `running` is true / after `start()` | Start/stop/reset motion, coordinated or one-off effects |
| **Implicit `Behavior`** | `Behavior on x { NumberAnimation { ... } }` | Automatically whenever that property changes | Consistent smooth transitions for state/binding changes |
| **Colour animation** | `ColorAnimation { target: swatch; property: "color" }` or `Behavior on color { ColorAnimation {} }` | While running / on colour change | Smooth interpolation between colours |

Two facts to keep in mind throughout:

- **Transforms do not change layout geometry.** `x`, `y`, `width`, `height` and layout allocation stay as declared; a scaled/rotated item can overlap siblings or draw outside its parent unless you clip (`clip: true`) or leave room.
- **One writer per property.** Do not combine an explicit animation and a `Behavior` on the same property; stop before resetting values.

Full details: [Transforms and Animations group overview](01.Transforms_and_Animations/README.md) · [Transforms](01.Transforms_and_Animations/00.Transforms/README.md) · [Animation](01.Transforms_and_Animations/01.Animation/README.md) · [Behavior](01.Transforms_and_Animations/02.Behavior/README.md) · [ColorAnimation](01.Transforms_and_Animations/03.ColorAnimation/README.md).

---

## 4. One-page quick reference

| Concept | Minimal syntax | Where |
|---|---|---|
| Colour dialog | `ColorDialog { id: d; onAccepted: root.c = d.selectedColor }` + `d.open()` | [ColorDialog](00.Dialogs/00.ColorDialog/README.md) |
| Message dialog | `MessageDialog { text: "Continue?"; buttons: MessageDialog.Ok \| MessageDialog.Cancel; onAccepted: ...; onRejected: ... }` | [Messagedialog](00.Dialogs/01.Messagedialog/README.md) |
| Rotate / scale / pivot | `Rectangle { rotation: 30; scale: 1.2; transformOrigin: Item.TopLeft }` | [Transforms](01.Transforms_and_Animations/00.Transforms/README.md) |
| Transform list | `transform: [ Rotation { angle: 30 }, Scale { xScale: 1.2; yScale: 1.2 } ]` | [Transforms](01.Transforms_and_Animations/00.Transforms/README.md) |
| Explicit animation | `NumberAnimation on x { from: 0; to: 300; duration: 1000; running: root.running }` | [Animation](01.Transforms_and_Animations/01.Animation/README.md) |
| Spin / pulse | `RotationAnimation on rotation { ... }` / `PropertyAnimation on scale { ... }` | [Animation](01.Transforms_and_Animations/01.Animation/README.md) |
| Implicit animation | `Behavior on x { NumberAnimation { duration: 400 } }` | [Behavior](01.Transforms_and_Animations/02.Behavior/README.md) |
| Animate colour | `ColorAnimation { target: swatch; property: "color"; from: "white"; to: "black"; duration: 900 }` | [ColorAnimation](01.Transforms_and_Animations/03.ColorAnimation/README.md) |

---

## 5. How the two groups fit together

Even though dialogs and animations are independent, the same QML habits appear in both groups:

- **State lives in the window (`root`)** — `selectedColor` / `status` in the dialog examples, `running` / `highlight` / `root.target*` in the animation examples. Child items bind to that state or handlers update it.
- **Bindings drive the UI** — status labels, swatches, positions and colours are bound to root properties so everything updates automatically.
- **Controls trigger actions** — `Button.onClicked` opens a dialog or toggles a state boolean; `Slider.onValueChanged` updates transform values.
- **`id: root` and clear event handlers** — each example keeps its public state at the top of the window and the handlers close to the objects they configure.
- **CMake adds only what is needed** — both dialog examples need `QuickDialogs2`; the four transform/animation examples only need `Quick`, `QuickControls2` and `QuickLayouts`.

---

## 6. Common mistakes at a glance

| Mistake | Symptom | Fix |
|---|---|---|
| Missing `import QtQuick.Dialogs` | `ColorDialog is not a type` / `MessageDialog is not a type` | Add the import and link `Qt6::QuickDialogs2` in CMake |
| Reading a dialog's result right after `open()` | Stale/default value | Handle `onAccepted` / `onRejected` |
| Applying a result in `onRejected` | Cancel changes the UI | Keep the previous state; only update status text |
| Putting a dialog inside a layout | Layout warnings / dialog not parented to window | Declare dialogs at window level |
| Expecting `scale`/`rotation` to change layout | Overlapping siblings / cut-off boxes | Transforms are visual only; reserve space or set `clip: true` |
| Forgetting `transformOrigin` / per-transform `origin` | Item rotates/scales around the wrong point | Set `transformOrigin` or `origin.x/y` explicitly |
| Forgetting to stop before reset | Reset value overwritten on the next frame | Set `running = false` / `stop()` first, then restore values |
| Two animations on the same property | Jitter or one animation ignored | One animation (or Behavior) per property |
| Two `Behavior on x` blocks on one item | Conflict | Use one Behavior per property |
| `NumberAnimation` on a colour | Colour does not animate / warnings | Use `ColorAnimation` |
| `duration` in seconds | Animation 1000× too fast | `duration` is milliseconds |

---

## 7. How the examples are built

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
06.QML_More_Elements/
├── README.md
├── 00.Dialogs/
│   ├── README.md
│   ├── 00.ColorDialog/
│   │   ├── README.md
│   │   └── example/           CMakeLists.txt, main.cpp, Main.qml
│   └── 01.Messagedialog/
│       ├── README.md
│       └── example/           CMakeLists.txt, main.cpp, Main.qml
└── 01.Transforms_and_Animations/
    ├── README.md
    ├── 00.Transforms/
    │   ├── README.md
    │   └── example/           CMakeLists.txt, main.cpp, Main.qml
    ├── 01.Animation/
    │   ├── README.md
    │   └── example/           CMakeLists.txt, main.cpp, Main.qml
    ├── 02.Behavior/
    │   ├── README.md
    │   └── example/           CMakeLists.txt, main.cpp, Main.qml
    └── 03.ColorAnimation/
        ├── README.md
        └── example/           CMakeLists.txt, main.cpp, Main.qml
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — links `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts` (plus `Qt6::QuickDialogs2` for the two dialog topics); registers `Main.qml` as a QML module (`URI <Topic>Example`) |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine::loadFromModule("<Topic>Example", "Main")` (fully commented) |
| `Main.qml` | The full demo — dark card UI (`#12141c` window, `#1c1f2b` cards, `#2f3547` borders, `#7aa2f7` accents); every line commented |

Shared conventions across the six examples:

- **Self-contained examples** — no external images, models or C++ classes; each project builds and runs on its own.
- **Small, visible demos** — each example shows one idea directly: opening a colour picker and updating a swatch, confirming with a message box, comparing direct transform properties with a `transform` list, starting/stopping three explicit animations, clicking a stage to trigger `Behavior`s, and animating a swatch between palette colours.
- **Interactive where it helps** — buttons open dialogs and reset state; sliders update transforms; clicking the stage moves a tile; palette buttons restart `ColorAnimation` from the current colour.
- **Verified with Qt 6.10.2** — every QML file passes `qmllint` with no warnings, every example builds with CMake/Ninja, and every executable launches cleanly.

---

## 8. How to run the examples

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 06.QML_More_Elements/00.Dialogs/00.ColorDialog/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appColorDialogExample
```

Replace `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable and QML module URI per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `00.Dialogs/00.ColorDialog` | `appColorDialogExample` | `ColorDialogExample` |
| `00.Dialogs/01.Messagedialog` | `appMessageDialogExample` | `MessageDialogExample` |
| `01.Transforms_and_Animations/00.Transforms` | `appTransformsExample` | `TransformsExample` |
| `01.Transforms_and_Animations/01.Animation` | `appAnimationExample` | `AnimationExample` |
| `01.Transforms_and_Animations/02.Behavior` | `appBehaviorExample` | `BehaviorExample` |
| `01.Transforms_and_Animations/03.ColorAnimation` | `appColorAnimationExample` | `ColorAnimationExample` |

> **Dialog topics:** the two examples under `00.Dialogs/` link the extra `Qt6::QuickDialogs2` module (component `QuickDialogs2`) because they import `QtQuick.Dialogs`. The four transform/animation examples do not need it.

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 06.QML_More_Elements/00.Dialogs/00.ColorDialog/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the `example/` folder so `Main.qml` is found. With CMake, `Main.qml` is embedded in the executable as part of the `<Topic>Example` QML module. The dialog examples need the `QtQuick.Dialogs` QML module to be available in your Qt installation (it is part of the standard Qt 6 Quick Dialogs module).

---

## 9. Common mistakes across all topics

- ❌ **Treating a dialog like a visual item.** Dialogs come from `QtQuick.Dialogs` and are non-visual; declare them at window level and call `open()`.
- ❌ **Forgetting the `QuickDialogs2` CMake component.** Add `QuickDialogs2` to `find_package` and `Qt6::QuickDialogs2` to `target_link_libraries` for the two dialog examples.
- ❌ **Synchronous thinking about dialogs.** `open()` returns immediately; update state in `onAccepted` / `onRejected` / `onButtonClicked`.
- ❌ **Expecting transforms to affect layout.** `rotation`, `scale`, `transform` change painting only; keep enough space or set `clip: true`.
- ❌ **Mixing transform mechanisms without knowing it.** `rotation`/`scale`/`transformOrigin` and a `transform` list can both apply; use one or account for the combination.
- ❌ **Resetting a property while its animation is still running.** Stop the animation first, then restore the value.
- ❌ **Animating the same property from two sources.** Pick an explicit animation, a `Behavior`, or a binding — not several at once.
- ❌ **Forgetting `duration` is in milliseconds** and that `stop()` does not revert the property.
- ❌ **Using `NumberAnimation` for colours** instead of `ColorAnimation`.
- ❌ **Losing the current colour when chaining `ColorAnimation`.** Read the current colour into `from` after stopping, then set `to` and start.
- ❌ **Undersized windows cropping controls.** Resize the window or use `minimumWidth`/`minimumHeight` so cards and controls stay visible.

---

## 10. Key takeaways

- **Two groups, one chapter:** [Dialogs](00.Dialogs/README.md) covers async, non-visual standard dialogs; [Transforms and Animations](01.Transforms_and_Animations/README.md) covers immediate transforms and animation over time.
- **Dialogs are opened, not laid out.** Declare them at window level, call `open()`, and react to `accepted` / `rejected` later.
- **Your window owns the result.** Store the chosen colour or status in root properties and update them in the handlers.
- **`ColorDialog.selectedColor`** is read in `onAccepted`; preselected by assigning it before `open()`.
- **`MessageDialog.buttons`** is a flag combination (`Ok | Cancel`); `accepted` / `rejected` cover the common flow, and `buttonClicked(button, role)` tells you which button was pressed.
- **Transforms are properties, not animations.** `rotation`, `scale`, `transformOrigin` and `transform` change the painted result immediately and do not affect layout geometry.
- **Explicit animations** (`NumberAnimation on x`, `RotationAnimation on rotation`, `PropertyAnimation on scale`) run only while `running` / after `start()`; `loops: Animation.Infinite` repeats forever; `stop()` leaves the property at its current value, so restore values explicitly after stopping.
- **`Behavior on <property>`** wraps an animation that runs automatically whenever that property changes — no `start()` or `running` needed; one Behavior per property.
- **`ColorAnimation`** interpolates a colour property from `from` to `to`; the explicit form needs `target` and `property`, and setting `from` to the current colour chains repeated transitions smoothly.

---

## 11. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — `11.Dialog` (`00.ColorDialog`, `01.Messagedialog`) and `13.Animation` (`00.Transforms`, `01.Animation`, `02.Behavior`, `03.ColorAnimation`).
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8) — dialogs, popups and animation lectures.
- **Local session references:** [`OnSession/session_4/dialogue/Main.qml`](../OnSession/session_4/dialogue/Main.qml) and [`OnSession/session_4/animiation/Main.qml`](../OnSession/session_4/animiation/Main.qml).
- Qt documentation: [Qt Quick Dialogs](https://doc.qt.io/qt-6/qtquickdialogs-index.html) · [ColorDialog](https://doc.qt.io/qt-6/qml-qtquick-dialogs-colordialog.html) · [MessageDialog](https://doc.qt.io/qt-6/qml-qtquick-dialogs-messagedialog.html) · [Transforms](https://doc.qt.io/qt-6/qml-qtquick-item.html#transform-prop) · [Animation and Transitions](https://doc.qt.io/qt-6/qtquick-statesanimations-animations.html) · [Behavior](https://doc.qt.io/qt-6/qml-qtquick-behavior.html) · [ColorAnimation](https://doc.qt.io/qt-6/qml-qtquick-coloranimation.html).
- Related chapters: [05 — QML Basic Elements](../05.QML_Basic_Elements/README.md) · [09 — Qt Quick Controls](../09.QuickControls/README.md) · [11 — Resizing and Responsive Layouts](../11.Resizing_and_Responsive_Layouts/README.md).

---

**Previous chapter:** [05 — QML Basic Elements](../05.QML_Basic_Elements/README.md)  
**Next chapter:** [07 — QML Custom Elements](../07.QML_CustomElements/README.md)
