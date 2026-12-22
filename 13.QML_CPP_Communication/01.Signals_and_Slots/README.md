# 01 — Signals and Slots

> **Goal:** learn Qt's event system on both sides of a Qt Quick application — built-in QML signals and their parameters, property-change signals, `Connections`, custom QML signals, `signal.connect(method)`, and C++ signals/slots connected with `QObject::connect`.

**The one-sentence version:**

> A **signal** announces that something happened, and a **slot/handler** is the code that runs in response; QML gives elements automatic property-change signals and lets you declare custom ones, while C++ `QObject`s declare signals and slots that are wired together with `QObject::connect()` — and each side can observe the other.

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

A Qt application is **event-driven**: the user clicks, a property changes, a timer fires, a network reply arrives. Instead of polling, objects **emit signals** and interested objects **react in slots or handlers**.

Qt's signal/slot system exists in two syntaxes that share the same machinery:

| Side | Declare a signal | React to a signal |
|---|---|---|
| **QML** | built-in signals (`MouseArea.clicked`) or `signal greeting(string message)` | direct handler `onClicked: ...` / `onGreeting: ...`, or `Connections { target: ... }` |
| **C++** | `signals: void valueSent(int value);` | `public slots: void receiveValue(int value);` connected with `QObject::connect()` |

```text
Signal emitter                              Receiver / slot
──────────────                              ───────────────
MouseArea.clicked(mouse)       ─────────►   onClicked: function(mouse) { ... }
Rectangle.width changed        ─────────►   onWidthChanged: { ... }
root.greeting(message)         ─────────►   onGreeting: ...   /  signal.connect(method)
Sender::valueSent(value)       ─────────►   Receiver::receiveValue(value)   (C++ connect)
Receiver::received(value)      ─────────►   Connections { target: receiver; function onReceived(v) { ... } }
```

QML signals are syntactic sugar over the same meta-object mechanism used by C++ `QObject`s. That is why QML can listen to C++ signals and QML handlers can be connected like slots.

### Why this matters before the C++ bridge

Everything in the rest of the chapter is built on this idea:

- `Q_PROPERTY` works because QML bindings react to the property's `NOTIFY` signal.
- Calling a C++ button action works because `Button.onClicked` emits a signal handled in QML.
- A backend notifying the UI (`taskCompleted`) works because `Connections` listens to a C++ signal.
- Connecting two C++ objects without touching QML uses `QObject::connect()`.

---

## 2. Key properties and API

### Built-in QML signals used in the example

| Element | Signal | Parameters | Fires when |
|---|---|---|---|
| `MouseArea` | `clicked` | `mouse` (`x`, `y`, `button`, ...) | primary button clicked |
| `MouseArea` | `doubleClicked` | `mouse` | double-click |
| `MouseArea` | `entered` / `exited` | — | pointer enters/leaves (requires `hoverEnabled: true`) |
| `MouseArea` | `positionChanged` | `mouse` | pointer moves inside the area |
| `MouseArea` | `pressAndHold` | `mouse` | long press detected |
| `MouseArea` | `released` | `mouse` | mouse button released (observed via `Connections`) |
| any property | `<property>Changed` | new value (for some types) | property value changes |

### Custom QML signal and connection API

| Syntax | Purpose |
|---|---|
| `signal greeting(string message)` | Declares a signal on the root object |
| `root.greeting("Hello")` | Emits the signal (a signal is also a callable function in QML) |
| `onGreeting: function(message) { ... }` | Direct handler automatically generated for the signal |
| `root.greeting.connect(root.handleGreeting)` | Connect signal to a named QML function dynamically |
| `root.greeting.disconnect(root.handleGreeting)` | Remove that connection |
| `Connections { target: obj; function onX(...) { ... } }` | Separate listener object; can be enabled/disabled/conditional |
| `enabled: condition` (on `Connections`) | Temporarily turn the listener on/off |

### C++ API used in the example

| Syntax | Purpose |
|---|---|
| `class Sender : public QObject { Q_OBJECT ... }` | Enables signals, slots and meta-object features |
| `signals: void valueSent(int value);` | Declares a signal (implemented by moc) |
| `emit valueSent(value);` | Emits the signal (calls all connected slots) |
| `public slots: void sendValue(int value);` | A slot; callable from C++/QML and connectable |
| `QObject::connect(&sender, &Sender::valueSent, &receiver, &Receiver::receiveValue);` | Type-safe signal-to-slot connection |
| `setContextProperty("sender", &sender)` | Exposes the C++ object to QML under a name |

---

## 3. Signals, methods and handlers

### Three ways to react to a signal

```qml
// 1. Direct handler — auto-named on + SignalName
MouseArea {
    onClicked: function(mouse) { console.log(mouse.x, mouse.y) }
}

// 2. Named function connected with .connect()
Component.onCompleted: root.greeting.connect(root.handleGreeting)
function handleGreeting(message) { console.log(message) }

// 3. Separate Connections object (required for C++ objects, useful for conditional listening)
Connections {
    target: receiver
    function onReceived(value) { console.log("received", value) }
}
```

### Direct handler vs `Connections`

| | Direct handler (`onX:`) | `Connections` |
|---|---|---|
| Where declared | On the emitter itself | Anywhere that can see the target |
| Good for | Signals of the element / root | Signals of another element or a C++ object |
| Conditional listening | Hard (handler always exists) | `enabled: root.listening` |
| Multiple listeners? | One handler per object | Add a second `Connections` if needed |
| Qt 6 syntax | `onX: function(args) {}` or block | `function onX(args) { ... }` |

### Signal parameters in arrow/function form

```qml
onClicked: mouse => {
    root.recordEvent("onClicked — x=" + Math.round(mouse.x)
                     + ", y=" + Math.round(mouse.y))
}
```

In JavaScript, unused parameters can be omitted; in `Connections`, declare the parameters you need in the function signature (`function onReleased(mouse)`).

### C++ → C++ and C++ → QML in the example

```cpp
// main.cpp
Sender sender;
Receiver receiver;

// C++ signal → C++ slot
QObject::connect(&sender, &Sender::valueSent,
                 &receiver, &Receiver::receiveValue);

engine.rootContext()->setContextProperty("sender", &sender);
engine.rootContext()->setContextProperty("receiver", &receiver);
```

```qml
// Main.qml — QML calls the C++ slot, then listens to the Receiver's signal
Button {
    text: "Send " + root.cppValue + " to C++"
    onClicked: {
        sender.sendValue(root.cppValue) // QML → C++ slot
        root.cppValue += 10
    }
}

Connections {
    target: receiver
    function onReceived(value) {
        root.cppText = "C++ slot received " + value + " → QML Connections.onReceived()"
    }
}
```

The full chain: **QML button → `Sender::sendValue()` → emits `valueSent()` → `QObject::connect` calls `Receiver::receiveValue()` → emits `received()` → QML `Connections.onReceived()` updates the label**.

---

## 4. How the example is built

```text
01.Signals_and_Slots/
├── README.md
└── example/
    ├── CMakeLists.txt   # Qt6::Quick, QuickControls2, QuickLayouts; QML_FILES + SOURCES
    ├── main.cpp         # creates Sender + Receiver, QObject::connect, exposes both to QML
    ├── Sender.h         # QObject with public slot sendValue(int) and signal valueSent(int)
    ├── Sender.cpp       # emits valueSent(value)
    ├── Receiver.h       # QObject with public slot receiveValue(int) and signal received(int)
    ├── Receiver.cpp     # emits received(value)
    └── Main.qml         # four demo cards covering QML signals and the C++ chain
```

### Window layout

`Main.qml` is a dark 2 × 2 grid of cards inside a `Window`:

| Card | Demonstrates | Interaction |
|---|---|---|
| **1 · Built-in signals and parameters** | `MouseArea` `clicked`, `doubleClicked`, `entered`, `exited`, `positionChanged`, `pressAndHold`, plus a `Connections` listening to `released` | Move the pointer / click / double-click / hold inside the demo rectangle; the green status line reports each signal event (with coordinates for pointer events) |
| **2 · Custom signal: handler + `connect()`** | `signal greeting(string message)`, automatic `onGreeting`, method connected with `greeting.connect(handleGreeting)` and disconnected/reconnected with a button | Click “Emit greeting()”; toggle the connection button and emit again |
| **3 · Property-change signals** | `onWidthChanged`, `onHeightChanged`, `onColorChanged`, `onDescriptionChanged`; `width: height + 80` makes a binding fire `onWidthChanged` as a side effect | Click the panel — it changes height, color and description; all bindings/signals fire |
| **4 · C++ signal → C++ slot → QML** | `Sender` → `Receiver` with `QObject::connect`, then `received()` observed by QML `Connections` | Click “Send N to C++”; watch the label update and terminal print `qInfo()` lines |

### Registration in CMake

`Sender.h/.cpp` and `Receiver.h/.cpp` are listed in `SOURCES` of `qt_add_qml_module(...)` so they are compiled into the executable and moc sees the `Q_OBJECT` classes. They are exposed to QML with `setContextProperty` (not `QML_ELEMENT`), which is fine for this first example because the focus is signals and slots, not type registration. Topic 04 replaces this pattern with `QML_ELEMENT`.

---

## 5. Example in this folder

### Project files

| File | Role |
|---|---|
| [`example/CMakeLists.txt`](example/CMakeLists.txt) | Build script — executable `appSignalsAndSlotsExample`, QML module URI `SignalsAndSlotsExample`, links Qt Quick/Controls/Layouts |
| [`example/main.cpp`](example/main.cpp) | Creates `Sender` and `Receiver` before the engine, connects them, exposes both with `setContextProperty`, loads `Main.qml` |
| [`example/Sender.h`](example/Sender.h) | `QObject` subclass with `sendValue(int)` slot and `valueSent(int)` signal |
| [`example/Sender.cpp`](example/Sender.cpp) | Emits `valueSent()` after logging with `qInfo()` |
| [`example/Receiver.h`](example/Receiver.h) | `QObject` subclass with `receiveValue(int)` slot and `received(int)` signal |
| [`example/Receiver.cpp`](example/Receiver.cpp) | Emits `received()` after logging |
| [`example/Main.qml`](example/Main.qml) | Full commented UI with the four cards and all QML signal demos |

### Build and run

```bash
cd 13.QML_CPP_Communication/01.Signals_and_Slots/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appSignalsAndSlotsExample
```

Run from a terminal to see the `qInfo()` lines printed by `Sender` and `Receiver` while clicking the card 4 button.

---

## 6. Line by line

| Line / construct | What it does |
|---|---|
| `signal greeting(string message)` | Declares a custom signal on the root `Window`; parameters are typed |
| `onGreeting: function(message) { ... }` | Automatic direct handler for `greeting`; runs whenever the signal is emitted |
| `root.greeting.connect(root.handleGreeting)` | Connects the signal to a plain QML function (done once in `Component.onCompleted`) |
| `root.greeting.disconnect(root.handleGreeting)` | Removes the connection; the direct `onGreeting` handler still runs |
| `onClicked: mouse => { ... }` | Direct handler receiving the `mouse` signal parameter |
| `Connections { target: mouseArea; function onReleased(mouse) { ... } }` | Separate listener for another object's signal (Qt 6 function syntax) |
| `onWidthChanged: { ... }` / `onColorChanged: { ... }` | Property-change signals fired automatically by QML |
| `width: height + 80` | A binding; changing `height` re-evaluates `width`, which fires `onWidthChanged` |
| `property string description: "initial"` + `onDescriptionChanged` | Custom properties also get automatic `on<Property>Changed` signals |
| `QObject::connect(&sender, &Sender::valueSent, &receiver, &Receiver::receiveValue);` | Type-safe C++ signal-to-slot wiring in `main.cpp` |
| `signals: void valueSent(int value);` | Declares the C++ signal; moc generates the implementation |
| `emit valueSent(value);` | Emits to every connected slot/handler |
| `public slots: void sendValue(int value);` | Slot callable from QML and from C++ |
| `engine.rootContext()->setContextProperty("sender", &sender);` | Exposes the C++ object under a QML name |
| `sender.sendValue(root.cppValue)` (QML) | Calls the C++ slot directly from JavaScript |
| `Connections { target: receiver; function onReceived(value) { ... } }` | QML observes the C++ `Receiver::received` signal |
| `QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, ...)` | Standard failure guard in `main.cpp` |

---

## 7. Common mistakes

- ❌ **Forgetting `Q_OBJECT` in a C++ class.** Without it, signals/slots are not registered with the meta-object system and `connect` fails or the class does not compile.
- ❌ **Listening to a C++ signal with a handler placed on the wrong object.** A `Connections` block must set `target` to the object that emits the signal (`receiver`, not `sender`).
- ❌ **Using Qt 5 `Connections` syntax in Qt 6.** Prefer `function onReceived(value) { ... }`; the old `onReceived: { ... }` assignment form is deprecated and can conflict with property names.
- ❌ **Forgetting to call the custom signal.** Declaring `signal greeting(string message)` does nothing until you emit `greeting("...")` (or click a control that emits it).
- ❌ **Connecting the same signal twice** to the same method. Each `connect()` call adds another invocation; `Component.onCompleted` runs once, but repeating it in a handler duplicates connections.
- ❌ **Disconnecting a different function object.** `signal.disconnect(method)` only removes the exact function reference that was connected; anonymous lambdas cannot be disconnected unless stored in a variable.
- ❌ **Using a `MouseArea` with signal parameters but ignoring them** (for example `onClicked:` without a `mouse` argument when you need coordinates). The signal still fires, but you lose the data.
- ❌ **Relying on `hoverEnabled` default.** `entered`/`exited` and hover position changes only fire when `hoverEnabled: true`.
- ❌ **Blocking the GUI in a C++ slot or QML handler.** Signal handlers run on the GUI thread; long work freezes animations and input.
- ❌ **Capturing a pointer to a temporary in a queued connection.** The argument must stay valid until delivered; use value types or QObject ownership carefully.
- ❌ **Expecting a signal to return a value.** Signals are notifications; they have no return type. Use a method/property when you need a result.
- ❌ **Mixing `Connections` on a C++ object that was not exposed to QML.** If `main.cpp` forgot `setContextProperty("receiver", &receiver)`, the target is undefined and no handler runs.

---

## 8. Exercise

1. Add an `onPressed` handler to the `MouseArea` in card 1 that shows the press position.
2. Give `Receiver` a second signal `errorOccurred(QString message)` and emit it from `main.cpp` or from `Sender` when the value is negative; show it in a second `Connections` block.
3. In card 2, add a second button that calls `root.greeting.connect(root.handleGreeting)` twice; explain why the method now runs twice per emission and how to prevent it.
4. Bind `Connections.enabled` in card 1 to a `CheckBox` so the user can turn `onReleased` listening on and off.
5. Add a custom signal to the root with two parameters (`signal moved(int x, int y)`) and connect it to two different functions; disconnect one.
6. **Stretch:** connect `Sender::valueSent` directly to a QML function instead of a C++ slot, using `connect()` from `Component.onCompleted`. What ownership/lifetime rule must hold?

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What is the difference between a signal and a slot?** | A signal announces an event (no return value, only declaration); a slot is a member function that can be connected to signals and called from QML. |
| **Do I need `emit`?** | `emit` is a macro that expands to nothing; it documents intent and is conventional. `valueSent(x)` alone compiles. |
| **Can one signal call multiple slots?** | Yes. `QObject::connect()` returns a connection that adds to the list; all connected slots run when the signal is emitted. |
| **What is the QML equivalent of `QObject::connect`?** | `signal.connect(method)` for QML signals, or declaring an `onSignal:` handler / `Connections`. |
| **How does a `Connections` block know the parameter list?** | From the signal declaration: `function onReceived(value)` must match the parameters you want to use (fewer are allowed). |
| **Why did `onWidthChanged` fire when I only changed height?** | Because `width` is bound to `height + 80`; changing `height` re-evaluates the binding and assigns a new width, which emits `widthChanged`. |
| **Are property-change signals available for every property?** | Every QML property gets a `<name>Changed` signal automatically; custom C++ properties get one only if declared with `Q_PROPERTY(... NOTIFY ...)`. |
| **What is the order of execution when a signal is emitted?** | Connected slots run in connection order (for direct connections on the same thread). Do not rely on ordering between unrelated listeners. |
| **How do I disconnect a C++ connection?** | Save the `QMetaObject::Connection` returned by `connect()` and call `QObject::disconnect(connection)`, or `disconnect(sender, signal, receiver, slot)`. |
| **Can QML connect to a signal with no parameters?** | Yes — use `function onMySignal() { ... }` or `onClicked: { ... }`. |
| **Why use `Connections` instead of a direct handler for `receiver`?** | `receiver` is a context property, not the root object; `Connections { target: receiver }` is the standard way to observe a foreign object's signal. |

---

**Previous:** [chapter 13 — QML and C++ Communication](../README.md)  
**Next:** [02 — Context Property and Invokable](../02.Context_Property_and_Invokable/README.md)
