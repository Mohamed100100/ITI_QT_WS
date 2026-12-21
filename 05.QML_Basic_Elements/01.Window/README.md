# 01 — Window

> **Goal:** create the **top-level window** of a Qt Quick application and know how it differs from an `Item` and from `ApplicationWindow`.

**The one-sentence version:**

> `Window` is the QML type that creates an **OS-level window**; everything you see in the application lives inside its content tree.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What `Window` is](#1-what-window-is)
2. [The visual tree](#2-the-visual-tree)
3. [Example in this folder](#3-example-in-this-folder)
4. [Essential properties](#4-essential-properties)
5. [`Window` vs `Item` vs `ApplicationWindow`](#5-window-vs-item-vs-applicationwindow)
6. [Signals and lifecycle](#6-signals-and-lifecycle)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)

---

## 1. What `Window` is

- A **root visual container** that maps to a real window on the operating system (title bar, frame, drawing surface).
- It is **not an `Item`** — it does **not** inherit `anchors`, `border:`, `radius`, `rotation`, or other item properties.
- Its child items form the **scene** that Qt Quick renders through the scene graph on the GPU.
- In **Qt 6**, `Window` is available straight from `import QtQuick` (in Qt 5 it lived in `import QtQuick.Window`). The `QtQuick.Window` module still exists for `Screen` and window attached properties.

---

## 2. The visual tree

```text
Window  (OS window: title, frame, size, visibility)
└── contentItem  (implicit root item that hosts the QML children)
    ├── Rectangle  (anchors.fill: parent)
    │   └── Text   (anchors.centerIn: parent)
    └── MouseArea  (anchors.fill: parent)
```

A `Window` does not need a separate `Item` at its root — the window itself parents its declared children. Use an `Item` when you want a **movable / groupable sub-container** inside the window (see [09 — Item](../09.Item/README.md)).

---

## 3. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 05.QML_Basic_Elements / 01.Window / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Window — the top-level OS window in Qt Quick.
// Goal  : create a visible 640x480 window with a title and a centered label,
//         and show the lifecycle handlers (Component.onCompleted / onClosing).
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// import QtQuick brings Window, Rectangle, Text, MouseArea, ... into scope.
// In Qt 6, Window lives in QtQuick (in Qt 5 it was in QtQuick.Window).
import QtQuick

// Window is the root object: it creates a real window on the operating system.
// It is NOT an Item, so it has no anchors / border / radius of its own.
Window {
    // Identifier used to reference this window from QML / JavaScript.
    id: root

    // Initial client-area size of the window in pixels.
    width: 640
    height: 480

    // A Window starts hidden; set visible to true to show it.
    visible: true

    // Text displayed in the title bar / task switcher.
    // qsTr() marks the string for translation.
    title: qsTr("05.01 — Window")

    // A Rectangle child fills the window and provides a background color
    // (plus rounded corners / borders if needed, which Window itself lacks).
    Rectangle {
        // anchors.fill: parent stretches this item to cover the window's
        // content area. For a direct child of Window, parent is contentItem.
        anchors.fill: parent
        color: "#1e1e2e"

        // Text displays a greeting, centered inside the background rectangle.
        Text {
            anchors.centerIn: parent
            text: qsTr("Hello from a Qt Quick Window")
            color: "white"
            font.pixelSize: 24
        }
    }

    // Component.onCompleted runs once, after the whole object tree is created.
    // Good place for startup logging or one-time initialisation.
    Component.onCompleted: console.log("Window created:", width, "x", height)

    // onClosing fires when the user / system asks to close the window.
    // The parameter is a QQuickCloseEvent; setting close.accepted = false
    // would cancel the close. Here we log the event and accept it.
    onClosing: (close) => {
        console.log("Window is closing")
        close.accepted = true
    }
}
```

### Line by line

| Line | What it does |
|---|---|
| `import QtQuick` | Brings `Window`, `Rectangle`, `Text`, `MouseArea`, … into scope |
| `Window { ... }` | Creates the top-level window object (root of the `.qml` file) |
| `width` / `height` | Sets the window's initial client size in pixels |
| `visible: true` | **Shows** the window — without it a standalone `Window` stays hidden |
| `title` | Text shown in the title bar / task switcher |
| `Rectangle { anchors.fill: parent }` | Fills the window's content area as the background |
| `Text { anchors.centerIn: parent }` | Centers the label inside the rectangle |
| `Component.onCompleted` | Called once after the whole tree has been created |
| `onClosing: (close) => …` | Called when the user tries to close; `close.accepted = false` would cancel it |

---

## 4. Essential properties

| Property | Type | Purpose | Typical default |
|---|---|---|---|
| `width` / `height` | `int` | Window content size in pixels | `0` — always set it |
| `visible` | `bool` | Whether the window is shown | `false` |
| `title` | `string` | Title bar / task switcher text | `""` |
| `color` | `color` | Background color of the content surface | white |
| `minimumWidth` / `minimumHeight` | `int` | Lower size limit when resizing | `0` |
| `maximumWidth` / `maximumHeight` | `int` | Upper size limit when resizing | large |
| `opacity` | `real` | Whole-window opacity (`0.0`–`1.0`) | `1.0` |
| `visibility` | enum | `Window.Windowed`, `Window.Minimized`, `Window.Maximized`, `Window.FullScreen`, `Window.Hidden`, `Window.AutomaticVisibility` | `Window.Windowed` |
| `flags` | `Qt::WindowFlags` | Frame/behaviour hints, e.g. `Qt.Window \| Qt.FramelessWindowHint` | `Qt.Window` |
| `modality` | enum | Whether the window blocks input to other windows | `Qt.NonModal` |

> **`qml` tool vs built app:** when you run `qml Main.qml`, the `qml` runtime opens the window; in a built `QQmlApplicationEngine` app the C++ side loads the QML module and the window still needs `visible: true`.

---

## 5. `Window` vs `Item` vs `ApplicationWindow`

| | `Window` | `Item` | `ApplicationWindow` |
|---|---|---|---|
| **What it is** | OS window | Invisible base visual item | `Window` + Qt Quick Controls extras |
| **Module** | `QtQuick` | `QtQuick` | `QtQuick.Controls` |
| **Size** | `width` / `height` of the window | `width` / `height` inside a scene | `width` / `height` of the window |
| **Visual of its own** | No (background `color` only) | No | No |
| **Anchors / `x` / `y`** | ❌ not an `Item` | ✅ | ❌ not an `Item` |
| **Built-in `header` / `footer` / `menuBar`** | ❌ | ❌ | ✅ |
| **When to use** | Plain Qt Quick window | Grouping, layout, invisible container | Controls-based app (toolbar, status bar, menu) |

When you need **rounded corners, borders, or gradients** around the whole app, put a `Rectangle` inside the `Window` and anchor it to fill the window — not on the `Window` itself (see [02 — Rectangle](../02.Rectangle/README.md)).

---

## 6. Signals and lifecycle

| Handler / signal | When it fires |
|---|---|
| `Component.onCompleted` | Once the whole QML tree is created |
| `onClosing: (close) => { … }` | User / system asks to close; set `close.accepted = false` to cancel |
| `onActiveChanged` | Window gains/loses focus (`active` property) |
| `onVisibilityChanged` | `visibility` state changes (minimized, maximized, hidden, …) |
| `Component.onDestruction` | Window object is about to be destroyed |

```qml
Window {
    onClosing: (close) => {
        if (hasUnsavedChanges) {
            console.log("Blocked closing")
            close.accepted = false
        }
    }
}
```

---

## 7. Common mistakes

- ❌ **Forgetting `visible: true`** → the process runs but no window appears.
- ❌ **Putting a `Window` inside an `Item` or `Rectangle`** → `Window` is not a visual child item; keep it at the top level of the file (or as a separate window opened programmatically).
- ❌ **Using `anchors.fill: parent` on `Window`** → `Window` has no `anchors`; anchor the child `Rectangle` instead.
- ❌ **Setting `border` / `radius` on `Window`** → those belong to `Rectangle`.
- ❌ **Using Qt 5 `import QtQuick 2.x` / `import QtQuick.Window 2.x`** → Qt 6 uses unversioned imports and exposes `Window` from `QtQuick`.

---

## 8. Exercise

1. Add `minimumWidth: 320` and `minimumHeight: 240`, then notice the window cannot be resized smaller.
2. Add a `Text` bound to `width` and `height` (for example `text: width + " × " + height`) and resize the window.
3. Change `onClosing` to ask for confirmation (set `close.accepted = false` in one branch) and observe the difference.

---

**Previous:** [Chapter 05 — QML Basic Elements](../README.md)  
**Next:** [02 — Rectangle](../02.Rectangle/README.md)
