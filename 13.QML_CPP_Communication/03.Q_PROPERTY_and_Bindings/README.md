# 03 — Q_PROPERTY and Bindings

> **Goal:** Expose C++ state to QML as a reactive property with `Q_PROPERTY` (`READ`, `WRITE`, `NOTIFY`, `FINAL`), let QML bindings update themselves automatically, and write values back from QML into the C++ setter.

This topic is part of [chapter 13 — QML and C++ Communication](../README.md).

---

## Summary

A **`Q_PROPERTY`** registers a C++ value in Qt's meta-object system so QML sees it as a native property. QML reads go through the `READ` getter, writes go through the `WRITE` setter, and the `NOTIFY` signal tells every binding that read the property to re-evaluate. A property without `WRITE` is read-only; a computed getter can still refresh through another property's `NOTIFY` signal, as `doubled` does here. This topic uses a `Counter` exposed as the context property `counter` and a three-card example covering `READ + NOTIFY`, `WRITE` from QML and C++, and explicit signal observation with `Connections`.

```text
┌──────────────────────────── QML ─────────────────────────────┐
│ Label { text: counter.value }  ← binding reads property      │
│         │ read (READ)                   ▲ NOTIFY re-evaluates│
│         ▼                               │ re-evaluates       │
│ Slider.onMoved → counter.value = 25     │                    │
│         │ WRITE setValue(25)            │                    │
└─────────┼───────────────────────────────┼────────────────────┘
          ▼                               │ valueChanged(25)
┌──────────────────────── C++: Counter ────────────────────────┐
│ setValue(25) → if value changed: m_value = 25                │
│              → emit valueChanged(25)  ──► refreshes bindings │
│ doubled() = m_value * 2  (computed READ, same NOTIFY)        │
└──────────────────────────────────────────────────────────────┘
```

---

## Table of Contents

1. [What is a Q_PROPERTY?](#1-what-is-a-q_property)
2. [Declaring Properties](#2-declaring-properties)
3. [Reading and Bindings](#3-reading-and-bindings)
4. [Writing from QML](#4-writing-from-qml)
5. [NOTIFY Signals and Connections](#5-notify-signals-and-connections)
6. [Complete Example](#6-complete-example)
7. [Q_PROPERTY vs Q_INVOKABLE](#7-q_property-vs-q_invokable)
8. [Context Properties in this Example](#8-context-properties-in-this-example)
9. [Common Pitfalls](#9-common-pitfalls)
10. [Key Takeaways](#10-key-takeaways)

---

## 1. What is a Q_PROPERTY?

A `Q_PROPERTY` declares a property in a `QObject` subclass. Qt's meta-object compiler (`moc`) records it, and the QML engine can then read it, write it, bind to it, and observe its change signal — just like a built-in QML property.

```cpp
Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)
                 │    │         │              │            │
                 │    │         │              │            └ FINAL: cannot be overridden
                 │    │         │              └ NOTIFY: signal emitted when it changes
                 │    │         └ WRITE: QML assignment calls this setter
                 │    └ READ: QML read calls this getter
                 └ C++ type and property name
```

**Key characteristics:**

- Registered in the **meta-object system** — requires `Q_OBJECT` and `moc`
- QML reads call the **`READ`** getter; QML writes call the **`WRITE`** setter
- **`NOTIFY`** is the signal that makes bindings reactive
- **`FINAL`** prevents derived classes from overriding the property
- Read-only properties omit `WRITE`; a computed property can still be reactive by reusing another property's `NOTIFY` signal
- QML can only see the property through `Q_PROPERTY` — a plain C++ member or getter/setter pair is invisible to QML

### What QML can do with the exposed object

| QML code | C++ requirement | Result |
|---|---|---|
| `counter.value` | `Q_PROPERTY(... READ value ...)` | Calls `value()`, returns the number |
| `counter.value = 25` | `WRITE setValue` | Calls `setValue(25)` |
| `text: counter.value` | `NOTIFY valueChanged` | Binding re-evaluates when the signal fires |
| `counter.doubled` | `READ doubled NOTIFY valueChanged` | Computed read-only value, refreshed by `valueChanged` |
| `counter.step = 5` | `WRITE setStep` | Writes the step through the C++ setter |
| `counter.increment()` | `Q_INVOKABLE void increment()` | Calls a C++ command method |

In this folder's example, the `Counter` object is published under the QML name `counter`, so QML uses `counter.value`, `counter.step`, `counter.doubled`, and `counter.increment()`.

---

## 2. Declaring Properties

The example's `Counter` declares three properties and two `NOTIFY` signals.

**`Counter.h`** (excerpt)

```cpp
class Counter : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)
    Q_PROPERTY(int step READ step WRITE setStep NOTIFY stepChanged FINAL)
    Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)

public:
    explicit Counter(QObject *parent = nullptr);

    int value() const;
    int step() const;
    int doubled() const;

    void setValue(int value);
    void setStep(int step);

    Q_INVOKABLE void increment();
    Q_INVOKABLE void decrement();
    Q_INVOKABLE void reset();

signals:
    void valueChanged(int value);
    void stepChanged(int step);

private:
    int m_value = 0;
    int m_step = 1;
};
```

| Property | Kind | Getter | Setter | `NOTIFY` | Notes |
|---|---|---|---|---|---|
| `value` | read/write | `value()` | `setValue()` | `valueChanged(int)` | Main counter value; starts at `0` |
| `step` | read/write | `step()` | `setStep()` | `stepChanged(int)` | How much `increment()`/`decrement()` adds; starts at `1`, clamped to at least `1` |
| `doubled` | read-only, computed | `doubled()` | — | `valueChanged(int)` | Returns `m_value * 2`; no separate storage |

**Naming conventions** used here (and recommended by Qt):

- Property name: lowerCamelCase (`value`, `step`, `doubled`)
- Getter: the property name (`value()`)
- Setter: `set` + capitalised property name (`setValue()`)
- Change signal: property name + `Changed` (`valueChanged(int)`)

### Setter implementation

**`Counter.cpp`** (excerpt)

```cpp
void Counter::setValue(int value)
{
    if (m_value == value)
        return;

    m_value = value;
    qInfo() << "[Counter] value →" << m_value;
    emit valueChanged(m_value);
}

void Counter::setStep(int step)
{
    if (step < 1)
        step = 1;

    if (m_step == step)
        return;

    m_step = step;
    qInfo() << "[Counter] step →" << m_step;
    emit stepChanged(m_step);
}

int Counter::doubled() const
{
    return m_value * 2;
}
```

Three rules are visible in these setters:

1. **Store the new value** in the member.
2. **Guard against equal values** so nothing is emitted when the value did not change.
3. **Emit the `NOTIFY` signal** after storing, so bindings see the new value.

The `Q_INVOKABLE` methods route through the same setters, keeping the guard and `NOTIFY` logic in one place:

```cpp
void Counter::increment() { setValue(m_value + m_step); }
void Counter::decrement() { setValue(m_value - m_step); }
void Counter::reset()     { setValue(0); setStep(1); }
```

### Supported property types

Qt converts common C++ types to QML/JS types automatically: `int`, `double`, `bool`, `QString`, `QStringList`/`QVariantList`, `QVariantMap`, `QDateTime`, and `QObject*`. For custom C++ types, register them with Qt's meta-type system first.

> **Note:** `doubled` has no `WRITE`, so QML can read it but cannot assign to `counter.doubled`. It refreshes because it shares `valueChanged` with `value`.

---

## 3. Reading and Bindings

In QML, a **binding** is an expression assigned to a property. QML records which properties the expression reads; when a `NOTIFY` signal fires for any of them, the expression is evaluated again.

**`Main.qml`** — the first card:

```qml
Label {
    text: counter.value
}

Label {
    text: "2 × " + counter.value + " = " + counter.doubled
}
```

Neither label has an update function. When C++ calls `setValue()`, `valueChanged` fires, and both labels re-evaluate because their expressions read `counter.value` (directly, or through `counter.doubled`).

The same mechanism drives the progress bar in the second card:

```qml
Rectangle {
    width: parent.width * Math.max(0, Math.min(100, counter.value)) / 100

    Behavior on width {
        NumberAnimation { duration: 120 }
    }
}
```

The bar's width is a binding on `counter.value`; the animation only smooths the visual transition.

### Keeping a control and a C++ property in sync

The slider is both an input (user drags write to C++) and an output (C++ changes should move it). The example uses an explicit `Binding` element plus a handler:

```qml
Slider {
    id: valueSlider
    from: 0
    to: 100
    stepSize: 1

    // Keep the slider in sync when C++ changes counter.value.
    Binding {
        target: valueSlider
        property: "value"
        value: counter.value
    }

    // User changes write back to C++.
    onMoved: counter.value = Math.round(value)
}
```

The `onMoved` line is an **imperative write** to the C++ property, so it runs the C++ setter. The guard in `setValue()` prevents a redundant `valueChanged` when the slider's rounded value equals the current value, which also stops a feedback loop between the slider and C++.

> **Note:** Imperatively assigning to a QML property that is itself bound (for example `someLabel.text = ...`) breaks its binding. The example avoids that for reactive state: QML bindings read the C++ property, while user input writes back to C++ through the setter.

---

## 4. Writing from QML

There are two ways QML changes C++ state in this example — both end up in the same setters.

### 1. Direct property assignment

```qml
onMoved: counter.value = Math.round(value)
```

This invokes `WRITE setValue(int)`. For the step, a helper sets the property directly:

```qml
function setStep(value) {
    counter.step = value
}
```

The step buttons call that helper:

```qml
Button {
    text: "5"
    checkable: true
    checked: counter.step === 5
    onClicked: root.setStep(5)
}
```

### 2. Calling a C++ method (`Q_INVOKABLE`)

The buttons in the second card call C++ commands:

```qml
Button { text: "− step";  onClicked: counter.decrement() }
Button { text: "+ step";  onClicked: counter.increment() }
Button { text: "Reset";   onClicked: counter.reset() }
```

Those methods call `setValue()`/`setStep()` internally, so the `NOTIFY` signals are emitted exactly as they are for a QML property assignment.

### The write path

```text
QML: counter.value = 25
    → C++ setter setValue(25)          (WRITE)
    → if value changed: store 25
    → emit valueChanged(25)            (NOTIFY)
    → every binding that read value or doubled re-evaluates
    → Connections.onValueChanged(25) runs if connected
```

Because `increment()`, `decrement()`, and `reset()` also funnel through `setValue()`, a QML call and a C++ call produce the same notifications.

---

## 5. NOTIFY Signals and Connections

Bindings are automatic, but `NOTIFY` signals are still ordinary Qt signals. The third card listens to them explicitly with `Connections`:

```qml
Connections {
    target: counter

    function onValueChanged(value) {
        root.eventText = "valueChanged(" + value
                         + ") arrived — bindings above have already refreshed."
    }

    function onStepChanged(step) {
        root.eventText = "stepChanged(" + step + ") arrived."
    }
}
```

Use bindings when the goal is to display derived state. Use `Connections` when a change needs a **side effect** the UI cannot express as a binding: logging, sound, starting an animation, calling another C++ method, or showing a transient notification.

| Mechanism | When it runs | Typical use |
|---|---|---|
| Binding (`text: counter.value`) | Automatically, whenever a read property emits its `NOTIFY` signal | Display state, computed labels, widths, enabled states |
| `Connections { target: counter }` | Whenever the connected signal fires | Logging, side effects, triggering commands |

`onValueChanged` may run after QML has refreshed bindings — the example's message says so — but do not rely on ordering between independent bindings and signal handlers for correctness. Keep side-effect handlers small and independent.

---

## 6. Complete Example

The folder's example exposes `Counter` as the context property `counter` and demonstrates all three property aspects:

- `counter.value` / `counter.doubled` → `READ` + `NOTIFY`, automatic binding refresh
- `Slider.onMoved → counter.value = ...`, step buttons, and `Q_INVOKABLE` methods → `WRITE` + setters
- `Connections { target: counter }` → explicit listeners for `valueChanged` and `stepChanged`

### Project Structure

```text
03.Q_PROPERTY_and_Bindings/
├── README.md
└── example/
    ├── CMakeLists.txt   # target appQPropertyBindingsExample, URI QPropertyBindingsExample
    ├── main.cpp         # Counter before engine, setContextProperty("counter", &counter)
    ├── Counter.h        # value/step/doubled, Q_INVOKABLE methods, NOTIFY signals
    ├── Counter.cpp      # setters with change guards + emit
    └── Main.qml         # 3 cards: READ+NOTIFY, WRITE, Connections
```

### `CMakeLists.txt`

```cmake
cmake_minimum_required(VERSION 3.16)
project(QPropertyBindingsExample VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appQPropertyBindingsExample
    main.cpp
)

qt_add_qml_module(appQPropertyBindingsExample
    URI QPropertyBindingsExample
    VERSION 1.0
    QML_FILES
        Main.qml
    SOURCES
        Counter.h
        Counter.cpp
)

target_link_libraries(appQPropertyBindingsExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
```

`Counter.h` and `Counter.cpp` are listed in `SOURCES` so `moc` processes `Q_OBJECT` and the `Q_PROPERTY` declarations. The URI matches `engine.loadFromModule("QPropertyBindingsExample", "Main")`.

### `Counter.h`

```cpp
#ifndef COUNTER_H
#define COUNTER_H

#include <QObject>

class Counter : public QObject
{
    Q_OBJECT

    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)
    Q_PROPERTY(int step READ step WRITE setStep NOTIFY stepChanged FINAL)
    Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)

public:
    explicit Counter(QObject *parent = nullptr);

    int value() const;
    int step() const;
    int doubled() const;

    void setValue(int value);
    void setStep(int step);

    Q_INVOKABLE void increment();
    Q_INVOKABLE void decrement();
    Q_INVOKABLE void reset();

signals:
    void valueChanged(int value);
    void stepChanged(int step);

private:
    int m_value = 0;
    int m_step = 1;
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

int Counter::step() const
{
    return m_step;
}

int Counter::doubled() const
{
    return m_value * 2;
}

void Counter::setValue(int value)
{
    if (m_value == value)
        return;

    m_value = value;
    qInfo() << "[Counter] value →" << m_value;
    emit valueChanged(m_value);
}

void Counter::setStep(int step)
{
    if (step < 1)
        step = 1;

    if (m_step == step)
        return;

    m_step = step;
    qInfo() << "[Counter] step →" << m_step;
    emit stepChanged(m_step);
}

void Counter::increment()
{
    setValue(m_value + m_step);
}

void Counter::decrement()
{
    setValue(m_value - m_step);
}

void Counter::reset()
{
    setValue(0);
    setStep(1);
}
```

### `main.cpp`

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "Counter.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Declared BEFORE the engine so the engine (and QML) is destroyed first.
    Counter counter;

    QQmlApplicationEngine engine;

    // Expose the C++ object under the QML name "counter" before loading QML.
    engine.rootContext()->setContextProperty("counter", &counter);

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("QPropertyBindingsExample", "Main");

    return app.exec();
}
```

### `Main.qml` Overview

`Main.qml` is a dark three-card window. The full commented source is in [`example/Main.qml`](example/Main.qml); the key wiring is shown below.

| Card | Demonstrates | Interaction |
|---|---|---|
| **1 · READ + NOTIFY** | `value` and `doubled` bindings refresh automatically | Change the value from card 2; the green `counter.value` box and the blue `2 × value = doubled` label update with no manual refresh code |
| **2 · WRITE** | QML assignment calls `setValue()`; `step` writes call `setStep()`; C++ invokables call the same setters | Drag the slider, press **− step**, **+ step**, **Reset**, or choose step **1 / 5 / 10**; the progress bar, value boxes, and step label all update |
| **3 · NOTIFY via `Connections`** | `valueChanged` and `stepChanged` are ordinary signals | The purple banner shows the last signal payload and confirms bindings have refreshed |

**Card 1 — bindings on `READ` + `NOTIFY` properties**

```qml
Label {
    text: counter.value
}

Label {
    text: "2 × " + counter.value + " = " + counter.doubled
}
```

**Card 2 — QML slider, progress binding, and C++ invokables**

```qml
Slider {
    id: valueSlider
    Layout.fillWidth: true
    from: 0
    to: 100
    stepSize: 1

    Binding {
        target: valueSlider
        property: "value"
        value: counter.value
    }

    onMoved: counter.value = Math.round(value)
}

Rectangle {
    width: parent.width * Math.max(0, Math.min(100, counter.value)) / 100
    height: parent.height
    radius: 7
    color: "#7aa2f7"

    Behavior on width {
        NumberAnimation { duration: 120 }
    }
}

Button { text: "− step";  onClicked: counter.decrement() }
Button { text: "+ step";  onClicked: counter.increment() }
Button { text: "Reset";   onClicked: counter.reset() }
```

**Card 3 — explicit NOTIFY listeners**

```qml
Connections {
    target: counter

    function onValueChanged(value) {
        root.eventText = "valueChanged(" + value
                         + ") arrived — bindings above have already refreshed."
    }

    function onStepChanged(step) {
        root.eventText = "stepChanged(" + step + ") arrived."
    }
}
```

The complete loop:

```text
User drags slider or presses C++ command button
    → counter.value = 25 / counter.increment()
    → Counter::setValue() / Counter::setStep()
    → emit valueChanged() / stepChanged()
    → QML bindings re-evaluate (value, doubled, slider, progress bar, step label)
    → Connections handlers update eventText
```

### Build and Run

```bash
cd 13.QML_CPP_Communication/03.Q_PROPERTY_and_Bindings/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appQPropertyBindingsExample
```

Run from a terminal to see the `qInfo()` lines when `setValue()` or `setStep()` runs. Running `qml Main.qml` directly is not enough because `counter` is injected by `main.cpp`.

### Things to try

1. Press **+ step**: `counter.value` and the `counter.doubled` label update together; the purple banner reports `valueChanged(...)`.
2. Drag the slider: the C++ setter runs on each move, the progress bar follows through its binding, and the slider stays in sync if C++ changes the value.
3. Press **Reset**: the value returns to `0` and step returns to `1`; the step label and checked step button update through `counter.step` bindings.
4. Choose step **10**, then press **+ step** twice: value advances by `10` each time, and `stepChanged(10)` appears in the banner.
5. Note the terminal output: pressing **Reset** when already at `0`/step `1` emits nothing because the guards skip equal values.

---

## 7. Q_PROPERTY vs Q_INVOKABLE

| Aspect | `Q_PROPERTY` | `Q_INVOKABLE` (or `public slots:`) |
|---|---|---|
| Purpose | Expose **state** as a property | Expose a **method** / command |
| QML usage | `counter.value` / `counter.value = 25` | `counter.increment()` |
| Reactive bindings | ✅ Through `NOTIFY` | ❌ Calls are not bindings; re-read only when another dependency changes |
| Access path | `READ` getter / `WRITE` setter | Method call |
| Typical use | Displayed or editable state, progress, labels, enabled flags | Actions, commands, calculations, reset/start/stop |
| Example in this folder | `value`, `step`, `doubled` | `increment()`, `decrement()`, `reset()` |

Use both together: properties hold reactive state, invokables perform actions that change that state through the setters. Calling `counter.increment()` still updates all bindings because `increment()` calls `setValue()`, which emits `valueChanged`.

`setContextProperty()` in `main.cpp` is a separate concern — it injects the `Counter` object into QML under the name `counter`. Whether QML sees `value` or can call `increment()` depends on the `Q_PROPERTY` and `Q_INVOKABLE` declarations.

---

## 8. Context Properties in this Example

The example uses the context-property mechanism from topic 02 to make the C++ object reachable:

```cpp
Counter counter;                                        // created BEFORE engine
QQmlApplicationEngine engine;

engine.rootContext()->setContextProperty("counter", &counter);
engine.loadFromModule("QPropertyBindingsExample", "Main");
```

Important points:

- **Order:** `Counter` is declared before `QQmlApplicationEngine` so QML is destroyed first and never sees a dangling pointer.
- **Before load:** `setContextProperty()` runs before `loadFromModule()` so bindings can resolve `counter` while `Main.qml` is created.
- **Global name:** `counter` is visible to every QML file loaded by this engine without an `import`.
- **Reactive behavior comes from `Q_PROPERTY`:** the context property only exposes the object; `READ`, `WRITE`, and `NOTIFY` make its state reactive.

For larger applications, prefer registering the class in a QML module with `QML_ELEMENT` / `QML_SINGLETON` (topic 04). Context properties are convenient for injecting one existing object, such as the `Counter` in this example.

---

## 9. Common Pitfalls

| Pitfall | Symptom | Fix |
|---|---|---|
| **Missing `NOTIFY`** | QML shows the initial value and never updates | Add `NOTIFY <signal>` and emit it when the value changes |
| **Forgot to emit in the setter** | C++ changes or QML writes don't refresh bindings | Emit the `NOTIFY` signal after storing the new value |
| **No equal-value guard** | Extra re-evaluations, feedback loops, or noisy signal logs | Return early when the incoming value equals the stored value, as `setValue()` does |
| **Binding loop between control and property** | Slider/value flickers or warns | Round values consistently and keep the setter guard; use the explicit `Binding` pattern shown here |
| **Missing `Q_OBJECT` / `moc`** | `Q_PROPERTY`, signals and invokables are unknown to QML | Add `Q_OBJECT`, list the header/source in `qt_add_qml_module(SOURCES ...)` |
| **Getter/setter/signal signature mismatch** | Compile error or meta-object error | Keep `READ`, `WRITE`, `NOTIFY` names and types consistent with the C++ declarations |
| **Assigning to a read-only property** | QML error such as `Cannot assign to read-only property` | Only expose `WRITE` for properties QML should change; read `counter.doubled` only |
| **Imperative assignment to a bound QML property** | Binding stops updating | Declare bindings in QML and write to the C++ property instead; avoid `label.text = ...` on a bound label |
| **Using an invokable as reactive state** | Value becomes stale until the method is called again | Use `Q_PROPERTY` + `NOTIFY` for state that the UI displays |
| **Non-QML-friendly property type** | QML sees an opaque/undefined value | Use built-in convertible types or register the custom type |
| **Context property set after load** | `ReferenceError: counter is not defined` | Call `setContextProperty()` before `loadFromModule()` |
| **C++ object destroyed before engine** | Crash or dangling pointer at shutdown | Declare the object before `QQmlApplicationEngine` or parent it to a longer-lived owner |

---

## 10. Key Takeaways

| Rule | Explanation |
|---|---|
| **`Q_PROPERTY` = meta-object property** | `Q_OBJECT` + `moc` + `READ`/`WRITE`/`NOTIFY` make C++ state visible to QML |
| **`READ` exposes a getter** | QML reads call the getter; use a `const` getter |
| **`WRITE` exposes a setter** | QML assignments call the setter; omit it for read-only properties |
| **`NOTIFY` drives bindings** | Bindings that read the property re-evaluate when the signal fires |
| **Emit only on real change** | Guard setters against equal values to avoid extra work and loops |
| **Computed properties can stay reactive** | `doubled` reuses `valueChanged` and needs no separate signal |
| **`FINAL` seals the property** | Prevents derived-class overrides and is recommended in Qt 6 |
| **Bindings display; `Connections` react** | Use bindings for derived UI state; use `Connections` for side effects |
| **Writes go through the setter** | QML assignments and `Q_INVOKABLE` commands all route through `setValue()`/`setStep()` |
| **Context property is only delivery** | `setContextProperty("counter", &counter)` exposes the object; `Q_PROPERTY` makes it reactive |
| **For production, use registered types** | `QML_ELEMENT` / `QML_SINGLETON` (topic 04) give type safety and module scoping |

---

## References

- [Q_PROPERTY](https://doc.qt.io/qt-6/qobject.html#Q_PROPERTY)
- [The Property System](https://doc.qt.io/qt-6/properties.html)
- [Exposing C++ Attributes to QML](https://doc.qt.io/qt-6/qtqml-cppintegration-exposecppattributes.html)
- [Property Binding](https://doc.qt.io/qt-6/qtqml-syntax-propertybinding.html)
- [QQmlContext::setContextProperty](https://doc.qt.io/qt-6/qqmlcontext.html#setContextProperty)

---

**Previous:** [02 — Context Property and Invokable](../02.Context_Property_and_Invokable/README.md)  
**Next:** [04 — QML Types and Singletons](../04.QML_Types_and_Singletons/README.md)
