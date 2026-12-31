# 04 — QML Types and Singletons

> **Goal:** Register C++ `QObject` classes as proper QML types with `QML_ELEMENT` (instantiable from QML) and `QML_SINGLETON` (one engine-owned global instance), wire them through `qt_add_qml_module()`, and import the QML module by URI — no manual `setContextProperty()` or `qmlRegisterType()` calls.

This topic is part of [chapter 13 — QML and C++ Communication](../README.md).

---

## Summary

**QML type registration** lets QML use a C++ class as if it were a built-in QML type. Marking a class with `QML_ELEMENT` makes it instantiable — QML writes `Counter { }` and the engine creates and owns a new C++ object. Adding `QML_SINGLETON` creates exactly one engine-owned instance exposed under the type name — QML writes `AppState.counter` with no instance declaration. The build system generates the registration code from `qt_add_qml_module(... SOURCES ...)`, and each QML file simply imports the module by its URI. This replaces string-based `setContextProperty()` lookup and imperative `qmlRegisterType()` calls with typed, `qmllint`-friendly declarations.

```text
┌───────────────────────── C++ types ──────────────────────────┐
│ Counter.h   QML_ELEMENT             → instantiable class     │
│ AppState.h  QML_ELEMENT+QML_SINGLETON → one shared object    │
│ #include <QtQml/qqml.h>               Q_OBJECT + Q_PROPERTY  │
└──────────────────────────────┬───────────────────────────────┘
                               │ qt_add_qml_module(SOURCES ...)
                               ▼ generates registration code
┌──────────────── QML: import QmlTypesExample ─────────────────┐
│ Counter { id: leftCounter }    ← QML owns a new C++ object   │
│ Counter { id: rightCounter }   ← independent instance/state  │
│ AppState.counter / increment() ← engine-owned singleton      │
│ SingletonReader.qml            ← reads the SAME AppState     │
└──────────────────────────────────────────────────────────────┘
```

---

## Table of Contents

1. [What is QML Type Registration?](#1-what-is-qml-type-registration)
2. [QML_ELEMENT: Instantiable Types](#2-qml_element-instantiable-types)
3. [QML_SINGLETON: Shared Instance](#3-qml_singleton-shared-instance)
4. [Module Setup and Import](#4-module-setup-and-import)
5. [Properties, Signals and Invokables on Registered Types](#5-properties-signals-and-invokables-on-registered-types)
6. [Complete Example](#6-complete-example)
7. [QML_ELEMENT vs Context Property](#7-qml_element-vs-context-property)
8. [QML_SINGLETON vs Context Property](#8-qml_singleton-vs-context-property)
9. [Common Pitfalls](#9-common-pitfalls)
10. [Key Takeaways](#10-key-takeaways)

---

## 1. What is QML Type Registration?

Type registration tells the QML engine that a C++ class belongs to a **QML module** and can be used by importing that module.

```cpp
#include <QtQml/qqml.h>   // QML_ELEMENT / QML_SINGLETON macros

class Counter : public QObject
{
    Q_OBJECT
    QML_ELEMENT       // registers Counter as a type in the current QML module
    ...
};
```

The registration pipeline in a modern Qt 6 project:

```text
C++ header with QML_ELEMENT / QML_SINGLETON
    │  listed under qt_add_qml_module(... SOURCES ...)
    ▼
CMake + Qt build tools scan the class and generate type registration
    │  plus moc metadata for Q_OBJECT
    ▼
QML module "QmlTypesExample" is linked into the executable
    │
    ▼
QML file: import QmlTypesExample
    ├── Counter { }              → new C++ object created by QML
    └── AppState.counter         → engine-owned singleton instance
```

Registration does **not** replace `Q_PROPERTY`, `Q_INVOKABLE`, or signals — it only makes the class visible to QML. Reactivity still comes from the same `Q_PROPERTY` rules covered in topic 03.

**Old vs modern approach:**

- Qt 5 / early Qt 6 code used imperative calls in `main.cpp`: `qmlRegisterType<Counter>(...)` and `qmlRegisterSingletonType<AppState>(...)`.
- Those calls still work, but `QML_ELEMENT` / `QML_SINGLETON` plus `qt_add_qml_module()` are the declarative Qt 6 replacement and integrate with CMake, `qmllint`, and Qt tooling.
- With registration, `main.cpp` only loads the module; it does not inject or register anything manually.

---

## 2. QML_ELEMENT: Instantiable Types

`QML_ELEMENT` registers a C++ class as an **instantiable QML type**. Every QML declaration of that type creates a separate C++ instance that QML owns.

**`Counter.h`** (this folder's example)

```cpp
#ifndef COUNTER_H
#define COUNTER_H

#include <QObject>
#include <QtQml/qqml.h>

class Counter : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)

public:
    explicit Counter(QObject *parent = nullptr);

    int value() const;
    void setValue(int value);

    Q_INVOKABLE void increment();

signals:
    void valueChanged(int value);

private:
    int m_value = 0;
};

#endif // COUNTER_H
```

The class name `Counter` becomes the QML type name. After importing the module, QML creates objects just like built-in types:

```qml
import QmlTypesExample

Counter {
    id: leftCounter
}
```

The example creates **two independent instances**:

```qml
Counter {
    id: leftCounter
}

Counter {
    id: rightCounter
}
```

Each declaration is a separate C++ `Counter` with its own `m_value`. Incrementing `leftCounter` does not change `rightCounter`; the labels `leftCounter.value` and `rightCounter.value` update independently through `valueChanged`.

**Key points:**

- `QML_ELEMENT` registers the **class**, not a single object.
- QML creates instances on demand and owns their lifetime; they are destroyed with the QML object tree/engine.
- The class must derive from `QObject` (or an appropriate QML-compatible base), use `Q_OBJECT`, and include `<QtQml/qqml.h>`.
- The type name starts with an uppercase letter, matching QML object-type naming rules.
- The header must be visible to the build tool via `qt_add_qml_module(... SOURCES ...)`.

---

## 3. QML_SINGLETON: Shared Instance

`QML_SINGLETON` registers a class with **exactly one instance per QML engine**, exposed under the type name. QML never writes `AppState { }`; it accesses the singleton directly.

**`AppState.h`** (this folder's example)

```cpp
#ifndef APPSTATE_H
#define APPSTATE_H

#include <QObject>
#include <QString>
#include <QtQml/qqml.h>

class AppState : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(int counter READ counter WRITE setCounter NOTIFY counterChanged FINAL)
    Q_PROPERTY(QString lastAction READ lastAction WRITE setLastAction NOTIFY lastActionChanged FINAL)

public:
    explicit AppState(QObject *parent = nullptr);

    int counter() const;
    void setCounter(int value);

    QString lastAction() const;
    void setLastAction(const QString &action);

    Q_INVOKABLE void increment();
    Q_INVOKABLE void reset();

signals:
    void counterChanged(int value);
    void lastActionChanged(const QString &action);

private:
    int m_counter = 0;
    QString m_lastAction = QStringLiteral("Ready");
};

#endif // APPSTATE_H
```

Usage in QML — note there is no object declaration for `AppState`:

```qml
Label {
    text: "counter = " + AppState.counter
}

Button {
    text: "AppState.increment()"
    onClicked: AppState.increment()
}
```

A second QML file reads the **same** instance:

```qml
// SingletonReader.qml
import QmlTypesExample

Label {
    text: "AppState.counter = " + AppState.counter
}
```

When `AppState.increment()` runs in `Main.qml`, the `SingletonReader.qml` label refreshes because its binding reads the same `AppState.counter` property. Both boxes display the same C++ object's state.

**Key points:**

- Use **both** `QML_ELEMENT` and `QML_SINGLETON` — `QML_SINGLETON` augments the registration to expose a singleton instead of an instantiable type.
- QML accesses it through the **type name**: `AppState.counter`, `AppState.increment()`, `AppState.lastAction`.
- The engine owns the instance and creates it when needed. It is shared by every QML file (and component) in that engine that imports the module.
- The singleton must be default-constructible (`AppState(QObject *parent = nullptr)` here), or provide a `static` factory function such as `static AppState *create(QQmlEngine *, QJSEngine *)` when it needs constructor arguments.
- It is **per engine**, not a process-wide C++ static. Two separate `QQmlEngine` instances get their own `AppState`.
- `lastAction` is reactive too: `increment()` sets it to `"incremented to N"` and `reset()` sets it to `"reset to 0"`; the initial text is `"Ready"`.

---

## 4. Module Setup and Import

The module is declared once in `CMakeLists.txt` and imported by URI in every QML file that uses its types.

### `CMakeLists.txt` (key part)

```cmake
qt_add_qml_module(appQmlTypesSingletonsExample
    URI QmlTypesExample
    VERSION 1.0
    QML_FILES
        Main.qml
        SingletonReader.qml
    SOURCES
        Counter.h
        Counter.cpp
        AppState.h
        AppState.cpp
)
```

| Argument | Role |
|---|---|
| `URI QmlTypesExample` | Module name used by `import QmlTypesExample` in QML and by `engine.loadFromModule("QmlTypesExample", "Main")` in `main.cpp` |
| `VERSION 1.0` | Module version metadata |
| `QML_FILES` | QML components that belong to the module. `SingletonReader.qml` becomes a type available inside the module |
| `SOURCES` | C++ files compiled into the target. The QML type scanner reads the headers for `QML_ELEMENT`/`QML_SINGLETON`, and `moc` processes `Q_OBJECT` classes |

### Importing in QML

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Import the module that contains Counter and AppState.
import QmlTypesExample
```

Both `Main.qml` and `SingletonReader.qml` import `QmlTypesExample`, because each file must resolve the types it uses. Once imported, `Main.qml` can also use `SingletonReader { }` as a type from the same module.

### `main.cpp`

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // No setContextProperty() and no qmlRegisterType() calls.
    engine.loadFromModule("QmlTypesExample", "Main");

    return app.exec();
}
```

Because generated registration code is compiled into the executable, loading `Main` from module `QmlTypesExample` is enough for QML to find `Counter` and `AppState`.

> **Note:** Running `qml Main.qml` directly from the source folder cannot resolve these C++ types — the module must be built and the application executed.

---

## 5. Properties, Signals and Invokables on Registered Types

Registration answers “**what types exist in this module?**”. Reactivity and methods still follow the same rules as topic 03.

| Feature | How it is declared | How QML uses it |
|---|---|---|
| Reactive value | `Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)` | `leftCounter.value` (binding refreshes on `valueChanged`) |
| Read/write from QML | `WRITE` setter | `leftCounter.value = 10` |
| Command method | `Q_INVOKABLE void increment()` | `leftCounter.increment()` |
| C++ signal | `signals: void valueChanged(int value)` | `Connections { target: leftCounter; function onValueChanged(v) { ... } }` |
| Singleton state | `Q_PROPERTY` on `AppState` | `AppState.counter`, `AppState.lastAction` |
| Singleton command | `Q_INVOKABLE` on `AppState` | `AppState.increment()`, `AppState.reset()` |
| Singleton signal | `signals:` on `AppState` | `Connections { target: AppState; function onCounterChanged(v) { ... } }` |

The difference from topic 03 is **delivery and ownership**, not reactivity:

- **Topic 03** injected one existing `Counter` instance under the string name `counter`.
- **Topic 04** registers `Counter` as a type; QML creates instances with `Counter { }`, and each instance is reactive in exactly the same way (`value` binding updates when `valueChanged` emits).
- `AppState` exposes singleton state with the same `Q_PROPERTY` mechanism, so bindings in any file reading `AppState.counter` refresh together.

---

## 6. Complete Example

The folder's example proves C++ classes can be first-class QML types with no manual wiring:

- `Counter { id: leftCounter }` and `Counter { id: rightCounter }` → two independent `QML_ELEMENT` instances
- `AppState.counter` / `AppState.increment()` → one shared `QML_SINGLETON` across `Main.qml` and `SingletonReader.qml`

### Project Structure

```text
04.QML_Types_and_Singletons/
├── README.md
└── example/
    ├── CMakeLists.txt     # target appQmlTypesSingletonsExample, URI QmlTypesExample
    ├── main.cpp           # loadFromModule only; no setContextProperty/registration
    ├── Counter.h          # QML_ELEMENT + Q_PROPERTY value + Q_INVOKABLE increment
    ├── Counter.cpp        # value/setValue/increment implementation
    ├── AppState.h         # QML_ELEMENT + QML_SINGLETON + counter/lastAction properties
    ├── AppState.cpp       # setters + increment/reset
    ├── Main.qml           # imports QmlTypesExample; two Counters + AppState + SingletonReader
    └── SingletonReader.qml # imports QmlTypesExample; reads AppState.counter
```

### `CMakeLists.txt`

```cmake
cmake_minimum_required(VERSION 3.16)
project(QmlTypesSingletonsExample VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appQmlTypesSingletonsExample
    main.cpp
)

qt_add_qml_module(appQmlTypesSingletonsExample
    URI QmlTypesExample
    VERSION 1.0
    QML_FILES
        Main.qml
        SingletonReader.qml
    SOURCES
        Counter.h
        Counter.cpp
        AppState.h
        AppState.cpp
)

target_link_libraries(appQmlTypesSingletonsExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
```

### `Counter.h`

```cpp
#ifndef COUNTER_H
#define COUNTER_H

#include <QObject>
#include <QtQml/qqml.h>

class Counter : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)

public:
    explicit Counter(QObject *parent = nullptr);

    int value() const;
    void setValue(int value);

    Q_INVOKABLE void increment();

signals:
    void valueChanged(int value);

private:
    int m_value = 0;
};

#endif // COUNTER_H
```

### `Counter.cpp`

```cpp
#include "Counter.h"

#include <QDebug>

Counter::Counter(QObject *parent)
    : QObject(parent)
{
}

int Counter::value() const
{
    return m_value;
}

void Counter::setValue(int value)
{
    if (m_value == value)
        return;

    m_value = value;
    qInfo() << "[Counter] value →" << m_value;
    emit valueChanged(m_value);
}

void Counter::increment()
{
    setValue(m_value + 1);
}
```

### `AppState.h`

```cpp
#ifndef APPSTATE_H
#define APPSTATE_H

#include <QObject>
#include <QString>
#include <QtQml/qqml.h>

class AppState : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(int counter READ counter WRITE setCounter NOTIFY counterChanged FINAL)
    Q_PROPERTY(QString lastAction READ lastAction WRITE setLastAction NOTIFY lastActionChanged FINAL)

public:
    explicit AppState(QObject *parent = nullptr);

    int counter() const;
    void setCounter(int value);

    QString lastAction() const;
    void setLastAction(const QString &action);

    Q_INVOKABLE void increment();
    Q_INVOKABLE void reset();

signals:
    void counterChanged(int value);
    void lastActionChanged(const QString &action);

private:
    int m_counter = 0;
    QString m_lastAction = QStringLiteral("Ready");
};

#endif // APPSTATE_H
```

### `AppState.cpp`

```cpp
#include "AppState.h"

#include <QDebug>

AppState::AppState(QObject *parent)
    : QObject(parent)
{
}

int AppState::counter() const
{
    return m_counter;
}

void AppState::setCounter(int value)
{
    if (m_counter == value)
        return;

    m_counter = value;
    qInfo() << "[AppState] counter →" << m_counter;
    emit counterChanged(m_counter);
}

QString AppState::lastAction() const
{
    return m_lastAction;
}

void AppState::setLastAction(const QString &action)
{
    if (m_lastAction == action)
        return;

    m_lastAction = action;
    emit lastActionChanged(m_lastAction);
}

void AppState::increment()
{
    setCounter(m_counter + 1);
    setLastAction(QStringLiteral("incremented to %1").arg(m_counter));
}

void AppState::reset()
{
    setCounter(0);
    setLastAction(QStringLiteral("reset to 0"));
}
```

### `main.cpp`

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("QmlTypesExample", "Main");

    return app.exec();
}
```

### `Main.qml` Overview

`Main.qml` is a dark two-card window with a header. The full commented source is in [`example/Main.qml`](example/Main.qml); the key wiring is shown below.

| Card | Demonstrates | Interaction |
|---|---|---|
| **1 · QML_ELEMENT** | QML creates two independent `Counter` objects | Press **leftCounter.increment()** or **rightCounter.increment()**; only that counter's value changes |
| **2 · QML_SINGLETON** | One engine-owned `AppState` shared by `Main.qml` and `SingletonReader.qml` | Press **AppState.increment()** or **AppState.reset()**; both boxes show the same `counter` and the action label updates |

**Card 1 — two QML-created C++ objects**

```qml
Counter {
    id: leftCounter
}

Label {
    text: leftCounter.value
}

Button {
    text: "leftCounter.increment()"
    onClicked: leftCounter.increment()
}

Counter {
    id: rightCounter
}

Label {
    text: rightCounter.value
}

Button {
    text: "rightCounter.increment()"
    onClicked: rightCounter.increment()
}
```

**Card 2 — one singleton, two readers**

```qml
Label {
    text: "counter = " + AppState.counter
}

Label {
    text: "lastAction: " + AppState.lastAction
}

Button {
    text: "AppState.increment()"
    onClicked: AppState.increment()
}

Button {
    text: "AppState.reset()"
    onClicked: AppState.reset()
}

// A second QML component reading the SAME singleton.
SingletonReader {
    Layout.fillWidth: true
    Layout.preferredHeight: 150
}
```

**`SingletonReader.qml`** — a separate file importing the same module:

```qml
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QmlTypesExample

Rectangle {
    id: root
    radius: 12
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 6

        Label {
            text: "SingletonReader.qml"
            color: "#7c86a8"
            font.pixelSize: 11
        }

        Label {
            text: "AppState.counter = " + AppState.counter
            color: "#7aa2f7"
            font.pixelSize: 20
            font.bold: true
        }

        Item { Layout.fillHeight: true }
    }
}
```

The complete flow:

```text
QML: AppState.increment()
    → AppState C++ Q_INVOKABLE method
    → setCounter(++m_counter) → emits counterChanged()
    → every binding reading AppState.counter re-evaluates
      (Main.qml AND SingletonReader.qml)
    → setLastAction("incremented to N") → emits lastActionChanged()
```

### Build and Run

```bash
cd 13.QML_CPP_Communication/04.QML_Types_and_Singletons/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appQmlTypesSingletonsExample
```

Run from a terminal to see the `qInfo()` lines from `Counter.cpp` and `AppState.cpp`. Running `qml Main.qml` from source cannot work because the C++ types live in the compiled module.

### Things to try

1. Press **leftCounter.increment()** twice, then **rightCounter.increment()** once: the two values evolve independently — they are separate QML-created C++ objects.
2. Press **AppState.increment()**: the counter rises in both the left `AppState` box and the `SingletonReader.qml` box, and `lastAction` becomes `"incremented to N"`.
3. Press **AppState.reset()**: both readers return to `0` and `lastAction` becomes `"reset to 0"`.
4. Change `QML_ELEMENT` on `Counter` to also add `QML_SINGLETON` as an experiment and re-run: `Counter { }` declarations then become redundant/invalid because the type is now accessed by type name — useful confirmation that the two macros produce different QML usage.
5. Notice `main.cpp` has no mention of `Counter`, `AppState`, or `"counter"` — the module import is the only bridge.

---

## 7. QML_ELEMENT vs Context Property

| Aspect | Context Property (topic 02/03) | `QML_ELEMENT` (this topic) |
|---|---|---|
| Setup | `setContextProperty("counter", &counter)` in `main.cpp` | Macro in header + `qt_add_qml_module(SOURCES ...)` + `import` in QML |
| What it exposes | One **existing object instance** under a runtime string name | A **class** that QML can instantiate |
| QML usage | `counter.value`, `counter.increment()` | `Counter { id: leftCounter }` then `leftCounter.value` |
| Instance count | Exactly the one object you injected | As many as QML declares (`leftCounter`, `rightCounter`, …) |
| Ownership | C++ owns; must outlive the engine | QML owns; destroyed with the QML object tree/engine |
| Type checking / `qmllint` | ❌ Unknown identifier at lint time | ✅ Module types are known to tooling |
| Scope | Root context — all QML files in that engine, no import | Module-scoped — each file must `import` the module |
| Multi-engine apps | Inject separately into each engine | Import module in each engine; types work there |
| Best for | Injecting an existing app-wide object (settings, controller, fake backend) | Reusable QML components, data models, multiple QML-created instances, production types |

Legacy imperative `qmlRegisterType<Counter>("Module", 1, 0, "Counter")` achieves a similar result to `QML_ELEMENT` but lives in `main.cpp` and lacks the same CMake/tooling integration.

---

## 8. QML_SINGLETON vs Context Property

A context property can also provide an app-wide singleton-like object, so the two are easy to confuse.

| Aspect | Context Property | `QML_SINGLETON` |
|---|---|---|
| Declaration | Runtime: `setContextProperty("appState", &state)` | Compile-time macro on the class: `QML_ELEMENT` + `QML_SINGLETON` |
| QML access | `appState.counter` (arbitrary string name) | `AppState.counter` (type name) |
| Import needed | No — root context is global to the engine | Yes — `import QmlTypesExample` in each file |
| Who creates it | You create the C++ object in `main.cpp` | The QML engine creates it when needed |
| Who owns it | C++ (must outlive the engine) | The QML engine |
| Constructor needs | Any constructor you choose | Default-constructible, or a `static create(QQmlEngine *, QJSEngine *)` factory |
| Scope | One object injected into that engine's root context | One instance per `QQmlEngine` that imports/uses the module |
| Type safety / `qmllint` | ❌ Runtime string lookup | ✅ Registered type, lint-visible |
| Multi-engine behavior | Each engine needs its own injection of the same object if you want sharing | Each engine gets a **separate** singleton instance |
| Best for | Injecting an existing object you already own, test doubles, quick prototypes | Typed app-wide services/state with no `main.cpp` wiring (theme, settings, session, shared counters) |

**Important nuance:** `QML_SINGLETON` is **per QML engine**, not a C++ process-wide global. If two `QQmlEngine` objects are created in the same process, each engine owns its own `AppState` instance. Context properties can inject the *same* C++ object into multiple engines, at the cost of manual lifetime management and no lint/type support.

**Avoid mutable global state sprawl:** singletons are convenient, but keep them focused on genuinely app-wide state (theme, session, settings) and design a way to reset them for tests.

---

## 9. Common Pitfalls

| Pitfall | Symptom | Fix |
|---|---|---|
| **Forgetting `import QmlTypesExample`** | `Counter is not a type` / `AppState is not defined` | Add the module import to **every** QML file that references the types (`SingletonReader.qml` needs it too) |
| **URI mismatch** | Module fails to load / `Main.qml` not found | Keep `URI` in `qt_add_qml_module`, `import` in QML, and `engine.loadFromModule("...", "Main")` identical |
| **Missing `<QtQml/qqml.h>`** | `QML_ELEMENT` / `QML_SINGLETON` not recognized | Include `<QtQml/qqml.h>` in the header declaring the macros |
| **Not listing files in `SOURCES`** | Type is unknown to QML or meta-object code is missing | Add the `.h` and `.cpp` files under `qt_add_qml_module(... SOURCES ...)` |
| **Missing `Q_OBJECT`** | Properties, signals and invokables fail | Add `Q_OBJECT` and let `moc` process the class |
| **Expecting `QML_ELEMENT` to be a singleton** | Each `Counter { }` has its own state; there is no module-wide object | Add `QML_SINGLETON` for a single engine-owned instance |
| **Trying to write `AppState { }`** | Type isn't instantiable / QML error | Singletons are accessed only by type name (`AppState.counter`); don't declare one |
| **Singleton has no default constructor and no factory** | Engine cannot create the singleton | Provide a default constructor (as `AppState` does) or `static create(QQmlEngine *, QJSEngine *)` |
| **Expecting the singleton to be process-wide** | Two engines show different state | Understand it is one instance **per engine**; use a shared C++ service if cross-engine sharing is required |
| **Registered type properties are not reactive** | Binding shows stale value | Registration is not enough — use `Q_PROPERTY` with `NOTIFY` and emit it in the setter (topic 03) |
| **Running `qml Main.qml` directly** | `Counter`/`AppState` unresolved | Build the CMake project and run the executable; the module is compiled in |
| **Implicit context properties still lingering** | Confusing two access patterns | Remove `setContextProperty()` wiring when moving to registered types; use `Counter { }` / `AppState` |
| **Type name starts lowercase** | QML cannot use the type | Name QML type classes with an uppercase first letter (`Counter`, `AppState`) |

---

## 10. Key Takeaways

| Rule | Explanation |
|---|---|
| **`QML_ELEMENT` registers a class** | QML creates new instances with `Counter { }`; QML owns them |
| **`QML_SINGLETON` registers a shared instance** | One engine-owned object per engine, accessed as `AppState.counter` |
| **Use both macros for singletons** | `QML_ELEMENT` + `QML_SINGLETON` on the class |
| **Declare the module in CMake** | `qt_add_qml_module()` with the module `URI`, `QML_FILES`, and C++ `SOURCES` |
| **Import the module everywhere** | Every QML file using the types needs `import QmlTypesExample` |
| **No manual registration** | No `setContextProperty()` or `qmlRegisterType()` in `main.cpp`; just `loadFromModule()` |
| **Include `<QtQml/qqml.h>` and `Q_OBJECT`** | Required for the macros and meta-object features |
| **Registration ≠ reactivity** | Use `Q_PROPERTY` + `NOTIFY` for bindings, `Q_INVOKABLE` for commands, signals + `Connections` for side effects |
| **Singleton is per engine** | Not a process-wide C++ static; each `QQmlEngine` gets its own instance |
| **Context property vs type** | Context property injects one existing object under a string; `QML_ELEMENT` registers a class; `QML_SINGLETON` adds a typed engine-owned singleton |
| **Prefer registered types for production** | Type safety, ownership clarity, module scoping, and `qmllint` support |

---

## References

- [Defining QML Types from C++](https://doc.qt.io/qt-6/qtqml-cppintegration-definetypes.html)
- [Exposing C++ Attributes to QML](https://doc.qt.io/qt-6/qtqml-cppintegration-exposecppattributes.html)
- [qt_add_qml_module](https://doc.qt.io/qt-6/qt-add-qml-module.html)
- [QML Object Types](https://doc.qt.io/qt-6/qtqml-typesystem-objecttypes.html)
- [Singleton Types in QML](https://doc.qt.io/qt-6/qtqml-typesystem-objecttypes.html#singleton-types)

---

**Previous:** [03 — Q_PROPERTY and Bindings](../03.Q_PROPERTY_and_Bindings/README.md)  
**Next:** [05 — Task Manager App](../05.Task_Manager_App/README.md)
