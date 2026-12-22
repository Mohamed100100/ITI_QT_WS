# 04 — QML Types and Singletons

> **Goal:** register C++ `QObject` classes as proper QML types with `QML_ELEMENT` (instantiable from QML) and `QML_SINGLETON` (one engine-owned global instance), wire them through `qt_add_qml_module()`, and import the QML module by URI — no manual `setContextProperty()` or `qmlRegisterType()` calls.

**The one-sentence version:**

> Mark a C++ class with `QML_ELEMENT` to let QML create instances like `Counter { }`, add `QML_SINGLETON` to expose one shared object as `AppState.counter`, and list the file in `qt_add_qml_module(SOURCES ...)` so Qt generates the registration code automatically.

This topic is part of [chapter 13 — QML and C++ Communication](../README.md).

---

## Table of contents

1. [What it is](#1-what-it-is)
2. [Key properties and API](#2-key-properties-and-api)
3. [Signals, methods and handlers](#3-signals-methods-and-handlers)
4. [How the example is built](#4-how-the-example-is-built)
5. [Example in this folder](#5-example-in-this-folder)
6. [Line by line](#6-line-by-line)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)
9. [Quick Q&A](#9-quick-qa)

---

## 1. What it is

Topics 02 and 03 injected a **single object instance** with `setContextProperty`. That is convenient, but QML cannot create new instances, the name is a runtime string, and the object is visible everywhere (or not) by accident.

Modern Qt 6 registers the **C++ class** as a QML type instead:

```cpp
// Counter.h
#include <QObject>
#include <QtQml/qqml.h>

class Counter : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)
    ...
};
```

```cmake
# CMakeLists.txt
qt_add_qml_module(appQmlTypesSingletonsExample
    URI QmlTypesExample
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

```qml
// Main.qml
import QmlTypesExample

Counter { id: left }       // QML creates a C++ object (QML_ELEMENT)
Counter { id: right }      // a second, independent C++ object
Text { text: AppState.counter }   // engine-owned global singleton (QML_SINGLETON)
```

`qt_add_qml_module()` scans the listed `SOURCES`, sees `QML_ELEMENT` / `QML_SINGLETON` in the headers (they expand to annotations in the class metadata), and generates the registration code. QML files access the types by importing the module’s **URI**.

### `QML_ELEMENT` — instantiable type

| Property | Behavior |
|---|---|
| QML syntax | `Counter { value: 5 }`, `Counter { id: c }` |
| Instance ownership | QML creates the instance and owns it (parented into the QML object tree) |
| Each declaration | Fresh instance with its own state |
| C++ constructor | Default/`QObject *parent = nullptr` constructor is used unless you pass properties in QML |
| Best for | Reusable widgets/backends that QML should instantiate |

### `QML_SINGLETON` — one global instance

| Property | Behavior |
|---|---|
| QML syntax | `AppState.counter`, `AppState.increment()` — **not** `AppState { }` |
| Instance count | Exactly one per QML engine (created on first access or eagerly by the engine) |
| Instance ownership | Owned by the QML engine |
| Visibility | Every QML file that imports the module (and files in the same module) sees the same instance |
| C++ constructor | Must be default-constructible (`QObject *parent = nullptr`) **or** provide a static `create()` factory |
| Best for | App-wide state: settings, session, theme, shared counters/caches |

### `QML_ELEMENT` vs `setContextProperty`

| Aspect | `setContextProperty` (topics 02–03) | `QML_ELEMENT` (this topic) |
|---|---|---|
| Object created by | C++ (`Backend backend;` in `main.cpp`) | QML (`Counter { }`) |
| QML access name | String passed to `setContextProperty` | Class name, available after `import <URI>` |
| Scope | Whole engine root context | The importing QML file’s namespace |
| Multiple instances | Only the one C++ object | As many as QML declares |
| Tooling / `qmllint` | Context property not known statically (may warn as unqualified) | Known type, checked in the module |
| Lifetime | You must ensure it outlives the engine | Engine/QML tree handles it |
| Setup | A line in `main.cpp` | A macro in the header + CMake `SOURCES` list |

### `QML_ELEMENT` vs `qmlRegisterType`

Before Qt 6 macros, registration was imperative in `main.cpp`:

```cpp
// Legacy (Qt 5 / early Qt 6) — still works, not used in this chapter's examples
qmlRegisterType<Counter>("QmlTypesExample", 1, 0, "Counter");
qmlRegisterSingletonType<AppState>("QmlTypesExample", 1, 0, "AppState",
    [](QQmlEngine *, QJSEngine *) -> QObject * { return new AppState; });
```

| Aspect | `qmlRegisterType` / `qmlRegisterSingletonType` | `QML_ELEMENT` / `QML_SINGLETON` |
|---|---|---|
| Where declared | `main.cpp` (imperative call) | C++ class header (declarative) |
| Module registration | Manual string URI + version | `qt_add_qml_module(URI ...)` |
| Versioning | Explicit major/minor in every call | Module `VERSION` in CMake |
| Tooling integration | Limited | QML import scanner, qmlcachegen, qmllint, qmltc understand it |
| Risk | Easy to forget a line, module strings drift | Annotation sits next to the class |

Both approaches work in Qt 6; the macro approach is what Qt’s own documentation and CMake helpers recommend for new code.

---

## 2. Key properties and API

### C++ registration macros

| Macro | Header | Effect |
|---|---|---|
| `QML_ELEMENT` | `<QtQml/qqml.h>` | Registers the class as an instantiable type in the current QML module |
| `QML_SINGLETON` | `<QtQml/qqml.h>` | Makes the registered type a singleton (usually combined with `QML_ELEMENT`) |
| `QML_NAMED_ELEMENT(Name)` | `<QtQml/qqml.h>` | Register under a custom QML name (not needed here) |
| `QML_UNCREATABLE(...)` | `<QtQml/qqml.h>` | Expose a type as a namespace of enums/functions only |
| `Q_OBJECT` | `<QObject>` | Required for meta-object features/properties/signals |

### Example classes

| Class | Registration | Public API | QML use |
|---|---|---|---|
| `Counter` | `QML_ELEMENT` | `Q_PROPERTY(int value READ/WRITE/NOTIFY FINAL)`, `Q_INVOKABLE void increment()` | `Counter { id: leftCounter }`; two independent instances |
| `AppState` | `QML_ELEMENT` + `QML_SINGLETON` | `Q_PROPERTY(int counter ... FINAL)`, `Q_PROPERTY(QString lastAction ... FINAL)`, `Q_INVOKABLE void increment()`, `Q_INVOKABLE void reset()` | `AppState.counter`, `AppState.increment()`, `AppState.reset()` |

### QML module wiring

| Piece | Value in the example | Purpose |
|---|---|---|
| `qt_add_qml_module` `URI` | `QmlTypesExample` | Import name in QML; first arg to `engine.loadFromModule("QmlTypesExample", "Main")` |
| `QML_FILES` | `Main.qml`, `SingletonReader.qml` | QML sources compiled into the module |
| `SOURCES` | `Counter.h/.cpp`, `AppState.h/.cpp` | C++ classes compiled into the executable and scanned for QML macros |
| QML `import` | `import QmlTypesExample` | Makes `Counter` and `AppState` visible in the file |
| `engine.loadFromModule(...)` | `loadFromModule("QmlTypesExample", "Main")` | Loads the root QML file from the module |

The generated module registration is created at build time by Qt’s `qmltyperegistrar`; no hand-written `qmlRegisterType` calls are needed.

### `AppState` singleton API

```cpp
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
};
```

---

## 3. Signals, methods and handlers

### How `QML_ELEMENT` instances behave in QML

```qml
Counter { id: leftCounter }   // C++ Counter #1, owned by QML
Counter { id: rightCounter }  // C++ Counter #2, owned by QML

Button { text: "leftCounter.increment()"; onClicked: leftCounter.increment() }
Button { text: "rightCounter.increment()"; onClicked: rightCounter.increment() }
```

- Each declaration creates a separate `Counter` C++ object.
- `leftCounter.value` and `rightCounter.value` are independent properties, each with its own `valueChanged` NOTIFY signal.
- `Component.onCompleted` in the instance would run after construction, exactly like a QML component.
- Destroying the QML item destroys the C++ object (it is a child of the QML parent context).

### How `QML_SINGLETON` behaves across files

```qml
// Main.qml
import QmlTypesExample

Label { text: "counter = " + AppState.counter }
Button { text: "increment"; onClicked: AppState.increment() }

SingletonReader { }       // another QML file reading AppState
```

```qml
// SingletonReader.qml
import QmlTypesExample

Label { text: "AppState.counter = " + AppState.counter }
```

When `AppState.increment()` emits `counterChanged()`, **both** labels re-evaluate — they are bound to the same singleton in the same engine.

```text
QML engine
└── QmlTypesExample module
    ├── type Counter     → QML creates instances: leftCounter, rightCounter
    └── singleton AppState → one C++ object behind the type name in every file
                              ├── Main.qml binding "counter = " + AppState.counter
                              └── SingletonReader.qml binding "AppState.counter = " + AppState.counter
```

### Lifetime rules for singletons

- The singleton is created by the QML engine; do not also create a local `AppState` in `main.cpp` — you would have two unrelated instances.
- Because it is engine-owned, it is destroyed when the engine is destroyed. Do not store references to it in objects that outlive the engine.
- If the singleton needs constructor arguments, implement:

  ```cpp
  static AppState *create(QQmlEngine *, QJSEngine *) { return new AppState(/* args */); }
  ```

  (Declared in the class; Qt calls it instead of the default constructor.) The simple examples here only need the default constructor.

### Module-scoped types vs context properties in the same app

Do not mix the two casually. If `Counter` is a `QML_ELEMENT`, use `Counter { }` from QML. If another object is still a context property, keep its name distinct and remember its lifetime rules from topic 02. In a larger app, prefer registered types throughout.

---

## 4. How the example is built

```text
04.QML_Types_and_Singletons/
├── README.md
└── example/
    ├── CMakeLists.txt     # URI QmlTypesExample; QML_FILES Main.qml, SingletonReader.qml; SOURCES Counter.h/.cpp, AppState.h/.cpp
    ├── main.cpp           # only loads the module — no setContextProperty, no qmlRegisterType
    ├── Counter.h          # QML_ELEMENT; Q_PROPERTY value; Q_INVOKABLE increment()
    ├── Counter.cpp        # setter + emit valueChanged; increment()
    ├── AppState.h         # QML_ELEMENT + QML_SINGLETON; counter + lastAction properties; invokables
    ├── AppState.cpp       # singleton implementation + qInfo() logs
    ├── Main.qml           # two Counter instances + singleton bindings/buttons + SingletonReader
    └── SingletonReader.qml# separate QML file reading the same AppState singleton
```

### Window layout

| Card | Demonstrates | Interaction |
|---|---|---|
| **1 · `QML_ELEMENT`** | Two `Counter {}` instances created in QML from the C++ class | Press `leftCounter.increment()` and `rightCounter.increment()` independently; the two values diverge, proving they are separate C++ objects |
| **2 · `QML_SINGLETON`** | `AppState.counter` / `AppState.lastAction` read in `Main.qml` and in `SingletonReader.qml` | Press `AppState.increment()` or `AppState.reset()`; both boxes update together from the one engine-owned instance |

### `main.cpp` after switching to `QML_ELEMENT`

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed,
                     &app, []() { QCoreApplication::exit(-1); },
                     Qt::QueuedConnection);
    engine.loadFromModule("QmlTypesExample", "Main");
    return app.exec();
}
```

No backend object lives in `main.cpp`; QML creates the `Counter` instances and the engine creates the `AppState` singleton. That is the key architectural difference from topics 02–03.

---

## 5. Example in this folder

| File | Role |
|---|---|
| [`example/CMakeLists.txt`](example/CMakeLists.txt) | Registers the QML module `QmlTypesExample`, compiles `Counter` and `AppState` with their macros |
| [`example/main.cpp`](example/main.cpp) | Loads the module; includes a comment comparing with legacy `qmlRegisterType` |
| [`example/Counter.h`](example/Counter.h) | `QML_ELEMENT` class with `Q_PROPERTY` + `Q_INVOKABLE` |
| [`example/Counter.cpp`](example/Counter.cpp) | Guarded setter, `valueChanged` emission, `increment()` |
| [`example/AppState.h`](example/AppState.h) | `QML_ELEMENT` + `QML_SINGLETON` class with two properties and invokables |
| [`example/AppState.cpp`](example/AppState.cpp) | Singleton implementation, logs each change |
| [`example/Main.qml`](example/Main.qml) | Imports `QmlTypesExample`, creates two `Counter` instances, drives/reads `AppState` |
| [`example/SingletonReader.qml`](example/SingletonReader.qml) | Second QML component reading the same singleton without properties |

### Build and run

```bash
cd 13.QML_CPP_Communication/04.QML_Types_and_Singletons/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appQmlTypesSingletonsExample
```

Run from a terminal to see `[Counter] value → ...` and `[AppState] counter → ...` logs.

---

## 6. Line by line

| Line / construct | What it does |
|---|---|
| `#include <QtQml/qqml.h>` | Provides `QML_ELEMENT` and `QML_SINGLETON` macros |
| `Q_OBJECT` | Enables the meta-object system (required for properties/signals/slots and registration) |
| `QML_ELEMENT` (in `Counter`) | Registers `Counter` as an instantiable type in the current QML module |
| `QML_ELEMENT` + `QML_SINGLETON` (in `AppState`) | Registers `AppState` as a singleton type accessible by type name |
| `Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)` | Reactive property exposed to QML, same rules as topic 03 |
| `Q_INVOKABLE void increment();` | Method callable from QML (`leftCounter.increment()`) |
| `explicit AppState(QObject *parent = nullptr);` | Default-constructible singleton (engine can create it) |
| `qt_add_qml_module(app... URI QmlTypesExample ...)` | Declares the QML module URI; build tools generate type registration |
| `SOURCES Counter.h Counter.cpp AppState.h AppState.cpp` | Adds C++ sources to the module so the macros are found and moc runs |
| `import QmlTypesExample` in `Main.qml` / `SingletonReader.qml` | Brings the module’s types into scope for that QML file |
| `Counter { id: leftCounter }` | Creates a C++ `Counter` instance owned by QML |
| `Counter { id: rightCounter }` | Creates a second independent C++ `Counter` instance |
| `leftCounter.increment()` | Calls the C++ `Q_INVOKABLE` method on that instance |
| `AppState.counter` | Reads the singleton’s property through the type name (no instance declaration) |
| `AppState.increment()` | Calls the singleton’s C++ invokable |
| `SingletonReader { ... }` in `Main.qml` | Instantiates a second QML component; it imports the module and reads the same singleton |
| `engine.loadFromModule("QmlTypesExample", "Main")` | Loads `Main.qml` from the module registered by `qt_add_qml_module` |
| Commented `qmlRegisterType(...)` / `qmlRegisterSingletonType(...)` in `main.cpp` | Shows the legacy imperative registration for comparison |

---

## 7. Common mistakes

- ❌ **Forgetting to list the C++ file/header in `qt_add_qml_module(SOURCES ...)`.** The macro is present in the header but the type never gets registered (`Counter is not a type` in QML). Add both `.h` and `.cpp`.
- ❌ **Forgetting `Q_OBJECT`.** `QML_ELEMENT`/`QML_SINGLETON` rely on meta-object data; without `Q_OBJECT` the class is not a QObject-registered type.
- ❌ **Forgetting to `import <URI>` in a QML file.** Types from a QML module are not global; each QML file must import the module URI (or be in a directory that resolves it).
- ❌ **URI mismatch.** `qt_add_qml_module(URI X)` and `engine.loadFromModule("X", "Main")` and `import X` in QML must all match exactly, including case.
- ❌ **Declaring `QML_SINGLETON` without `QML_ELEMENT`.** `QML_SINGLETON` modifies registration; you normally need both macros so the type is registered and marked singleton.
- ❌ **Trying to instantiate a singleton: `AppState { }`.** QML reports `AppState is not a type` or “singleton cannot be instantiated”. Use `AppState.property` / `AppState.method()`.
- ❌ **No default constructor on a `QML_SINGLETON` and no `create()` factory.** The engine cannot create the single instance; QML reports an error. Add `explicit AppState(QObject *parent = nullptr)` or a static `create(QQmlEngine *, QJSEngine *)`.
- ❌ **Creating a local `AppState` in `main.cpp` and also accessing `AppState` in QML.** That creates two separate instances; QML uses the engine’s singleton, not your local object. Let the engine own it.
- ❌ **Using a singleton for per-screen/per-object state.** If each screen needs its own counter, use a `QML_ELEMENT` instance (`Counter { }`), not a singleton.
- ❌ **Using a context property with the same name as the registered type or a QML id.** Shadowing causes confusing lookups; pick distinct names.
- ❌ **Declaring a `Q_PROPERTY` with `NOTIFY` but not emitting the signal in the setter.** QML bindings won’t refresh (same rule as topic 03).
- ❌ **Assuming `qmlRegisterType` and `QML_ELEMENT` both being present is harmless.** Registering the same type twice can cause duplicate/ambiguous registration; use one approach per type.
- ❌ **Using `QML_ELEMENT` from a different module without exporting it.** QML modules must be imported; modules not linked into the build won’t be available at runtime.

---

## 8. Exercise

1. Add a second `QML_ELEMENT` type `LabeledCounter` that has a `Q_PROPERTY(QString label ...)` and a `Counter` child (or its own value); use it in `Main.qml`.
2. Add a `Q_PROPERTY(int max READ max WRITE setMax NOTIFY maxChanged FINAL)` to `Counter` and clamp `increment()` at the maximum.
3. Add a `QML_SINGLETON` `Settings` class with a `bool darkMode` property; bind the window background color to `Settings.darkMode`.
4. Remove `QML_ELEMENT` from `Counter` while keeping its `Q_PROPERTY` declarations and try to use it in QML; observe the error, then add it back.
5. Add `QML_NAMED_ELEMENT(MyCounter)` to a copy of `Counter` and update QML to `MyCounter { }`; note the difference between C++ class name and QML type name.
6. **Stretch:** give `AppState` a `Q_PROPERTY(QVariantList history ...)` that records every counter value, and show it in a `ListView`. Which singleton lifetime rules still apply?

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between `QML_ELEMENT` and `QML_SINGLETON`?** | `QML_ELEMENT` makes a type instantiable in QML (`Counter { }`); `QML_SINGLETON` makes it a single engine-owned instance accessed by type name (`AppState.counter`). `QML_SINGLETON` is normally combined with `QML_ELEMENT`. |
| **How many `AppState` instances exist?** | Exactly one per `QQmlEngine`, created on demand (or at engine startup depending on usage), shared by every QML file importing the module in that engine. |
| **Why can’t I write `AppState { }`?** | Singletons are not instantiable from QML; they are accessed through their type name. QML reports a “singleton” error. |
| **What is the QML module URI?** | The `URI` argument of `qt_add_qml_module()`. QML files `import` it; `engine.loadFromModule()` takes it as the first argument. |
| **Do I still need `setContextProperty`?** | No. `QML_ELEMENT` types and `QML_SINGLETON` are created/owned by QML/engine. Use context properties only for injecting external objects that don’t belong in a module. |
| **Is `qmlRegisterType` obsolete?** | No — it still works and is useful for dynamic/plugin scenarios — but `QML_ELEMENT` is the modern, tool-friendly way in Qt 6 applications. |
| **How does `moc`/registration actually happen?** | `moc` processes `Q_OBJECT`; the QML type registrar sees `QML_ELEMENT` annotations in the generated metadata and emits registration code into the module. |
| **Can I pass constructor arguments to a singleton?** | Yes, via a static `create(QQmlEngine *, QJSEngine *)` factory declared in the class. Otherwise use a default constructor and set properties afterward. |
| **Can a QML_ELEMENT type be used in a `ListView` delegate?** | Yes — instantiate it in the delegate like any QML type. |
| **Do singleton properties need `NOTIFY`?** | Yes, for bindings to update. It’s still a `Q_PROPERTY`, just registered as part of a singleton type. |

---

**Previous:** [03 — Q_PROPERTY and Bindings](../03.Q_PROPERTY_and_Bindings/README.md)  
**Next:** [05 — Task Manager App](../05.Task_Manager_App/README.md)
