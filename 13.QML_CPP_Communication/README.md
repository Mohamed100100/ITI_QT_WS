# 13 — QML and C++ Communication

> **Goal:** learn how QML and C++ talk to each other — Qt's signals/slots system on both sides of the boundary, `setContextProperty` + `Q_INVOKABLE`, `Q_PROPERTY` bindings, `QML_ELEMENT` / `QML_SINGLETON` registration, and a complete Task Manager app that combines all of them.

This is chapter **13**, right after [12 — QML Code Organization](../12.QML_Code_Organization/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

The frontend chapters built the UI in QML. This chapter adds the **backend**: C++ objects that QML can call, properties QML can bind to, and signals that travel in both directions. The examples are built incrementally — from a single signal/slot connection, through context properties and `Q_PROPERTY`, to modern QML type registration, and finally a full mini application.

**The one-sentence version:**

> QML reaches C++ through a few well-defined doors — context properties or registered QML types — calls C++ through `Q_INVOKABLE` methods/slots, binds to C++ state through `Q_PROPERTY` + `NOTIFY`, and hears C++ events through signals observed with `Connections`; in the other direction, QML signals and property writes call back into the same C++ object.

## Overview

![Diagram of Qt QML and C++ integration: QML UI elements use signals, method calls and property bindings, which reach C++ QObject classes through the Qt meta-object system, context properties, registered types and signal/slot connections.](images/chapter-13-overview.png)

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 01 | **Signals and Slots** | [`01.Signals_and_Slots`](01.Signals_and_Slots/README.md) | QML built-in signals and parameters, property-change signals, `Connections`, custom QML signals, `signal.connect(method)` / `disconnect`, C++ signals/slots with `QObject::connect`, and a C++ signal observed from QML |
| 02 | **Context Property and Invokable** | [`02.Context_Property_and_Invokable`](02.Context_Property_and_Invokable/README.md) | `QQmlContext::setContextProperty`, `Q_INVOKABLE` methods with arguments and return values, `public slots`, C++ signal → QML `Connections`, and object lifetime rules |
| 03 | **Q_PROPERTY and Bindings** | [`03.Q_PROPERTY_and_Bindings`](03.Q_PROPERTY_and_Bindings/README.md) | `Q_PROPERTY` with `READ` / `WRITE` / `NOTIFY` / `FINAL`, computed read-only properties, QML bindings updating automatically, writing back from QML, guarding setters |
| 04 | **QML Types and Singletons** | [`04.QML_Types_and_Singletons`](04.QML_Types_and_Singletons/README.md) | `QML_ELEMENT` instantiable types, `QML_SINGLETON` global instances, importing the QML module, `qt_add_qml_module`, and how this compares to `setContextProperty` / `qmlRegisterType` |
| 05 | **Task Manager App** | [`05.Task_Manager_App`](05.Task_Manager_App/README.md) | A full mini app: a C++ `TaskManager` backend (`QML_ELEMENT`, `Q_PROPERTY`, `Q_INVOKABLE`, signals, `QVariantList` model) driving a QML `ListView`, progress bar, counters and status events |

### Suggested reading order

1. [01 — Signals and Slots](01.Signals_and_Slots/README.md) — start with the event system on both sides.
2. [02 — Context Property and Invokable](02.Context_Property_and_Invokable/README.md) — expose one C++ object and call it.
3. [03 — Q_PROPERTY and Bindings](03.Q_PROPERTY_and_Bindings/README.md) — make C++ state reactive.
4. [04 — QML Types and Singletons](04.QML_Types_and_Singletons/README.md) — register C++ classes as proper QML types.
5. [05 — Task Manager App](05.Task_Manager_App/README.md) — combine everything in one runnable app.

---

## 1. Why QML and C++ need a bridge

QML is excellent at describing UI and handling user interaction. C++ is excellent at data models, business rules, networking, persistence and long-running work. A Qt Quick application normally uses **both**:

```text
┌─────────────────────────────────────────────────────────────┐
│                    Qt Quick application                     │
│                                                             │
│   QML (frontend)                         C++ (backend)      │
│   ──────────────                         ──────────────      │
│   Window, Rectangle, Button              QObject subclasses  │
│   property bindings                      data + logic       │
│   signals & handlers                     signals & slots     │
│   ListView delegates                     Q_PROPERTY getters  │
│                                          Q_INVOKABLE methods │
│                                                             │
│                  QQmlApplicationEngine                      │
│             (creates objects, owns bindings,                │
│              invokes methods, relays signals)               │
└─────────────────────────────────────────────────────────────┘
```

The engine is the bridge. It turns C++ methods into callable QML functions, C++ `Q_PROPERTY` declarations into reactive QML properties, and connects Qt's meta-object signal/slot system in both directions.

### The two directions

| Direction | Mechanism | Example |
|---|---|---|
| **QML → C++** | Call a `Q_INVOKABLE` method or public slot | `backend.greet("Sara")` |
| **QML → C++** | Write a `Q_PROPERTY` (calls the setter) | `counter.value = 25` |
| **QML → C++** | Connect a QML signal or handler to C++ | `button.clicked.connect(backend.handleClick)` |
| **C++ → QML** | Emit a signal observed with `Connections` | `emit messageLogged("saved")` |
| **C++ → QML** | Emit a `Q_PROPERTY` `NOTIFY` signal | `emit valueChanged(25)` |
| **C++ → QML** | Update a model (`QVariantList`, `QAbstractItemModel`) | `tasksChanged()` rebuilds a `ListView` |

### What can cross the boundary

| C++ type | QML / JavaScript type | Notes |
|---|---|---|
| `QString` | `string` | UTF-16 text; conversions are automatic |
| `int`, `double`, `bool` | `number`, `bool` | `double` maps cleanly; `qreal` is `double` in Qt 6 |
| `QUrl` | `url` | Common for images and links |
| `QDateTime` | `date` | Passed as a JavaScript `Date` |
| `QStringList`, `QVariantList` | array | Useful as `ListView` models (`modelData`) |
| `QVariantMap` | object | Often used per item in a `QVariantList` |
| `QObject *` | object reference | Must outlive QML usage (lifetime matters) |
| custom `enum` | enum value | Register with `Q_ENUM` / `QML_ELEMENT` |

Qt automatically converts these basic types. For custom C++ value types (a `Task` struct, for example) you normally expose them as `QVariantMap` / `QVariantList` (as topic 05 does) or register them as QML value types / `Q_GADGET` types.

---

## 2. The mental model: how a call travels

When QML runs `counter.increment()` on an object exposed to it, the call does **not** become C++ source code at compile time — it travels through Qt's **meta-object system**:

```text
QML expression            meta-object system                  C++
─────────────            ───────────────────                  ───
counter.increment()  ──►  find type + method name   ──►  Counter::increment()
counter.value        ◄──  call READ getter           ◄──  Counter::value()
counter.value = 10   ──►  call WRITE setter          ──►  Counter::setValue(10)
valueChanged(10)     ◄──  emit NOTIFY signal         ◄──  QML re-evaluates bindings
```

Three consequences follow:

1. **`moc` (Meta-Object Compiler) is essential.** Every class that QML can see must inherit `QObject`, contain `Q_OBJECT`, and have its header processed by `moc`. That is why the example `CMakeLists.txt` files list both `.h` and `.cpp` files in `SOURCES`.
2. **The compiler cannot check QML calls.** A misspelled method name is a runtime error/warning (`TypeError: Property 'greet' ... is not a function`), not a compile error. `qmllint` and careful API naming help.
3. **The bridge is dynamic but convenient.** You get reactivity (bindings, signals) without writing glue code for every property.

---

## 3. The four ways to expose C++ to QML

The chapter follows the same progression Qt learners usually take:

| Approach | Where used | Pros | Watch out for |
|---|---|---|---|
| **Context property** — `engine.rootContext()->setContextProperty("counter", &counter)` | Topics 02, 03 | Fastest to set up; works with any `QObject` | Name is a runtime string; object is not a declared QML type; it is visible everywhere (global namespace pollution); must outlive the engine |
| **`qmlRegisterType` / `qmlRegisterSingletonType`** (imperative) | Mentioned in topic 04; legacy reference | Explicit registration in `main.cpp`; works in Qt 5 and early Qt 6 | Verbose; easy to forget; not integrated with CMake/QML tooling as cleanly |
| **`QML_ELEMENT` / `QML_SINGLETON` macros** (declarative) | Topics 04, 05 | Type-safe, module-scoped, integrates with `qt_add_qml_module`, `qmllint`, qmlcachegen; clean C++ headers | Requires Qt 6-style CMake QML module and `import <URI>` in QML |
| **C++ model / property returning `QObject *`** | Topic 05 (`QVariantList`), later model/view chapter | Rich data, multiple objects | Owner/lifetime must be explicit (parenting or `QQmlEngine::setObjectOwnership`) |

### Context property vs registered type

```text
Context property (topics 02–03)              QML_ELEMENT (topics 04–05)
────────────────────────────────             ────────────────────────────
main.cpp:                                    counter.h:
    Counter counter;                             class Counter : public QObject {
    engine.rootContext()                             Q_OBJECT
        ->setContextProperty(                         QML_ELEMENT
            "counter", &counter);                     ...
                                                 };
QML:                                         CMake:
    Text { text: counter.value }                 qt_add_qml_module(... SOURCES counter.h ...)
                                                 QML:
                                                 import MyModule
                                                 Counter { id: counter }   ← QML creates it
```

**Use context properties** for small demos, injecting a singleton service, or exposing an existing object owned elsewhere. **Prefer `QML_ELEMENT` / `QML_SINGLETON`** in production code when the backend belongs to your QML module: QML then creates, owns and type-checks it.

### The full picture of chapter 13's examples

```text
topic 01: Signals & Slots
  QML built-ins + custom signals + Connections  ↔  Sender/Receiver QObjects via QObject::connect
                      │
topic 02: Context Property & Q_INVOKABLE
  setContextProperty("backend", &backend)  →  backend.greet(), backend.sayHello(), messageLogged()
                      │
topic 03: Q_PROPERTY & Bindings
  setContextProperty("counter", &counter)  →  counter.value, counter.step, counter.doubled (READ/WRITE/NOTIFY)
                      │
topic 04: QML Types & Singletons
  QML_ELEMENT → Counter { }        QML_SINGLETON → AppState.counter (no setContextProperty)
                      │
topic 05: Task Manager App
  TaskManager { id: manager } — Q_PROPERTY + Q_INVOKABLE + signals + QVariantList model
  QML ListView / ProgressBar / counters driven entirely by C++ state
```

---

## 4. Signals and slots across the boundary

### QML-side signals

Every QML property has an automatic change signal `on<Property>Changed`, and built-in elements declare their own signals with parameters:

```qml
MouseArea {
    onClicked: mouse => console.log("clicked at", mouse.x, mouse.y)
    onDoubleClicked: mouse => console.log("double click", mouse.x, mouse.y)
    onPositionChanged: mouse => console.log("moved", mouse.x, mouse.y)
}

Rectangle {
    id: box
    onWidthChanged: console.log("width is now", width)
    onColorChanged: console.log("color changed")
}
```

You can declare your own:

```qml
Window {
    signal greeting(string message)

    onGreeting: function(message) { console.log("direct handler:", message) }

    Component.onCompleted: greeting.connect(handleGreeting)
    function handleGreeting(message) { console.log("connected method:", message) }
}
```

### `Connections` — listening from outside

Use `Connections` when the listener is a different object (or you want to observe a C++ object’s signal):

```qml
Connections {
    target: backend
    function onMessageLogged(message) {
        statusLabel.text = message
    }
}
```

In Qt 6, handler functions inside `Connections` should be declared as **functions** (`function onSignalName(params) { ... }`) rather than the old Qt 5 property-assignment syntax (`onSignalName: { ... }`). Both syntaxes are sometimes seen, but the function form is the documented modern form and avoids warnings.

### C++-side signals and slots

```cpp
class Sender : public QObject {
    Q_OBJECT
public slots:
    void sendValue(int value) { emit valueSent(value); }
signals:
    void valueSent(int value);
};
```

Connect once in C++:

```cpp
QObject::connect(&sender, &Sender::valueSent,
                 &receiver, &Receiver::receiveValue);
```

Then any call to `sender.sendValue(42)` invokes `receiver.receiveValue(42)`. The signal is a **notification**, not a function call: the sender does not know (or care) who is listening.

### Signal/slot rules to remember

- Signals are declared under `signals:` and have **no return type**.
- Emit with `emit signalName(...)` (the macro is optional but conventional; it expands to nothing).
- A signal can connect to **slots, invokable methods, functors/lambdas**, or another signal.
- Connections are type-checked at compile time when using the pointer-to-member syntax (`&Sender::valueSent`), unlike the old `SIGNAL()` / `SLOT()` macros.
- A connection lives as long as both objects exist; use the `QObject::connect` return value (`QMetaObject::Connection`) if you need to `disconnect()` explicitly.
- **Queued connections** matter across threads. Signals emitted from a worker thread to a QML/GUI object are delivered on the GUI thread automatically when the receiver lives on the GUI thread (see later Threads chapter).
- Avoid emitting signals with raw pointers to objects that may be destroyed before delivery; use QObject parents or value types.

---

## 5. Properties and bindings across the boundary

Signals report events; **properties** report state. A C++ property exposed with `Q_PROPERTY` becomes a real QML property:

```cpp
Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)
```

| Clause | Meaning |
|---|---|
| `int value` | Type and QML name |
| `READ value` | Getter used when QML reads `counter.value` |
| `WRITE setValue` | Setter called when QML assigns `counter.value = 10` |
| `NOTIFY valueChanged` | Signal QML listens to so **bindings re-evaluate** |
| `FINAL` | Prevents derived classes overriding the property (Qt 6 recommendation) |

The implementation pattern:

```cpp
int Counter::value() const { return m_value; }

void Counter::setValue(int value) {
    if (m_value == value)
        return;                 // guard: no signal when unchanged
    m_value = value;
    emit valueChanged(m_value); // notify QML
}
```

QML then treats it exactly like a built-in property:

```qml
Text { text: "Value: " + counter.value }   // re-evaluates on valueChanged()
Button { onClicked: counter.value = 42 }    // calls setValue(42)
```

### Why `NOTIFY` is not optional

Without `NOTIFY`, QML can still read and write the property, but **bindings will not update** when C++ changes it. The UI silently drifts out of date. Always declare a `NOTIFY` signal for every property that can change at runtime; emit it only when the value actually changes.

### Computed read-only properties

```cpp
Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)
```

No `WRITE` means QML can read `counter.doubled` but cannot assign to it. Since it is derived from `value`, it reuses `valueChanged` as its notify signal — no extra storage and no extra sync code.

### Two-way bindings in QML

A QML `Binding` (or property binding) and a control with internal writes need care: if the user drags a `Slider`, the control itself changes its `value`; assigning to it in `onMoved` breaks or fights the binding. Topic 03 solves this cleanly with the `Binding` element plus `onMoved: counter.value = Math.round(value)`.

### Read-only vs writable vs constant

| C++ declaration | QML can read? | QML can write? | Typical use |
|---|---|---|---|
| `Q_PROPERTY(T x READ x WRITE setX NOTIFY xChanged)` | ✅ | ✅ | Two-way editable state |
| `Q_PROPERTY(T x READ x NOTIFY xChanged)` | ✅ | ❌ | Computed / backend-owned read-only value |
| `Q_PROPERTY(T x READ x CONSTANT)` | ✅ | ❌ | Never changes after construction |
| `Q_PROPERTY(T x READ x WRITE setX)` (no NOTIFY) | ✅ | ✅ | Avoid for dynamic values — bindings won’t update |

---

## 6. Calling C++ from QML: `Q_INVOKABLE` and slots

Two declarations make a C++ method callable from QML:

```cpp
class Backend : public QObject {
    Q_OBJECT
public:
    Q_INVOKABLE QString greet(const QString &name) const; // normal method exposed
    Q_INVOKABLE int add(int a, int b) const;

public slots:
    void sayHello();                                       // slot: callable from QML too
};
```

| Form | Callable from QML? | Can be connected to a signal? | Notes |
|---|---|---|---|
| `Q_INVOKABLE void doWork();` | ✅ | ✅ (as a functor/method pointer) | Explicit, works on any public method |
| `public slots: void doWork();` | ✅ | ✅ | Traditional Qt style, also callable from QML |
| plain `public: void doWork();` | ❌ | ✅ with pointer-to-member `connect` | Not in the meta-object method table until marked |

### What happens when QML calls a C++ method

```text
QML: backend.greet("Sara")
  → QML engine looks up "greet" on the exposed object's meta-object
  → converts JS string "Sara" to QString
  → invokes Backend::greet(QString)
  → converts returned QString back to a JS string
```

If the method returns `void`, QML gets `undefined` — fine. If an argument type cannot be converted, QML logs a `TypeError` and the call fails.

### Method-call checklist

- Mark methods with `Q_INVOKABLE` (or put them in `public slots:`).
- Pass and return **metatype-compatible** values (`QString`, numbers, `bool`, `QVariantList`, `QVariantMap`, `QObject *`, registered types).
- Keep methods small and validate arguments — QML is a dynamic caller and can pass anything.
- Use `const` on getters/read-only methods.
- Remember: QML calls are **synchronous** on the GUI thread. Long-running work belongs in a worker thread, not in an invokable method (later Threads chapter).

---

## 7. How the examples are built

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
13.QML_CPP_Communication/
├── 01.Signals_and_Slots/example/
│   ├── CMakeLists.txt
│   ├── main.cpp
│   ├── Sender.h / Sender.cpp
│   ├── Receiver.h / Receiver.cpp
│   └── Main.qml
├── 02.Context_Property_and_Invokable/example/
│   ├── CMakeLists.txt
│   ├── main.cpp
│   ├── Backend.h / Backend.cpp
│   └── Main.qml
├── 03.Q_PROPERTY_and_Bindings/example/
│   ├── CMakeLists.txt
│   ├── main.cpp
│   ├── Counter.h / Counter.cpp
│   └── Main.qml
├── 04.QML_Types_and_Singletons/example/
│   ├── CMakeLists.txt
│   ├── main.cpp
│   ├── Counter.h / Counter.cpp
│   ├── AppState.h / AppState.cpp
│   ├── Main.qml
│   └── SingletonReader.qml
└── 05.Task_Manager_App/example/
    ├── CMakeLists.txt
    ├── main.cpp
    ├── TaskManager.h / TaskManager.cpp
    └── Main.qml
```

| Topic | C++ bridge used | QML file(s) | What the user can do |
|---|---|---|---|
| 01 | `setContextProperty` for `sender` and `receiver`; `QObject::connect` between C++ signal and slot | `Main.qml` | Trigger QML built-in/custom signals; send values through C++ `Sender` → `Receiver` → QML `Connections` |
| 02 | `setContextProperty("backend", &backend)`; `Q_INVOKABLE`, `public slots`, `signals` | `Main.qml` | Call `backend.greet()`, `backend.add()`, `backend.sayHello()`, `backend.notify()`; see `messageLogged` arrive |
| 03 | `setContextProperty("counter", &counter)`; `Q_PROPERTY` with `READ`/`WRITE`/`NOTIFY` | `Main.qml` | Drag slider or click buttons; every bound label, progress bar and `Connections` event updates automatically |
| 04 | `QML_ELEMENT` (`Counter`) and `QML_SINGLETON` (`AppState`) via `qt_add_qml_module` | `Main.qml`, `SingletonReader.qml` | Create two independent `Counter {}` instances; share one `AppState` singleton across two QML files |
| 05 | `QML_ELEMENT` `TaskManager`; `Q_PROPERTY`, `Q_INVOKABLE`, signals, `QVariantList` model | `Main.qml` | Add, complete, remove, clear tasks; watch counters, progress bar, `ListView` and status events update from C++ state |

### Shared conventions across the five examples

- **Dark card UI** (`#12141c` window, `#171a24` / `#1c1f2b` cards, `#2f3547` borders, `#7aa2f7` accent) consistent with chapter 12.
- **Fully commented sources** — every C++ header/source, `main.cpp`, `CMakeLists.txt` and `Main.qml` explains *why*, not just *what*.
- **No external assets or dependencies** — each example is self-contained and builds with `Qt6::Quick`, `Qt6::QuickControls2` and `Qt6::QuickLayouts`.
- **Built and run with Qt 6.10.2** — all five configure, compile and launch cleanly under CMake/Ninja.

### CMake patterns used in the chapter

```cmake
find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)
qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appExampleExample main.cpp)

qt_add_qml_module(appExampleExample
    URI ExampleExample
    VERSION 1.0
    QML_FILES
        Main.qml
    SOURCES
        SomeClass.h
        SomeClass.cpp
)
```

- `QML_FILES` registers every QML file (including `SingletonReader.qml` in topic 04).
- `SOURCES` compiles the C++ classes and lets `moc` see `Q_OBJECT` headers.
- The `URI` is the import name in QML and the first argument to `engine.loadFromModule(...)` in `main.cpp`.
- With `QML_ELEMENT` / `QML_SINGLETON`, no manual `qmlRegisterType()` call is needed.

---

## 8. How to run the examples

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 13.QML_CPP_Communication/01.Signals_and_Slots/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appSignalsAndSlotsExample
```

Replace `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable, target and QML module URI per folder:

| Folder | Executable / target | QML module URI |
|---|---|---|
| `01.Signals_and_Slots` | `appSignalsAndSlotsExample` | `SignalsAndSlotsExample` |
| `02.Context_Property_and_Invokable` | `appContextPropertyInvokableExample` | `ContextPropertyInvokableExample` |
| `03.Q_PROPERTY_and_Bindings` | `appQPropertyBindingsExample` | `QPropertyBindingsExample` |
| `04.QML_Types_and_Singletons` | `appQmlTypesSingletonsExample` | `QmlTypesExample` |
| `05.Task_Manager_App` | `appTaskManagerExample` | `TaskManagerExample` |

### Option C — Qt's `qml` runtime (no build)

Because every example in this chapter has a **C++ backend**, `qml Main.qml` alone cannot run them: the QML would have no `backend`, `counter` or `TaskManager` object. Build the example with CMake (or open it in Qt Creator) so the C++ classes and QML module are compiled into the executable.

The only source-tree previews that work with `qml` are pure-QML fragments; treat `qml Main.qml` for this chapter as a syntax/preview aid only (and expect missing-type/context-property warnings).

### Optional: static QML checks (`qmllint`)

Each example exposes an `all_qmllint` target through `qt_add_qml_module`:

```bash
cmake --build build --target all_qmllint
```

Topics 04 and 05 (`QML_ELEMENT` / `QML_SINGLETON` types in an imported module) are checked with full type information and lint cleanly. Topics 01–03 expose C++ objects through `setContextProperty` at runtime, so `qmllint` cannot know `sender`, `receiver`, `backend` or `counter` statically and reports **`Unqualified access [unqualified]`** warnings for them. That is the expected cost of context properties described in §3 and repeated in topic 02's pitfalls.

### What to observe in the terminal

Each backend prints `qInfo()` lines. Run the executable from a terminal to see the round trip:

```text
[Backend] greet() → "Hello, Sara! Called from C++ via Q_INVOKABLE."
[Backend] sayHello() slot called
[Backend] notify() → Notification sent from QML at ...
[Counter] value → 1
[TaskManager] addTask() → "Write chapter notes"
```

---

## 9. Common mistakes across all topics

- ❌ **Forgetting `Q_OBJECT` or listing only the `.cpp` in `SOURCES`.** Without `Q_OBJECT` (and moc processing the header), `Q_INVOKABLE`, `Q_PROPERTY` and signals do not work. List both `.h` and `.cpp` in `qt_add_qml_module(SOURCES ...)`.
- ❌ **Omitting `NOTIFY` on a `Q_PROPERTY`.** QML reads/writes still compile at runtime, but bindings never refresh when C++ changes the property (topic 03).
- ❌ **Emitting `NOTIFY` on every assignment without a value check.** Causes needless binding churn and potential binding loops. Guard with `if (m_value == value) return;` (topic 03).
- ❌ **Expecting `Q_PROPERTY` write from C++ to call the QML binding as a setter.** C++ should mutate storage and emit the signal; QML bindings are one-way from expression to property unless using `Binding`/two-way patterns (topic 03).
- ❌ **Exposing a stack object as a context property without ensuring it outlives the engine.** Declare the C++ object *before* `QQmlApplicationEngine` in `main.cpp`, so it outlives the engine (topics 02–03).
- ❌ **Using `setContextProperty` with a name that collides with a QML type or changes between files.** Context properties are strings and globally visible; keep names unique, or prefer `QML_ELEMENT`/`QML_SINGLETON` (topics 02, 04).
- ❌ **Calling `setContextProperty` after `loadFromModule()`.** The QML root object is created before the new property exists; bindings that referenced it are broken or undefined. Set properties before loading.
- ❌ **Calling a plain public C++ method from QML.** Without `Q_INVOKABLE` or a `public slots:` declaration, QML sees no such method (`TypeError: ... is not a function`) (topic 02).
- ❌ **Using a `QML_ELEMENT` class from another module without importing that module.** QML types are scoped to their URI. Add `import MyModule` in every QML file that uses `Counter` / `AppState` (topic 04).
- ❌ **Declaring a `QML_SINGLETON` with no default constructor / factory.** The engine must be able to create the single instance; provide a default constructor (`explicit AppState(QObject *parent = nullptr)`), or a static `create()` if construction needs arguments (topic 04).
- ❌ **Assuming a `QML_SINGLETON` is an ordinary `AppState { }` QML object.** It is created by the engine on demand and accessed by the type name (`AppState.counter`), not instantiated in QML (topic 04).
- ❌ **Returning `QObject *` or pointers to temporaries without ownership.** QML may use them after the call; parent the returned object or use value types `QVariantList`/`QVariantMap` when data is short-lived (topic 05).
- ❌ **Forgetting the `function` keyword in `Connections` handlers in Qt 6.** Use `function onSignalName(args) { ... }`; the old assignment syntax is deprecated (topic 01).
- ❌ **Doing heavy work inside `Q_INVOKABLE` methods or signal handlers.** They run on the GUI thread and freeze the UI; move long tasks to a worker thread (later Threads chapter).
- ❌ **Using `QString::arg` on untrusted input or raw SQL from QML-facing methods.** Validate and parameterize any backend operation reachable from the UI.

---

## 10. Key takeaways

- **Signals report events, properties report state, methods perform commands.** Choose the right bridge feature for each need: `signal` for notifications, `Q_PROPERTY` for reactive values, `Q_INVOKABLE`/slots for actions.
- **`Q_OBJECT` + moc powers everything.** Every exposed C++ class is a `QObject` with its header processed by moc; CMake `SOURCES` lists both `.h` and `.cpp`.
- **Context properties are quick but global and stringly typed.** `setContextProperty()` before loading QML, object declared before the engine; good for demos and a few services.
- **`Q_PROPERTY` with `NOTIFY` makes C++ state reactive.** Guard setters with equality checks and always emit the notify signal on real changes.
- **`Q_INVOKABLE` and `public slots` make methods callable from QML.** Arguments/return values convert automatically for basic Qt types; plain public methods are invisible to QML.
- **`QML_ELEMENT` and `QML_SINGLETON` are the modern Qt 6 way.** Declare them in the header, register through `qt_add_qml_module`, and import the module URI in QML — no manual registration code.
- **`Connections` observes signals by target object; Qt 6 uses `function onX(...)` handlers.** In C++, `QObject::connect` with pointer-to-member syntax is compile-time checked.
- **The Task Manager app ties it all together** — a C++ `TaskManager` drives a QML `ListView`, counters, progress bar and status events without a single manual UI refresh.

---

## 11. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — reference folders `08.Signals_Slots` and `16.Cpp_QML_Communication/Qml_Cpp_Comm`.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8).
- Qt documentation:
  - [Signals & Slots](https://doc.qt.io/qt-6/signalsandslots.html)
  - [The Meta-Object System](https://doc.qt.io/qt-6/metaobjects.html)
  - [Exposing Attributes of C++ Types to QML](https://doc.qt.io/qt-6/qtqml-cppintegration-exposecppattributes.html)
  - [Overview — QML and C++ Integration](https://doc.qt.io/qt-6/qtqml-cppintegration-overview.html)
  - [Interacting with QML Objects from C++](https://doc.qt.io/qt-6/qtqml-cppintegration-interactqmlfromcpp.html)
  - [Defining QML Types from C++](https://doc.qt.io/qt-6/qtqml-cppintegration-definetypes.html)
  - [QQmlContext](https://doc.qt.io/qt-6/qqmlcontext.html) · [Q_PROPERTY](https://doc.qt.io/qt-6/properties.html) · [Q_INVOKABLE](https://doc.qt.io/qt-6/qobject.html#Q_INVOKABLE)
- Related chapters: [02 — Frontend and Backend](../02.Frontend_Backend/README.md) · [03 — New Project](../03.New_Project/README.md) · [12 — QML Code Organization](../12.QML_Code_Organization/README.md) ·
