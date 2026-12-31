# 01 — Signals and Slots

> **Goal:** Master Qt's event system on both sides of the QML/C++ boundary — how signals fire, how slots receive them, and how to connect them in every direction.

This topic is part of [chapter 13 — QML and C++ Communication](../README.md).

---

## Summary

Qt is event-driven: a **signal** announces that something happened, and a **handler or slot** runs in response. QML gives every element built-in signals, every property an automatic change signal, and lets you declare custom signals handled directly, through `Connections`, or with `signal.connect()`. C++ `QObject` classes declare signals and slots and wire them with `QObject::connect()`. Across the boundary, C++ signals are observed in QML with `Connections`, while QML can call or connect to C++ slots. This topic covers those paths and ends with one runnable example that demonstrates them in four cards.

```text
┌──────────────────────────── QML ─────────────────────────────┐
│ built-in signals     property signals      custom signals    │
│ onClicked            onWidthChanged         signal greeting()│
│       │                     │                     │          │
│       └────────────► handler / Connections ◄─────┘           │
└───────────────┬──────────────────────────────▲───────────────┘
                │ call slot / connect          │ C++ signal
                ▼                              │ observed with
┌─────────────────────────── C++ ──────────────┴───────────────┐
│ QObject: signals: ── QObject::connect() ──► public slots     │
│           emit signal(args)                                  │
└──────────────────────────────────────────────────────────────┘
```

---

## Table of Contents

1. [What Are Signals and Slots?](#1-what-are-signals-and-slots)
2. [QML Built-in Signals](#2-qml-built-in-signals)
3. [Property Change Signals](#3-property-change-signals)
4. [Custom QML Signals](#4-custom-qml-signals)
5. [The `Connections` Element](#5-the-connections-element)
6. [Programmatic Connection: `signal.connect()`](#6-programmatic-connection-signalconnect)
7. [C++ Signals and Slots](#7-c-signals-and-slots)
8. [Crossing the Boundary: C++ Signal → QML](#8-crossing-the-boundary-c-signal--qml)
9. [Crossing the Boundary: QML Signal → C++](#9-crossing-the-boundary-qml-signal--c)
10. [Complete Example](#10-complete-example)
11. [Common Pitfalls](#11-common-pitfalls)
12. [Key Takeaways](#12-key-takeaways)

---

## 1. What Are Signals and Slots?

Signals and slots are Qt's **observer pattern** implementation:

| Concept | Analogy | Qt Implementation |
|---------|---------|-------------------|
| **Signal** | A doorbell — anyone can press it | `signals: void clicked();` |
| **Slot** | The person who answers the door | `public slots: void onClicked();` |
| **Connect** | Wiring the doorbell to the person | `QObject::connect(...)` |

**Key principle:** The signal emitter doesn't know or care who's listening. This decouples the event source from the event handler.

```text
┌─────────────┐      emit signal(args)      ┌─────────────┐
│   Sender    │ ──────────────────────────► │  Receiver   │
│  (emitter)  │                             │   (slot)    │
└─────────────┘                             └─────────────┘
       │                                            ▲
       └──────────── 0, 1 or many connections ─────┘
```

The same idea exists on both sides of a Qt Quick application:

| Side | Declare a signal | React to a signal |
|---|---|---|
| **QML** | built-in signals (`MouseArea.clicked`) or `signal greeting(string message)` | direct handler `onClicked: ...` / `onGreeting: ...`, or `Connections { target: ... }` |
| **C++** | `signals: void valueSent(int value);` | `public slots: void receiveValue(int value);` connected with `QObject::connect()` |

QML signals are syntactic sugar over the same meta-object mechanism used by C++ `QObject`s. That is why QML can listen to C++ signals and QML handlers can be connected like slots.

### Why this matters before the C++ bridge

Everything in the rest of the chapter is built on this idea:

- `Q_PROPERTY` works because QML bindings react to the property's `NOTIFY` signal.
- Calling a C++ button action works because `Button.onClicked` emits a signal handled in QML.
- A backend notifying the UI (`taskCompleted`) works because `Connections` listens to a C++ signal.
- Connecting two C++ objects without touching QML uses `QObject::connect()`.

---

## 2. QML Built-in Signals

Every QML element declares its own signals. You handle them with `on<SignalName>` handlers.

### MouseArea Signals

```qml
MouseArea {
    anchors.fill: parent
    hoverEnabled: true // required for entered / exited / hover moves

    // Click with position
    onClicked: mouse => {
        console.log("Clicked at:", mouse.x, mouse.y)
    }

    // Press and release
    onPressed: mouse => console.log("Pressed")
    onReleased: mouse => console.log("Released")

    // Hover
    onEntered: console.log("Mouse entered")
    onExited: console.log("Mouse exited")

    // Drag / move
    onPositionChanged: mouse => {
        console.log("Moving at:", mouse.x, mouse.y)
    }

    // Long press
    onPressAndHold: mouse => {
        console.log("Press and hold — wasHeld:", mouse.wasHeld)
    }
}
```

### Button Signals

```qml
Button {
    onClicked: console.log("Button clicked")
    onPressed: console.log("Button pressed")
    onReleased: console.log("Button released")
    onCanceled: console.log("Click canceled (e.g., dragged away)")
}
```

### TextInput Signals

```qml
TextInput {
    onTextChanged: console.log("Text:", text)
    onAccepted: console.log("Enter pressed")
    onEditingFinished: console.log("Focus lost or Enter pressed")
}
```

### Signal Parameters

Signals can carry data. The parameter is available in the handler:

```qml
MouseArea {
    onClicked: mouse => {
        // mouse is a MouseEvent object with x, y, button, modifiers, etc.
        console.log("Button:", mouse.button) // Qt.LeftButton, Qt.RightButton, ...
    }
}
```

In JavaScript, unused parameters can be omitted; in `Connections`, declare the parameters you need in the function signature.

In the [example](example/Main.qml) for this folder, card 1 exercises these `MouseArea` signals and also uses a `Connections` block to observe `released` from outside the `MouseArea`.

---

## 3. Property Change Signals

Every QML property automatically has a change signal: `on<PropertyName>Changed`.

```qml
Rectangle {
    id: box
    width: 100
    height: 100
    color: "red"

    // Auto-generated handlers
    onWidthChanged: console.log("Width:", width)
    onHeightChanged: console.log("Height:", height)
    onColorChanged: console.log("Color:", color)
    onXChanged: console.log("X position:", x)
    onYChanged: console.log("Y position:", y)
    onVisibleChanged: console.log("Visible:", visible)

    // Animate width, triggers onWidthChanged repeatedly
    Behavior on width { NumberAnimation { duration: 500 } }

    MouseArea {
        anchors.fill: parent
        onClicked: box.width = box.width === 100 ? 200 : 100
    }
}
```

**Use case:** Reacting to state changes without manual polling.

In this folder's example, card 3 binds `width: height + 80` and reacts to `onWidthChanged`, `onHeightChanged`, `onColorChanged` and `onDescriptionChanged` (for a custom `description` property). Clicking changes `height`, `color` and `description` — never `width` directly — yet the binding recomputes `width` and fires `onWidthChanged` as a side effect.

---

## 4. Custom QML Signals

Declare your own signals in any QML object:

```qml
Window {
    id: root

    // Declare custom signals
    signal greeting(string message)
    signal userAction(string actionName, int timestamp)
    signal dataReady(var data) // var = any JavaScript value

    // Direct handler (like onClicked)
    onGreeting: message => console.log("Greeting:", message)

    // Trigger signals
    Component.onCompleted: {
        root.greeting("Hello from QML!")
        root.userAction("startup", Date.now())
        root.dataReady({ name: "Test", value: 42 })
    }
}
```

### Signal Parameters

```qml
Item {
    id: pad

    signal coordinatesChanged(real x, real y)

    onCoordinatesChanged: (x, y) => {
        console.log("X:", x, "Y:", y)
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: mouse => {
            pad.coordinatesChanged(mouse.x, mouse.y)
        }
    }
}
```

Signals are notifications: they have parameters, no return type, and can have zero or many listeners. In the example for this folder, the root `Window` declares `signal greeting(string message)`, emits it from a button, and handles it with both an automatic `onGreeting` handler and a named function connected with `connect()`.

---

## 5. The `Connections` Element

Use `Connections` when:

- Listening to a **different object** (not the parent)
- Observing **C++ object signals**
- Creating **conditional connections** (`enabled: ...`)

### Basic Syntax (Qt 6)

```qml
Connections {
    target: someObject // The object whose signals we listen to

    function onSignalName(param1, param2) {
        // Handle signal
    }
}
```

### Example: Listening to Another QML Object

```qml
Window {
    id: root
    width: 400
    height: 200
    visible: true

    signal notify(string message)

    Text { id: statusLabel; text: "Waiting..." }

    // Listen to root's signal from a child
    Connections {
        target: root
        function onNotify(message) {
            statusLabel.text = message
        }
    }

    Button {
        text: "Notify"
        onClicked: root.notify("Button was clicked!")
    }
}
```

### Example: Listening to a C++ Object

```qml
// main.cpp exposes the C++ object as a context property:
// engine.rootContext()->setContextProperty("receiver", &receiver);

Connections {
    target: receiver

    function onReceived(value) {
        root.cppText = "C++ slot received " + value
                       + " → QML Connections.onReceived()"
    }
}
```

Replace `receiver` and `onReceived` with any exposed C++ object and its signal — for example a backend with `fileSaved(QString)` and `errorOccurred(QString)` would use `function onFileSaved(fileName) { ... }` and `function onErrorOccurred(errorMessage) { ... }`.

`Connections` is a separate QML object, so it can be enabled/disabled conditionally and is destroyed with the rest of the QML object tree. It automatically disconnects when the target is destroyed.

---

## 6. Programmatic Connection: `signal.connect()`

Instead of declarative `Connections`, connect signals in JavaScript code:

```qml
Window {
    id: root

    signal greeting(string message)

    function handleGreeting(msg) {
        console.log("Handler:", msg)
    }

    Component.onCompleted: {
        // Connect signal to a named function
        root.greeting.connect(root.handleGreeting)

        // Store an inline lambda so it can be disconnected later
        const lambdaHandler = msg => console.log("Lambda:", msg)
        root.greeting.connect(lambdaHandler)

        // Connect signal to another signal (relay), for example:
        // root.greeting.connect(otherObject.otherSignal)

        // Trigger — all connected listeners run
        root.greeting("Hello!")

        // Disconnect when done
        root.greeting.disconnect(root.handleGreeting)
        root.greeting.disconnect(lambdaHandler)
    }
}
```

The direct `onGreeting` handler still runs independently of `connect()`/`disconnect()`: those calls only add or remove extra listeners.

### When to Use `connect()` vs `Connections`

| `Connections` | `signal.connect()` |
|---------------|-------------------|
| Declarative, in QML tree | Imperative, in JavaScript |
| Auto-disconnects when destroyed | Disconnect explicitly when needed |
| Better for static UI structure | Better for dynamic/conditional connections |
| Clear `target:` object | Target is the signal object itself |

In this folder's example, card 2 connects `root.greeting` to `root.handleGreeting` in `Component.onCompleted`, then lets the user disconnect and reconnect it with a button.

---

## 7. C++ Signals and Slots

### The C++ classes in this folder

These are the actual `Sender` and `Receiver` classes used by the example.

**`Sender.h`**

```cpp
#ifndef SENDER_H
#define SENDER_H

#include <QObject>

class Sender : public QObject
{
    Q_OBJECT

public:
    explicit Sender(QObject *parent = nullptr);

public slots:
    void sendValue(int value);

signals:
    void valueSent(int value);
};

#endif // SENDER_H
```

**`Sender.cpp`**

```cpp
#include "Sender.h"

#include <QDebug>

Sender::Sender(QObject *parent)
    : QObject(parent)
{
}

void Sender::sendValue(int value)
{
    qInfo() << "[Sender] emitting valueSent(" << value << ")";
    emit valueSent(value);
}
```

**`Receiver.h`**

```cpp
#ifndef RECEIVER_H
#define RECEIVER_H

#include <QObject>

class Receiver : public QObject
{
    Q_OBJECT

public:
    explicit Receiver(QObject *parent = nullptr);

public slots:
    void receiveValue(int value);

signals:
    void received(int value);
};

#endif // RECEIVER_H
```

**`Receiver.cpp`**

```cpp
#include "Receiver.h"

#include <QDebug>

Receiver::Receiver(QObject *parent)
    : QObject(parent)
{
}

void Receiver::receiveValue(int value)
{
    qInfo() << "[Receiver] slot receiveValue(" << value << ") called";
    emit received(value);
}
```

### Connecting in C++

Here is the pure-C++ pattern using those same classes (a standalone sketch — the project's real `main.cpp` also creates the QML engine in §10):

```cpp
#include <QCoreApplication>
#include "Sender.h"
#include "Receiver.h"

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);

    Sender sender;
    Receiver receiver;

    // Modern syntax: pointer-to-member (compile-time checked)
    QObject::connect(&sender, &Sender::valueSent,
                     &receiver, &Receiver::receiveValue);

    // Trigger: Sender emits valueSent(42), Receiver::receiveValue(42) runs,
    // then Receiver emits received(42) (with no listeners in this sketch).
    sender.sendValue(42);

    // Output:
    // [Sender] emitting valueSent( 42 )
    // [Receiver] slot receiveValue( 42 ) called

    return 0; // no event loop needed for this synchronous demo
}
```

### Lambda as Slot

```cpp
QObject::connect(&sender, &Sender::valueSent,
                 [](int value) {
                     qInfo() << "Lambda received:" << value;
                 });
```

### Connecting Signal to Signal (Relay)

A signal can be connected directly to another signal. Here `Forwarder::forwardValue(int)` must itself be declared under `signals:`:

```cpp
QObject::connect(&sender, &Sender::valueSent,
                 &forwarder, &Forwarder::forwardValue);
```

In QML, both `Sender` and `Receiver` are exposed to QML as context properties in §10, so QML can call `sender.sendValue(...)` and observe `receiver.received(...)`.

---

## 8. Crossing the Boundary: C++ Signal → QML

This is the most common pattern: a C++ backend notifies a QML frontend. The C++ object is exposed with `setContextProperty`, and QML listens with `Connections`.

The minimal standalone sketch below uses a timer-driven `Backend` to show the pattern (use your own `qt_add_qml_module` URI; `SignalsApp` is just the URI for this sketch). The folder's actual example does the same thing with `Sender` → `Receiver` and a `Connections` block targeting `receiver`.

### Setup

**`Backend.h`**

```cpp
#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include <QTimer>

class Backend : public QObject
{
    Q_OBJECT

public:
    explicit Backend(QObject *parent = nullptr) : QObject(parent)
    {
        // Simulate periodic updates
        QTimer *timer = new QTimer(this);
        QObject::connect(timer, &QTimer::timeout, this, [this]() {
            ++m_counter;
            emit counterChanged(m_counter);
        });
        timer->start(1000); // every second
    }

signals:
    void counterChanged(int newValue);
    void statusUpdated(const QString &status);

public slots:
    void doWork()
    {
        emit statusUpdated("Working...");
        // ... do something ...
        emit statusUpdated("Done!");
    }

private:
    int m_counter = 0;
};

#endif // BACKEND_H
```

**`main.cpp`**

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "Backend.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    Backend backend; // Before engine! It must outlive the QML engine.

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("backend", &backend);
    engine.loadFromModule("SignalsApp", "Main");

    return app.exec();
}
```

**`Main.qml`**

```qml
import QtQuick
import QtQuick.Controls

Window {
    width: 400
    height: 300
    visible: true

    Column {
        anchors.centerIn: parent
        spacing: 20

        Text {
            id: counterLabel
            text: "Counter: 0"
            font.pixelSize: 24
        }

        Text {
            id: statusLabel
            text: "Idle"
            font.pixelSize: 16
            color: "#888"
        }

        Button {
            text: "Do Work"
            onClicked: backend.doWork()
        }
    }

    // C++ signals → QML handlers
    Connections {
        target: backend

        function onCounterChanged(newValue) {
            counterLabel.text = "Counter: " + newValue
        }

        function onStatusUpdated(status) {
            statusLabel.text = status
        }
    }
}
```

### What Happens

```text
Every second in C++:
    Backend emits counterChanged(1)
           │
           ▼
    QQmlApplicationEngine (signal/slot bridge)
           │
           ▼
    QML Connections.onCounterChanged(1)
           │
           ▼
    counterLabel.text = "Counter: 1"
```

`doWork()` is a `public slots:` method, so QML can call it directly as `backend.doWork()`. For methods that only need to be callable from QML, `Q_INVOKABLE` is the lighter, more explicit choice (see topic 02).

---

## 9. Crossing the Boundary: QML Signal → C++

QML can also trigger C++ slots. A QML button click, a custom QML signal, or a `connect()` call can all reach C++.

### C++ Controller

**`Controller.h`**

```cpp
#ifndef CONTROLLER_H
#define CONTROLLER_H

#include <QObject>
#include <QDebug>

class Controller : public QObject
{
    Q_OBJECT

public:
    explicit Controller(QObject *parent = nullptr) : QObject(parent) {}

public slots:
    void handleButtonClick()
    {
        qInfo() << "C++: Button was clicked!";
        ++m_clickCount;
        qInfo() << "Total clicks:" << m_clickCount;
    }

    void handleUserInput(const QString &text)
    {
        qInfo() << "C++: User typed:" << text;
    }

private:
    int m_clickCount = 0;
};

#endif // CONTROLLER_H
```

**`main.cpp`**

```cpp
Controller controller; // before the engine, just like Backend in §8
engine.rootContext()->setContextProperty("controller", &controller);
```

### `Main.qml` — Three Ways to Connect

```qml
Column {
    spacing: 12

    // Method 1: Direct slot call in a handler
    Button {
        text: "Click Me (Method 1)"
        onClicked: controller.handleButtonClick()
    }

    // Method 2: Connect a built-in signal to a C++ slot
    Button {
        id: btn2
        text: "Click Me (Method 2)"
        Component.onCompleted: {
            btn2.clicked.connect(controller.handleButtonClick)
        }
    }

    // Method 3: Custom signal → C++ slot
    TextField {
        id: input
        placeholderText: "Type and press Enter"
        focus: true

        // TextField already has built-in signals such as accepted();
        // use a distinct name for the custom signal.
        signal submitted(string text)
        onSubmitted: text => controller.handleUserInput(text)
        Keys.onReturnPressed: input.submitted(input.text)
    }
}
```

Method 1 is the simplest and is what this folder's example uses in card 4:

```qml
Button {
    text: "Send " + root.cppValue + " to C++"
    onClicked: {
        sender.sendValue(root.cppValue) // QML → C++ public slot
        root.cppValue += 10
    }
}
```

---

## 10. Complete Example

The example in this folder combines everything above in one runnable app:

- `MouseArea` built-in signals and their parameters (card 1)
- automatic property-change signals, including a binding side effect (card 3)
- a custom `greeting(string)` signal with a direct `onGreeting` handler and `signal.connect()` / `disconnect()` (card 2)
- C++ `Sender` → C++ `Receiver` connected with `QObject::connect`, then observed from QML with `Connections` (card 4)
- context properties exposing the C++ objects to QML

### Project Structure

```text
01.Signals_and_Slots/
├── README.md
└── example/
    ├── CMakeLists.txt   # target appSignalsAndSlotsExample, URI SignalsAndSlotsExample
    ├── main.cpp         # connects Sender → Receiver, exposes both to QML
    ├── Sender.h         # QObject with public slot sendValue(int) and signal valueSent(int)
    ├── Sender.cpp       # emits valueSent(value)
    ├── Receiver.h       # QObject with public slot receiveValue(int) and signal received(int)
    ├── Receiver.cpp     # emits received(value)
    └── Main.qml         # four demo cards covering QML signals and the C++ chain
```

### `CMakeLists.txt`

```cmake
cmake_minimum_required(VERSION 3.16)
project(SignalsAndSlotsExample VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick QuickControls2 QuickLayouts)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(appSignalsAndSlotsExample
    main.cpp
)

qt_add_qml_module(appSignalsAndSlotsExample
    URI SignalsAndSlotsExample
    VERSION 1.0
    QML_FILES
        Main.qml
    SOURCES
        Sender.h
        Sender.cpp
        Receiver.h
        Receiver.cpp
)

target_link_libraries(appSignalsAndSlotsExample
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::QuickLayouts
)
```

`Sender.h/.cpp` and `Receiver.h/.cpp` are listed in `SOURCES` so they are compiled into the executable and moc sees their `Q_OBJECT` classes. They are exposed to QML with `setContextProperty` (not `QML_ELEMENT`), which is fine for this first example because the focus is signals and slots, not type registration. Topic 04 replaces this pattern with `QML_ELEMENT`.

### `main.cpp`

```cpp
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDebug>

#include "Sender.h"
#include "Receiver.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Backend objects. Declared BEFORE the engine so they outlive the QML
    // engine when the application exits.
    Sender sender;
    Receiver receiver;

    // C++ signal → C++ slot connection.
    QObject::connect(&sender, &Sender::valueSent,
                     &receiver, &Receiver::receiveValue);

    QQmlApplicationEngine engine;

    // Expose the C++ objects to QML under the names "sender" and "receiver".
    engine.rootContext()->setContextProperty("sender", &sender);
    engine.rootContext()->setContextProperty("receiver", &receiver);

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Load "Main.qml" from the module URI declared in CMakeLists.txt.
    engine.loadFromModule("SignalsAndSlotsExample", "Main");

    return app.exec();
}
```

### `Main.qml` Overview

`Main.qml` is a dark 2 × 2 grid of cards inside a 1080×840 `Window`. The full commented source is in [`example/Main.qml`](example/Main.qml); the key wiring is shown below.

| Card | Demonstrates | Interaction |
|---|---|---|
| **1 · Built-in signals and parameters** | `MouseArea` `clicked`, `doubleClicked`, `entered`, `exited`, `positionChanged`, `pressAndHold`, plus a `Connections` listening to `released` | Move the pointer / click / double-click / hold inside the demo rectangle; the green status line reports each signal event (with coordinates for pointer events) |
| **2 · Custom signal: handler + `connect()`** | `signal greeting(string message)`, automatic `onGreeting`, method connected with `greeting.connect(handleGreeting)` and disconnected/reconnected with a button | Click “Emit greeting()”; toggle the connection button and emit again |
| **3 · Property-change signals** | `onWidthChanged`, `onHeightChanged`, `onColorChanged`, `onDescriptionChanged`; `width: height + 80` makes a binding fire `onWidthChanged` as a side effect | Click the panel — it changes height, color and description; all bindings/signals fire |
| **4 · C++ signal → C++ slot → QML** | `Sender` → `Receiver` with `QObject::connect`, then `received()` observed by QML `Connections` | Click “Send N to C++”; watch the label update and terminal print `qInfo()` lines |

#### Card 1 — built-in signals, parameters and `Connections`

```qml
MouseArea {
    id: mouseArea
    anchors.fill: parent
    hoverEnabled: true // required for entered/exited/hover moves

    onClicked: mouse => {
        root.recordEvent("onClicked — x=" + Math.round(mouse.x)
                         + ", y=" + Math.round(mouse.y))
    }

    onDoubleClicked: mouse => {
        root.recordEvent("onDoubleClicked — x=" + Math.round(mouse.x)
                         + ", y=" + Math.round(mouse.y))
    }

    onEntered: root.recordEvent("onEntered — pointer entered the MouseArea")
    onExited: root.recordEvent("onExited — pointer left the MouseArea")
    onPositionChanged: mouse => {
        root.recordEvent("onPositionChanged — x=" + Math.round(mouse.x)
                         + ", y=" + Math.round(mouse.y))
    }
    onPressAndHold: mouse => {
        root.recordEvent("onPressAndHold — wasHeld=" + mouse.wasHeld)
    }
}

Connections {
    target: mouseArea
    function onReleased(mouse) {
        root.recordEvent("Connections.onReleased — x="
                         + Math.round(mouse.x) + ", y="
                         + Math.round(mouse.y))
    }
}
```

#### Card 2 — custom signal, handler and `connect()`

```qml
signal greeting(string message)

onGreeting: function(message) {
    root.customText = "onGreeting handler received: " + message
}

function handleGreeting(message) {
    root.methodText = "handleGreeting() method received: " + message
}

Component.onCompleted: {
    root.greeting.connect(root.handleGreeting)
}

Button {
    text: "Emit greeting()"
    onClicked: root.greeting("Hello from QML")
}

Button {
    text: root.methodConnected
          ? "Disconnect handleGreeting()"
          : "Connect handleGreeting()"
    onClicked: {
        if (root.methodConnected) {
            root.greeting.disconnect(root.handleGreeting)
            root.methodConnected = false
            root.methodText = "handleGreeting() is disconnected."
        } else {
            root.greeting.connect(root.handleGreeting)
            root.methodConnected = true
            root.methodText = "handleGreeting() is connected again."
        }
    }
}
```

#### Card 3 — property-change signals

```qml
Rectangle {
    id: pulseBox
    height: 64
    width: height + 80 // changing height re-evaluates this binding
    color: "#2b3550"

    property string description: "initial"

    onWidthChanged: {
        root.recordProperty("onWidthChanged — width is now "
                            + Math.round(width) + " (height "
                            + Math.round(height) + ")")
    }
    // onHeightChanged, onColorChanged and onDescriptionChanged call
    // root.recordProperty(...) in the same way.

    MouseArea {
        anchors.fill: parent
        onClicked: {
            pulseBox.height = pulseBox.height === 64 ? 84 : 64
            pulseBox.color = pulseBox.color === "#2b3550"
                             ? "#3a4a6a" : "#2b3550"
            pulseBox.description = pulseBox.description === "initial"
                                   ? "mutated" : "initial"
        }
    }
}
```

#### Card 4 — QML → C++ slot → QML `Connections`

```qml
Button {
    text: "Send " + root.cppValue + " to C++"
    onClicked: {
        sender.sendValue(root.cppValue) // QML → C++ public slot
        root.cppValue += 10
    }
}

Connections {
    target: receiver // C++ Receiver exposed in main.cpp
    function onReceived(value) {
        root.cppText = "C++ slot received " + value
                       + " → QML Connections.onReceived()"
    }
}
```

The complete chain:

```text
Button click ("Send 10 to C++")
    → QML calls sender.sendValue(10)         (C++ public slot)
    → Sender emits valueSent(10)
    → QObject::connect in main.cpp
    → Receiver::receiveValue(10)             (C++ public slot)
    → Receiver emits received(10)
    → QML Connections.onReceived(10)
    → root.cppText updated
```

### Build and Run

```bash
cd 13.QML_CPP_Communication/01.Signals_and_Slots/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appSignalsAndSlotsExample
```

Run from a terminal to see the `qInfo()` lines printed by `Sender` and `Receiver` while clicking the card 4 button. Previewing `Main.qml` directly with `qml Main.qml` is not enough because `sender` and `receiver` are context properties created by `main.cpp`.

### Things to try

1. Move, click, double-click and press-and-hold inside card 1; the green status line reports each event, and the release event comes from `Connections.onReleased`.
2. Click **Emit greeting()**: both labels update. Click **Disconnect handleGreeting()** and emit again: only `onGreeting` updates. Reconnect to bring the second label back.
3. Click the card 3 panel: height, color and description change; `onWidthChanged` also fires because `width` is bound to `height + 80`.
4. Click **Send N to C++**: the label shows the value received by `Receiver`, and the terminal logs each step of the C++ chain.

---

## 11. Common Pitfalls

| Pitfall | Problem | Solution |
|---------|---------|----------|
| **Old `Connections` syntax** | `onSignal: { ... }` assignment form is deprecated in Qt 6 | Use `Connections { function onSignal(params) { ... } }` |
| **Wrong parameter order/type** | Signal sends `(x, y)` but handler treats them as `(y, x)` | Match declaration order and types; omit trailing parameters you don't need, but don't reorder them |
| **Forgetting `Q_OBJECT`** | Signals/slots don't work; moc does not generate meta-object data | Add `Q_OBJECT` and make sure the header is processed by moc (listed in CMake `SOURCES`) |
| **Wrong `Connections.target`** | Listening to `sender` for `received()` (emitted by `receiver`) | Point `target` at the actual emitter of the signal |
| **Object destroyed / wrong lifetime** | Crash or no delivery if a C++ object dies before the QML engine or connection | Declare C++ objects before the engine; rely on automatic disconnect when a `QObject` receiver dies; save `QMetaObject::Connection` to disconnect explicitly |
| **Signal or handler name typo** | C++/QML wiring silently does nothing | Use `&Class::signal` pointer syntax for compile-time checking in C++; check QML handler names with `qmllint` |
| **Emitting in constructor** | Listeners are not connected yet | Emit after construction completes, from a slot/event/timer |
| **`hoverEnabled` left `false`** | `MouseArea.entered`/`exited` and hover movement never fire | Set `hoverEnabled: true` on the `MouseArea` |
| **Duplicate `connect()` calls** | Repeating a connection inside a click handler or repeated setup invokes the slot multiple times | Connect once in `Component.onCompleted`; disconnect before reconnecting or track connection state |
| **Disconnecting an anonymous lambda** | Inline lambda has no reference to pass to `disconnect()` | Store the function in a variable/property and disconnect that reference |
| **Custom signal name collides with a built-in** | Redeclaring a built-in name such as `editingFinished` on `TextField` is an error/conflict | Use the built-in signal or a distinct name such as `submitted` |
| **Blocking the GUI in a handler/slot** | Signal handlers run on the GUI thread; long work freezes animations and input | Keep handlers fast; offload long work to a worker thread or async API |
| **Expecting a signal to return a value** | Signals are notifications; they have no return type | Use a method or property when you need a result |
| **Forgetting to expose a C++ object to QML** | `Connections { target: receiver }` has no target and no handler runs | Add `setContextProperty("receiver", &receiver)` before loading QML (or register a QML type in topic 04) |

---

## 12. Key Takeaways

| Concept | Rule |
|---------|------|
| **Signals** | Declare under `signals:`, no return type, emit with `emit` |
| **Slots** | Any function can be a slot with `public slots:` or `Q_INVOKABLE` (the latter is for QML-callable methods that aren't slots) |
| **Connection** | `QObject::connect(sender, &Sender::sig, receiver, &Receiver::slot)` — compile-time checked |
| **QML handler** | `onSignalName: params => { ... }` or `onSignalName: function(params) { ... }` |
| **QML property signal** | Every QML property gets `on<PropertyName>Changed` automatically |
| **QML `Connections`** | `Connections { target: object; function onSignalName(params) { ... } }` — use for foreign/C++ signals and conditional listening |
| **QML programmatic connection** | `signal.connect(method)` / `signal.disconnect(method)` — remember to store lambdas you want to disconnect |
| **Crossing boundary** | C++ signals → QML `Connections`; QML signals/calls → C++ slots or `Q_INVOKABLE` methods |
| **Data flow** | Signals can carry any number of typed parameters, but never return data |
| **MOC** | `Q_OBJECT` plus moc processing is mandatory for C++ signal/slot classes |

---

## References

- [Qt Signals & Slots Documentation](https://doc.qt.io/qt-6/signalsandslots.html)
- [QML Connections](https://doc.qt.io/qt-6/qml-qtqml-connections.html)
- [Interacting with QML Objects from C++](https://doc.qt.io/qt-6/qtqml-cppintegration-interactqmlfromcpp.html)
- [QML Signal and Handler Event System](https://doc.qt.io/qt-6/qtqml-syntax-signals.html)

---

**Previous:** [chapter 13 — QML and C++ Communication](../README.md)  
**Next:** [02 — Context Property and Invokable](../02.Context_Property_and_Invokable/README.md)
