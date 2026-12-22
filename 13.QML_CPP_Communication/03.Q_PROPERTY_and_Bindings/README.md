# 03 — Q_PROPERTY and Bindings

> **Goal:** expose C++ state to QML as a reactive property with `Q_PROPERTY` (`READ`, `WRITE`, `NOTIFY`, `FINAL`), let QML bindings update themselves automatically, and write values back from QML into the C++ setter.

**The one-sentence version:**

> A `Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)` makes a C++ value look like a native QML property: QML reads call the getter, QML writes call the setter, and the `NOTIFY` signal tells every binding that read the property to re-evaluate.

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

QML’s biggest convenience is **reactive binding**: write `text: "Value: " + counter.value`, and when `value` changes the text updates automatically. To get that same reactivity from a C++ object, declare the value as a **`Q_PROPERTY`**:

```cpp
class Counter : public QObject
{
    Q_OBJECT
    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)
    ...
public:
    int value() const;
    void setValue(int value);
signals:
    void valueChanged(int value);
private:
    int m_value = 0;
};
```

```cpp
int Counter::value() const { return m_value; }

void Counter::setValue(int value)
{
    if (m_value == value)
        return;
    m_value = value;
    emit valueChanged(m_value);
}
```

Exposed to QML with `setContextProperty("counter", &counter)`, it behaves like any QML property:

```qml
Label { text: "counter.value = " + counter.value }  // READ + NOTIFY binding
Slider { onMoved: counter.value = Math.round(value) } // WRITE calls setValue()
Button { onClicked: counter.increment() }            // Q_INVOKABLE
```

```text
C++ side                                          QML side
────────                                          ────────
setValue(42)                                      Label { text: "Value: " + counter.value }
  ├─ guard: 42 != m_value                             ▲
  ├─ m_value = 42                                     │ binding re-evaluates
  └─ emit valueChanged(42) ───────────────────────►   │
                                                    Connections { onValueChanged } also runs

QML: counter.value = 25  ─────────────────────────► setValue(25)
```

### `Q_PROPERTY` syntax

```cpp
Q_PROPERTY(type name READ getter WRITE setter NOTIFY signal)
```

| Clause | Required? | Purpose |
|---|---|---|
| `type name` | ✅ | The property’s C++ type and QML name |
| `READ getter` | ✅ | Const getter called when QML reads `obj.name` |
| `WRITE setter` | optional | Setter called when QML writes `obj.name = x`; omit for read-only |
| `NOTIFY signal` | strongly recommended | Signal emitted when the value changes; makes bindings reactive |
| `FINAL` | optional (Qt 6) | Prevents derived classes from overriding the property |
| `CONSTANT` | optional | Value never changes after construction (no `NOTIFY` needed) |

Read-only computed properties use `READ` + `NOTIFY` and no `WRITE`:

```cpp
Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)
int Counter::doubled() const { return m_value * 2; }
```

### Why `NOTIFY` matters

Without `NOTIFY`, QML can still read and write the property, but **bindings never know when C++ changes it**:

```text
C++ m_value changes, no signal emitted
QML binding text: "Value: " + counter.value stays stale forever
```

With `NOTIFY`:

1. QML records that the binding read `counter.value`.
2. `setValue()` emits `valueChanged()`.
3. QML re-evaluates every binding that depended on `counter.value` (and any computed property sharing that signal, like `doubled`).
4. The UI updates — no manual refresh code.

### Read-only vs read/write

| Declaration | QML read | QML write | When to use |
|---|---|---|---|
| `READ value WRITE setValue NOTIFY valueChanged` | ✅ | ✅ (calls `setValue`) | User-editable or two-way state |
| `READ value NOTIFY valueChanged` | ✅ | ❌ | Computed or backend-owned state |
| `READ value CONSTANT` | ✅ | ❌ | Fixed value (e.g. version string) |
| `READ value WRITE setValue` (no `NOTIFY`) | ✅ | ✅ (no binding refresh) | Avoid for dynamic values |

---

## 2. Key properties and API

### `Counter` — the example’s public API

| C++ member | Kind | QML access |
|---|---|---|
| `Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)` | read/write property | `counter.value` (get), `counter.value = 25` (set), `onValueChanged` |
| `Q_PROPERTY(int step READ step WRITE setStep NOTIFY stepChanged FINAL)` | read/write property | `counter.step`, `counter.step = 5`, `onStepChanged` |
| `Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)` | read-only computed property | `counter.doubled` |
| `Q_INVOKABLE void increment();` | invokable method | `counter.increment()` |
| `Q_INVOKABLE void decrement();` | invokable method | `counter.decrement()` |
| `Q_INVOKABLE void reset();` | invokable method | `counter.reset()` |
| `int value() const;` | READ getter | called by QML reads |
| `void setValue(int value);` | WRITE setter | called by QML writes and C++ methods |
| `int step() const;` / `void setStep(int step);` | READ/WRITE | step size property |
| `int doubled() const;` | READ getter | computed value `value * 2` |
| `void valueChanged(int value);` | NOTIFY signal | re-evaluates bindings, delivered to `Connections` |
| `void stepChanged(int step);` | NOTIFY signal | updates step bindings |

### QML API used to drive the example

| QML construct | Purpose |
|---|---|
| `Label { text: "2 × " + counter.value + " = " + counter.doubled }` | Multi-property binding; re-evaluates on `valueChanged` |
| `Binding { target: valueSlider; property: "value"; value: counter.value }` | Keeps a control in sync with a C++ property without breaking user interaction |
| `Slider { onMoved: counter.value = Math.round(value) }` | QML write → C++ `setValue()` |
| `Rectangle { width: parent.width * ... counter.value ... }` | Visual binding driven by C++ state |
| `Button { onClicked: counter.increment() }` | Invokable method call into C++ |
| `Connections { target: counter; function onValueChanged(value) { ... } }` | Direct observation of the NOTIFY signal |
| `Connections { target: counter; function onStepChanged(step) { ... } }` | Observe the second property’s signal |

---

## 3. Signals, methods and handlers

### Binding lifecycle in the example

```text
Initial load
  ├─ Label reads counter.value      → records dependency on valueChanged
  ├─ Label reads counter.doubled    → records dependency on valueChanged
  ├─ Rectangle width reads counter.value → records dependency
  └─ Binding reads counter.value    → records dependency

User clicks "+ step"
  └─ QML: counter.increment()
       └─ C++: setValue(m_value + m_step)
            ├─ guard passes
            ├─ m_value changes
            ├─ emits valueChanged(newValue)
            │    ├─ every binding above re-evaluates
            │    └─ Connections.onValueChanged(value) runs
            └─ (step did not change → stepChanged is NOT emitted)

User drags the slider
  └─ Slider.onMoved → counter.value = Math.round(value)
       └─ QML property write → C++ Counter::setValue(...)
            └─ same emit → every binding and Connections update
```

### `Binding` element vs a plain property binding

A plain `Slider { value: counter.value }` starts as a binding, but as soon as the user drags the slider, the control writes to its own `value` internally and the binding is removed. The `Binding` element reinstalls the dependency declaratively:

```qml
Slider {
    id: valueSlider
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
```

Result: C++ changes move the slider; dragging the slider writes to C++; no binding loops because `setValue()` emits only on actual change.

### Reading the NOTIFY signal directly

Bindings hide the signal, but it is still an ordinary Qt signal. The example records the last event in a status card:

```qml
Connections {
    target: counter
    function onValueChanged(value) {
        root.eventText = "valueChanged(" + value + ") arrived — bindings have already refreshed."
    }
    function onStepChanged(step) {
        root.eventText = "stepChanged(" + step + ") arrived."
    }
}
```

This is useful for side effects (sound, logging, triggering another C++ call) that should not be part of a binding expression.

### Guarding the setter

```cpp
void Counter::setValue(int value)
{
    if (m_value == value)
        return;              // no change → no signal → no wasted work

    m_value = value;
    emit valueChanged(m_value);
}
```

Without the guard, assigning the same value re-emits `valueChanged`, causing needless binding evaluations. In a two-way binding (slider + C++ property), missing the guard can create feedback loops or jitter.

### Computed property shares a NOTIFY signal

```cpp
Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)
int Counter::doubled() const { return m_value * 2; }
```

`doubled` reuses `valueChanged` because it is derived from `value`. No separate setter, no separate signal, no sync bug possible.

---

## 4. How the example is built

```text
03.Q_PROPERTY_and_Bindings/
├── README.md
└── example/
    ├── CMakeLists.txt   # Qt6::Quick, QuickControls2, QuickLayouts; QML_FILES Main.qml; SOURCES Counter.h/.cpp
    ├── main.cpp         # Counter counter; declared before engine; setContextProperty("counter", &counter)
    ├── Counter.h        # Q_PROPERTY value/step/doubled; getters, setters, invokables, signals
    ├── Counter.cpp      # guarded setters, emit NOTIFY, increment/decrement/reset
    └── Main.qml         # 3 cards: READ+NOTIFY bindings, WRITE slider/buttons, NOTIFY Connections
```

### Window layout

| Card | Demonstrates | What you can do |
|---|---|---|
| **1 · READ + NOTIFY** | Three bindings: `counter.value`, a computed label using `value` + `doubled` | Change the value from the slider/buttons in card 2 and watch all labels update automatically |
| **2 · WRITE** | Slider writes `counter.value`; `− step`, `+ step`, `Reset`, step buttons `1`/`5`/`10`; animated bar bound to value | Drag slider, click step buttons, pick a step size, reset; each action goes through `setValue()`/`setStep()` |
| **3 · NOTIFY signal** | `Connections` listening to `valueChanged` and `stepChanged` | Watch the purple status box report the signal that just fired |

### Control/state ownership

```text
                     Counter (C++ QObject, single source of truth)
                     ├─ m_value : int = 0
                     ├─ m_step  : int = 1
                     └─ Q_PROPERTY value / step / doubled
                              ▲
        READ / NOTIFY         │          WRITE (setValue / setStep)
   ┌──────────────────────────┴───────────────────────────┐
   │                                                      │
   Labels, bar, doubled                      Slider.onMoved, step buttons
   (bindings re-evaluate)                    C++ invokables: increment/decrement/reset
```

All state lives in the C++ `Counter`. QML never keeps a copy; it reads through getters and writes through setters. There is no manual `refresh()` anywhere.

---

## 5. Example in this folder

| File | Role |
|---|---|
| [`example/CMakeLists.txt`](example/CMakeLists.txt) | Build script — executable `appQPropertyBindingsExample`, module URI `QPropertyBindingsExample` |
| [`example/main.cpp`](example/main.cpp) | Declares `Counter` before the engine, exposes it with `setContextProperty("counter", &counter)` |
| [`example/Counter.h`](example/Counter.h) | `Q_PROPERTY` declarations with `READ`/`WRITE`/`NOTIFY`/`FINAL` and comments explaining each clause |
| [`example/Counter.cpp`](example/Counter.cpp) | Guarded setters, NOTIFY emissions, invokable actions |
| [`example/Main.qml`](example/Main.qml) | Bindings, two-way slider, step buttons, progress bar and `Connections` |

### Build and run

```bash
cd 13.QML_CPP_Communication/03.Q_PROPERTY_and_Bindings/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appQPropertyBindingsExample
```

The terminal logs every setter call: `[Counter] value → 1`, `[Counter] step → 5`, etc.

---

## 6. Line by line

| Line / construct | What it does |
|---|---|
| `Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)` | Declares the writable reactive property `value`; `FINAL` blocks overriding |
| `Q_PROPERTY(int step READ step WRITE setStep NOTIFY stepChanged FINAL)` | Second writable reactive property |
| `Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)` | Read-only computed property sharing `valueChanged` as its notify signal |
| `int value() const { return m_value; }` | READ getter — called whenever QML evaluates `counter.value` |
| `if (m_value == value) return;` | Guard: no signal when value is unchanged |
| `m_value = value; emit valueChanged(m_value);` | Update storage then notify QML |
| `emit valueChanged(m_value);` | Re-evaluates all bindings that depended on `value` or `doubled` |
| `setStep`: `if (step < 1) step = 1;` | Clamps invalid user input from QML to keep the step positive |
| `void Counter::increment() { setValue(m_value + m_step); }` | Invokable reuses setter so guard + NOTIFY stay centralized |
| `int Counter::doubled() const { return m_value * 2; }` | Computed property getter; no storage to keep in sync |
| `engine.rootContext()->setContextProperty("counter", &counter);` | Publishes the `Counter` to QML in `main.cpp` |
| `Text`/`Label { text: counter.value }` (inside the card) | Binding: QML records dependency on `valueChanged` |
| `Binding { target: valueSlider; property: "value"; value: counter.value }` | Two-way sync for the slider without breaking on user drag |
| `onMoved: counter.value = Math.round(value)` | QML write → C++ `setValue()` |
| `width: parent.width * Math.max(0, Math.min(100, counter.value)) / 100` | Visual binding driven by the C++ property |
| `Connections { target: counter; function onValueChanged(value) { ... } }` | Direct listener on the NOTIFY signal |
| `Connections { target: counter; function onStepChanged(step) { ... } }` | Direct listener on the second property's signal |
| `Button { checkable: true; checked: counter.step === 1; onClicked: root.setStep(1) }` | Step selector button; `checked` binding reads `counter.step` |

---

## 7. Common mistakes

- ❌ **Omitting `NOTIFY`.** The property reads and writes, but QML bindings never refresh when C++ changes it. The UI drifts out of sync silently.
- ❌ **Forgetting to emit the NOTIFY signal in the setter.** Same symptom — bindings don’t know the property changed. Also check that you emit *after* updating the member.
- ❌ **Emitting `NOTIFY` without a guard.** Re-emitting for identical values churns bindings and can cause loops with two-way controls.
- ❌ **Emitting the wrong signal.** If `doubled` uses `valueChanged`, fine; if you add a property with its own signal, remember to emit that one too.
- ❌ **Making `value()` non-const.** READ getters should be `const`; QML and Qt’s meta-object system expect read access not to mutate the object.
- ❌ **Name collision between property and getter/setter.** Keep QML property names (declared in `Q_PROPERTY`) distinct from method names or follow the standard `value`/`value()`/`setValue()` convention.
- ❌ **Using a plain `value: counter.value` binding on an input control.** User drags break the binding. Use the `Binding` element or explicit `onMoved`/`onValueChanged` writes (see §3).
- ❌ **Missing `WRITE` when QML should set the property.** QML logs `Cannot assign to non-existent property` / read-only error. Add `WRITE` or remove the assignment.
- ❌ **Exposing a property but no QML access to the object.** Registering `Q_PROPERTY` does nothing until the instance is visible to QML (context property, `QML_ELEMENT`, or returned from another property/method).
- ❌ **Declaring `Q_PROPERTY` but forgetting `Q_OBJECT`.** moc won’t process the class; the property is unknown to QML and compile/link or runtime errors follow.
- ❌ **Mixing C++ direct mutations without emitting NOTIFY.** Any C++ code that changes `m_value` directly (not via `setValue`) must also emit `valueChanged()` — better: always mutate through the setter.
- ❌ **Expecting `CONSTANT` properties to update.** `CONSTANT` tells QML the value never changes; using it on mutable state gives stale bindings.
- ❌ **Using floating-point equality without tolerance for `double`/`qreal` properties.** `if (m_value == value)` is fine for integers; for floats, consider `qFuzzyCompare`.
- ❌ **Using C++ `Q_PROPERTY` for huge data or per-item models.** Properties are for scalar/selected state; lists of items belong in a model (`QVariantList` or `QAbstractItemModel`, topic 05 and later Model/View chapter).

---

## 8. Exercise

1. Add a read-only `Q_PROPERTY(int squared READ squared NOTIFY valueChanged FINAL)` returning `m_value * m_value`; bind a label to `counter.squared`.
2. Add a `Q_PROPERTY(int minimum READ minimum WRITE setMinimum NOTIFY minimumChanged FINAL)` and clamp `value` in `setValue` using it; show min/max inputs in QML.
3. Remove the `if (m_value == value) return;` guard and observe what happens when dragging the slider or pressing `Reset` twice — restore the guard.
4. Add a QML `SpinBox` bound to `counter.value` with a `Binding`; verify both directions.
5. Create a C++ `QTimer` in `Counter` that calls `increment()` every second, controlled by a `Q_PROPERTY(bool running ...)`; watch labels/bar animate.
6. **Stretch:** refactor `Counter` to use `QML_ELEMENT` (topic 04) and replace `setContextProperty` with `Counter { id: counter }` in `Main.qml`. Which changes in `main.cpp` and `CMakeLists.txt` are needed?

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **What does `Q_PROPERTY` actually do?** | Registers the property and its accessors in Qt’s meta-object data, so QML (and `QMetaProperty`, `qmlRegisterType`, bindings) can discover it by name. |
| **Why doesn’t my QML label update when C++ changes the value?** | The property probably lacks `NOTIFY`, or the setter changes the member without emitting the notify signal. Add/emit `valueChanged()`. |
| **Do I need a setter if the property is read-only?** | No — omit `WRITE` and expose only `READ` + `NOTIFY` (or `CONSTANT`). |
| **Is `NOTIFY` required?** | Not syntactically, but without it QML bindings do not update when C++ changes the value. Use it for any changing property. |
| **What is the difference between a `Q_PROPERTY` and a plain getter function?** | A property participates in QML binding/dependency tracking; a getter (`Q_INVOKABLE int value()`) is just a function call and has no automatic reactivity. |
| **Can QML write to a C++ property directly?** | Yes — `counter.value = 42` invokes `setValue(42)` if `WRITE` is declared and the object is writable. |
| **What does `FINAL` do?** | Prevents derived classes from re-declaring/overriding the property; recommended in Qt 6 for performance and predictable metadata. |
| **How does QML know which property a binding depends on?** | When the binding expression evaluates, the engine records property reads; the `NOTIFY` signal of each read property is connected to re-evaluation. |
| **Why use `Binding` with a `Slider` instead of `value: counter.value`?** | Internal control writes (dragging) remove ordinary bindings. The `Binding` element re-establishes the dependency while `onMoved` writes the value back. |
| **Can several properties share one NOTIFY signal?** | Yes — a computed property like `doubled` can reuse `valueChanged` because it is derived from `value`. Emit the signal whenever any of them changes. |
| **Does QML call the getter every time the binding re-evaluates?** | Yes. Getters should be cheap and side-effect free. |

---

**Previous:** [02 — Context Property and Invokable](../02.Context_Property_and_Invokable/README.md)  
**Next:** [04 — QML Types and Singletons](../04.QML_Types_and_Singletons/README.md)
