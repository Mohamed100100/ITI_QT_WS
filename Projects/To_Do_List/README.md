# To-Do List

> **Project type:** Simple single-window Qt 6 Quick application built entirely in QML.
>
> **Goal:** practise `ListModel`/`ListView`, delegate components, property bindings and form input by building a small task manager with add, complete, delete, filter and clear actions.

This project is part of [Projects](../README.md).

---

## Screenshot

![To-Do List main window](screenshots/to-do-list.png)

*To-Do List with starter tasks, completion state, filter counts and the clear-completed action.*

## Overview

To-Do List is a compact dark-themed desktop app. Type a task in the input field and press **Enter** or **Add**; the task appears in a `ListView` backed by a `ListModel`. Each row has a checkbox, the task text and a delete button. Three filter buttons — **All**, **Active** and **Done** — show the matching subset, and a footer button clears every completed task.

Tasks are kept in memory for the current session (no database or file persistence yet).

---

## Features

- **Add tasks** with the text field (`onAccepted`) or the **Add** button.
- **Toggle completion** with a checkbox; completed tasks get struck-through text and green accenting.
- **Delete** individual tasks with the `✕` button.
- **Filter** by All / Active / Done with live counts on each filter button.
- **Clear completed** removes every finished task in one action.
- **Live counters** in the header badge and footer (`active`, `done`, `total`).
- **Empty states** for an empty list and for a filter with no matches.
- **Starter tasks** included in the `ListModel` so the app is useful on first launch.
- **Clean dark UI** with gradient background, rounded cards, hover states and animations.

---

## Project structure

```text
To_Do_List/
├── CMakeLists.txt   # appToDoList executable + QML module URI ToDoList
├── main.cpp         # starts QGuiApplication + QQmlApplicationEngine
├── Main.qml         # complete UI: ListModel, helpers, filters, ListView delegate
└── README.md
```

`Main.qml` is intentionally self-contained: the project is meant as a simple first project rather than a multi-screen architecture demo.

---

## How it works

### Data model

```qml
ListModel {
    id: todoModel

    ListElement { taskText: "Review Qt Quick property bindings"; done: false }
    ListElement { taskText: "Build a reusable QML component"; done: true }
    ListElement { taskText: "Practice XMLHttpRequest with a REST API"; done: false }
}
```

Each task has two roles:

| Role | Type | Meaning |
|---|---|---|
| `taskText` | `string` | The task label |
| `done` | `bool` | Completion state |

### Actions

| Function | What it does |
|---|---|
| `addTask()` | Trims the input; ignores empty text; appends a new row; clears and refocuses the field |
| `toggleTask(index)` | Flips the selected row's `done` value with `todoModel.setProperty()` |
| `removeTask(index)` | Removes one row with `todoModel.remove()` |
| `clearCompleted()` | Iterates backwards and removes every row whose `done` is true |
| `refreshCounts()` | Recomputes `totalCount`, `activeCount`, `completedCount` and `visibleCount` |
| `matchesFilter(done)` | Returns whether a task should be shown under the current filter mode |

### Filtering

The `ListView` always uses the full `todoModel`; each delegate sets:

```qml
height: visible ? 66 : 0
visible: window.matchesFilter(done)
```

This keeps the model indexes stable for toggle/delete actions while hiding rows that do not match the selected filter.

### List delegate

Each row is a rounded `Rectangle` containing:

- a `CheckBox` bound to `done`,
- a `Label` with `font.strikeout: done`,
- a `ToolButton` with `✕` to delete the task,
- a `HoverHandler` for the hover colour.

---

## Build and run

### Requirements

- Qt 6.5 or newer (`qt_standard_project_setup(REQUIRES 6.5)`)
- CMake 3.16+
- Qt modules: `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`
- A C++17 compiler

### Command line (Linux / Ninja)

```bash
cmake -S Projects/To_Do_List -B /tmp/build-todo \
      -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-todo
/tmp/build-todo/appToDoList
```

Or open `Projects/To_Do_List/CMakeLists.txt` in Qt Creator and run `appToDoList`.

### Using the app

1. Type a task in **“What needs to be done?”** and press **Enter** or click **Add**.
2. Click a checkbox to mark a task done or active again.
3. Use **All / Active / Done** to filter the list.
4. Click **✕** on a row to delete it.
5. Click **Clear completed** to remove all finished tasks.

---

## Notes and limitations

- **No persistence:** tasks live only in the `ListModel`; closing the app resets them to the starter items. Add `Qt.labs.settings` or a C++ `QAbstractListModel` with file/database storage to persist.
- **No editing or due dates:** tasks can only be added, toggled and deleted.
- **Filtering hides delegates** with `visible`/`height`; for very large task lists a proxy model or `DelegateModel` filter would be more efficient.
- **UI is a single file:** intentionally simple; for a larger app split the row into a `TaskRow.qml` component and keep state in a model/controller.

---

## Related chapters

- [07 — QML Custom Elements](../../07.QML_CustomElements/README.md) — reusable components and custom signals
- [08 — Positioners, Layouts and Model/View](../../08.Positioners_Layouts_ModelView/README.md) — `ListModel`, `ListView`, delegates
- [09 — Qt Quick Controls](../../09.QuickControls/README.md) — `TextField`, `CheckBox`, `Button`, `ToolButton`
- [13 — QML and C++ Communication](../../13.QML_CPP_Communication/README.md) — upgrading to a C++ `QAbstractListModel` later

---

**Parent:** [Projects](../README.md)
