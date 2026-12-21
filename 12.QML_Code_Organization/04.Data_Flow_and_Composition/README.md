# 04 — Data Flow and Composition

> **Goal:** compose components so that state lives in one place (the screen), data flows down as properties, and user actions flow up as signals — with no sibling reaching into another sibling.

**The one-sentence version:**

> A screen owns its state, passes read-only data down to its children as properties, and listens to signals coming up; children never access each other and never mutate a parent's state directly, which keeps each component independent and easy to reason about.

This topic is part of [chapter 12 — QML Code Organization and Design Structure](../README.md).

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

Composition is how small components become a screen: the screen owns child components and arranges them. The important design question is not *where the components are placed* but *who owns the data and how it moves*.

The pattern used throughout organized QML code is **one-way data flow**:

```text
                  ┌──────────────────────────────┐
                  │        CounterScreen         │
                  │   property int count: 0      │  ← single source of truth
                  └───────┬──────────────▲───────┘
             data DOWN    │              │    events UP
        (property: count) │              │ (signals: increment, decrement, reset)
                          ▼              │
              ┌──────────────────┐   ┌────────────────────┐
              │  CounterDisplay  │   │  CounterControls   │
              │  read-only view  │   │  stateless buttons │
              └──────────────────┘   └────────────────────┘
```

### The three rules of one-way data flow

1. **The screen owns the state.** `CounterScreen.count` is the only place the number lives. If two components need the same value, the screen holds it and passes it to both — there is no duplicated copy to keep in sync.
2. **Data goes down through properties.** `CounterDisplay` receives `count: screen.count`. Because the property is bound in the parent, the display updates automatically whenever the screen's count changes.
3. **Events go up through signals.** `CounterControls` has buttons and emits `increment()`, `decrement()`, `reset()`. The screen handles those signals and is the only code that mutates `count`.

Because of these rules, the two children do not know each other exists:

- `CounterDisplay` cannot change the counter — it has no buttons and no access to `screen` or `CounterControls`.
- `CounterControls` does not know the current value — it only receives booleans (`canDecrement`, `canReset`) saying which actions are allowed.
- Replacing `CounterDisplay` with a graph, or `CounterControls` with a slider, touches only the screen's composition block; the other child keeps working unchanged.

### Presentational vs stateful components

| Role | Example | Has state? | Has signals? | Knows other components? |
|---|---|---|---|---|
| **Screen / container** | `CounterScreen` | Yes — owns `count` | Handles child signals | Yes — composes its children |
| **Presentational component** | `CounterDisplay` | No — derived values only | No | No |
| **Stateless control component** | `CounterControls` | No | Yes — emits user intent | No (only receives booleans) |

This split is also what makes testing and previewing easy: `CounterDisplay` can be shown with any `count` in isolation; `CounterControls` can be previewed and its signals observed. No fake backend or sibling setup is required.

### Why not let siblings talk directly?

In QML, a sibling can technically reference another sibling's id if they share a file. That is convenient for tiny demos and a trap in real screens:

- The two components become coupled: renaming one id breaks the other component's binding.
- A change in one card can silently mutate another card; tracing a bug means reading both files.
- Neither component can be reused elsewhere without bringing the other one along.
- When the state later moves to C++ or a model, every cross-reference has to be rewritten.

The screen is the natural coordinator because it already knows all its children. Keep cross-child communication explicit: `screen` passes data down to each child and decides how one child's signal affects another's input.

### Binding direction: QML is one-way by default

When the screen writes `count: screen.count` on a child, QML creates a one-way binding: changes in `screen.count` flow into the child. The child **must not** write back to its `count` property, because that would overwrite the binding (and break the flow). If a child needs to request a change, it emits a signal; the parent updates its own state; the binding then pushes the new value down.

If two-way syncing is genuinely required, QML offers `Binding { property: ...; target: ... }` with `Binding.TwoWayBinding` — but in UI code it is almost always a smell that state ownership is unclear. In this chapter's pattern there is no two-way binding anywhere.

---

## 2. Key properties and API

### Roles and interfaces in the example

| Component | Role | Inputs (properties) | Outputs (signals / readonly) | Owns state? |
|---|---|---|---|---|
| `CounterScreen` | Screen / container | — | — | Yes: `property int count: 0` |
| `CounterDisplay` | Presentational | `property int count: 0` | `readonly property string parity` (derived) | No |
| `CounterControls` | Stateless controls | `property bool canDecrement: true`, `property bool canReset: true` | `signal increment()`, `signal decrement()`, `signal reset()` | No |

### Wiring table (what the screen does)

| Child | API | Direction | Screen binding / handler |
|---|---|---|---|
| `CounterDisplay` | `count` | data **down** | `count: screen.count` |
| `CounterControls` | `canDecrement` | data **down** | `canDecrement: screen.count > 0` |
| `CounterControls` | `canReset` | data **down** | `canReset: screen.count !== 0` |
| `CounterControls` | `increment()` | event **up** | `onIncrement: screen.count += 1` |
| `CounterControls` | `decrement()` | event **up** | `onDecrement: screen.count -= 1` |
| `CounterControls` | `reset()` | event **up** | `onReset: screen.count = 0` |

### Key QML mechanics

| Concept | How it appears here |
|---|---|
| One-way property binding | `CounterDisplay { count: screen.count }` — updates automatically, child never writes it |
| Derived readonly value | `readonly property string parity: count % 2 === 0 ? "even" : "odd"` inside `CounterDisplay` |
| Signal declarations | `signal increment()` etc. on `CounterControls` |
| Signal handlers | `onIncrement`, `onDecrement`, `onReset` on the `CounterControls` instance |
| State ownership | `property int count: 0` declared only on `CounterScreen` |
| Enabled-state as input | `canDecrement` / `canReset` passed down instead of the raw count |
| Child layout sizing | Screen gives display `fillWidth/fillHeight`, controls a fixed preferred width; both use `Layout.*` inside the screen's `RowLayout` |

---

## 3. Signals, methods and handlers

### Declaration and handlers

```qml
// CounterControls.qml — stateless: only declares signals and emits them
signal increment()
signal decrement()
signal reset()

Button {
    text: "+  Increment"
    onClicked: root.increment()
}
Button {
    text: "−  Decrement"
    enabled: root.canDecrement
    onClicked: root.decrement()
}
Button {
    text: "Reset"
    enabled: root.canReset
    onClicked: root.reset()
}
```

```qml
// CounterScreen.qml — the only place that mutates state
CounterControls {
    canDecrement: screen.count > 0
    canReset: screen.count !== 0

    onIncrement: screen.count += 1
    onDecrement: screen.count -= 1
    onReset: screen.count = 0
}
```

**Why not emit `decrement()` when the button is disabled?** Because the `Button` has `enabled: root.canDecrement`; disabled buttons do not emit `clicked`, and the screen also guards the state transition with `screen.count > 0`. Inputs and guards both express the rule, so the component does not need to know the bounds.

**Watching data changes inside a presentational component.** `CounterDisplay` animates its number when `count` changes by using the property change handler `onCountChanged: bounce.restart()` on its root, and a `SequentialAnimation` that scales `numberLabel` briefly. This is a pure visual reaction to incoming data — it never changes `count`. Property change handlers (`on<Property>Changed`) are the standard way to observe property updates without introducing another signal in the API.

**Derived values instead of duplicated state.** The parity text (`"3 is odd"`) is not stored anywhere; `parity` is a `readonly property` computed from `count`. When `count` changes, QML re-evaluates it and the label binding updates. Keeping derived data as bindings/readonly properties means there is no second state variable to keep synchronized.

---

## 4. How the example is built

### Project structure

```text
04.Data_Flow_and_Composition/
├── README.md
└── example/
    ├── CMakeLists.txt
    ├── main.cpp
    ├── Main.qml             # Window + explanation + CounterScreen
    ├── CounterScreen.qml    # owns `count`; composes display + controls
    ├── CounterDisplay.qml   # receives `count`, shows number/parity, animates
    └── CounterControls.qml  # stateless buttons; emits increment/decrement/reset
```

### Wiring diagram

```text
Main.qml (Window)
└── ColumnLayout
    ├── header labels
    └── CounterScreen (Rectangle)
        ├── property int count: 0
        └── RowLayout
            ├── CounterDisplay   ← count: screen.count              (data down)
            └── CounterControls  → canDecrement / canReset           (data down)
                                 → onIncrement/onDecrement/onReset   (events up)
```

### How to read the flow: click "+ Increment"

1. User clicks the increment `Button` in `CounterControls`.
2. The button calls `root.increment()`, emitting the `increment()` signal of the `CounterControls` instance.
3. `CounterScreen`'s `onIncrement` handler runs `screen.count += 1`.
4. The `CounterDisplay` binding `count: screen.count` updates; its `text: String(root.count)` binding updates; `onCountChanged` triggers the bounce animation; `parity` re-computes.
5. `CounterControls` receives updated `canDecrement`/`canReset` booleans because they are bound to `screen.count > 0` and `screen.count !== 0`.

At no step does either child reference the other, and the count is stored only once.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented QML sources below:

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#8-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

### `Main.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Data flow and composition.
// Goal  : show the one-way data flow pattern used in organized QML:
//
//        CounterScreen owns the state (`count`).
//          ├── CounterDisplay  ← receives `count` as a property (data goes DOWN)
//          └── CounterControls → emits increment/decrement/reset (events go UP)
//
//        CounterDisplay and CounterControls never reference each other. They
//        only talk to their parent screen. This makes the two components easy
//        to test, move or reuse independently.
// ============================================================================

// QtQuick: Window.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    width: 760
    height: 520
    minimumWidth: 520
    minimumHeight: 440
    visible: true
    title: qsTr("12.04 — Data Flow and Composition")
    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        Label {
            Layout.fillWidth: true
            text: "Data flow — state lives in the screen"
            color: "white"
            font.pixelSize: 21
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "CounterScreen owns `count`. CounterDisplay receives it as a property; CounterControls only emits signals. No sibling reaches into another sibling's id."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // The screen fills the remaining space and is the only owner of state.
        CounterScreen {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
```

### `CounterScreen.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition
// example / CounterScreen.qml
// ----------------------------------------------------------------------------
// The SCREEN that composes two child components and owns the state they share.
//
// Pattern (one-way data flow):
//
//        ┌─────────────────────────────┐
//        │ CounterScreen               │
//        │   property int count        │  ← single source of truth
//        └───────┬─────────────▲───────┘
//        props   │             │ signals
//        down    ▼             │ up
//        ┌───────────────┐  ┌───────────────┐
//        │ CounterDisplay│  │CounterControls│
//        │ (read-only)   │  │ (stateless)   │
//        └───────────────┘  └───────────────┘
//
// CounterDisplay cannot change the count; it only shows it.
// CounterControls cannot store the count; it only asks the screen to change it.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: screen

    radius: 16
    color: "#171a24"
    border.color: "#2f3547"
    border.width: 1

    // ------------------------------------------------------------------------
    // THE single source of truth for this screen
    // ------------------------------------------------------------------------
    property int count: 0

    // ------------------------------------------------------------------------
    // Layout: display on the left, controls on the right
    // ------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 24

        // DATA DOWN: `count` is passed as a property. CounterDisplay never
        // modifies it — the binding stays one-way.
        CounterDisplay {
            Layout.fillWidth: true
            Layout.fillHeight: true
            count: screen.count
        }

        // EVENTS UP: CounterControls has no state; it reports what the user did.
        CounterControls {
            Layout.preferredWidth: 240
            Layout.fillHeight: true

            // Props down: the controls only know whether an action is allowed,
            // not what the current count is.
            canDecrement: screen.count > 0
            canReset: screen.count !== 0

            // Signals up: the screen is the only place that mutates `count`.
            onIncrement: screen.count += 1
            onDecrement: screen.count -= 1
            onReset: screen.count = 0
        }
    }
}
```

### `CounterDisplay.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition
// example / CounterDisplay.qml
// ----------------------------------------------------------------------------
// A PRESENTATIONAL component: it receives data through its public property and
// draws it. It has no buttons and never changes `count` itself.
//
// A presentational component is easy to reason about because it only depends
// on the values passed into it.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    radius: 14
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    // ------------------------------------------------------------------------
    // Public input (data comes DOWN from CounterScreen)
    // ------------------------------------------------------------------------
    property int count: 0

    // Derived value computed locally from the input; still read-only.
    readonly property string parity: count % 2 === 0 ? "even" : "odd"

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width - 40
        spacing: 8

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: "CounterDisplay.qml"
            color: "#7c86a8"
            font.pixelSize: 12
        }

        // The number: given a small bounce whenever `count` changes.
        Label {
            id: numberLabel
            Layout.alignment: Qt.AlignHCenter
            text: String(root.count)
            color: "white"
            font.pixelSize: 76
            font.bold: true
        }

        Label {
            Layout.alignment: Qt.AlignHCenter
            text: root.count + " is " + root.parity
            color: "#7aa2f7"
            font.pixelSize: 14
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: "No state, no signals — only the `count` property passed down by the screen."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    // Property-change handler on `count`: replay the small bounce animation.
    // This reacts to the incoming data without changing any state.
    onCountChanged: bounce.restart()

    SequentialAnimation {
        id: bounce
        NumberAnimation { target: numberLabel; property: "scale"; to: 1.15; duration: 90 }
        NumberAnimation { target: numberLabel; property: "scale"; to: 1.0; duration: 120 }
    }
}
```

### `CounterControls.qml`

```qml
// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition
// example / CounterControls.qml
// ----------------------------------------------------------------------------
// A STATELESS control component: it has no `count` property and stores nothing.
// It only knows which actions are currently allowed and reports user intent
// through signals. The parent screen decides what to do with them.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: root

    radius: 14
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    // ------------------------------------------------------------------------
    // Public inputs (props down) — only what the buttons need to know
    // ------------------------------------------------------------------------
    property bool canDecrement: true
    property bool canReset: true

    // ------------------------------------------------------------------------
    // Public outputs (signals up) — the component says WHAT happened, not WHY
    // ------------------------------------------------------------------------
    signal increment()
    signal decrement()
    signal reset()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 10

        Label {
            Layout.fillWidth: true
            text: "CounterControls.qml"
            color: "#7c86a8"
            font.pixelSize: 12
        }

        Button {
            Layout.fillWidth: true
            text: "+  Increment"
            onClicked: root.increment()
        }

        Button {
            Layout.fillWidth: true
            text: "−  Decrement"
            enabled: root.canDecrement
            onClicked: root.decrement()
        }

        Button {
            Layout.fillWidth: true
            text: "Reset"
            enabled: root.canReset
            onClicked: root.reset()
        }

        // Spacer so the explanation sits at the bottom of the panel.
        Item { Layout.fillHeight: true }

        Label {
            Layout.fillWidth: true
            text: "Stateless: emits signals up. The screen mutates `count`."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
```

---

## 6. Line by line

### `Main.qml`

- **`Window`** — size, minimum size, dark background, title.
- **Intro `ColumnLayout`** — two labels explaining the data-flow pattern, then `CounterScreen { Layout.fillWidth: true; Layout.fillHeight: true }` filling the rest of the window.
- `Main.qml` has **no state and no logic**; the pattern lives entirely between `CounterScreen` and its two children.

### `CounterScreen.qml`

- **`Rectangle { id: screen; radius: 16; ... }`** — visible card container for the composed screen.
- **`property int count: 0`** — the single source of truth; declared here because this screen's two children share it.
- **`RowLayout { anchors.fill: parent; anchors.margins: 24; spacing: 24 }`** — places the display on the left and the controls on the right.
- **`CounterDisplay { Layout.fillWidth: true; Layout.fillHeight: true; count: screen.count }`** — data flows down through a one-way binding; the display takes the flexible width.
- **`CounterControls { Layout.preferredWidth: 240; Layout.fillHeight: true; ... }`** — fixed-ish width column of buttons; inputs are the two booleans `canDecrement: screen.count > 0` and `canReset: screen.count !== 0`; handlers mutate `screen.count` in response to signals.

### `CounterDisplay.qml`

- **`Rectangle`** — dark card with rounded corners and border.
- **`property int count: 0`** — its only input. It has no output signals: it cannot ask for changes.
- **`readonly property string parity: count % 2 === 0 ? "even" : "odd"`** — derived locally from the input.
- **Inner `ColumnLayout { anchors.centerIn: parent; width: parent.width - 40 }`** — centers the content with horizontal padding.
- **`Label { id: numberLabel; text: String(root.count); font.pixelSize: 76 }`** — the large number.
- **Parity `Label`** — `root.count + " is " + root.parity`, bound and updated automatically.
- **`onCountChanged: bounce.restart()`** and **`SequentialAnimation { id: bounce; ... }`** — visual feedback only; uses `target: numberLabel; property: "scale"`, going to 1.15 then back to 1.0.

### `CounterControls.qml`

- **`Rectangle`** — dark panel; **`Layout.preferredWidth: 240`** is set by the screen.
- **`property bool canDecrement: true` / `property bool canReset: true`** — the only inputs; the controls never receive the raw count, so they cannot accidentally make decisions that belong to the screen.
- **`signal increment()`, `signal decrement()`, `signal reset()`** — three public outputs.
- **Three `Button`s** — `+ Increment` always enabled; `− Decrement` and `Reset` have `enabled` bound to the input booleans and emit their signal in `onClicked`.
- **Spacer + explanatory `Label`** — visual explanation of the stateless role.

---

## 7. Common mistakes

- ❌ **Siblings referencing each other's ids.** Even if `CounterDisplay` and `CounterControls` are instantiated in the same file, they must not reach into each other. Let the screen coordinate through properties and signals.
- ❌ **Child assigning to a parent-owned input.** `CounterDisplay` must never do `root.count = ...` on its input; that overwrites the screen's binding. If a child needs a change, add a signal and let the screen mutate its state.
- ❌ **Two components each keeping their own copy of the count.** Duplicated state goes out of sync; the screen is the only owner.
- ❌ **Passing the raw state into a component that should not know it.** Passing the whole `count` to `CounterControls` just so it can compare `count > 0` invites the control to make business decisions. Pass the derived boolean `canDecrement` instead.
- ❌ **Business logic inside the control component.** Controls emit intent (`increment`), they do not decide bounds, persistence or side effects; the screen (or a controller) owns that.
- ❌ **Using property change handlers to mutate the same property.** `onCountChanged: count = ...` causes binding loops or overwrites the parent's binding; use change handlers for side effects like animations or logging.
- ❌ **Naming signals like properties or handlers.** `signal increment()` is a clean event name; `signal onIncrement()` is confusing because QML creates `onIncrement` automatically for the handler.
- ❌ **Forgetting `required property` / typed inputs in delegates and repeated components.** In `Repeater` delegates, declare `required property var modelData` and `required property int index` so the data contract is explicit (see chapter 11).
- ❌ **Making a screen too clever by wiring children directly to each other via `Connections`.** If child A needs to change child B's display, express it as: A emits → screen updates state → B's property binding updates. One direction, easy to trace.
- ❌ **No default values for inputs.** `CounterDisplay {}` with `count` undefined would render `"undefined"`; defaults keep components valid in isolation.

---

## 8. Exercise

1. **Add a step size:** in `CounterScreen`, add `property int step: 1` and change the handlers to `screen.count += screen.step`. Pass `step` down to `CounterControls` and add `+10` / `-10` buttons — or a `RowLayout` of step buttons — that emit the existing signals after the screen decides the step via a second input `property int step` on the controls that emits `increment()` (screen adds `step`). Notice how the controls still never touch `count`.
2. **Add a "max" rule:** add `readonly property bool canIncrement: screen.count < 10` in `CounterScreen`, pass `canIncrement` down, and disable the Increment button in `CounterControls`. Add a matching bound in the screen handler (`screen.count = Math.min(screen.count + 1, 10)`).
3. **Add an event log owned by the screen:** `property var history: []`; in each handler push a small string and display the last entry in `CounterDisplay` via a new input `property string lastEvent: ""`. Still one-way.
4. **Try breaking the rule on purpose:** make `CounterDisplay` call `parent` or `screen.count` directly. Observe the warning / coupling, then revert and explain what would break if `CounterDisplay` were reused in another screen.
5. **Turn `CounterScreen` into a reusable component** used twice in `Main.qml` (two independent counters side by side). Each instance has its own `count`; neither can see the other's state.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Where should state live?** | In the lowest common owner of the components that need it — usually the screen that composes them. Not in a leaf component, not duplicated in two siblings. |
| **How does data get from the screen to a child?** | As a property set on the child instance (`count: screen.count`). QML keeps it updated through a one-way binding. |
| **How does a child ask for a change?** | It emits a signal (`increment()`). The parent handles it and changes its own state; the new value then flows back down via bindings. |
| **Why not bind both ways?** | Two-way binding hides ownership and creates loops. In UI composition, one-way flow is simpler to trace and debug; use signals for the reverse direction. |
| **Is `CounterDisplay` reusable elsewhere?** | Yes — it only needs `count`; it has no dependency on `CounterScreen` or `CounterControls`. |
| **Can `CounterControls` be reused?** | Yes — its API is three signals and two booleans. Any screen can compose it and decide what increment/decrement/reset mean. |
| **What is a "presentational" component?** | A component that only renders inputs and has no state or upward events (`CounterDisplay`). It is easy to test and move. |
| **What is a "stateless control" component?** | A component that renders buttons/inputs and emits signals but stores no application state (`CounterControls`). |
| **How do I observe a property change for an animation?** | Use the property change handler `onCountChanged` and trigger a visual animation (as `CounterDisplay` does), or use `Connections` if the target is external. Do not mutate state there. |
| **Does `Main.qml` need to know about `count`?** | No. `Main.qml` only hosts `CounterScreen`; the state and composition are encapsulated inside the screen. If another screen later needs the counter value, then the shell can lift the state up and pass it down. |

---

**Previous:** [03 — Component API](../03.Component_API/README.md)  
**Next:** [05 — Theme and Style System](../05.Theme_and_Style/README.md)
