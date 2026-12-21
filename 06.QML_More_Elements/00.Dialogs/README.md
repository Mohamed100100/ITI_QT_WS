# Dialogs — built-in colour and message dialogs

> **Goal:** learn how to use the standard dialogs provided by the `QtQuick.Dialogs` module — `ColorDialog` for choosing a colour and `MessageDialog` for asking a question / showing a message — including how to declare them, open them with `open()`, and react to `accepted` / `rejected`.

This is the first group of [chapter 06 — QML More Elements](../README.md). Everything in this folder uses the **`QtQuick.Dialogs`** module (CMake component `QuickDialogs2`, target `Qt6::QuickDialogs2`).

**The one-sentence version:**

> Declare the dialog once as a non-visual child of the window, call `open()` from a button, and handle the result asynchronously in `onAccepted` / `onRejected` — never try to lay the dialog out or read its result immediately after opening it.

---

## Topics in this group

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 00 | **ColorDialog** | [`00.ColorDialog`](00.ColorDialog/README.md) | Pick a colour with the platform-native color dialog: `selectedColor`, `open()`, `onAccepted`, `onRejected`, and preselecting a colour before opening |
| 01 | **Messagedialog** | [`01.Messagedialog`](01.Messagedialog/README.md) | Standard message box: `title`, `text`, `informativeText`, `detailedText`, `buttons` flag combinations, `onAccepted` / `onRejected`, and `onButtonClicked(button, role)` |

### Suggested reading order

1. [00.ColorDialog](00.ColorDialog/README.md) — the smallest dialog flow: open one dialog and read one value when accepted.
2. [01.Messagedialog](01.Messagedialog/README.md) — multiple standard buttons and the relationship between `accepted`, `rejected` and `buttonClicked`.

---

## Shared idea: how Qt Quick dialogs work

All dialogs in `QtQuick.Dialogs` share the same lifecycle:

```text
Button clicked
      │
      ▼
dialog.open()  ──►  dialog window appears (non-blocking)
      │
      ├── accepting button / OK ──► accepted() ──► onAccepted: commit the result
      │
      └── Cancel / close        ──► rejected() ──► onRejected: keep previous state
```

Important properties of the design:

- **They are non-visual objects.** A `ColorDialog` / `MessageDialog` derives from `QObject`, not `Item`. Declare it at window level (outside the layouts) and call `open()`. Putting it inside a `RowLayout` / `ColumnLayout` makes no sense.
- **`open()` is asynchronous.** It returns while the dialog is still showing; the result arrives later through `accepted` or `rejected`.
- **The parent owns application state.** Store the chosen colour or status message in properties on your window (`selectedColor`, `status`, counters) and update them in the handlers. The dialog itself only reports what happened.
- **Import and link the module.** QML: `import QtQuick.Dialogs`. CMake: add `QuickDialogs2` to `find_package(Qt6 REQUIRED COMPONENTS ...)` and link `Qt6::QuickDialogs2`.

---

## Files in each example

Every topic folder has a `README.md` (full walkthrough, 9 sections) and an `example/` folder that is a standalone CMake project:

```text
06.QML_More_Elements/00.Dialogs/
├── README.md                     ← this file
├── 00.ColorDialog/
│   ├── README.md
│   └── example/
│       ├── CMakeLists.txt        ← Quick, QuickControls2, QuickLayouts, QuickDialogs2
│       ├── main.cpp
│       └── Main.qml
└── 01.Messagedialog/
    ├── README.md
    └── example/
        ├── CMakeLists.txt        ← Quick, QuickControls2, QuickLayouts, QuickDialogs2
        ├── main.cpp
        └── Main.qml
```

### How to run

Follow the detailed instructions in [chapter 06 → How to run the examples](../README.md#8-how-to-run-the-examples). Quick version:

```bash
cd 06.QML_More_Elements/00.Dialogs/00.ColorDialog/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=~/Qt/6.10.2/gcc_64
cmake --build build
./build/appColorDialogExample
```

Or preview without building:

```bash
cd 06.QML_More_Elements/00.Dialogs/00.ColorDialog/example
qml Main.qml
```

---

## Common mistakes in this group

- ❌ **Forgetting `import QtQuick.Dialogs`** → `ColorDialog is not a type` / `MessageDialog is not a type`. Also add `QuickDialogs2` / `Qt6::QuickDialogs2` in CMake for the built app.
- ❌ **Reading the result right after `open()`.** The user has not answered yet; handle `onAccepted` / `onRejected`.
- ❌ **Applying the result in `onRejected`.** Cancel / close must leave the previous application state untouched.
- ❌ **Putting the dialog inside a layout.** Dialogs are non-visual objects; declare them at window level.
- ❌ **Using a binding for the dialog's input and writing it back in `onAccepted`.** Copy the current value into the dialog before calling `open()` instead.
- ❌ **Ignoring `onRejected`.** Always decide what cancel / close means for your state (usually: change nothing, optionally update a status message).

---

**Back to chapter:** [06 — QML More Elements](../README.md)  
**Next group:** [Transforms and Animations](../01.Transforms_and_Animations/README.md)
