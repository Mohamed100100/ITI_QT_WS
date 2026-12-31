# 05 — Task Manager App

> **Goal:** put the whole chapter together in one small but complete application: a C++ `TaskManager` backend registered with `QML_ELEMENT`, reactive `Q_PROPERTY` summaries, `Q_INVOKABLE` actions, C++ event signals, and a `QVariantList` model driving a QML `ListView`, progress bar, counters and status line.

This topic is part of [chapter 13 — QML and C++ Communication](../README.md).

---

## Summary

> The C++ `TaskManager` owns the task list and all mutations; QML reads its properties through bindings, calls its invokables from buttons and fields, renders its `QVariantList` as a `ListView`, and listens to its signals with `Connections` — no manual UI refresh anywhere.

![Diagram of the Task Manager app: the C++ TaskManager backend exposes tasks, counters and invokable methods to the QML window, with tasksChanged, taskAdded and taskCompleted signals.](images/task-manager-app.png)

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

This is the chapter’s **capstone example**: a dark-themed Task Manager window whose entire state and behavior come from C++. It combines every technique from topics 01–04 in a realistic structure:

```text
┌──────────────────────────────────────────────────────────────────────┐
│  Task Manager                                          QML frontend  │
│  ┌──────────────────────────────────────────────────────────────┐    │
│  │ Total tasks │ Completed │ Remaining        ProgressBar 1/3    │    │  ← Q_PROPERTY bindings
│  ├──────────────────────────────────────────────────────────────┤    │
│  │ [ What needs to be done?                     ] [ Add Task ]   │    │  ← Q_INVOKABLE addTask()
│  ├──────────────────────────────────────────────────────────────┤    │
│  │ ☐  Review signals and slots                         [Remove]  │    │  ← ListView model: QVariantList
│  │ ☑  Expose properties with Q_PROPERTY                [Remove]  │    │  ← completeTask(index)
│  │ ☐  Call Q_INVOKABLE methods from QML               [Remove]  │    │  ← removeTask(index)
│  ├──────────────────────────────────────────────────────────────┤    │
│  │ [Clear Completed] [Clear All]   taskAdded("...") — ...       │    │  ← C++ signals via Connections
│  └──────────────────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────────────────┘
                          ▲
                          │ only via properties, invokables, signals
                          ▼
              C++ TaskManager : QObject (QML_ELEMENT)
              ├── QVector<Task> m_tasks  (private)
              ├── Q_PROPERTY tasks / totalTasks / completedTasks / remainingTasks
              ├── Q_INVOKABLE addTask / completeTask / removeTask / clearCompleted / clearAll
              └── signals tasksChanged / taskAdded / taskCompleted
```

### Architectural idea

The UI is a pure projection of backend state:

- **No task list lives in QML.** The C++ `TaskManager` owns `m_tasks`.
- **No code in QML mutates the task list directly.** It calls a `Q_INVOKABLE` method; C++ validates, mutates, and emits.
- **Every visible number and item is a binding** (`manager.totalTasks`, `manager.tasks`, `root.progress`).
- **Event side effects use signals** (`taskAdded`, `taskCompleted`) through `Connections`.

This is same one-way data flow rule from chapter 12, extended across the C++/QML boundary: state in the backend, commands down (methods), events up (signals), UI refreshes via bindings.

### Where the backend lives

```qml
import TaskManagerExample     // module URI declared in CMakeLists.txt

TaskManager {
    id: manager
}
```

`TaskManager` is a `QML_ELEMENT`, so **QML creates the C++ object**. `main.cpp` does not need `setContextProperty`, and the engine owns the instance (destroying it with the QML tree).

---

## 2. Key properties and API

### C++ `TaskManager` API

| Member | Declaration | QML use |
|---|---|---|
| `tasks` | `Q_PROPERTY(QVariantList tasks READ tasks NOTIFY tasksChanged FINAL)` | `ListView { model: manager.tasks }`, delegate `taskRow.modelData.title` / `taskRow.modelData.done` |
| `totalTasks` | `Q_PROPERTY(int totalTasks READ totalTasks NOTIFY tasksChanged FINAL)` | Card “Total tasks”, progress denominator, enable/disable “Clear All” |
| `completedTasks` | `Q_PROPERTY(int completedTasks READ completedTasks NOTIFY tasksChanged FINAL)` | Card “Completed”, progress numerator, enable “Clear Completed” |
| `remainingTasks` | `Q_PROPERTY(int remainingTasks READ remainingTasks NOTIFY tasksChanged FINAL)` | Card “Remaining” |
| `addTask(title)` | `Q_INVOKABLE void addTask(const QString &title)` | Add Task button / Enter key |
| `completeTask(index)` | `Q_INVOKABLE void completeTask(int index)` | CheckBox click in list delegate |
| `removeTask(index)` | `Q_INVOKABLE void removeTask(int index)` | Remove button in list delegate |
| `clearCompleted()` | `Q_INVOKABLE void clearCompleted()` | Clear Completed button |
| `clearAll()` | `Q_INVOKABLE void clearAll()` | Clear All button |
| `tasksChanged()` | `signals: void tasksChanged()` | NOTIFY for all four properties |
| `taskAdded(title)` | `signals: void taskAdded(const QString &title)` | Status line via `Connections.onTaskAdded` |
| `taskCompleted(title)` | `signals: void taskCompleted(const QString &title)` | Status line via `Connections.onTaskCompleted` |

### Private storage and model conversion

```cpp
struct Task {
    QString title;
    bool done = false;
};
QVector<Task> m_tasks;
```

`m_tasks` is an implementation detail. `tasks()` converts it on demand to a `QVariantList` of `QVariantMap`s:

```cpp
QVariantList TaskManager::tasks() const
{
    QVariantList result;
    result.reserve(m_tasks.size());

    for (const Task &task : m_tasks) {
        QVariantMap map;
        map.insert(QStringLiteral("title"), task.title);
        map.insert(QStringLiteral("done"), task.done);
        result.append(map);
    }
    return result;
}
```

QML uses that list directly as a `ListView` model; the delegate declares `required property int index` and `required property var modelData`, so each row reads `taskRow.modelData.title`, `taskRow.modelData.done` and the `index` role.

### Why `QVariantList` instead of exposing `QVector<Task>`?

| Option | Pros | Cons |
|---|---|---|
| `QVariantList` of `QVariantMap` (used here) | No extra registration; works directly with `ListView`; easy to understand for a first bridge app | Rebuilds the whole JS array on every change; not ideal for thousands of rows; roles are dynamic strings |
| `QStringList` | Simplest list of strings | No per-item done state |
| `QAbstractListModel` | Efficient incremental updates (`beginInsertRows` etc.), proper roles, best for real apps | More boilerplate; belongs to the later Model/View chapter |
| `Q_GADGET`/registered value types | Typed structs across the boundary | Needs registration; more setup |

For a small demo, `QVariantList` is clear and self-contained. The later Model/View chapter replaces it with a proper `QAbstractListModel` when lists get large.

### QML structure

| Piece | Binding / call | Source of truth |
|---|---|---|
| Summary cards (`Repeater` over 3 descriptors) | `manager.totalTasks`, `manager.completedTasks`, `manager.remainingTasks` | C++ properties |
| Progress bar | `value: root.progress`, where `progress` is a readonly binding `completed/total` | Derived from C++ properties |
| Add row | `manager.addTask(titleField.text)` | `TextField` input passed to C++ |
| Task list | `model: manager.tasks`; delegate binds `taskRow.modelData.done/title`, calls `manager.completeTask(taskRow.index)` / `removeTask(taskRow.index)` | C++ model + invokables |
| Bulk buttons | `manager.clearCompleted()`, `manager.clearAll()`; enabled from C++ counts | C++ invokables + properties |
| Status line | `root.lastEvent` updated from `Connections` on `taskAdded` / `taskCompleted` | C++ event signals |

---

## 3. Signals, methods and handlers

### Flow 1 — adding a task

```text
User types title + clicks Add Task (or presses Enter)
        │
        ▼
QML: manager.addTask(titleField.text)         ← Q_INVOKABLE call
        │
        ▼
C++: TaskManager::addTask(title)
        ├─ trims; ignores empty input
        ├─ m_tasks.append({ trimmed, false })
        ├─ emit tasksChanged()                ← NOTIFY for ALL properties
        └─ emit taskAdded(trimmed)            ← semantic event
        │
        ├──► QML bindings re-evaluate:
        │      • summary cards (total/completed/remaining)
        │      • ProgressBar value
        │      • ListView model rebuilt from manager.tasks()
        │      • Clear All button enablement
        │
        └──► Connections.onTaskAdded(title) updates `root.lastEvent`
```

### Flow 2 — completing a task

```text
User checks the CheckBox in a delegate
        │
        ▼
QML: manager.completeTask(index)              ← Q_INVOKABLE call with ListView `index`
        │
        ▼
C++: bounds check → task.done = true
        ├─ emit tasksChanged()  → all count/progress/list bindings update
        └─ emit taskCompleted(title) → Connections updates status line
```

The `CheckBox` is disabled (`enabled: !taskRow.modelData.done`) after completion, so the same task cannot be completed twice; the C++ method also guards `if (task.done) return;` for safety.

### Flow 3 — clearing and removing

| Button | QML call | C++ behavior |
|---|---|---|
| Delegate `Remove` | `manager.removeTask(index)` | Bounds-check, erase index, emit `tasksChanged()` |
| `Clear Completed` | `manager.clearCompleted()` | Erase all `done` tasks; emit `tasksChanged()` only if list actually changed |
| `Clear All` | `manager.clearAll()` | Clear everything; emit `tasksChanged()` only if list was non-empty |

Every button’s `enabled` binding reads C++ state (`manager.completedTasks > 0`, `manager.totalTasks > 0`), so impossible actions are disabled automatically.

### Binding refresh vs event signals

| Signal | Listener | Purpose |
|---|---|---|
| `tasksChanged` | QML property bindings (implicit) | **State** refresh — cards, progress, list, button enablement |
| `taskAdded(title)` | `Connections.onTaskAdded` | **Event** side effect — status message |
| `taskCompleted(title)` | `Connections.onTaskCompleted` | **Event** side effect — status message |

This split is deliberate: `tasksChanged` is the NOTIFY signal and must fire for every state change; `taskAdded`/`taskCompleted` carry context (the title) and are only relevant for side effects, not for deriving the state itself.

---

## 4. How the example is built

```text
05.Task_Manager_App/
├── README.md
└── example/
    ├── CMakeLists.txt   # Qt6::Quick, QuickControls2, QuickLayouts; URI TaskManagerExample
    ├── main.cpp         # QQuickStyle::setStyle("Basic"); loads module
    ├── TaskManager.h    # QML_ELEMENT backend API: properties, invokables, signals, m_tasks
    ├── TaskManager.cpp  # Qt 6 implementation; seeded 3 starter tasks; QVariantList conversion
    └── Main.qml         # Complete Task Manager UI: header, summary, add row, ListView, footer
```

### Main.qml layout

```text
Window (1060×860, minimum 820×700, dark theme)
└── ColumnLayout (margins 24, spacing 16)
    ├── Header RowLayout
    │   ├── accent bar + ColumnLayout(Label "Task Manager", subtitle)
    │   └── Label "C++ backend · QML UI"
    ├── TaskManager { id: manager }          ← QML creates the C++ backend
    ├── Summary card (Rectangle 150 high)
    │   ├── RowLayout: Repeater(3 descriptor cards; summaryCard requires modelData) → Total / Completed / Remaining
    │   └── RowLayout: Label "Progress" + ProgressBar(value: root.progress) + "n / m"
    ├── Add-task card (Rectangle 84 high)
    │   ├── TextField id: titleField (onAccepted → root.submitTask())
    │   └── Button id: addButton (enabled when non-empty; manager.addTask(...); clear field)
    ├── Task list card (fills height, min 220)
    │   ├── Label empty state (visible when totalTasks === 0)
    │   └── ListView model: manager.tasks, spacing 10, clip, ScrollBar
    │       └── delegate Rectangle id: taskRow (62 high, required index + modelData)
    │           ├── CheckBox (checked taskRow.modelData.done; enabled !done; onClicked completeTask(taskRow.index))
    │           ├── ColumnLayout (title with strikeout when done; status "Open"/"Completed")
    │           └── Button "Remove" → removeTask(taskRow.index)
    ├── Bottom RowLayout
    │   ├── Button "Clear Completed" (enabled completedTasks > 0)
    │   ├── Button "Clear All" (enabled totalTasks > 0)
    │   └── Label lastEvent (right aligned)
    ├── Connections target: manager → onTaskAdded / onTaskCompleted update lastEvent
    └── Footer hint Label
```

### Starter data

The constructor seeds three tasks so the window opens with something visible:

```cpp
m_tasks = {
    { QStringLiteral("Review signals and slots"), false },
    { QStringLiteral("Expose properties with Q_PROPERTY"), true },
    { QStringLiteral("Call Q_INVOKABLE methods from QML"), false },
};
```

The initial UI therefore shows **3 total, 1 completed, 2 remaining**, progress **1/3**, and a checked middle task. `Clear All` empties the list; add new tasks to refill it.

### Why `QQuickStyle::setStyle("Basic")`?

In `main.cpp`:

```cpp
QQuickStyle::setStyle("Basic");
```

The Basic style leaves controls lightweight so the custom dark colors/backgrounds in `Main.qml` render predictably. It must be called before the QML engine loads QML. This is optional — the app works with any style — but keeps the demo’s dark palette consistent.

---

## 5. Example in this folder

| File | Role |
|---|---|
| [`example/CMakeLists.txt`](example/CMakeLists.txt) | Build script — executable `appTaskManagerExample`, module URI `TaskManagerExample`, links Qt Quick/Controls/Layouts |
| [`example/main.cpp`](example/main.cpp) | Sets the Basic style, creates `QGuiApplication` + `QQmlApplicationEngine`, loads `Main.qml` from the module |
| [`example/TaskManager.h`](example/TaskManager.h) | Fully documented backend: `QML_ELEMENT`, 4 `Q_PROPERTY`s, 5 `Q_INVOKABLE`s, 3 signals, private `Task` struct/vector |
| [`example/TaskManager.cpp`](example/TaskManager.cpp) | Seeded constructor, `QVariantList` conversion, bounds-checked mutations, NOTIFY/event emissions, `qInfo()` logs |
| [`example/Main.qml`](example/Main.qml) | The complete UI: summary cards, progress bar, add row, `ListView` with delegate controls, bulk actions, `Connections`, status line |

### Build and run

```bash
cd 13.QML_CPP_Communication/05.Task_Manager_App/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appTaskManagerExample
```

### Things to try in the running app

1. Type a task and press Enter; watch total count, remaining, progress bar, `ListView` and status line update together.
2. Complete the first task; its row turns green/struck-through, counts and progress move, `taskCompleted(...)` appears in the status line.
3. Check the terminal: every action logs from `TaskManager.cpp` (`addTask`, `completeTask`, `removeTask`, ...).
4. Remove a task with its `Remove` button; the list shrinks and counters update.
5. Click `Clear Completed` — only completed tasks disappear; `Clear Completed` disables when none remain.
6. Click `Clear All` — empty-state message appears; all counts are 0 and progress is 0; add a new task to bring the UI back.

---

## 6. Line by line

| Line / construct | What it does |
|---|---|
| `QML_ELEMENT` in `TaskManager` | Registers the class as an instantiable QML type; `Main.qml` imports `TaskManagerExample` and writes `TaskManager { id: manager }` |
| `Q_PROPERTY(QVariantList tasks READ tasks NOTIFY tasksChanged FINAL)` | Exposes the task list as a QML model/array; any change emits `tasksChanged` |
| `Q_PROPERTY(int totalTasks READ totalTasks NOTIFY tasksChanged FINAL)` | Read-only count derived from `m_tasks`; updates through the same NOTIFY |
| `Q_PROPERTY(int completedTasks ...)` / `remainingTasks` | Additional read-only summaries; all bound in the summary cards |
| `Q_INVOKABLE void addTask(const QString &title)` | QML → C++ command; trims, rejects empty, appends, emits `tasksChanged` then `taskAdded` |
| `Q_INVOKABLE void completeTask(int index)` | Bounds-checked index from the `ListView` delegate; marks done and emits both signals |
| `Q_INVOKABLE void removeTask(int index)` | Erases one item; emits `tasksChanged` |
| `Q_INVOKABLE void clearCompleted()` / `clearAll()` | Bulk mutations using `std::remove_if` / `clear`; emit only when something changed |
| `emit tasksChanged();` | Drives all bindings: cards, progress bar, `ListView` model, button enabled states |
| `emit taskAdded(trimmed);` | Event signal consumed by `Connections.onTaskAdded` for the status line |
| `emit taskCompleted(task.title);` | Event signal consumed by `Connections.onTaskCompleted` |
| `QVariantList TaskManager::tasks() const` | Converts `m_tasks` to a JS-friendly array of maps (`title`, `done`) every time the NOTIFY asks QML to re-read |
| `TaskManager::TaskManager(QObject *parent)` | Parents to QML; seeds the three starter tasks |
| `TaskManager { id: manager }` in `Main.qml` | QML instantiates and owns the C++ object (no `setContextProperty`) |
| `ListView { model: manager.tasks }` | Uses the `QVariantList` property as the model |
| `pragma ComponentBehavior: Bound` | Binds inline delegates to the surrounding component so they can use outer ids (`manager`, `taskList`) safely and lint-cleanly |
| `required property int index` / `required property var modelData` in `taskRow` | Gives the delegate its index (for invokable calls) and item map (`title`, `done`) |
| `required property var modelData` in `summaryCard` (Repeater delegate) | Gives the summary card its descriptor object (`label`, `value`, `color`) without implicit unqualified access |
| `manager.completeTask(taskRow.index)` in CheckBox | QML delegate index → C++ invokable |
| `manager.removeTask(taskRow.index)` in Remove button | Same pattern for removal |
| `function submitTask()` + `root.submitTask()` | Shared Add/Enter handler: guards empty input, calls `manager.addTask(...)`, clears the field |
| `enabled: manager.completedTasks > 0` on `Clear Completed` | Binding reads a C++ property to disable impossible actions |
| `readonly property real progress: manager.totalTasks === 0 ? 0 : manager.completedTasks / manager.totalTasks` | Derived QML binding; recomputes when either C++ count changes |
| `ProgressBar { value: root.progress }` + custom `contentItem` | Shows progress as a smooth animated bar |
| `Connections { target: manager; function onTaskAdded(title) { ... } }` | Listens to the C++ event signal; updates `root.lastEvent` |
| `QQuickStyle::setStyle("Basic")` in `main.cpp` | Selects a lightweight control style before QML loads, so the dark theme renders consistently |
| `engine.loadFromModule("TaskManagerExample", "Main")` | Loads `Main.qml` from the module declared in CMake |

---

## 7. Common mistakes

- ❌ **Keeping a copy of the task list in QML.** The C++ `m_tasks` is the single source of truth; QML should only render `manager.tasks` and call invokables. Copying state into QML causes desynchronization.
- ❌ **Mutating `manager.tasks` from QML.** `tasks()` returns a new `QVariantList`; modifying it in QML does not change `m_tasks`. Always call a `Q_INVOKABLE` method.
- ❌ **Forgetting to emit `tasksChanged()` after a mutation.** The list/counters/progress stay stale even though `m_tasks` changed.
- ❌ **Emitting `tasksChanged()` when nothing changed.** `clearCompleted()` / `clearAll()` guard for this; emitting unnecessarily rebuilds the list.
- ❌ **Missing bounds checks in `completeTask`/`removeTask`.** A stale delegate index or QML typo must not crash the backend; return early if `index < 0 || index >= m_tasks.size()`.
- ❌ **Not checking empty/whitespace input in `addTask`.** Both QML (button `enabled`) and C++ (`addTask` guard) should validate; QML validation alone is not enough.
- ❌ **Using `Q_PROPERTY(QVariantList ...)` for huge lists.** Every change rebuilds the whole array and resets the `ListView`. For large/real models, use `QAbstractListModel` with incremental `beginInsertRows`/`endInsertRows` (later Model/View chapter).
- ❌ **Binding a delegate `CheckBox.checked` to `modelData.done` and also handling `onClicked` with `manager.completeTask`.** This app disables the checkbox once done and calls the invokable on click; if the model update is async or fails, the check state may briefly differ. For production, either make the control read-only after action or sync in the handler.
- ❌ **Using `required property` in delegates while targeting older Qt.** `required` works in Qt 6; keep it for cleaner bindings and no implicit unqualified access.
- ❌ **Forgetting `import TaskManagerExample` in `Main.qml`.** `TaskManager` will be reported as an unknown type.
- ❌ **Forgetting to list `TaskManager.h` in CMake `SOURCES`.** The macro won’t be found; `TaskManager is not a type` at runtime.
- ❌ **Creating `TaskManager` in `main.cpp` as well as in QML.** You get two independent backends; QML only talks to the instance it created. Either use QML creation (as here) or inject a singleton/context property, not both.
- ❌ **Calling C++ methods that do heavy work inside `onClicked`.** This demo only mutates a small vector; real I/O/database operations should be async or on a worker thread.
- ❌ **Forgetting the `function` keyword in `Connections` handlers.** Use `function onTaskAdded(title) { ... }` (Qt 6 style).

---

## 8. Exercise

1. Add a `Q_INVOKABLE void renameTask(int index, const QString &title)` and an inline rename button/field in the delegate; keep the empty-title guard.
2. Add a `Q_INVOKABLE void clearSelection()` or `Q_PROPERTY(int lastCompletedIndex ...)` that remembers which task was last completed and highlights that row.
3. Persist tasks to a JSON file using `QFile`/`QJsonDocument` in `TaskManager` (load in constructor, save after mutations). Keep the QML API unchanged — only C++ internals should change.
4. Replace the `QVariantList` model with a `QAbstractListModel` subclass (`TaskListModel`) exposing roles `title` and `done`; update the delegate to use `model.title`/`model.done`. Compare performance and complexity.
5. Add a `Q_PROPERTY(int filterMode READ filterMode WRITE setFilterMode NOTIFY filterModeChanged FINAL)` with All / Open / Done options, and make `tasks()` return only the filtered items.
6. Add a `Q_PROPERTY(double progress READ progress NOTIFY tasksChanged FINAL)` to C++ and bind the `ProgressBar` directly to `manager.progress`, removing the QML `progress` binding — which architecture is cleaner?
7. **Stretch:** split `Main.qml` into components (`SummaryCard.qml`, `TaskRow.qml`, `TaskInput.qml`) following chapter 12, passing data in and emitting signals/calling the manager from the screen. Keep the C++ backend unchanged.

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **Where is the task list stored?** | In `TaskManager::m_tasks` (a `QVector<Task>`) in C++. QML receives a converted `QVariantList` snapshot via the `tasks` property. |
| **Why does the whole list refresh when one task changes?** | `tasks()` rebuilds the `QVariantList` and `tasksChanged()` tells QML to re-read the model. Fine for small lists; use `QAbstractListModel` for large ones. |
| **How does the CheckBox know its task?** | The `ListView` delegate gets `index` (position in the list) and `modelData` (`title`, `done`); `completeTask(index)` passes the index back to C++. |
| **Why does `TaskManager` need `QML_ELEMENT`?** | So QML can write `TaskManager { id: manager }` instead of receiving it as a context property. It is registered in the `TaskManagerExample` module. |
| **Why are there both `tasksChanged` and `taskAdded` signals?** | `tasksChanged` is the property NOTIFY driving bindings; `taskAdded(title)` is a semantic event carrying context for side effects. |
| **What happens if QML passes an invalid index?** | `completeTask`/`removeTask` bounds-check and ignore it; no crash. |
| **Can I add a task from C++ directly?** | Yes — call `manager.addTask("...")` in C++; QML bindings update through `tasksChanged()` just like QML-triggered calls. |
| **Why start with starter tasks?** | So the initial window shows realistic values and the model/view/checkbox visual state is immediately visible. `Clear All` empties them. |
| **Does the status line update if I only click `Clear All`?** | `Clear All` emits `tasksChanged` (bindings update) but not `taskAdded`/`taskCompleted`, so `lastEvent` keeps the previous message. Add a `listCleared()` signal if you want it to update. |
| **Can the backend run without QML?** | Yes — `TaskManager` is a normal `QObject`. QML only adds bindings/invokable access; unit tests can instantiate it directly in C++. |

---

**Previous:** [04 — QML Types and Singletons](../04.QML_Types_and_Singletons/README.md)  
**Next:** [chapter 13 — QML and C++ Communication](../README.md)
