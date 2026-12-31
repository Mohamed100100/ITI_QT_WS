# 02 — Context Property and Invokable

> **Goal:** Expose a C++ object to QML using `setContextProperty`, make its methods callable via `Q_INVOKABLE` and `public slots`, and handle object lifetime correctly.

This topic is part of [chapter 13 — QML and C++ Communication](../README.md).

---

## Summary

A **context property** injects an existing C++ `QObject` into QML's root context under a string name (`backend`), making it visible to every QML file loaded by that engine. QML can call methods marked `Q_INVOKABLE` or declared under `public slots:`, pass arguments and receive return values through automatic Qt/JS type conversion, and observe C++ signals with `Connections`. The C++ object stays owned by C++ and must outlive the engine. For type-safe, module-scoped registration, prefer `QML_ELEMENT` / `QML_SINGLETON` (topic 04).

```text
┌─────────────────────── main.cpp (C++) ───────────────────────┐
│ Backend backend;                     ← created first         │
│ QQmlApplicationEngine engine;                                │
│ engine.rootContext()                                         │
│     ->setContextProperty("backend", &backend);               │
└──────────────────────────────┬───────────────────────────────┘
                               │ injects object under a string name
                               ▼
┌────────────────────── QML root context ──────────────────────┐
│ "backend" → Backend*        visible to every QML file        │
│                                                              │
│ backend.greet("Sara")  ← Q_INVOKABLE returns string          │
│ backend.add(2, 3)      ← Q_INVOKABLE returns number          │
│ backend.sayHello()     ← public slot called from QML         │
│ backend.notify(...) ──► emit messageLogged ──► Connections   │
└──────────────────────────────────────────────────────────────┘
```

---

## Table of Contents

1. [What is a Context Property?](#1-what-is-a-context-property)
2. [Setting Up Context Property](#2-setting-up-context-property)
3. [Q_INVOKABLE Methods](#3-q_invokable-methods)
4. [Public Slots](#4-public-slots)
5. [C++ Signals → QML Connections](#5-c-signals--qml-connections)
6. [Object Lifetime Rules](#6-object-lifetime-rules)
7. [Complete Example](#7-complete-example)
8. [Context Property vs QML_ELEMENT](#8-context-property-vs-qml_element)
9. [Common Pitfalls](#9-common-pitfalls)
10. [Key Takeaways](#10-key-takeaways)

---

## 1. What is a Context Property?

A context property injects a C++ object into QML's **global namespace**. Once set, any QML file loaded by that engine can access it by name.

```text
┌─────────────────────────────────────────────────────────────┐
│                    QQmlApplicationEngine                    │
│                                                             │
│   ┌─────────────────┐                                       │
│   │  QML Context    │  ← Global namespace for QML           │
│   │                 │                                       │
│   │  "backend" ─────┼──► Backend* (C++ object)              │
│   │  "counter" ─────┼──► Counter* (C++ object)              │
│   │                 │                                       │
│   └─────────────────┘                                       │
│                                                             │
│   Main.qml can now use: backend.anything, counter.anything  │
└─────────────────────────────────────────────────────────────┘
```

**Key characteristics:**

- Name is a **runtime string** — no compile-time checking
- Globally visible to **all QML files** loaded by that engine
- QML **does not own** the object — C++ must keep it alive
- Methods must be marked `Q_INVOKABLE` or declared under `public slots:` to be callable from QML
- Only properties declared with `Q_PROPERTY` (and `NOTIFY` for reactivity) are visible as QML properties; plain C++ fields are not

### What QML can do with the exposed object

| QML code | C++ requirement | Result |
|---|---|---|
| `backend.greet("Sara")` | `Q_INVOKABLE QString greet(const QString &)` | Calls the method, returns the string |
| `backend.add(2, 3)` | `Q_INVOKABLE int add(int, int)` | Returns number `5` |
| `backend.notify("hi")` | `Q_INVOKABLE void notify(...)` | Runs C++ code, emits `messageLogged` |
| `backend.sayHello()` | `public slots: void sayHello()` | Slots are callable from QML too |
| `Connections { target: backend; function onMessageLogged(m) { ... } }` | `signals: void messageLogged(const QString &)` | Handler runs when C++ emits |

Methods that are **not** marked `Q_INVOKABLE`/slot/`Q_PROPERTY` are invisible to QML even though they are `public` in C++.

### When to use context properties

| Good fit | Poor fit |
|---|---|
| A single app-wide service (settings, session, controller) | Creating many objects from QML |
| Quick prototypes and teaching examples | Large projects where global names collide |
| Injecting an existing object owned elsewhere | Objects whose lifetime is shorter than the engine |
| Test doubles / fake backends | Code that needs compile-time or `qmllint` visibility |

For larger apps, prefer `QML_ELEMENT` / `QML_SINGLETON` (topic 04) so the C++ type is registered in a named module and checked by tooling.

---

## 2. Setting Up Context Property

### Basic Setup

**`main.cpp`**

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext> // Required!
#include "Backend.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // STEP 1: Create the C++ object BEFORE the engine.
    Backend backend;

    // STEP 2: Create the engine.
    QQmlApplicationEngine engine;

    // STEP 3: Expose the object to QML as "backend".
    engine.rootContext()->setContextProperty("backend", &backend);

    // STEP 4: Load QML (it can now resolve "backend").
    engine.loadFromModule("ContextPropertyInvokableExample", "Main");

    return app.exec();
}
```

The module URI must match the `URI` passed to `qt_add_qml_module(...)` in `CMakeLists.txt`.

### Multiple Context Properties

```cpp
Backend backend;
Counter counter;
Settings settings;

engine.rootContext()->setContextProperty("backend", &backend);
engine.rootContext()->setContextProperty("counter", &counter);
engine.rootContext()->setContextProperty("settings", &settings);
```

### QML Usage

```qml
// Any QML file loaded by this engine can access these objects directly.
Column {
    Text { text: backend.userName }          // Read a Q_PROPERTY or call a method
    Text { text: "Count: " + counter.value } // Another context property
    Button { onClicked: backend.save() }     // Call an invokable method
}
```

`setContextProperty(name, object)` adds an entry to the engine's **root `QQmlContext`**. That context is the parent of every QML file loaded by the engine, so the name is visible everywhere without an `import`.

---

## 3. Q_INVOKABLE Methods

`Q_INVOKABLE` marks a C++ method as callable from QML. Unlike a signal, it can take arguments and return a value. Unlike a slot, it does not need to be connected to a signal — it is an ordinary C++ method with an explicit QML-callable marker.

### Declaration

The core API of this folder's `Backend`:

**`Backend.h`** (excerpt)

```cpp
class Backend : public QObject
{
    Q_OBJECT

public:
    explicit Backend(QObject *parent = nullptr);

    Q_INVOKABLE QString greet(const QString &name) const;
    Q_INVOKABLE int add(int a, int b) const;
    Q_INVOKABLE void notify(const QString &message);

public slots:
    void sayHello();

signals:
    void messageLogged(const QString &message);
};
```

Other useful `Q_INVOKABLE` shapes (illustrative — not all are in this folder's `Backend`):

```cpp
// Returning a list of strings
Q_INVOKABLE QStringList getAvailableThemes() {
    return {"Dark", "Light", "Auto"};
}

// Arguments with a default value (Qt 6 accepts omitted trailing arguments)
Q_INVOKABLE void logMessage(const QString &msg,
                            const QString &level = "INFO") {
    qInfo() << "[" << level << "]" << msg;
}

// const method (read-only operation)
Q_INVOKABLE bool isValidEmail(const QString &email) const {
    return email.contains("@") && email.contains(".");
}
```

### QML Usage

```qml
Column {
    spacing: 10

    // Call with no arguments
    Button {
        text: "Say Hello"
        onClicked: backend.sayHello()
    }

    // Call with an argument and capture the return value
    Button {
        text: "Greet"
        onClicked: {
            let result = backend.greet("Sara")
            console.log("C++ returned:", result)
            greetingLabel.text = result
        }
    }

    // Multiple arguments
    Button {
        text: "Add 5 + 3"
        onClicked: {
            let sum = backend.add(5, 3)
            console.log("Sum:", sum) // 8
        }
    }

    // Get an array from C++ and use it as a model
    Repeater {
        model: backend.getAvailableThemes()
        delegate: Button {
            text: modelData
            onClicked: console.log("Selected:", modelData)
        }
    }

    // Default argument: QML can omit the trailing parameter
    Button {
        text: "Log"
        onClicked: backend.logMessage("Button clicked") // Uses default "INFO"
    }

    Text { id: greetingLabel; text: "Click Greet button" }
}
```

### Type Conversion

| C++ Type | QML/JS Type | Notes |
|----------|-------------|-------|
| `QString` | `string` | Automatic |
| `int`, `double`, `bool` | `number`, `bool` | Automatic |
| `QStringList`, `QVariantList` | `array` | For models, data |
| `QVariantMap` | `object` | Key-value pairs |
| `QObject*` | `object` | Pointer to another C++ object |
| `QDateTime` | `date` | JavaScript `Date` |

> **Not reactive:** an invokable call inside a binding is evaluated only when QML dependencies on the QML side change. It does **not** become a reactive C++ property; use `Q_PROPERTY` with `NOTIFY` for that (topic 03).

---

## 4. Public Slots

Slots are also callable from QML. Traditionally used for signal handlers, they work as regular command methods too.

### Q_INVOKABLE vs Public Slots

| Feature | `Q_INVOKABLE` | `public slots:` |
|---------|---------------|-----------------|
| Callable from QML | ✅ Yes | ✅ Yes |
| Callable from C++ | ✅ Yes (normal method) | ✅ Yes |
| Connectable to Qt signals | ✅ Yes | ✅ Yes (traditional purpose) |
| Return values | ✅ Yes | ✅ Yes |
| Recommended use | New code, explicit QML API | Signal handlers, command actions, legacy compatibility |

At runtime there is no difference for a QML call: `backend.sayHello()` works the same whether `sayHello` is marked `Q_INVOKABLE` or declared under `public slots:`.

### Example

**`Backend.h`** (illustrative API)

```cpp
class Backend : public QObject
{
    Q_OBJECT

public:
    // Q_INVOKABLE for regular API methods
    Q_INVOKABLE QString greet(const QString &name) const;
    Q_INVOKABLE QString processData(const QString &input);

public slots:
    // Slots for signal-driven operations and command actions
    void sayHello();
    void handleButtonClick();
    void onSettingsChanged(const QString &key, const QVariant &value);

    // Slots can also be called directly from QML
    void reset() {
        m_data.clear();
        emit dataReset();
    }

signals:
    void messageLogged(const QString &message);
    void dataReset();
    void processingFinished(const QString &result);

private:
    QString m_data;
};
```

In the folder example, `sayHello()` is the public slot. It takes no arguments, is called directly as `backend.sayHello()`, and internally calls `notify(...)` so QML's `Connections.onMessageLogged` shows that the slot actually ran.

---

## 5. C++ Signals → QML Connections

Context properties work seamlessly with `Connections`. A signal declared by the C++ `QObject` becomes observable in QML.

**`Backend.h`** — signals:

```cpp
signals:
    void messageLogged(const QString &message); // used in this folder's example
    void progressUpdated(int percent);          // illustrative
    void errorOccurred(const QString &error);   // illustrative
```

**`Main.qml`** — listen with `Connections`:

```qml
Connections {
    target: backend

    function onMessageLogged(message) {
        root.logText = "C++ signal received: " + message
    }
}
```

If the backend also exposes `progressUpdated` and `errorOccurred`, the same block can contain:

```qml
Connections {
    target: backend

    function onMessageLogged(message) {
        logView.append(message)
    }

    function onProgressUpdated(percent) {
        progressBar.value = percent
    }

    function onErrorOccurred(error) {
        errorDialog.text = error
        errorDialog.open()
    }
}
```

Use the Qt 6 `function onSignalName(parameters) { ... }` syntax inside `Connections`. The `target` must be the C++ object that emits the signal (here, `backend`).

---

## 6. Object Lifetime Rules

**Critical rule:** the C++ object must outlive the QML engine. Because QML does not own a context property object, it only holds a pointer to the C++ object.

### Correct Order

```cpp
int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // ✅ CORRECT: C++ object declared BEFORE engine.
    Backend backend;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("backend", &backend);
    engine.loadFromModule("ContextPropertyInvokableExample", "Main");

    return app.exec();
} // backend destroyed AFTER engine — safe!
```

Stack objects are destroyed in **reverse order of declaration**. Declaring `Backend` before `QQmlApplicationEngine` means the engine (and the QML object tree that references `backend`) is destroyed first, then `backend` is destroyed.

### Wrong Order (Crash Risk)

```cpp
int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // ❌ WRONG: backend declared AFTER engine.
    Backend backend;

    engine.rootContext()->setContextProperty("backend", &backend);
    engine.loadFromModule("ContextPropertyInvokableExample", "Main");

    return app.exec();
} // backend destroyed FIRST, engine still alive → dangling pointer during teardown
```

### Why This Matters

```text
Engine loads Main.qml
    │
    ▼
QML creates bindings: Text { text: backend.userName }
    │
    ▼
QML stores a pointer to the Backend object
    │
    ▼
If Backend is destroyed before the engine → dangling pointer → crash risk!
```

### Heap vs Stack

| Approach | Code | Pros/Cons |
|----------|------|-----------|
| **Stack** (recommended) | `Backend backend;` | Simple, automatic cleanup, guaranteed lifetime |
| **Heap with parent** | `auto *backend = new Backend(&app);` | Fine if the parent ensures lifetime; `app` outlives `engine` here |
| **Heap without owner** | `new Backend` | Leak unless you delete it; do not rely on QML to delete it |

Also call `setContextProperty()` **before** `loadFromModule()`; QML is instantiated during loading and needs the name to already exist.

---

## 7. Complete Example

The example in this folder proves that the object registered as `backend` is a live C++ `QObject`:

- `backend.greet(name)` → `Q_INVOKABLE`, returns a string
- `backend.add(a, b)` → `Q_INVOKABLE`, returns a number
- `backend.notify(text)` → `Q_INVOKABLE`, emits a C++ signal
- `backend.sayHello()` → public slot, callable from QML
- `Connections { target: backend }` → listens to `messageLogged()`

### Project Structure

```text
02.Context_Property_and_Invokable/
├── README.md
└── example/
    ├── CMakeLists.txt   # target appContextPropertyInvokableExample, URI ContextPropertyInvokableExample
    ├── main.cpp         # Backend before engine, setContextProperty, loadFromModule
    ├── Backend.h        # Q_INVOKABLE greet/add/notify, slot sayHello, signal messageLogged
    ├── Backend.cpp      # implementations + qInfo() logs
    └── Main.qml         # 3 cards: invokable returns, number/slot, signal + Connections
```

### `CMakeLists.txt`

```cmake
cmake_minimum_required(VERSION 3.16)
project(ContextPropertyInvokableExample VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appContextPropertyInvokableExample
    main.cpp
)

qt_add_qml_module(appContextPropertyInvokableExample
    URI ContextPropertyInvokableExample
    VERSION 1.0
    QML_FILES
        Main.qml
    SOURCES
        Backend.h
        Backend.cpp
)

target_link_libraries(appContextPropertyInvokableExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
```

`Backend.h`/`Backend.cpp` are listed in `SOURCES` so moc processes the `Q_OBJECT` class. `Backend` is exposed with `setContextProperty`, so it does **not** need `QML_ELEMENT` here (topic 04 covers that approach).

### `Backend.h`

```cpp
#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include <QString>

class Backend : public QObject
{
    Q_OBJECT

public:
    explicit Backend(QObject *parent = nullptr);

    Q_INVOKABLE QString greet(const QString &name) const;
    Q_INVOKABLE int add(int a, int b) const;
    Q_INVOKABLE void notify(const QString &message);

public slots:
    void sayHello();

signals:
    void messageLogged(const QString &message);
};

#endif // BACKEND_H
```

### `Backend.cpp`

```cpp
#include "Backend.h"

#include <QDebug>

Backend::Backend(QObject *parent)
    : QObject(parent)
{
}

QString Backend::greet(const QString &name) const
{
    const QString result =
        QStringLiteral("Hello, %1! Called from C++ via Q_INVOKABLE.")
            .arg(name.trimmed().isEmpty() ? QStringLiteral("stranger")
                                          : name.trimmed());
    qInfo() << "[Backend] greet() →" << result;
    return result;
}

int Backend::add(int a, int b) const
{
    qInfo() << "[Backend] add(" << a << "," << b << ")";
    return a + b;
}

void Backend::notify(const QString &message)
{
    qInfo() << "[Backend] notify() →" << message;
    emit messageLogged(message);
}

void Backend::sayHello()
{
    qInfo() << "[Backend] sayHello() slot called";
    notify(QStringLiteral("sayHello() public slot was called from QML"));
}
```

### `main.cpp`

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "Backend.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Declared BEFORE the engine so the engine (and QML) is destroyed first.
    Backend backend;

    QQmlApplicationEngine engine;

    // Expose the C++ object under the QML name "backend" before loading QML.
    engine.rootContext()->setContextProperty("backend", &backend);

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("ContextPropertyInvokableExample", "Main");

    return app.exec();
}
```

### `Main.qml` Overview

`Main.qml` is a dark three-card window. The full commented source is in [`example/Main.qml`](example/Main.qml); the key wiring is shown below.

| Card | Demonstrates | Interaction |
|---|---|---|
| **1 · `Q_INVOKABLE` — arguments and return value** | `QString greet(const QString &name) const` | Type a name (or keep “Sara”), press **Call backend.greet()** or Enter; the label shows the returned string and the terminal logs the C++ call |
| **2 · `Q_INVOKABLE` number + public slot** | `int add(int, int)` and `void sayHello()` slot | **Call backend.add(2, 3)** shows `2 + 3 = 5`; **Call backend.sayHello() slot** logs and emits `messageLogged` |
| **3 · C++ signal → QML `Connections`** | `notify()` emits `messageLogged(const QString &)` | **Call backend.notify()** updates the blue status box through `Connections.onMessageLogged` |

**Card 1 — invokable with a string argument and return value**

```qml
property string name: nameField.text
property string greetResult: "Press the button to call backend.greet()."

function callGreet() {
    root.greetResult = backend.greet(root.name)
}

TextField {
    id: nameField
    text: "Sara"
    onAccepted: root.callGreet()
}

Button {
    text: "Call backend.greet()"
    onClicked: root.callGreet()
}
```

**Card 2 — invokable returning a number and a public slot**

```qml
property string addResult: "—"

function callAdd() {
    root.addResult = "2 + 3 = " + backend.add(2, 3)
}

function callSlot() {
    backend.sayHello()
}

Button {
    text: "Call backend.add(2, 3)"
    onClicked: root.callAdd()
}

Button {
    text: "Call backend.sayHello() slot"
    onClicked: root.callSlot()
}
```

**Card 3 — C++ signal observed with `Connections`**

```qml
function callNotify() {
    backend.notify("Notification sent from QML at "
                   + new Date().toLocaleTimeString())
}

Button {
    text: "Call backend.notify() → emit messageLogged()"
    onClicked: root.callNotify()
}

Connections {
    target: backend
    function onMessageLogged(message) {
        root.logText = "C++ signal received: " + message
    }
}
```

The complete QML → C++ → QML round trip:

```text
Button click
    → root.callNotify()
    → backend.notify(text)                 (C++ Q_INVOKABLE)
    → emit messageLogged(text)             (C++ signal)
    → Connections.onMessageLogged(text)    (QML handler)
    → root.logText updated
```

### Build and Run

```bash
cd 13.QML_CPP_Communication/02.Context_Property_and_Invokable/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appContextPropertyInvokableExample
```

Run from a terminal to see the `qInfo()` lines from `Backend.cpp` while pressing the buttons. Previewing `Main.qml` directly with `qml Main.qml` is not enough because `backend` is injected by `main.cpp`.

### Things to try

1. Type a name and press Enter (or **Call backend.greet()**): the label shows the returned string and the terminal logs `[Backend] greet() → ...`.
2. Press **Call backend.add(2, 3)**: the label shows `2 + 3 = 5`.
3. Press **Call backend.sayHello() slot**: the terminal logs the slot call, and the blue status box updates because `sayHello()` calls `notify(...)`.
4. Press **Call backend.notify()**: the blue status box shows the signal payload with a timestamp.

---

## 8. Context Property vs QML_ELEMENT

| Aspect | Context Property | `QML_ELEMENT` |
|--------|------------------|---------------|
| **Setup** | `setContextProperty("name", &obj)` in `main.cpp` | `QML_ELEMENT` macro in header |
| **QML usage** | Direct: `backend.method()` | `Backend { id: backend }` then `backend.method()` |
| **Type safety** | ❌ Runtime string lookup | ✅ Compile-time type registration |
| **Ownership** | C++ owns, must outlive engine | QML creates and owns |
| **Scope** | Global (all QML files) | Module-scoped (import required) |
| **qmllint** | ❌ Warnings (unknown identifier) | ✅ Full type checking |
| **Best for** | Quick demos, existing objects, singletons | Production code, reusable components |

A context property is one **object instance** injected under a string name. `QML_ELEMENT` registers a **class** in a QML module, and QML instantiates it when you declare `Backend { }`. Topic 04 covers `QML_ELEMENT` and `QML_SINGLETON` in detail.

---

## 9. Common Pitfalls

| Pitfall | Symptom | Fix |
|---------|---------|-----|
| **Object declared after engine** | Crash or dangling pointer during teardown | Declare the C++ object BEFORE `QQmlApplicationEngine` |
| **Setting property after load** | QML can't see the object (or sees `undefined`) | Call `setContextProperty` BEFORE `loadFromModule()` |
| **Calling a plain public method** | `TypeError: ... is not a function` | Mark the method with `Q_INVOKABLE` or put it under `public slots:` |
| **Forgetting `Q_OBJECT`** | Signals, slots and invokables don't work | Add `Q_OBJECT` and ensure moc processes the header |
| **Header not in CMake `SOURCES`** | Missing meta-object code; signals/invokables fail | List `Backend.h` (and `.cpp`) in `qt_add_qml_module(... SOURCES ...)` |
| **Forgetting `#include <QQmlContext>`** | Compile error on `engine.rootContext()->setContextProperty(...)` | Include `<QQmlContext>` in `main.cpp` |
| **Name collision** | Unexpected lookups/shadowing | Use unique camelCase names (e.g. `appBackend`, not `backend` or a QML type name) |
| **Assuming another engine sees the property** | QML file in a second `QQmlEngine` gets `ReferenceError` | Context properties belong to the engine/context they were set on; inject there too or register a QML type |
| **Context property is not global beyond the engine** | Confusing behavior in multi-engine apps | Understand that `rootContext()` is per `QQmlApplicationEngine` |
| **Using an invokable as if it were a reactive binding** | Value stays stale when C++ state changes | Use `Q_PROPERTY` + `NOTIFY` (topic 03) for reactive state |
| **Returning a pointer to a local/temporary** | Crash or garbage data | Return value types (`QString`, numbers, `QVariantList`/`QVariantMap`) or heap objects with clear ownership |
| **Assuming QML will delete the object** | Leak if heap-allocated without parent | Keep it on the stack or parent it to `app` / another long-lived owner |
| **Doing blocking work in an invokable or slot** | UI freezes while C++ runs | Keep QML-facing methods fast; offload long work to a worker thread or async API |
| **Passing a non-const reference to a temporary** | Compile error or awkward API | Use by-value or `const &` for `QString`, lists, maps |

---

## 10. Key Takeaways

| Rule | Explanation |
|------|-------------|
| **Declare before engine** | C++ object must outlive `QQmlApplicationEngine` |
| **Set before load** | `setContextProperty()` must be called before `loadFromModule()` |
| **Mark methods** | Use `Q_INVOKABLE` or `public slots:` for QML-callable methods |
| **Types convert automatically** | `QString`, numbers, `QVariantList`, `QVariantMap` work seamlessly |
| **Signals work too** | C++ signals → QML `Connections` with `function onSignalName()` |
| **Context properties are global** | Any QML file loaded by that engine can access them; use sparingly in production |
| **Context property ≠ QML type** | It injects one object instance; `QML_ELEMENT` registers a class for QML to instantiate |
| **QML does not own it** | Keep the object alive in C++ (stack or parented heap object) |
| **Reactive values need `Q_PROPERTY`** | Invokable calls are commands, not bindings; use `Q_PROPERTY` + `NOTIFY` for state (topic 03) |
| **Prefer registered types in production** | `QML_ELEMENT` / `QML_SINGLETON` give type safety, ownership and tooling support (topic 04) |

---

## References

- [QQmlContext::setContextProperty](https://doc.qt.io/qt-6/qqmlcontext.html#setContextProperty)
- [Q_INVOKABLE](https://doc.qt.io/qt-6/qobject.html#Q_INVOKABLE)
- [Exposing C++ to QML](https://doc.qt.io/qt-6/qtqml-cppintegration-exposecppattributes.html)

---

**Previous:** [01 — Signals and Slots](../01.Signals_and_Slots/README.md)  
**Next:** [03 — Q_PROPERTY and Bindings](../03.Q_PROPERTY_and_Bindings/README.md)
