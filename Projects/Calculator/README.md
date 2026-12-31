# Calculator — Gemy Calculator

> **Project type:** Qt 6 Quick desktop app with a QML frontend and a small C++ backend.
>
> **Goal:** build a working calculator that demonstrates the QML ↔ C++ bridge — a QML keypad updates a display, and pressing `=` calls a C++ `Q_INVOKABLE` method that evaluates the expression and returns a result.

This project is part of [Projects](../README.md).

---

## Overview

Gemy Calculator is a compact calculator window with a dark display and a 4×4 button grid. The user builds an arithmetic expression by pressing number and operator buttons; the expression is shown on the lower line of the display, and the last result stays visible on the upper line.

The QML side (`Main.qml`) owns the UI state (`inputNumber`, `result`) and the custom `MButton` component. When the user presses `=`, QML calls `backend.processExpression(inputNumber)`. `CalculatorBackend` is a C++ `QObject` exposed to QML as the context property `backend`; it evaluates the expression with `QJSEngine` and returns the result as a `QString`.

```text
┌──────────────────────────────┐
│              last result  ── │  result (small text)
│ ──────────────────────────── │
│                   5+3*2   ── │  inputNumber (large text)
├──────────────────────────────┤
│  7     8     9     /         │
│  4     5     6     *         │
│  1     2     3     -         │
│  0     C     =     +         │
└──────────────────────────────┘
```

---

## Features

- **Basic arithmetic:** `+`, `-`, `*`, `/`, using JavaScript precedence when evaluated.
- **Dual-line display:** previous result at the top, current expression at the bottom.
- **Button grid:** `7 8 9 /`, `4 5 6 *`, `1 2 3 -`, `0 C = +`.
- **Clear (`C`):** resets both `inputNumber` and `result`.
- **Evaluate (`=`):** sends the expression to the C++ backend, stores the returned result, and clears the input for the next calculation.
- **Custom `MButton` component:** reusable button with `btnText` alias, `btnClicked` signal, hover/press colours, hover scale (`1.05`) and smooth `Behavior` animations.
- **C++ backend:** `CalculatorBackend::processExpression()` is `Q_INVOKABLE` and exposed through `QQmlContext::setContextProperty("backend", &backend)`.
- **Fixed presentation:** 300×420 `Window`, dark display rectangle, 4-column `GridLayout` keypad.

---

## Project structure

```text
Calculator/
├── CMakeLists.txt          # CMake project, executable appCalculator, QML module Calculator
├── main.cpp                # Starts QGuiApplication, exposes backend, loads Calculator/Main
├── Main.qml                # Calculator window, display, properties and keypad layout
├── MButton.qml             # Reusable custom button component (btnText / btnClicked)
├── calculatorbackend.hpp   # CalculatorBackend QObject declaration and Q_INVOKABLE API
├── calculatorbackend.cpp   # CalculatorBackend implementation using QJSEngine
└── README.md
```

---

## How it works

### 1. Expose the C++ backend (`main.cpp`)

```cpp
CalculatorBackend backend;
engine.rootContext()->setContextProperty("backend", &backend);
engine.loadFromModule("Calculator", "Main");
```

`backend` is now a global context property visible to every QML expression. `backend` lives on the stack in `main()`, which is safe because QML is destroyed before `main()` returns.

### 2. Backend evaluation (`calculatorbackend.cpp`)

```cpp
QString CalculatorBackend::processExpression(QString expr)
{
    QJSEngine engine;
    QJSValue result = engine.evaluate(expr);
    // debug logging with std::cout ...
    return result.toString();
}
```

`QJSEngine` evaluates the expression using JavaScript syntax and converts the value to a string for QML. Because the keypad only inserts digits and the four operators, valid input is a simple arithmetic expression such as `5+3*2`.

### 3. QML state (`Main.qml`)

| Property | Initial value | Role |
|---|---|---|
| `inputNumber` | `""` | Current expression shown on the big lower line; each numeric/operator button appends to it |
| `result` | `"0"` | Last evaluated value shown on the small upper line |

Each `MButton` appends to `inputNumber`, except:

```qml
MButton { btnText: "C"; onBtnClicked: { inputNumber = ""; result = "0" } }

MButton { btnText: "="; onBtnClicked: {
    result = backend.processExpression(inputNumber)
    inputNumber = ""
} }
```

### 4. Custom button component (`MButton.qml`)

`MButton` is a reusable QML component built from an `Item` root containing a `Rectangle` and a `MouseArea`:

- `property alias btnText: btnTxtId.text` — lets the parent set the label.
- `signal btnClicked()` — emitted from the `MouseArea.onClicked` handler and handled by `onBtnClicked` in `Main.qml`.
- `MouseArea` with `hoverEnabled: true` gives `containsMouse` and `pressed` states.
- `Behavior on scale` uses a `SpringAnimation`; `Behavior on color` uses a `ColorAnimation`.

### 5. Interaction flow

```text
Press "7"       → inputNumber = "7"
Press "+"       → inputNumber = "7+"
Press "3"       → inputNumber = "7+3"
Press "*"       → inputNumber = "7+3*"
Press "2"       → inputNumber = "7+3*2"
Press "="       → backend.processExpression("7+3*2") → result = "13"
                inputNumber cleared, result "13" remains above the display
Press "C"       → inputNumber = "", result = "0"
```

---

## Build and run

### Requirements

- Qt 6.8 or newer (the project uses `qt_standard_project_setup(REQUIRES 6.8)` and `engine.loadFromModule`)
- CMake 3.16+
- Qt modules: `Qt6::Quick` plus the QML imports `QtQuick.Controls` and `QtQuick.Layouts`
- A C++ compiler with C++17 support

### Command line (Linux / Ninja)

```bash
cmake -S Projects/Calculator -B /tmp/build-calculator \
      -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-calculator
/tmp/build-calculator/appCalculator
```

Using a Makefile generator instead of Ninja works too — omit `-G Ninja`. You can also open `Projects/Calculator/CMakeLists.txt` in Qt Creator and press **Run**.

---

## Key files and APIs

| File | What to look at |
|---|---|
| `main.cpp` | `CalculatorBackend backend;`, `setContextProperty("backend", &backend)`, `engine.loadFromModule("Calculator", "Main")` |
| `calculatorbackend.hpp` | `Q_OBJECT`, `Q_INVOKABLE QString processExpression(QString expr)` |
| `calculatorbackend.cpp` | `QJSEngine engine; engine.evaluate(expr); result.toString()` |
| `Main.qml` | `inputNumber` / `result` properties, `GridLayout` with `columns: 4`, button handlers |
| `MButton.qml` | `btnClicked` signal, `btnText` alias, `MouseArea` hover/press states, `SpringAnimation` |
| `CMakeLists.txt` | `qt_add_executable(appCalculator main.cpp)`, `qt_add_qml_module(appCalculator URI Calculator ...)` |

---

## Notes and limitations

- **Not a full expression parser.** `QJSEngine::evaluate()` evaluates JavaScript; it is fine for this keypad's digits/operators but is not a secure or strict arithmetic validator for arbitrary user input.
- **No error handling for invalid expressions.** Pressing `=` on an incomplete expression (such as `5+`) or appending an operator twice produces whatever `QJSEngine` returns (for example an error string or `undefined`). Validate or wrap expressions if extending the calculator.
- **No decimal point, parentheses, backspace, keyboard input, history, or sign toggle** yet — only the buttons shown in the grid.
- **Operator behaviour follows JavaScript precedence:** `2+3*4` returns `14`, not `20`.
- **Debug output:** `calculatorbackend.cpp` prints the expression and result to stdout with `std::cout`; remove that for a production app.
- **UI is intentionally small and simple:** display preferred width/height are fixed in QML, while the window itself is a 300×420 `Window`.
- This project uses the context-property approach. For registered QML types (`QML_ELEMENT` / `QML_SINGLETON`) and `Q_PROPERTY` bindings, see [chapter 13 — QML and C++ Communication](../../13.QML_CPP_Communication/README.md) and the [Task Manager app](../../13.QML_CPP_Communication/05.Task_Manager_App/README.md).

---

## Related chapters

- [08 — Positioners, Layouts and Model/View](../../08.Positioners_Layouts_ModelView/README.md) — `GridLayout` and `Layout.*` sizing
- [09 — Qt Quick Controls](../../09.QuickControls/README.md) — control basics and custom component patterns
- [13 — QML and C++ Communication](../../13.QML_CPP_Communication/README.md) — context properties, `Q_INVOKABLE`, signals and registered types

---

**Parent:** [Projects](../README.md)
