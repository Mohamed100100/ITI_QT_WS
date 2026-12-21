# 01 — Custom_Button

> **Goal:** learn how to turn plain QML elements into a **reusable custom element** (`MButton`) — a `.qml` file with its own public properties, a custom signal, and a private visual implementation — and then use it multiple times from `Main.qml`.

**The one-sentence version:**

> A custom element in QML is just a **`.qml` file whose file name becomes a new type**; you expose what users may configure (`property` / `property alias`) and what they may react to (`signal`), while the internal elements stay private.

This topic is part of [chapter 07 — QML Custom Elements](../README.md).

---

## Table of contents

1. [What a custom element is](#1-what-a-custom-element-is)
2. [The rule: file name = type name](#2-the-rule-file-name--type-name)
3. [Anatomy of MButton](#3-anatomy-of-mbutton)
4. [The example folder](#4-the-example-folder)
5. [`MButton.qml` — the component](#5-mbuttonqml--the-component)
6. [`Main.qml` — using the component](#6-mainqml--using-the-component)
7. [Line by line](#7-line-by-line)
8. [How the click travels](#8-how-the-click-travels)
9. [The public interface](#9-the-public-interface)
10. [Sizing the component](#10-sizing-the-component)
11. [Reuse and customization](#11-reuse-and-customization)
12. [CMake and QML modules](#12-cmake-and-qml-modules)
13. [Growing the component](#13-growing-the-component)
14. [Common mistakes](#14-common-mistakes)
15. [Exercise](#15-exercise)
16. [Quick Q&A](#16-quick-qa)

---

## 1. What a custom element is

Built-in QML elements — `Window`, `Item`, `Rectangle`, `Text`, `MouseArea`, … — are C++ classes registered with the QML engine. A **custom element** is the next step: you compose those existing elements inside one `.qml` file, give that file a name, and from then on use it **exactly like a built-in element**:

```qml
MButton {
    btnText: "Save"
    onBtnClicked: console.log("saved")
}
```

```text
Built-in elements                              Custom element
─────────────────                              ──────────────
Rectangle   Text   MouseArea   ──────────►     MButton.qml  →  type MButton
(you wire them together                      └─ one reusable thing: a button
 in every screen that needs a button)           with a small public API
```

A `.qml` file can play two different roles:

| Role | Example | How it is used |
|---|---|---|
| **Application entry / screen** | `Main.qml` | Loaded by `QQmlApplicationEngine::loadFromModule(...)` in `main.cpp` |
| **Reusable component** | `MButton.qml` | Instantiated inside other QML files with `MButton { ... }` |

Both are written in the same QML syntax — the difference is **how they are used**, not a special language feature.

### Why make a custom element?

- **Encapsulation** — callers see `btnText`, `btnColor`, `btnClicked`; they never touch the internal `Rectangle`, `Text`, or `MouseArea`.
- **Reuse** — write the button once, instantiate it as many times as needed; each instance can still be configured separately.
- **Consistency** — every button in the app has the same padding, radius, hover behaviour, and signal name; fixing a bug in one file fixes all instances.
- **Clean screens** — `Main.qml` describes *what* the UI has (three buttons, labels, click handlers), not *how* a button is drawn.

---

## 2. The rule: file name = type name

QML's component resolution is built on a very simple convention:

| File name | Type name you use in QML |
|---|---|
| `MButton.qml` | `MButton` |
| `Label.qml` | `Label` |
| `SettingsPage.qml` | `SettingsPage` |

Rules and consequences:

1. **The file name must start with an uppercase letter** to be used as a type (`MButton.qml`, not `mButton.qml`).
2. **The name is case-sensitive and exact.** `MButton { }` looks for `MButton.qml` — `Mbutton.qml` will not match and QML reports `MButton is not a type`.
3. **Same folder / same QML module → no import needed.** `MButton.qml` and `Main.qml` are both listed in the same `qt_add_qml_module(... QML_FILES ...)`, so `Main.qml` can use `MButton` directly. (If the component lived in another module or an imported directory, you would `import` that module/path.)
4. **The type comes from the root object inside the file.** `MButton.qml` can have any root element — here it is an `Item` — and that becomes the base of every `MButton` instance.
5. **Avoid names that clash with built-in types.** Naming the file `Button.qml` shadows/conflicts with `QtQuick.Controls`'s `Button`; a prefix such as `MButton` or `AppButton` avoids ambiguity.
6. **The file must be part of the build.** In a CMake project it must be listed under `QML_FILES` of `qt_add_qml_module()` (see [§12](#12-cmake-and-qml-modules)).

---

## 3. Anatomy of MButton

`MButton.qml` has one root `Item` that groups three visible children, plus a small **public interface** declared on the root:

```text
MButton.qml
┌─ Item (id: rootId) ──────────────────────────────────┐
│  PUBLIC INTERFACE (usable from outside)               │
│    signal btnClicked()                                │
│    property alias btnText  → btnTxtId.text            │
│    property color btnColor      (default #ffd54f)     │
│    property color btnTextColor  (default #1e1e2e)     │
│                                                       │
│  PRIVATE IMPLEMENTATION                               │
│  ┌─ Rectangle (id: buttonId) ──────────────────────┐ │
│  │ anchors.fill: parent                             │ │
│  │ implicitWidth  = label width  + 32               │ │
│  │ implicitHeight = label height + 20               │ │
│  │ color ← btnColor (darkens when pressed,          │ │
│  │                   lightens on hover)             │ │
│  │ ┌─ Text (id: btnTxtId) ───────────────────────┐  │ │
│  │ │ text ← "Button" (or btnText via alias)      │  │ │
│  │ │ color ← btnTextColor                        │  │ │
│  │ └─────────────────────────────────────────────┘  │ │
│  │ ┌─ MouseArea (id: mouseAreaId) ───────────────┐  │ │
│  │ │ anchors.fill: parent, hoverEnabled: true    │  │ │
│  │ │ onClicked → rootId.btnClicked()             │  │ │
│  │ └─────────────────────────────────────────────┘  │ │
│  └──────────────────────────────────────────────────┘ │
└───────────────────────────────────────────────────────┘
```

What each part does and why it is designed that way:

| Part | Role | Why |
|---|---|---|
| **Root `Item`** | Invisible container; defines the component's geometry and holds the public API | An `Item` has no visuals of its own, so the outer shape can be changed later (e.g. swap `Rectangle` for an `Image` or `Rectangle` + shadow) without changing the public type or callers |
| **`Rectangle`** | Draws the button surface, padding, radius, border, and state colour | Visual-only concern; hidden from callers unless exposed |
| **`Text`** | Displays the label | Its `text` is exposed only through the `btnText` alias |
| **`MouseArea`** | Detects click/hover and shows the hand cursor | Input-only concern; it translates a raw click into the semantic `btnClicked()` signal |
| **`signal btnClicked()`** | Tells the outside world “the button was clicked” | The component does **not** decide what a click means (save? close? fetch?); the screen using `MButton` decides |
| **`property alias btnText`** | Lets callers set/get the label | The internal `Text` id is private to `MButton.qml`; an alias is the controlled door to it |
| **`btnColor` / `btnTextColor`** | Let callers theme the button | Normal properties with sensible defaults; internal bindings react when callers overwrite them |

> **Key separation:** `MButton` reports the event (`btnClicked`); `Main.qml` handles the event (`onBtnClicked`). That is what makes the component reusable across screens with different behaviour.

---

## 4. The example folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), the fully commented [`Main.qml`](example/Main.qml), and the reusable component [`MButton.qml`](example/MButton.qml):

```text
01.Custom_Button/
├── README.md
└── example/
    ├── CMakeLists.txt   ← builds the executable; lists Main.qml + MButton.qml in QML_FILES
    ├── main.cpp         ← QGuiApplication + QQmlApplicationEngine loads Main.qml
    ├── Main.qml         ← window that creates three MButton instances
    └── MButton.qml      ← the custom button element (file name = type name)
```

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

| File | Role |
|---|---|
| `MButton.qml` | The **definition**: root `Item` + `Rectangle` + `Text` + `MouseArea` + public API |
| `Main.qml` | The **usage**: three instances of `MButton` with different labels, colours, and widths |
| `CMakeLists.txt` | Registers **both** QML files in the `CustomButtonExample` QML module |
| `main.cpp` | Loads `Main` from the `CustomButtonExample` module |

---

## 5. `MButton.qml` — the component

```qml
// ============================================================================
// 07.QML_CustomElements / 01.Custom_Button / example / MButton.qml
// ----------------------------------------------------------------------------
// MButton — a reusable custom button component written in pure QML.
//
// A file named MButton.qml automatically declares a QML type called `MButton`.
// Any other QML file in the same QML module can create it with `MButton { ... }`.
//
// Public interface exposed to users of the component:
//   Properties:
//     btnText       → alias to the internal Text.text (read / write)
//     btnColor      → background colour of the button
//     btnTextColor  → colour of the label
//   Signal:
//     btnClicked()  → emitted when the internal MouseArea is clicked
//
// Everything else (the Rectangle, Text, MouseArea and their ids) is an
// implementation detail and stays private inside this component.
// ============================================================================

// import QtQuick gives us Item, Rectangle, Text and MouseArea.
import QtQuick

// Root element: an invisible Item that groups and sizes the visible children.
// The file name (MButton.qml) is the public type name used by other QML files.
Item {
    // Root id used inside this file to reach the public properties and signal.
    id: rootId

    // The root Item has no visual appearance of its own. Its implicit size is
    // taken from the inner Rectangle so layouts and anchors get a sensible
    // default size. If a user sets `width` / `height` on an MButton instance,
    // that explicit value wins and the Rectangle stretches to fill it because
    // of `anchors.fill: parent` below.
    implicitWidth: buttonId.implicitWidth
    implicitHeight: buttonId.implicitHeight

    // ------------------------------------------------------------------------
    // PUBLIC INTERFACE — everything a user of MButton may set or connect to.
    // ------------------------------------------------------------------------

    // Custom signal: emitted when the button is clicked. Users connect to it
    // with the handler `onBtnClicked: { ... }` on each MButton instance.
    signal btnClicked()

    // Property alias: re-exposes the internal label's `text` property under
    // the public name `btnText`. Reading or writing `btnText` on an instance
    // reads/writes `btnTxtId.text` directly — it is the same property, not a
    // copy, so changes are reflected in both directions automatically.
    property alias btnText: btnTxtId.text

    // Custom properties with default values. The user can override them on an
    // instance; bindings inside this file keep the visuals in sync whenever
    // they change.
    property color btnColor: "#ffd54f"       // normal background colour
    property color btnTextColor: "#1e1e2e"   // label colour

    // ------------------------------------------------------------------------
    // VISUAL IMPLEMENTATION — private children of the root Item.
    // ------------------------------------------------------------------------

    // The visible button surface.
    Rectangle {
        id: buttonId

        // Stretch to the root Item's size. When the root uses its implicit
        // size, that equals implicitWidth/implicitHeight below; when the user
        // sets width/height explicitly, the button follows those values.
        anchors.fill: parent

        // Size requested by the content: label size + padding on each side.
        // `implicitWidth`/`implicitHeight` on Text are computed from the text
        // and font; adding padding guarantees the label always fits.
        implicitWidth: btnTxtId.implicitWidth + 32
        implicitHeight: btnTxtId.implicitHeight + 20
        radius: 8

        // Binding: the colour reacts to mouse state automatically —
        // darker while pressed, slightly lighter while hovered, normal otherwise.
        color: mouseAreaId.pressed
               ? Qt.darker(rootId.btnColor, 1.2)
               : mouseAreaId.containsMouse
                 ? Qt.lighter(rootId.btnColor, 1.08)
                 : rootId.btnColor

        // Thin darker border so light buttons stay visible on light windows.
        border.width: 1
        border.color: Qt.darker(rootId.btnColor, 1.35)

        // Label centred inside the rectangle.
        Text {
            id: btnTxtId
            anchors.centerIn: parent
            text: "Button"                    // default label; change via btnText
            color: rootId.btnTextColor
            font.pixelSize: 16
        }

        // MouseArea makes the rectangle clickable. It is invisible and fills
        // the whole button so every pixel inside accepts clicks and hover.
        MouseArea {
            id: mouseAreaId
            anchors.fill: parent

            // Required for `containsMouse` (used in the colour binding above)
            // and for hover feedback.
            hoverEnabled: true

            // Show a pointing-hand cursor while the pointer is over the button.
            cursorShape: Qt.PointingHandCursor

            // On click emit the component's public signal. The file using
            // MButton decides what happens by writing `onBtnClicked: ...`.
            onClicked: rootId.btnClicked()
        }
    }
}
```

Reading the file from top to bottom:

1. **`MButton.qml` → type `MButton`.** No declaration inside the file says “this is a button type”; the file name is the declaration.
2. **Root `Item`** is the component's public object. Callers can set `width`, `height`, `anchors`, `x`, `y`, `visible`, etc. — all normal `Item` properties work on every `MButton` instance.
3. **Public API comes first** (`btnClicked`, `btnText`, `btnColor`, `btnTextColor`) so anyone opening the file sees what can be configured before reading the visuals.
4. **Implementation children are private.** Their `id`s (`buttonId`, `btnTxtId`, `mouseAreaId`) are only in scope inside `MButton.qml`.
5. **Internal bindings use the public properties** (`rootId.btnColor`, `rootId.btnTextColor`) so changing a property on an instance updates the visuals automatically.
6. **`MouseArea.onClicked` emits the custom signal** with `rootId.btnClicked()`. No application logic (logging, navigation, network) lives inside the component.

---

## 6. `Main.qml` — using the component

```qml
// ============================================================================
// 07.QML_CustomElements / 01.Custom_Button / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Custom_Button — building and reusing a custom QML element.
// Goal  : create three instances of the custom `MButton` component defined in
//         MButton.qml, configure each one through its public properties, and
//         react to its custom `btnClicked` signal in this file.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Column, Text, anchors, etc. into scope.
// MButton does NOT need an import because MButton.qml lives in the same QML
// module/folder and its file name becomes a type name available here.
import QtQuick

// Root OS window of the example.
Window {
    // Internal id so the click counter can be referenced from handlers below.
    id: window

    // Window geometry and visibility.
    width: 640
    height: 480
    visible: true
    title: qsTr("07.01 — Custom Button (MButton)")

    // State kept by the *user* of the component. MButton knows nothing about
    // it — the component only emits btnClicked(); this file decides what to do.
    property int clickCount: 0

    // Column stacks the custom buttons vertically and centers them.
    Column {
        anchors.centerIn: parent
        spacing: 14
        width: 300

        // --------------------------------------------------------------------
        // INSTANCE 1 — default colours, custom label
        // `MButton { ... }` creates an instance just like a built-in element.
        // btnText writes through the alias to the internal Text.text.
        // onBtnClicked is the handler for the custom signal btnClicked().
        // --------------------------------------------------------------------
        MButton {
            anchors.horizontalCenter: parent.horizontalCenter
            btnText: "Button 1"
            onBtnClicked: {
                window.clickCount += 1
                console.log(btnText + " clicked — total: " + window.clickCount)
            }
        }

        // --------------------------------------------------------------------
        // INSTANCE 2 — same component, different colours
        // btnColor / btnTextColor are custom properties declared in MButton.qml.
        // Each instance owns its own values; changing one does not affect others.
        // --------------------------------------------------------------------
        MButton {
            anchors.horizontalCenter: parent.horizontalCenter
            btnText: "Button 2"
            btnColor: "#80cbc4"
            btnTextColor: "#102027"
            onBtnClicked: {
                window.clickCount += 1
                console.log(btnText + " clicked — total: " + window.clickCount)
            }
        }

        // --------------------------------------------------------------------
        // INSTANCE 3 — explicit width overrides the implicit content width.
        // MButton's root Item exposes implicitWidth/implicitHeight, so giving
        // `width: 260` here stretches the button while the label stays centred.
        // --------------------------------------------------------------------
        MButton {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 260
            btnText: "A wider MButton"
            btnColor: "#ff8a80"
            btnTextColor: "white"
            onBtnClicked: {
                window.clickCount += 1
                console.log(btnText + " clicked — total: " + window.clickCount)
            }
        }

        // Simple readout proving that the parent receives the signal and can
        // update its own state. `clickCount` is a normal property binding.
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Total clicks: " + window.clickCount
            color: "#555"
        }
    }
}
```

This screen shows the three most important things about using a custom element:

- **Instantiation feels like a built-in type** — `MButton { ... }` needs no `import` because `MButton.qml` is in the same QML module as `Main.qml`.
- **Each instance is independent** — three buttons, three sets of property values (`btnText`, `btnColor`, `btnTextColor`, and an explicit `width: 260` on the third one).
- **The parent handles the custom signal** — every `onBtnClicked` handler increments `window.clickCount` and logs the clicked label; the `Text` binding at the bottom updates automatically.

---

## 7. Line by line

### `MButton.qml`

| Line / construct | What it does |
|---|---|
| `import QtQuick` | Brings `Item`, `Rectangle`, `Text`, `MouseArea` into scope (the component only needs core `QtQuick`) |
| `Item { id: rootId ... }` | Root container; also gives the component a stable internal reference `rootId` for the public API |
| `implicitWidth: buttonId.implicitWidth` | Preferred width of the whole component = the inner rectangle's content-based size |
| `implicitHeight: buttonId.implicitHeight` | Preferred height = the inner rectangle's content-based size |
| `signal btnClicked()` | Declares a custom signal; callers connect with `onBtnClicked:` |
| `property alias btnText: btnTxtId.text` | Alias to the label's `text`; reading/writing `btnText` reads/writes the `Text` directly |
| `property color btnColor: "#ffd54f"` | Public style property with a default; overridable per instance |
| `property color btnTextColor: "#1e1e2e"` | Public label-colour property with a default |
| `Rectangle { id: buttonId ... }` | Visible button background; private implementation |
| `anchors.fill: parent` | Rectangle follows the root `Item`'s actual size |
| `implicitWidth: btnTxtId.implicitWidth + 32` | Rectangle's natural width = label width + 16 px padding each side |
| `implicitHeight: btnTxtId.implicitHeight + 20` | Natural height = label height + 10 px padding top/bottom |
| `radius: 8` | Rounded corners |
| `color: mouseAreaId.pressed ? ...` | Binding: darker while pressed, lighter while hovered, otherwise `btnColor` |
| `border.width: 1; border.color: ...` | Thin darker outline derived from `btnColor` |
| `Text { id: btnTxtId ... }` | Centered label; `text` defaults to `"Button"` and is exposed through `btnText` |
| `MouseArea { id: mouseAreaId ... }` | Invisible click/hover handler filling the rectangle |
| `hoverEnabled: true` | Required for `containsMouse` (hover colour) |
| `cursorShape: Qt.PointingHandCursor` | Hand cursor over the button |
| `onClicked: rootId.btnClicked()` | Converts the raw click into the component's semantic signal |

### `Main.qml`

| Line / construct | What it does |
|---|---|
| `import QtQuick` | Brings `Window`, `Column`, `Text`, … into scope. `MButton` needs no import (same module) |
| `Window { id: window ... }` | Application window; `id: window` lets handlers read/write `window.clickCount` |
| `property int clickCount: 0` | Screen-level state; `MButton` has no idea it exists |
| `Column { anchors.centerIn: parent; spacing: 14; width: 300 }` | Centers and stacks the instances and the click readout |
| `MButton { ... }` | Creates an instance of the custom component, exactly like a built-in element |
| `btnText: "Button 1"` | Writes through the alias into that instance's internal `Text.text` |
| `btnColor: "#80cbc4"` / `btnTextColor: ...` | Overrides the custom style properties for this instance only |
| `width: 260` | Explicit width overrides the component's implicit width; the inner rectangle stretches |
| `onBtnClicked: { ... }` | Handler for the custom signal — runs when `rootId.btnClicked()` is emitted |
| `window.clickCount += 1` | Side effect decided by the parent, not the component |
| `console.log(btnText + ...)` | Reading the alias gives the label of *that* instance |
| `Text { text: "Total clicks: " + window.clickCount }` | Binding updates automatically when `clickCount` changes |

---

## 8. How the click travels

When the user clicks a button, the event goes through four layers:

```text
User clicks inside the Rectangle
        │
        ▼
MouseArea.onClicked (in MButton.qml)
        │  the low-level input event ends here
        ▼
rootId.btnClicked()  — custom signal emitted
        │  component's public "notification" boundary
        ▼
onBtnClicked (in Main.qml, on that MButton instance)
        │  screen-level logic
        ├──► window.clickCount += 1
        └──► console.log(...)
                    │
                    ▼
Text { text: "Total clicks: " + window.clickCount }   ← binding re-evaluates
```

Two important distinctions:

- **`onClicked` is built-in** (from `MouseArea`); it lives *inside* the component.
- **`onBtnClicked` is custom** (from `signal btnClicked()`); it lives *where the component is used*.

The component never calls the parent directly. It only emits its signal, so any number of screens can attach different behaviours without editing `MButton.qml`.

---

## 9. The public interface

A reusable component's **public API** is everything declared on the root element (or made accessible through it). The three main tools are properties, property aliases, and signals:

| Tool | Syntax in `MButton.qml` | Used from outside as | Best for |
|---|---|---|---|
| **Custom property** | `property color btnColor: "#ffd54f"` | `btnColor: "#80cbc4"` | Values that belong to the component's own API and drive internal bindings |
| **Property alias** | `property alias btnText: btnTxtId.text` | `btnText: "Save"` (and reading `btnText`) | Exposing an **existing** property of an internal child without duplicating storage |
| **Custom signal** | `signal btnClicked()` | `onBtnClicked: { ... }` | Notifying the outside world that something happened |
| **Built-in root property** | inherited from `Item` | `width: 260`, `anchors...`, `visible` | Geometry/layout properties already provided by the root type |

### Property alias vs custom property

```qml
// Alias: no new value is stored. btnText IS btnTxtId.text.
property alias btnText: btnTxtId.text

// Custom property: stores its own value; the visuals bind to it.
property color btnColor: "#ffd54f"
```

- Use an **alias** when the child already has the property you want to expose (`Text.text`, `Rectangle.color`, `Image.source`, …). The alias points at that property live in both directions.
- Use a **custom property** when you want a clean API value with a default and internal bindings that derive from it (as with `btnColor` → pressed/hover/normal colour). If you aliased `btnColor` straight to `buttonId.color`, you could not also bind `buttonId.color` to hover/pressed logic without a binding conflict.
- An alias target must be a real property on an `id` visible inside the file; aliasing something that does not exist fails at load time.
- You can expose as many aliases/properties as you want, but keep the API **small and intentional** — every exposed member is something you have to maintain.

### Custom signals

```qml
signal btnClicked()                 // declaration on the root
rootId.btnClicked()                 // emit it (function-call syntax)
onBtnClicked: { ... }               // handler name = "on" + capitalised signal name
```

- Signal names start with a lowercase letter; the handler capitalises the first letter after `on`.
- Signals can carry parameters, e.g. `signal clickedAt(real x, real y)` → handler `onClickedAt: (x, y) => { ... }`; emit with `rootId.clickedAt(mouseAreaId.mouseX, mouseAreaId.mouseY)`.
- A signal is a notification, not a return value; the caller cannot return data through it.

---

## 10. Sizing the component

A root `Item` has **zero width and height by default**. If you forget to size the component, everything inside is clipped or invisible and the button cannot be clicked. This example handles sizing the idiomatic QML way:

```qml
Item {
    implicitWidth: buttonId.implicitWidth
    implicitHeight: buttonId.implicitHeight

    Rectangle {
        id: buttonId
        anchors.fill: parent
        implicitWidth: btnTxtId.implicitWidth + 32
        implicitHeight: btnTxtId.implicitHeight + 20
        // ...
    }
}
```

How the size chain works:

| Step | Value |
|---|---|
| `Text.implicitWidth` / `implicitHeight` | Computed by QML from the string + font (no explicit size set) |
| `Rectangle.implicitWidth` / `implicitHeight` | Label's implicit size + padding |
| `Item.implicitWidth` / `implicitHeight` | Copies the rectangle's implicit size |
| `Item.width` / `height` when caller sets nothing | Defaults to the implicit size |
| `Item.width` / `height` when caller sets `width: 260` | Explicit value wins; `anchors.fill: parent` stretches the rectangle to 260 |

- **`implicitWidth` / `implicitHeight` = the size the item would like to have based on its content.** Layouts (`RowLayout`, `ColumnLayout`, anchors) use it to compute natural sizes.
- **`width` / `height` = the actual size.** Setting them explicitly overrides the implicit size — that is why `MButton { width: 260 }` works without any extra code in the component.
- The source exercise also uses `width: buttonId.width; height: buttonId.height` on the root. That works, but it turns the root's size into a one-way binding to the child, so callers cannot freely assign `width`/`height` to an instance. `implicitWidth`/`implicitHeight` is the recommended pattern for reusable elements.
- If you later add padding properties, compute the implicit sizes from them instead of hardcoding `32` / `20`.

---

## 11. Reuse and customization

The same `MButton.qml` can be used in any QML file of the same module:

```qml
MButton {
    btnText: "Button 1"                       // default colours
    onBtnClicked: console.log(btnText + " clicked")
}

MButton {
    btnText: "Button 2"
    btnColor: "#80cbc4"                       // teal
    btnTextColor: "#102027"
    onBtnClicked: console.log(btnText + " clicked")
}

MButton {
    width: 260                                // explicit width overrides implicit width
    btnText: "A wider MButton"
    btnColor: "#ff8a80"
    btnTextColor: "white"
    onBtnClicked: console.log(btnText + " clicked")
}
```

What is shared and what is per instance:

| Thing | Shared? | Notes |
|---|---|---|
| Component definition (`MButton.qml`) | ✅ Shared | One file defines the look, padding, radius, and click wiring for all instances |
| Signals emitted | ✅ Same signal name | Each instance emits its own `btnClicked()` |
| Property values (`btnText`, `btnColor`, `btnTextColor`, `width`, …) | ❌ Per instance | Each instance stores its own values and has its own internal children |
| Internal children (`Rectangle`, `Text`, `MouseArea`) | ❌ Per instance | Every instance constructs its own private object tree |

You can read an alias back at any time — inside a handler `btnText` returns that instance's current label, and changing `btnText` in code updates the internal `Text` immediately (two-way link).

> **Scope reminder:** the internal ids (`buttonId`, `btnTxtId`, `mouseAreaId`) exist only inside `MButton.qml`. In `Main.qml` they are not visible — use the exposed properties/aliases/signals. The root id `rootId` is likewise private to `MButton.qml`.

---

## 12. CMake and QML modules

Both QML files belong to the same QML module, declared in [`example/CMakeLists.txt`](example/CMakeLists.txt):

```cmake
qt_add_qml_module(appCustomButtonExample
    URI CustomButtonExample
    VERSION 1.0
    QML_FILES
        Main.qml
        MButton.qml
)
```

Why this matters:

- **`QML_FILES` must list every component.** `MButton.qml` is not discovered automatically by the build. If it is missing from `QML_FILES`, the module's generated `qmldir`/type registration will not know `MButton`, and `Main.qml` fails at runtime with `MButton is not a type`.
- **Same URI = same module scope.** Because `Main.qml` and `MButton.qml` share `URI CustomButtonExample`, `Main.qml` can instantiate `MButton` without an import.
- **`main.cpp` only loads the entry point** — `engine.loadFromModule("CustomButtonExample", "Main")`. The engine resolves `MButton` from the same module automatically.
- **The `qml` preview tool works too** when run from the `example/` folder, because `MButton.qml` sits next to `Main.qml`:

```bash
cd 07.QML_CustomElements/01.Custom_Button/example
qml Main.qml
```

- **Building with CMake** embeds both `Main.qml` and `MButton.qml` (via `qmlcachegen`) and registers their types; the executable is self-contained:

```bash
cd 07.QML_CustomElements/01.Custom_Button/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appCustomButtonExample
```

Replace the Qt path with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). This is the same build flow as the chapter 05 examples — see [How to run the examples](../README.md#3-how-to-run-the-examples).

---

## 13. Growing the component

Once the basic pattern is clear, the same structure scales:

### Add more exposed properties

```qml
Item {
    id: rootId
    // ...
    property alias btnText: btnTxtId.text
    property color btnColor: "#ffd54f"
    property color btnTextColor: "#1e1e2e"
    property real btnRadius: 8
    property real horizontalPadding: 16
    property real verticalPadding: 10
    property bool hoverEnabled: true
    // ...
    Rectangle {
        id: buttonId
        radius: rootId.btnRadius
        // width: label width + rootId.horizontalPadding * 2 ...
    }
    MouseArea {
        id: mouseAreaId
        hoverEnabled: rootId.hoverEnabled
        enabled: rootId.enabled    // inherited from Item / MouseArea
        // ...
    }
}
```

Callers can then configure every instance without touching the internals.

### Signals with parameters

```qml
// In MButton.qml
signal btnClicked(real x, real y)

MouseArea {
    id: mouseAreaId
    anchors.fill: parent
    onClicked: (mouse) => rootId.btnClicked(mouse.x, mouse.y)
}

// In Main.qml
MButton {
    btnText: "Tell me where"
    onBtnClicked: (x, y) => console.log("clicked at", x, y)
}
```

### Methods as part of the API

A QML component can also expose JavaScript functions (methods) on its root:

```qml
Item {
    id: rootId
    function focusButton() { mouseAreaId.forceActiveFocus() }
}
```

Call them through an instance id: `btn1.focusButton()`.

### Container components (`default property`)

For a component that should *hold* arbitrary children (a card, a panel, a custom layout), declare a default property so children written inside the instance are redirected to an internal container:

```qml
Item {
    id: rootId
    default property alias content: innerColumn.data
    Column { id: innerColumn; anchors.fill: parent }
}
```

### Choosing the right approach

| Situation | Approach |
|---|---|
| Reusable visual element used across screens | **Named `.qml` file** (`MButton.qml`) — the pattern in this topic |
| One-off component used as a delegate in a `ListView` / `Repeater` | Inline `Component { ... }` (same idea, no file) |
| A component that should behave like a Qt Quick Control (focus, accessibility, styles) | Start from `QtQuick.Controls` `Button` / `Control` and customise `background` / `contentItem` |
| Many components in one feature/module | Put them in a folder and register them in a QML module (`qt_add_qml_module`), or add a `qmldir` |

> **Design rule of thumb:** keep the public API on the root element, keep implementation details (IDs, helper items, layout structure) private, and emit semantic signals instead of embedding application logic.

---

## 14. Common mistakes

- ❌ **Wrong file name / case** — `mbutton.qml` or `Mbutton.qml` does not define `MButton`; QML reports `MButton is not a type`.
- ❌ **Forgetting `MButton.qml` in `QML_FILES`** — works if you happen to run `qml Main.qml` from the folder, but the CMake-built module does not know the type and the app fails at startup.
- ❌ **Root `Item` has no size** — without `implicitWidth`/`implicitHeight` (or explicit `width`/`height`), the component is 0×0: nothing is visible and clicks do not register.
- ❌ **Trying to reach internal ids from `Main.qml`** — `btnTxtId` / `buttonId` do not exist outside `MButton.qml`; expose them with aliases/properties instead.
- ❌ **Assigning an undeclared property** (`btnColor: "red"` when `MButton.qml` has no `btnColor`) — QML error: cannot assign to non-existent property.
- ❌ **Wrong handler name** — a custom `signal btnClicked()` produces `onBtnClicked`, not `onClicked`. Using `onClicked` on `MButton` fails unless `MButton` itself declares a `clicked` signal.
- ❌ **Trying to connect `btnClicked` as a property** — signals are emitted/connected via handlers, not assigned a value.
- ❌ **Hard-coding behaviour inside the component** — calling network/dialog code inside `MButton` makes it unusable elsewhere; emit the signal and let each screen decide.
- ❌ **Alias to a non-existent target** — `property alias x: something.text` requires `something` to be an `id` visible in the file with a `text` property.
- ❌ **Conflicting bindings after exposing a child colour via alias** — if you write `property alias btnColor: buttonId.color`, do not also assign `buttonId.color: ...` (the two assignments fight over the same property). Use a normal `property color` + binding, as this example does.

---

## 15. Exercise

1. **Expose the corner radius.** Add `property real btnRadius: 8` to `MButton.qml`, bind `radius: rootId.btnRadius`, and give the third instance `btnRadius: 18`. Run the app and confirm only that button is rounder.
2. **Send the click position.** Change the signal to `signal btnClicked(real x, real y)`, emit it from `MouseArea` with `mouse.x` / `mouse.y`, and update the three `onBtnClicked` handlers to log the position.
3. **Add a hover-readout.** Expose `readonly property bool hovered: mouseAreaId.containsMouse` and add a `Text` in `Main.qml` bound to `btn1.hovered` (give the first button an `id`). Move the mouse over it and watch the text change.
4. **Make the button reusable in another screen.** Copy `MButton.qml` into a new example (or add another QML file to the module) and instantiate it there. Remember to add the new file to `QML_FILES` and load the right entry file from `main.cpp` / the preview command.
5. **Stretch challenge.** Add a `disabled` look: declare `property bool btnEnabled: true`, set `MouseArea.enabled: rootId.btnEnabled`, and lower the rectangle's opacity when disabled.

---

## 16. Quick Q&A

| Question | Answer |
|---|---|
| **Why can't `Main.qml` access `Text.text` directly?** | The `Text` and its `id` are implementation details local to `MButton.qml`; QML component instances expose only properties declared on the root. Expose the value with `property alias btnText: btnTxtId.text`. |
| **How do I let callers change the label?** | A `property alias` (here `btnText`) or a normal custom property. The alias writes straight into the internal `Text.text`. |
| **How does the parent react to a click?** | Declare `signal btnClicked()` on the root, emit it from `MouseArea.onClicked`, and write `onBtnClicked: { ... }` on the instance in `Main.qml`. |
| **Can I still set `width`/`height` on an `MButton`?** | Yes. They are properties of the root `Item`. With `implicitWidth`/`implicitHeight` set, an explicit `width`/`height` overrides the natural size and the inner rectangle stretches via `anchors.fill`. |
| **What happens if the root has no size?** | The root `Item` defaults to 0×0; children are clipped/not hit-tested and the button is effectively invisible. Always give it an intrinsic size or set width/height. |
| **Why is no `import` needed for `MButton`?** | `MButton.qml` and `Main.qml` are in the same directory and same QML module (`QML_FILES` of the same `qt_add_qml_module`). For a component in another module, import that module's URI. |
| **What is the difference between `property` and `property alias`?** | A `property` creates a new storage slot with a default; an alias points directly at an existing property of an internal object, so reads/writes go straight to that object and no duplicate value exists. |
| **Can a component have more than one public signal?** | Yes — declare as many `signal` lines on the root as needed; each gets its own `on<SignalName>` handler. |
| **Can I read a property alias back?** | Yes — reading `btnText` on an instance returns the current internal text, and assigning to it updates the label. |
| **Why must `MButton.qml` be listed in CMake `QML_FILES`?** | `qt_add_qml_module` generates the module's type registration from the listed files. Unlisted files are not embedded/registered, so `MButton` is unknown to the built module. |
| **How do I reuse the component in many screens?** | Keep it in the same QML module and instantiate `MButton { ... }` anywhere in that module; for larger projects, group components into their own QML module and `import` it. |

---

**Previous:** [07 — QML Custom Elements](../README.md)  
**Next:** [08 — Positioners, Layouts and Model/View](../../08.Positioners_Layouts_ModelView/README.md)
