
# Gemy Calculator

A simple **calculator application** built using **Qt Quick (QML)** for the frontend and **C++** for the backend.  
It supports basic arithmetic operations with a clean, fixed-size display and interactive buttons.

---

## Features

- Supports basic arithmetic operations: `+`, `-`, `*`, `/`.
- Input screen shows the **current expression** typed by the user.
- Result screen shows the **last calculated result**.
- `C` button clears both input and result.
- `=` button evaluates the expression using a **C++ backend**.
- Fixed display screen and responsive buttons.
- Custom button component `MButton` used for smooth UI behavior.
- Works in a desktop environment using **Qt Quick Controls 2**.

---

## Project Structure

```

Calculator/
├── main.cpp               # Entry point; sets up QML engine and backend
├── Main.qml               # QML frontend (UI)
├── MButton.qml            # Custom button component for calculator buttons
├── calculatorbackend.h    # C++ backend header
├── calculatorbackend.cpp  # C++ backend implementation
└── resources.qrc          # QML resource file (optional, for qrc system)

````

---

## User Interface (UI)

- The **display screen** is a `Rectangle` at the top of the window:
  - Shows **last result** in smaller font on top.
  - Shows **current input** in larger font at the bottom.
  - A separator line visually divides input and result.

- The **button grid** is arranged in a `GridLayout`:
  - 4 columns for numbers and operators.
  - Row 1: `7 8 9 /`
  - Row 2: `4 5 6 *`
  - Row 3: `1 2 3 -`
  - Row 4: `0 C = +`

- Buttons append to `inputNumber` or trigger **backend evaluation** (`=`).

---

## How It Works

### 1. Frontend (QML)
- Handles user interaction with buttons.
- Updates properties:
  - `inputNumber` → current typed expression.
  - `result` → last evaluated result.

### 2. Backend (C++)
- Exposed to QML as `backend`.
- Provides the function:

```cpp
QString processExpression(QString expr);
````

* Uses **QJSEngine** to evaluate the expression safely:

```cpp
QJSEngine engine;
QJSValue result = engine.evaluate(expr);
return result.toString();
```

* QML calls this function when the user presses `=`.

### 3. Flow Example

1. User types: `7 + 3 * 2`
2. `inputNumber` = `"7+3*2"`
3. Press `=`
4. QML calls `backend.processExpression("7+3*2")`
5. Backend returns `"13"`
6. `result` updated in QML
7. `inputNumber` cleared for new entry

---

## How to Run

1. Open the project in **Qt Creator**.
2. Ensure all QML files (`Main.qml`, `MButton.qml`) and backend C++ files are included.
3. Build the project.
4. Run the executable.
5. Use buttons to type numbers and operators.
6. Press `=` to calculate, `C` to clear.

---

## Example Usage

```
Input: 5 + 8 / 2
Press "="
Result: 9
```

* Previous result remains visible above input.
* Current input is cleared for next calculation.

---

## Notes

* **Fixed Display Size:** The screen does not resize with window resizing.
* **Custom Button Component:** `MButton.qml` handles hover scaling and click signals.
* **Safe Backend Evaluation:** Expressions are evaluated using `QJSEngine`.
* Can be extended for:

  * Decimal numbers
  * Parentheses
  * Advanced functions (sqrt, pow, etc.)

---


