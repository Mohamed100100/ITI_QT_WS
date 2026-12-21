# 07 — QML Custom Elements

> **Goal:** go beyond the built-in QML elements and learn how to write your own **reusable custom elements** — start with the classic **Custom_Button** (`MButton`) pattern: a `.qml` file whose name becomes a new type, with exposed properties, property aliases, custom signals, and a private visual implementation.

This is chapter **07**, right after [06 — QML More Elements](../06.QML_More_Elements/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> A custom QML element is a **`.qml` file named after the type you want** (`MButton.qml` → `MButton`); you expose a small public API on its root (`property`, `property alias`, `signal`) and keep the internal `Rectangle` / `Text` / `MouseArea` tree private.

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 1 | **Custom_Button** | [`01.Custom_Button`](01.Custom_Button/README.md) | How to write a reusable custom element in QML: `MButton.qml` naming rule, root `Item`, public properties, `property alias`, custom signals, implicit sizing, multiple instances, and registering `QML_FILES` in CMake |

### Suggested reading order

1. [Custom_Button](01.Custom_Button/README.md) — the full walkthrough of the `MButton` component.

---

## 1. The big idea

Chapter [05 — QML Basic Elements](../05.QML_Basic_Elements/README.md) introduced the elements QML gives you out of the box (`Window`, `Item`, `Rectangle`, `Text`, `MouseArea`, `Image`, …). In real applications you rarely stop there: the same combinations appear again and again — a button, a card, a labeled input, a toolbar item. Instead of rebuilding that combination on every screen, you **combine the built-ins once in a `.qml` file** and turn that file into a new element.

```text
Built-in QML elements (chapter 05)              Custom element (chapter 07)
──────────────────────────────────              ───────────────────────────
Rectangle + Text + MouseArea  ────────────────► MButton.qml  →  use it as `MButton { ... }`
you re-wire it on every screen                  write the wiring once, reuse it everywhere
```

```text
                   ┌─────────────────────────────────────────┐
Public API         │  MButton                                │  what Main.qml sees:
(declared on root) │    btnText        (property alias)       │    MButton {
                   │    btnColor       (property)             │      btnText: "Button 1"
                   │    btnTextColor   (property)             │      onBtnClicked: ...
                   │    btnClicked()   (signal)               │    }
                   └────────────────────┬────────────────────┘
                                        │ hides
                   ┌────────────────────▼────────────────────┐
Private implementation
(in MButton.qml)   │  Item                                   │
                   │  └── Rectangle                          │
                   │      ├── Text                           │
                   │      └── MouseArea                      │
                   └─────────────────────────────────────────┘
```

The pattern rests on four ideas:

| Idea | In `MButton` |
|---|---|
| **File name = type name** | `MButton.qml` declares the type `MButton`; `Main.qml` instantiates it with `MButton { ... }` |
| **Encapsulation** | The `Rectangle`, `Text`, and `MouseArea` IDs live only inside `MButton.qml`; callers cannot (and need not) touch them |
| **Public API** | `btnText` / `btnColor` / `btnTextColor` configure the component; `btnClicked()` notifies the parent when it is clicked |
| **Reuse** | Each `MButton { ... }` instance has its own property values, own visuals, and own `onBtnClicked` handler |

---

## 2. The map of the chapter

```text
Built-in elements from chapter 05
  Window, Item, Rectangle, Text, MouseArea, Image, ...
                │
                │  compose into ONE file named after the new type
                ▼
        MButton.qml   →   type MButton
        ├── root Item                    (the component's public object)
        ├── Rectangle                    (visuals — private)
        ├── Text                         (label — exposed through btnText alias)
        ├── MouseArea                    (input — emits btnClicked signal)
        └── public API
              property alias btnText
              property color btnColor
              property color btnTextColor
              signal btnClicked()
                │
                │  instantiate as many times as needed
                ▼
        Main.qml
        ├── MButton { btnText: "Button 1" ... }
        ├── MButton { btnText: "Button 2"; btnColor: ... }
        └── MButton { width: 260; ... }
```

---

## 3. How to run the examples

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
07.QML_CustomElements/01.Custom_Button/
├── README.md          ← the topic notes (full explanation of the pattern)
└── example/           ← complete CMake project
    ├── CMakeLists.txt ← builds the app; QML_FILES lists Main.qml + MButton.qml
    ├── main.cpp       ← QGuiApplication + QQmlApplicationEngine loads Main.qml
    ├── Main.qml       ← uses the custom element
    └── MButton.qml    ← the custom element itself
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — creates the executable and registers **both** `Main.qml` and `MButton.qml` in the QML module |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine` loading `Main.qml` (fully commented) |
| `Main.qml` | The screen that instantiates the custom element (fully commented) |
| `MButton.qml` | The custom element definition — file name equals the QML type name (fully commented) |

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 07.QML_CustomElements/01.Custom_Button/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appCustomButtonExample
```

Replace the `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable to launch per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `01.Custom_Button` | `appCustomButtonExample` | `CustomButtonExample` |

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 07.QML_CustomElements/01.Custom_Button/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the `example/` folder so `MButton.qml` is found next to `Main.qml`. With CMake, both files are embedded in the executable as part of the `CustomButtonExample` QML module.

---

## 4. One-page quick reference

| Concept | Syntax | Where |
|---|---|---|
| Define a component | Create a file whose name is the type: `MButton.qml` | [Custom_Button §2](01.Custom_Button/README.md#2-the-rule-file-name--type-name) |
| Instantiate it | `MButton { btnText: "Save" }` (same folder/module, no import) | [Custom_Button §6](01.Custom_Button/README.md#6-mainqml--using-the-component) |
| Expose a child property | `property alias btnText: btnTxtId.text` | [Custom_Button §9](01.Custom_Button/README.md#9-the-public-interface) |
| Declare a custom property | `property color btnColor: "#ffd54f"` | [Custom_Button §9](01.Custom_Button/README.md#9-the-public-interface) |
| Declare a custom signal | `signal btnClicked()` | [Custom_Button §9](01.Custom_Button/README.md#9-the-public-interface) |
| Emit the signal | `rootId.btnClicked()` inside `MouseArea.onClicked` | [Custom_Button §5](01.Custom_Button/README.md#5-mbuttonqml--the-component) |
| Handle the signal | `MButton { onBtnClicked: { ... } }` | [Custom_Button §8](01.Custom_Button/README.md#8-how-the-click-travels) |
| Give the component a natural size | `implicitWidth` / `implicitHeight` on the root | [Custom_Button §10](01.Custom_Button/README.md#10-sizing-the-component) |
| Register QML files | `qt_add_qml_module(... QML_FILES Main.qml MButton.qml)` | [Custom_Button §12](01.Custom_Button/README.md#12-cmake-and-qml-modules) |

---

## 5. Key takeaways

- **A custom element is a `.qml` file.** Its **file name (with capital first letter) becomes the type name**; no extra registration syntax is needed inside QML itself.
- **The root element is the component's public object.** In `MButton.qml` it is an `Item`: invisible by itself, it holds the public API and the visible children.
- **Expose only what callers should change.** Use `property alias` to open an existing child property (`btnText` → `Text.text`), or a normal `property` with a default when internal bindings derive from it (`btnColor`, `btnTextColor`).
- **Use signals for notifications, not for application logic.** `MouseArea.onClicked` emits `btnClicked()`; the screen using `MButton` decides what the click does via `onBtnClicked`.
- **Give reusable elements an intrinsic size** with `implicitWidth` / `implicitHeight` based on their content, so layouts can size them naturally while callers can still override `width` / `height`.
- **List every component in CMake `QML_FILES`** so it becomes part of the QML module and is available to other files in that module — forgetting `MButton.qml` means `MButton is not a type` in the built app.
- **Reuse scales naturally**: multiple `MButton { ... }` instances share one definition but each has its own properties, internal child tree, and signal handlers.

---

## 6. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — `07.QML_CustomElements` / `Custom_Button` example.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8).
- Qt documentation: [QML Object Types](https://doc.qt.io/qt-6/qtqml-typesystem-objecttypes.html) · [Defining QML Types from QML](https://doc.qt.io/qt-6/qtqml-documents-definetypes.html) · [Property Binding](https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html) · [Signal and Handler Event System](https://doc.qt.io/qt-6/qtqml-syntax-signals.html) · [qt_add_qml_module](https://doc.qt.io/qt-6/qt-add-qml-module.html).
- Local source exercise: [`OnSession/session_3/Custom_Button/`](../OnSession/session_3/Custom_Button/README.md).

---

**Previous chapter:** [06 — QML More Elements](../06.QML_More_Elements/README.md)  
**Next chapter:** [08 — Positioners, Layouts and Model/View](../08.Positioners_Layouts_ModelView/README.md)
