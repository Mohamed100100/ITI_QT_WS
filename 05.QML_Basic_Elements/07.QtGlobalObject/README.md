# 07 — Qt Global Object

> **Goal:** use the built-in **`Qt` global object** — the always-available singleton that provides utility functions, namespaced enums, and application/platform information.

**The one-sentence version:**

> `Qt` is a **global QML object** you can call from anywhere: `Qt.rgba()`, `Qt.formatDateTime()`, `Qt.platform.os`, `Qt.createQmlObject()`, `Qt.md5()`, and the Qt enums.

This topic is part of [chapter 05 — QML Basic Elements](../README.md).

---

## Table of contents

1. [What the `Qt` object is](#1-what-the-qt-object-is)
2. [What it provides](#2-what-it-provides)
3. [Color helpers](#3-color-helpers)
4. [Date and time formatting](#4-date-and-time-formatting)
5. [Platform, locale, and application state](#5-platform-locale-and-application-state)
6. [Enums and type constructors](#6-enums-and-type-constructors)
7. [Dynamic object creation](#7-dynamic-object-creation)
8. [Example in this folder](#8-example-in-this-folder)
9. [Common mistakes](#9-common-mistakes)
10. [Exercise](#10-exercise)

---

## 1. What the `Qt` object is

- A **built-in global singleton** available in every QML file — no extra import and no `id`.
- It is not a visual item and not a class you instantiate; you call its functions and read its properties directly as `Qt.<member>`.
- It lives in the Qt QML module (`QtQml`), which `import QtQuick` pulls in.
- It is the QML equivalent of namespace-level utilities in C++ (`QColor`, `QDateTime`, `QGuiApplication`, …).

```qml
// ============================================================================
// 05.QML_Basic_Elements / 07.QtGlobalObject / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : The Qt global object (singleton available in every QML file).
// Goal  : use Qt.platform, Qt.locale(), Qt.application, Qt.formatDateTime(),
//         Qt.md5(), Qt.rgba()/Qt.darker(), and Qt.createQmlObject().
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Item, Rectangle, Column, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 700
    height: 560
    visible: true
    title: qsTr("05.07 — Qt Global Object")

    // A plain Item acts as the container / parent for the dynamically created
    // rectangle. Item is visible only through its children.
    Item {
        id: container
        anchors.fill: parent

        // Dark background for the whole window.
        Rectangle {
            anchors.fill: parent
            color: "#181a20"
        }

        // Column with one line per Qt function/property demonstrated.
        Column {
            anchors.centerIn: parent
            spacing: 14

            // Qt.application is a sub-object; .active tells whether the app has
            // focus. In a binding it would update automatically on focus change.
            Text {
                color: "white"
                font.bold: true
                font.pixelSize: 18
                text: "Application active: " + Qt.application.active
            }

            // Qt.platform.os returns the OS name ("linux", "windows", ...).
            Text {
                color: "#c0caf5"
                text: "Platform: " + Qt.platform.os
            }

            // Qt.locale() returns the current locale object; .name is e.g. en_US.
            Text {
                color: "#c0caf5"
                text: "Locale: " + Qt.locale().name
            }

            // Qt.formatDateTime formats a JS Date using Qt date/time tokens.
            Text {
                color: "#c0caf5"
                text: "Now: " + Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss")
            }

            // Qt.md5() computes the MD5 hash of a string (hex string result).
            Text {
                color: "#c0caf5"
                text: "MD5('Hello, World!'): " + Qt.md5("Hello, World!")
            }

            // Color helpers: Qt.rgba() builds a red color, Qt.darker() darkens it.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 260
                height: 60
                radius: 10
                color: Qt.darker(Qt.rgba(1, 0, 0, 1), 1.5)

                Text {
                    anchors.centerIn: parent
                    color: "white"
                    text: "Qt.darker(Qt.rgba(1, 0, 0, 1), 1.5)"
                }
            }
        }

        // Hint explaining the orange square added at runtime (see below).
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            color: "#9ece6a"
            text: "The orange square at (30, 30) was created with Qt.createQmlObject()"
        }

        // Component.onCompleted runs once the object tree is built.
        // Create a new QML object at runtime from a QML string and parent it
        // to `container`. The parent owns the new object (destroyed with it).
        Component.onCompleted: {
            const dynamicRect = Qt.createQmlObject(
                'import QtQuick; Rectangle { width: 90; height: 90; radius: 10; color: "orange" }',
                container)

            // Position the dynamically created rectangle in container coordinates.
            dynamicRect.x = 30
            dynamicRect.y = 30
        }
    }
}
```

---

## 2. What it provides

| Category | Members |
|---|---|
| **Colors** | `Qt.rgba()`, `Qt.hsla()`, `Qt.hsva()`, `Qt.lighter()`, `Qt.darker()`, `Qt.tint()`, `Qt.colorEqual()` |
| **Date / time** | `Qt.formatDate()`, `Qt.formatTime()`, `Qt.formatDateTime()` |
| **Value-type constructors** | `Qt.point()`, `Qt.size()`, `Qt.rect()`, `Qt.font()`, `Qt.vector2d()`, `Qt.vector3d()`, `Qt.vector4d()`, `Qt.quaternion()`, `Qt.matrix4x4()` |
| **Platform / locale** | `Qt.platform` (`os`, `theme`, …), `Qt.locale()` |
| **Application / input / style** | `Qt.application`, `Qt.inputMethod`, `Qt.styleHints`, `Qt.uiLanguage` |
| **Dynamic object creation** | `Qt.createQmlObject()`, `Qt.createComponent()`, `Qt.binding()` |
| **Encoding / hashing** | `Qt.btoa()` (Base64 encode), `Qt.atob()` (decode), `Qt.md5()` |
| **Miscellaneous** | `Qt.quit()`, `Qt.openUrlExternally()`, `Qt.resolvedUrl()`, `Qt.exit()` |
| **Enums** | `Qt.LeftButton`, `Qt.RightButton`, `Qt.AlignHCenter`, `Qt.PointingHandCursor`, `Qt.Window`, … |

> `Qt` mixes **functions** and **objects**: `Qt.platform.os` is a property on a sub-object, while `Qt.rgba(...)` is a function call. Always check which one you're using.

---

## 3. Color helpers

| Function | Result |
|---|---|
| `Qt.rgba(r, g, b, a)` | Color from 0–1 red/green/blue/alpha |
| `Qt.hsla(h, s, l, a)` | Color from hue/saturation/lightness (0–1) |
| `Qt.lighter(color, factor)` | Brighter copy (factor > 1 brightens) |
| `Qt.darker(color, factor)` | Darker copy (factor > 1 darkens) |
| `Qt.tint(color, tintColor)` | Blends `tintColor` over `color` |
| `Qt.colorEqual(a, b)` | Compares two colors |

```qml
Rectangle {
    color: Qt.darker(Qt.rgba(1, 0, 0, 1), 1.5)   // dark red
}
```

---

## 4. Date and time formatting

JavaScript's `new Date()` gives the current date/time as a `Date` value; `Qt` formats it as a string:

```qml
Text { text: Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss") }
Text { text: Qt.formatDate(new Date(), "ddd, MMM d yyyy") }
Text { text: Qt.formatTime(new Date(), "hh:mm AP") }
```

Format tokens follow Qt's `QDateTime::toString()` patterns:

| Token | Meaning | Example |
|---|---|---|
| `yyyy` | 4-digit year | `2026` |
| `MM` | 2-digit month | `12` |
| `dd` | 2-digit day | `20` |
| `HH` / `hh` | 24-hour / 12-hour | `23` / `11` |
| `mm` | minutes | `05` |
| `ss` | seconds | `42` |
| `AP` / `ap` | AM/PM | `PM` |

> Don't confuse this with [property change handlers](../08.PropertyChangeHandlers/README.md) — formatting a date is a plain function call, not a handler.

---

## 5. Platform, locale, and application state

```qml
Text { text: "OS: " + Qt.platform.os }         // "linux", "windows", "osx", "android", "ios", …
Text { text: "Locale: " + Qt.locale().name }   // e.g. "en_US"
Text { text: "Active: " + Qt.application.active }
```

| Member | What it tells you |
|---|---|
| `Qt.platform.os` | Operating system name string |
| `Qt.platform.theme` | Platform theme name (where supported) |
| `Qt.locale()` | Current locale object (`name`, `language`, `territory`, number/date formatting) |
| `Qt.application.active` | `true` when the application has focus |
| `Qt.application.name` / `version` | Application metadata set in C++ |
| `Qt.inputMethod` | Virtual keyboard / input method object |
| `Qt.styleHints` | Platform style hints (e.g. cursor blink rate) |
| `Qt.uiLanguage` | Current UI translation language |

Using `Qt.application.active` in a binding makes the UI react to focus changes automatically (see [05 — Property Bindings](../05.PropertyBindings/README.md)).

---

## 6. Enums and type constructors

```qml
MouseArea { acceptedButtons: Qt.LeftButton | Qt.RightButton }
Text      { horizontalAlignment: Qt.AlignHCenter }
Text      { color: Qt.rgba(0.2, 0.4, 1.0, 1.0) }
property point p: Qt.point(10, 20)
```

Qt enums are namespaced behind `Qt.` — e.g. `Qt.LeftButton`, `Qt.AlignHCenter`, `Qt.PointingHandCursor`, `Qt.Window`, `Qt.ShiftModifier`. Type constructors return QML value types and are listed in [04 — Data Types](../04.DataTypes/README.md#4-constructing-value-types).

---

## 7. Dynamic object creation

Sometimes you need to create an object **at runtime** (after a click, when data arrives, …). `Qt` offers two ways:

### `Qt.createQmlObject()` — from a QML string

```qml
Component.onCompleted: {
    const rect = Qt.createQmlObject(
        'import QtQuick; Rectangle { width: 90; height: 90; radius: 10; color: "orange" }',
        parentItem)          // parent object that owns the new item
    rect.x = 30
    rect.y = 30
}
```

### `Qt.createComponent()` / `Component.createObject()` — from a reusable component

```qml
Component {
    id: boxComponent
    Rectangle { width: 80; height: 80; color: "orange" }
}

MouseArea {
    anchors.fill: parent
    onClicked: {
        const box = boxComponent.createObject(parentItem, { x: 40, y: 40 })
        if (box === null)
            console.error("Object creation failed")
    }
}
```

| | `Qt.createQmlObject()` | `Component.createObject()` |
|---|---|---|
| Source | QML code in a string | A declared `Component { … }` |
| Best for | Small one-off dynamic snippets | Reusable dynamic objects |
| Compile-time checks | ❌ | ✅ (component is compiled with the file) |
| Memory | Call `object.destroy()` when done | Call `object.destroy()` when done |

> Dynamically created objects are **not** tracked by bindings you didn't declare on them, and they stay alive until you call `destroy()` or their parent is destroyed. Prefer `createObject` over string-based `createQmlObject` when you can.

---

## 8. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):


> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#3-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
import QtQuick

Window {
    width: 700
    height: 560
    visible: true
    title: qsTr("05.07 — Qt Global Object")

    Item {
        id: container
        anchors.fill: parent

        Rectangle {
            anchors.fill: parent
            color: "#181a20"
        }

        Column {
            anchors.centerIn: parent
            spacing: 14

            Text {
                color: "white"
                font.bold: true
                font.pixelSize: 18
                text: "Application active: " + Qt.application.active
            }

            Text { color: "#c0caf5"; text: "Platform: " + Qt.platform.os }
            Text { color: "#c0caf5"; text: "Locale: " + Qt.locale().name }
            Text { color: "#c0caf5"; text: "Now: " + Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss") }
            Text { color: "#c0caf5"; text: "MD5('Hello, World!'): " + Qt.md5("Hello, World!") }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 260
                height: 60
                radius: 10
                color: Qt.darker(Qt.rgba(1, 0, 0, 1), 1.5)

                Text {
                    anchors.centerIn: parent
                    color: "white"
                    text: "Qt.darker(Qt.rgba(1, 0, 0, 1), 1.5)"
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            color: "#9ece6a"
            text: "The orange square at (30, 30) was created with Qt.createQmlObject()"
        }

        // Dynamic object creation at startup.
        Component.onCompleted: {
            const dynamicRect = Qt.createQmlObject(
                'import QtQuick; Rectangle { width: 90; height: 90; radius: 10; color: "orange" }',
                container)
            dynamicRect.x = 30
            dynamicRect.y = 30
        }
    }
}
```

### What it demonstrates

| Member | Shown by |
|---|---|
| `Qt.application.active` | First line of the column |
| `Qt.platform.os` | Platform line |
| `Qt.locale().name` | Locale line |
| `Qt.formatDateTime()` | Current date/time line |
| `Qt.md5()` | Hash line |
| `Qt.darker()` + `Qt.rgba()` | Dark-red rounded rectangle |
| `Qt.createQmlObject()` | Orange square created at `(30, 30)` in `Component.onCompleted` |

---

## 9. Common mistakes

- ❌ **Writing `Qt.formatDate()` into a `date` property** → it returns a **`string`**; keep `new Date()` for the `date` value and format only for display.
- ❌ **Confusing `Qt.formatTime` tokens** → `hh` is 12-hour (use with `AP`), `HH` is 24-hour.
- ❌ **Passing a non-Item as the parent of `Qt.createQmlObject()`** → the parent must be an object (usually an `Item`) so ownership and coordinates are correct.
- ❌ **Using `Qt.createQmlObject()` inside bindings** → bindings re-evaluate many times and leak objects; create in `Component.onCompleted` or event handlers.
- ❌ **Forgetting to destroy dynamic objects** → call `obj.destroy()` when the object is no longer needed.
- ❌ **Hard-coding `Qt.platform.os` checks everywhere** → prefer platform style hints where possible; OS-specific branches are hard to maintain.
- ❌ **Assuming `Qt` needs an import** → it is always present; importing `QtQuick` is enough (and `QtQml` alone also exposes it).

---

## 10. Exercise

1. Display the current date with `Qt.formatDate(new Date(), "dd/MM/yyyy")` and the time with `Qt.formatTime`.
2. Use `Qt.lighter()` and `Qt.darker()` on the same color and show both rectangles side by side.
3. In `onClicked` of a `MouseArea`, create a new `Rectangle` with `Qt.createQmlObject()` at the click position.
4. Replace that with a `Component { … }` + `createObject()` and pass `x` / `y` through the second argument.
5. Print `Qt.btoa("Qt 6")` and `Qt.atob(Qt.btoa("Qt 6"))` to the console.

---

**Previous:** [06 — MouseArea](../06.MouseArea/README.md)  
**Next:** [08 — Property Change Handlers](../08.PropertyChangeHandlers/README.md)
