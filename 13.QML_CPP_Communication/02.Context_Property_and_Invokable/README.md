# 02 — Context Property and Invokable

> **Goal:** expose an existing C++ `QObject` to QML with `QQmlContext::setContextProperty()`, call its methods from QML using `Q_INVOKABLE` and `public slots`, and receive a C++ signal in QML with `Connections`.

**The one-sentence version:**

> `engine.rootContext()->setContextProperty("backend", &backend)` publishes a C++ object under a QML name, after which QML can call any method marked `Q_INVOKABLE` or declared as a `public slot`, and react to signals the object emits.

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

Sometimes the C++ object already exists and is managed outside QML — an application controller, a database service, a hardware interface, a test double. You do not want QML to create it; you want QML to **call it**. The quickest bridge is a **context property**:

```cpp
// main.cpp
Backend backend;                      // lives in C++
QQmlApplicationEngine engine;
engine.rootContext()->setContextProperty("backend", &backend);
engine.loadFromModule("ContextPropertyInvokableExample", "Main");
```

```qml
// Main.qml — `backend` is now a global name in every QML file of this engine
Text { text: backend.greet("Sara") }
Button { onClicked: backend.sayHello() }
```

`setContextProperty(name, object)` adds an entry to the engine's **root `QQmlContext`**. That context is the parent of every QML file loaded by the engine, so the name is visible everywhere without an `import`. This is why context properties are popular in quick demos — and why they need discipline in larger apps (see §7).

```text
main.cpp                                   QML root context
────────                                   ────────────────
Backend backend;                   ┌──────────────────────────────┐
QQmlApplicationEngine engine;      │  "backend" → &backend        │
engine.rootContext()               │  "Qt"      → ...             │
    ->setContextProperty(          │  ...                         │
        "backend", &backend);      └──────────────┬───────────────┘
                                                  │ visible in every QML file
                                     Main.qml     ▼
                                     backend.greet("Sara")
                                     backend.add(2, 3)
                                     backend.notify("...")
                                     backend.sayHello()
```

### What QML can do with the exposed object

| QML code | C++ requirement | Result |
|---|---|---|
| `backend.greet("Sara")` | `Q_INVOKABLE QString greet(const QString &)` | Calls the method, returns the string |
| `backend.add(2, 3)` | `Q_INVOKABLE int add(int, int)` | Returns number `5` |
| `backend.notify("hi")` | `Q_INVOKABLE void notify(...)` | Runs C++ code, emits `messageLogged` |
| `backend.sayHello()` | `public slots: void sayHello()` | Slots are callable from QML too |
| `Connections { target: backend; function onMessageLogged(m) { ... } }` | `signals: void messageLogged(const QString &)` | Handler runs when C++ emits |

Methods/properties that are **not** marked `Q_INVOKABLE`/slot/`Q_PROPERTY` are invisible to QML even though they are `public` in C++.

### When to use context properties

| Good fit | Poor fit |
|---|---|
| A single app-wide service (settings, session, controller) | Creating many objects from QML |
| Quick prototypes and teaching examples | Large projects where global names collide |
| Injecting an existing object owned elsewhere | Objects whose lifetime is shorter than the engine |
| Test doubles / fake backends | Code that needs compile-time or `qmllint` visibility |

For larger apps, prefer `QML_ELEMENT` / `QML_SINGLETON` (topic 04) so the C++ type is registered in a named module and checked by tooling.

---

## 2. Key properties and API

### C++ side — exposing and marking methods

| Item | Where | Purpose |
|---|---|---|
| `#include <QQmlContext>` | `main.cpp` | Provides `QQmlContext` API |
| `QQmlApplicationEngine engine;` | `main.cpp` | Owns QML engine and root context |
| `engine.rootContext()->setContextProperty("backend", &backend);` | `main.cpp` | Injects object under QML name `backend`; **call before loading QML** |
| `Q_INVOKABLE` | `Backend.h` | Marks an ordinary method callable from QML |
| `public slots:` | `Backend.h` | Slots are callable from QML *and* connectable to signals |
| `signals:` | `Backend.h` | Signals observable from QML with `Connections` |
| `Q_OBJECT` | `Backend.h` | Enables meta-object features (signals, slots, invokables) |

### Example `Backend` API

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

### QML side — using the object

| QML construct | Meaning |
|---|---|
| `backend.greet(root.name)` | Direct JavaScript call into the C++ invokable; return value is usable in an expression |
| `backend.add(2, 3)` | Number arguments/return values are converted automatically |
| `backend.sayHello()` | Public slot called like a method |
| `backend.notify("...")` | Invokable that emits a signal; the call returns immediately |
| `Connections { target: backend; function onMessageLogged(message) { ... } }` | Listens to `messageLogged`; parameter types convert to JS |
| `Text { text: backend.greet("x") }` | Warning: an invokable call is **not** a reactive binding; it runs only when reevaluated (use `Q_PROPERTY` for reactive values — topic 03) |

### Context property vs `Q_PROPERTY`

`setContextProperty` itself does not make state reactive. If you expose a C++ object with properties, QML bindings react only to changes announced by those properties’ `NOTIFY` signals (topic 03). Calling an invokable inside a binding is a one-time evaluation unless QML knows which property changes should re-trigger it (it does not).

---

## 3. Signals, methods and handlers

### The complete QML → C++ → QML round trip in this example

```text
Click "Call backend.notify()"
        │
        ▼
QML: backend.notify("Notification sent...")        ← invokable call
        │
        ▼
C++: Backend::notify(message)
        ├── qInfo() << "[Backend] notify() →" ...
        └── emit messageLogged(message)
                    │
                    ▼
QML: Connections { target: backend
       function onMessageLogged(message) {
           root.logText = "C++ signal received: " + message
       }
     }
        │
        ▼
Label updates in the UI
```

### Q_INVOKABLE vs public slot

| Aspect | `Q_INVOKABLE` method | `public slots:` method |
|---|---|---|
| Callable from QML | ✅ | ✅ |
| Callable from C++ | ✅ | ✅ |
| Connectable to Qt signals | ✅ (as a normal member function pointer) | ✅ |
| Typical use | Functions that return a value / pure API (`greet`, `add`) | Command-style actions, especially ones that may also be connected to signals (`sayHello`) |
| Difference at runtime | None for QML calls | None for QML calls |

Choose whichever reads more clearly; many code bases use `Q_INVOKABLE` for QML-facing methods and `public slots` when a function is explicitly designed as a slot.

### Calling `sayHello()` and `notify()` — why both exist

- `notify(const QString &message)` takes **arguments** and demonstrates parameter conversion.
- `sayHello()` takes **no arguments** and is declared under `public slots:`, showing the slot path.
- `sayHello()` internally calls `notify(...)`, so the QML label also shows that the slot actually ran — one label can confirm both calls.

### Returning values vs emitting signals

- `greet()` and `add()` **return** values directly to the QML caller.
- `notify()` and `sayHello()` return nothing; they communicate asynchronously via `messageLogged` and `Connections`. In a real backend, signals are how you report results that happen later (network reply, timer, file I/O).

---

## 4. How the example is built

```text
02.Context_Property_and_Invokable/
├── README.md
└── example/
    ├── CMakeLists.txt   # Qt6::Quick, QuickControls2, QuickLayouts; QML_FILES Main.qml
    ├── main.cpp         # declares Backend before engine; setContextProperty("backend", &backend)
    ├── Backend.h        # Q_INVOKABLE greet/add/notify; slot sayHello; signal messageLogged
    ├── Backend.cpp      # implementations + qInfo() logs
    └── Main.qml         # 3 cards: invokable returns, slot/number, signal + Connections
```

### Window layout

| Card | Demonstrates | What happens when you interact |
|---|---|---|
| **1 · Q_INVOKABLE — arguments and return value** | `QString greet(const QString &name) const` | Type a name (or keep “Sara”), press **Call backend.greet()** or Enter; the label shows the returned string and the terminal logs the C++ call |
| **2 · Q_INVOKABLE number + public slot** | `int add(int, int)` and `void sayHello()` slot | **Call backend.add(2, 3)** shows `2 + 3 = 5`; **Call backend.sayHello() slot** logs and emits `messageLogged` |
| **3 · C++ signal → QML `Connections`** | `notify()` emits `messageLogged(const QString &)` | **Call backend.notify()** updates the blue status box through `Connections.onMessageLogged` |

### Object lifetime in `main.cpp`

```cpp
QGuiApplication app(argc, argv);
Backend backend;                 // (1) constructed first
QQmlApplicationEngine engine;    // (2) engine owns QML tree
engine.rootContext()->setContextProperty("backend", &backend);
...
return app.exec();               // (3) engine destroyed first, then backend
```

C++ local objects are destroyed in **reverse order of declaration**. Declaring `Backend` before the engine makes the engine (and QML objects holding a pointer to `backend`) shut down first, then `backend` is destroyed. If you reversed the order, QML could access a destroyed C++ object during teardown.

If `Backend` needs to outlive `main()` or be shared, heap-allocate it with `new Backend(&app)` (parented to the application) or use a member of an application object; don't let a raw pointer dangle.

---

## 5. Example in this folder

| File | Role |
|---|---|
| [`example/CMakeLists.txt`](example/CMakeLists.txt) | Build script — executable `appContextPropertyInvokableExample`, module URI `ContextPropertyInvokableExample` |
| [`example/main.cpp`](example/main.cpp) | Creates `Backend` before the engine, injects it with `setContextProperty`, loads `Main.qml` |
| [`example/Backend.h`](example/Backend.h) | Fully documented `Backend` QObject: 3 `Q_INVOKABLE` methods, 1 public slot, 1 signal |
| [`example/Backend.cpp`](example/Backend.cpp) | Implementations with `qInfo()` logging |
| [`example/Main.qml`](example/Main.qml) | Dark 3-card UI calling the C++ object and listening to its signal |

### Build and run

```bash
cd 13.QML_CPP_Communication/02.Context_Property_and_Invokable/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appContextPropertyInvokableExample
```

Watch the terminal for lines such as `[Backend] greet() → "Hello, Sara! ..."` while pressing the buttons.

---

## 6. Line by line

| Line / construct | What it does |
|---|---|
| `Backend backend;` (before `QQmlApplicationEngine engine;`) | Creates the C++ object and ensures it outlives the QML engine |
| `engine.rootContext()` | Returns the engine-wide `QQmlContext`; the root of the QML name lookup chain |
| `setContextProperty("backend", &backend)` | Registers the object under the QML identifier `backend` (must happen before `loadFromModule`) |
| `Q_INVOKABLE QString greet(const QString &name) const;` | Exposes `greet` to QML; `QString` maps to `string`; `const` is good practice for read-only methods |
| `Q_INVOKABLE int add(int a, int b) const;` | Exposes a method with numeric args and return value |
| `Q_INVOKABLE void notify(const QString &message);` | Exposes a void method that triggers a C++ signal |
| `public slots: void sayHello();` | Slot callable from QML just like an invokable |
| `signals: void messageLogged(const QString &message);` | Signal QML can observe with `Connections` |
| `emit messageLogged(message);` | Emits the signal to all listeners, including QML |
| `backend.greet(root.name)` in QML | Calls the C++ invokable and assigns its result to `greetResult` |
| `backend.add(2, 3)` in QML | Calls the C++ invokable; returns `5` |
| `backend.sayHello()` in QML | Calls the public slot |
| `backend.notify(...)` in QML | Calls the invokable; the C++ signal arrives asynchronously via `Connections` |
| `Connections { target: backend; function onMessageLogged(message) { ... } }` | Separately listens to the C++ signal and updates `logText` |
| `nameField.text` binding to `root.name` | Keeps the UI state (name) in a property and passes it as an argument |

---

## 7. Common mistakes

- ❌ **Exposing the object after `engine.loadFromModule(...)`.** QML is instantiated during loading; bindings/handlers created before the property exists see `undefined`. Always call `setContextProperty` before loading.
- ❌ **Declaring `Backend` after `QQmlApplicationEngine`.** The engine is destroyed first during stack unwinding, leaving QML with a dangling pointer while the backend is still alive — or worse, reverse lifetime hazards. Declare the backend before the engine (or parent it to `app`).
- ❌ **Calling a plain public method from QML.** Without `Q_INVOKABLE`/`public slots`, QML reports `TypeError: Property 'foo' ... is not a function`. Public C++ access is not enough.
- ❌ **Forgetting `Q_OBJECT`.** Signals, slots and invokables are not registered; moc-generated code is missing.
- ❌ **Not listing the header in CMake `SOURCES`.** If `Backend.h` is not part of `qt_add_qml_module(... SOURCES ...)`, moc may not process it (automoc usually scans headers included by sources, but listing both is the explicit, reliable pattern used in this repo).
- ❌ **Using a context property name that clashes with a QML type/property/id.** The lookup can shadow or be shadowed; choose a unique camelCase name (`backend`, `appController`).
- ❌ **Relying on a context property inside `Component.onCompleted` of the root before loading finishes.** It is already available if set before `loadFromModule`, but be careful with dynamically created components created in another engine/context.
- ❌ **Treating an invokable call as a reactive binding.** `Text { text: backend.greet(name) }` only re-evaluates when `name` changes (if it is a QML property), not when C++ state changes. Use a `Q_PROPERTY` with `NOTIFY` for reactive values (topic 03).
- ❌ **Returning a pointer to a temporary or object without ownership.** QML may keep the JS value; return value types (`QString`, numbers, `QVariantList`/`QVariantMap`) for safety.
- ❌ **Doing blocking work in an invokable method.** `greet()` runs synchronously on the GUI thread; long work stalls UI and animations.
- ❌ **Assuming every QML file in *other engines* sees the context property.** Context properties belong to the engine/context they were set on; a second `QQmlEngine` needs its own injection or a registered type.
- ❌ **Using old-style `Q_INVOKABLE void foo(QString s)` with a non-const reference to a temporary.** Use by-value or `const &` for strings/lists.

---

## 8. Exercise

1. Add a `Q_INVOKABLE QString reverse(const QString &text) const` to `Backend` and a button that calls it.
2. Add a `Q_INVOKABLE` method that takes two numbers and returns their product; display the result in a label.
3. Move the `setContextProperty` line after `loadFromModule` and run the app — observe the QML errors, then restore it.
4. Add a `Q_PROPERTY(QString status READ status NOTIFY statusChanged FINAL)`-style property to a copy of `Backend` and bind a `Label` to it; compare with `greet()` returning a value.
5. Add a `Q_INVOKABLE bool isValidName(const QString &name) const` that checks trimmed length ≥ 3; in QML, disable the greeting button and show a hint when invalid.
6. **Stretch:** convert the example to use `QML_ELEMENT` + `QML_SINGLETON` (topic 04) so `main.cpp` no longer calls `setContextProperty` at all.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is a QML context?** | A `QQmlContext` holds name→object bindings used to resolve unqualified identifiers in QML. The root context is the engine-wide parent of every QML file's context. |
| **How do I expose a C++ object with `setContextProperty`?** | `engine.rootContext()->setContextProperty("name", &object);` before loading QML. |
| **Why didn’t my method work from QML?** | It is probably a plain public method. Add `Q_INVOKABLE` (or move it to `public slots:`). Check the application output for `TypeError: ... is not a function`. |
| **Can a Q_INVOKABLE method return a value?** | Yes — `QString`, `int`, `double`, `bool`, `QVariantList`, `QVariantMap`, `QObject *`, etc. QML receives it as a JavaScript value. |
| **Can QML pass arguments to a C++ method?** | Yes. Basic Qt/JS-compatible types convert automatically; pass `QString`, numbers, booleans, arrays/objects (`QVariantList`/`QVariantMap`). |
| **What is the difference between a context property and a QML type?** | A context property is one **object instance** injected under a string name globally. A QML type is a **class registration**; QML can instantiate it (or access a singleton) by type name in a module. |
| **Can I change the context property later?** | Yes, `setContextProperty` again with the same name, but existing bindings that captured the old object won't automatically migrate. Set it once before loading. |
| **Do I need `setContextProperty` for every C++ class?** | No. For classes that QML should instantiate or access as typed singletons, use `QML_ELEMENT` / `QML_SINGLETON` (topic 04). |
| **Why does the C++ object need to be declared before the engine?** | Qt parents QML-created objects under the engine; local variables die in reverse order. Backend before engine ensures QML is destroyed first while the backend pointer is still valid. |
| **How does QML get notified of C++ changes?** | Emit a C++ signal: either a `Q_PROPERTY`'s `NOTIFY` signal (topic 03) for reactive state, or an event signal observed with `Connections`. |

---

**Previous:** [01 — Signals and Slots](../01.Signals_and_Slots/README.md)  
**Next:** [03 — Q_PROPERTY and Bindings](../03.Q_PROPERTY_and_Bindings/README.md)
