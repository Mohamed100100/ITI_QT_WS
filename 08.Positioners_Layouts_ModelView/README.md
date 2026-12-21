# 08 — Positioners, Layouts and Model/View

> **Goal:** learn the three ways QML organizes more than one item — **positioners** (`Row`, `Column`, `Grid`, `Flow`), **layouts** (`RowLayout`, `ColumnLayout`, `GridLayout`), and **Model/View** (`ListView`, `GridView`, `TableView`, `Repeater`) — and know exactly **when to use each one**.

This is chapter **08**, right after [07 — QML Custom Elements](../07.QML_CustomElements/README.md). Every topic below is an **index entry of its own**: a sub-folder with a focused `README.md` and a complete runnable project in its `example/` sub-folder.

**The one-sentence version:**

> **Positioners arrange fixed-size children, layouts arrange and resize children, and Model/View repeats a delegate over data with scrolling and recycling.**

---

## Table of contents

| # | Topic | Folder | What you learn |
|---|---|---|---|
| 1 | **Positioners** | [`01.Positioners`](01.Positioners/README.md) | `Row`, `Column`, `Grid`, `Flow`: automatic placement of children that keep their own size |
| 2 | **Layouts** | [`02.Layouts`](02.Layouts/README.md) | `RowLayout`, `ColumnLayout`, `GridLayout`: responsive arrangement with `Layout.fillWidth`, min/max, spans, and alignment |
| 3 | **Model/View** | [`03.ModelView`](03.ModelView/README.md) | `ListView`, `GridView`, `TableView`, `Repeater`: model → view → delegate, roles, scrolling, and recycling |

---

## 1. The three tools in one picture

```text
STATIC, HAND-WRITTEN UI                              DATA-DRIVEN UI
─────────────────────                                ──────────────
Positioners                  Layouts                 Model/View
(QtQuick)                    (QtQuick.Layouts)       (QtQuick)
Row, Column, Grid, Flow      RowLayout,              ListView, GridView,
                             ColumnLayout,           TableView, Repeater
                             GridLayout
      │                            │                        │
      ▼                            ▼                        ▼
arrange only                 arrange + resize         model → view → delegate
children keep own size       children stretch          delegates repeat over data
no scrolling                 no scrolling              scrolling + recycling
```

A concrete comparison with the same three boxes:

```text
Positioner: Row                       Layout: RowLayout
┌────┐ ┌────┐ ┌────┐                  ┌──────────────┐ ┌────┐
│ 60 │ │ 60 │ │ 60 │                  │ fillWidth    │ │ 60 │
└────┘ └────┘ └────┘                  └──────────────┘ └────┘
fixed children, packed left            leftover space given to the stretchy child

Model/View: ListView
┌────────────────────────────────────┐
│ delegate for model[0]              │  ← created only when visible
├────────────────────────────────────┤
│ delegate for model[1]              │  ← recycled while scrolling
├────────────────────────────────────┤
│ delegate for model[2]              │
└────────────────────────────────────┘
```

---

## 2. The difference

| Feature | **Positioners** | **Layouts** | **Model/View** |
|---|---|---|---|
| **Module** | `QtQuick` | `QtQuick.Layouts` | `QtQuick` |
| **Types** | `Row`, `Column`, `Grid`, `Flow` | `RowLayout`, `ColumnLayout`, `GridLayout` | `ListView`, `GridView`, `TableView`, `Repeater` |
| **Where children come from** | You declare every child | You declare every child | A model (data) + a delegate |
| **Typical count** | Small, fixed | Small, fixed | Any size, often dynamic |
| **Who controls child size** | The child itself | The layout (`Layout.*`) | The view/delegate (cells, delegate size) |
| **Stretch / fill available space** | ❌ never | ✅ `Layout.fillWidth`, `Layout.fillHeight` | Views fill their own area; delegates/cells define item size |
| **Minimum / maximum constraints** | ❌ | ✅ `Layout.minimum*`, `Layout.maximum*` | Cell/delegate sizing |
| **Scrolling** | ❌ | ❌ | ✅ `ListView`, `GridView`, `TableView` (not `Repeater`) |
| **Recycling** | ❌ | ❌ | ✅ views (not `Repeater`) |
| **Selection / current item** | ❌ | ❌ | ✅ `currentIndex` on views |
| **Responsive to window resize** | ❌ (only `Flow` wraps) | ✅ | ✅ views resize their viewport/cells |
| **Key API** | `spacing`, `columns`, `flow` | `Layout.fillWidth`, `Layout.preferredWidth`, `Layout.alignment`, spans | `model`, `delegate`, `cellWidth`, `rowHeightProvider`, `currentIndex` |
| **Best for** | Toolbars, icon rows, keypads, tag clouds | Forms, page structure, dashboards, any responsive UI | Contacts, chats, galleries, tables, dynamic repeated data |
| **Avoid when** | You need stretching or responsiveness | You have a huge/dynamic data set | You only have 2–3 static children |

> **`Repeater` is special:** it belongs to the Model/View pattern because it repeats a delegate over a model, but it is **not a view** — it does not scroll, does not recycle, and creates every delegate immediately. It is usually placed inside a positioner or layout (`Row`, `Grid`, `Flow`, `RowLayout`, …).

---

## 3. When to use what

### Decision tree

```text
Does the number of items come from data (ListModel / array / number / C++ model)?
│
├─ YES ──► Do you need scrolling, selection, or many items?
│          │
│          ├─ YES ──► ListView   (vertical/horizontal list)
│          │          GridView   (tiles)
│          │          TableView  (rows × columns)
│          │
│          └─ NO  ──► Repeater inside a positioner or layout
│                     (small fixed set, no scrolling/recycling)
│
└─ NO ───► Are the children fixed-size, and do you only need placement?
           │
           ├─ YES ──► Positioner: Row / Column / Grid / Flow
           │
           └─ NO  ──► Layout: RowLayout / ColumnLayout / GridLayout
                      (stretch, min/max, alignment, responsive)
```

### Scenario table

| You need to… | Use | Why |
|---|---|---|
| Put fixed-size icons in a horizontal toolbar | `Row` | Simple placement, children keep their size |
| Stack fixed-height menu entries | `Column` | Simple vertical placement |
| Build a fixed keypad or a small button pad | `Grid` | Matrix of fixed-size children |
| Show tags/chips that wrap when space runs out | `Flow` | Wrapping depends on the positioner's width |
| Build a form with labels and fields that resize | `GridLayout` | Cells, spans, alignment, fillWidth |
| Build a page with header / content / footer | `ColumnLayout` | Fixed header/footer + `Layout.fillHeight` content |
| Build a toolbar where the title stretches | `RowLayout` | `Layout.fillWidth` on the stretchy child |
| Build a responsive dashboard | Layouts + views | Layouts organize cards; views handle data inside them |
| Show a scrollable contact list | `ListView` | Virtualized vertical list |
| Show a photo gallery / app launcher | `GridView` | Virtualized grid of cells |
| Show tabular data | `TableView` | Row/column layout with scrolling |
| Repeat a small fixed set of chips | `Repeater` | No scrolling needed; all delegates are cheap |
| Repeat 10,000 rows | `ListView` / `GridView` / `TableView` | Recycling keeps memory and startup cost low |

### When **not** to use each

| Tool | Don't use it when… |
|---|---|
| **Positioners** | You need children to stretch, shrink, or adapt to window resizing |
| **Layouts** | You are displaying a large dynamic data set (no scrolling/recycling) |
| **Model/View** | You have a handful of static children and no model — a layout/positioner is simpler |
| **Repeater** | The data set is large, scrollable, or frequently changing — use a real view |

---

## 4. Can they be combined?

Yes — real screens usually combine all three. The rule is **nest by responsibility**, not by convenience:

```text
ColumnLayout (page structure)
├── RowLayout (toolbar: title stretches, buttons fixed)
├── ListView (Layout.fillWidth + Layout.fillHeight)
│   └── delegate: RowLayout (each row: avatar fixed, text fills)
└── Row (fixed-size footer icons — a positioner is enough here)
```

- **Layouts can contain views.** Give the view `Layout.fillWidth: true` and `Layout.fillHeight: true` so it has a real viewport to scroll in.
- **Delegates can contain layouts or positioners.** A delegate is just a component; it can use `RowLayout` for a row of avatar + text, or `Row` for fixed icons.
- **Repeater can live inside a positioner or layout.** The surrounding item positions the repeated delegates.
- **Don't mix geometry authorities.** Avoid anchors on direct children of layouts/positioners; let the container position them. Anchor the container itself instead.
- **A view is not a replacement for a layout.** Use layouts for the page skeleton and views for the data region inside it.

---

## 5. The map of the chapter

```text
08.Positioners_Layouts_ModelView
│
├── 01.Positioners
│   ├── Row      → horizontal, fixed-size children
│   ├── Column   → vertical, fixed-size children
│   ├── Grid     → matrix, fixed-size children
│   └── Flow     → wrapping, fixed-size children
│
├── 02.Layouts
│   ├── RowLayout     → stretch horizontally
│   ├── ColumnLayout  → stretch vertically
│   └── GridLayout    → cells, spans, responsive grids
│
└── 03.ModelView
    ├── ListModel     → data + roles
    ├── ListView      → scrollable vertical list
    ├── GridView      → scrollable tiles
    ├── TableView     → scrollable rows × columns
    └── Repeater      → repeat delegates without scrolling
```

---

## 6. How to run the examples

Every topic folder keeps its notes in `README.md` and its code in an **`example/`** sub-folder, which is a complete, standalone **Qt 6 / CMake project**:

```text
08.Positioners_Layouts_ModelView/01.Positioners/
├── README.md          ← the topic notes
└── example/           ← complete CMake project
    ├── CMakeLists.txt
    ├── main.cpp
    └── Main.qml
```

| File (inside `example/`) | Role |
|---|---|
| `CMakeLists.txt` | Build script — creates the executable and registers `Main.qml` as a QML module |
| `main.cpp` | C++ entry point — `QGuiApplication` + `QQmlApplicationEngine` loading `Main.qml` (fully commented) |
| `Main.qml` | The QML demo (fully commented) |

### Option A — Qt Creator (recommended)

Open the topic's `example/CMakeLists.txt` as a project, select a Qt 6 kit, press **Run**.

### Option B — terminal (CMake)

```bash
cd 08.Positioners_Layouts_ModelView/01.Positioners/example
cmake -S . -B build -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build build
./build/appPositionersExample
```

Replace `CMAKE_PREFIX_PATH` with your Qt 6 installation (for example `~/Qt/6.10.2/gcc_64`). The executable per folder:

| Folder | Executable / target | QML module URI | Extra import |
|---|---|---|---|
| `01.Positioners` | `appPositionersExample` | `PositionersExample` | `QtQuick` only |
| `02.Layouts` | `appLayoutsExample` | `LayoutsExample` | `QtQuick` + `QtQuick.Layouts` |
| `03.ModelView` | `appModelViewExample` | `ModelViewExample` | `QtQuick` only |

### Option C — Qt's `qml` runtime (no build, fastest for quick edits)

```bash
cd 08.Positioners_Layouts_ModelView/01.Positioners/example
qml Main.qml
```

`qml` ships with Qt 6 (in the Qt installation's `bin/` folder). Run it from the `example/` folder so relative resources resolve.

---

## 7. One-page quick reference

| Task | Use | Minimal syntax |
|---|---|---|
| Horizontal fixed-size items | `Row` | `Row { spacing: 8; Rectangle { width: 50; height: 50 } }` |
| Vertical fixed-size items | `Column` | `Column { spacing: 8; Rectangle { width: 120; height: 30 } }` |
| Fixed matrix | `Grid` | `Grid { columns: 3; spacing: 6; ... }` |
| Wrapping chips/tags | `Flow` | `Flow { width: 300; spacing: 6; ... }` |
| Horizontal stretch | `RowLayout` | `RowLayout { Rectangle { Layout.fillWidth: true } }` |
| Vertical stretch | `ColumnLayout` | `ColumnLayout { Rectangle { Layout.fillHeight: true } }` |
| Responsive form / grid | `GridLayout` | `GridLayout { columns: 2; ... }` |
| Fixed child in a layout | `Layout.preferredWidth/Height` | `Layout.preferredWidth: 120` |
| Min/max size in a layout | `Layout.minimum*/maximum*` | `Layout.maximumWidth: 220` |
| Span cells | `GridLayout` | `Layout.columnSpan: 2` |
| Scrollable list | `ListView` | `ListView { model: m; delegate: ... }` |
| Scrollable tiles | `GridView` | `GridView { cellWidth: 100; cellHeight: 100; ... }` |
| Scrollable table | `TableView` | `TableView { rowHeightProvider: ...; columnWidthProvider: ... }` |
| Repeat without scrolling | `Repeater` | `Repeater { model: 4; Rectangle { ... } }` |

---

## 8. Key takeaways

- **Positioners are placement-only.** `Row`, `Column`, `Grid`, and `Flow` never resize their children; every child needs its own size.
- **Layouts are placement + sizing.** `Layout.fillWidth`, `Layout.fillHeight`, preferred/min/max sizes, alignment, and spans make a UI responsive.
- **Model/View is data-driven repetition.** A model holds the data, a view lays out/scolls, and a delegate draws one item.
- **Use real views for large/dynamic data.** `ListView`, `GridView`, and `TableView` recycle delegates; `Repeater` does not.
- **`Repeater` is not a view.** It is a lightweight way to repeat delegates over a small model inside a positioner or layout.
- **Combine them by responsibility.** Layouts for the page skeleton, views for data regions, positioners for small fixed groups, delegates for one item.
- **Do not fight the container.** Avoid anchors on direct children of positioners/layouts; use `Layout.*` or let the positioner place them.

---

## 9. References

- **GitHub:** [anaskhamees/Qt6_QML](https://github.com/anaskhamees/Qt6_QML) — positioners, layouts, views, and ListModel examples.
- **YouTube:** [Advanced QT QML 6 C++ Playlist — Arnab Jha](https://www.youtube.com/playlist?list=PLwYSFsagcWqD1uVvLB7R6BwHOZQD6Lyz8).
- Qt documentation: [Positioners](https://doc.qt.io/qt-6/qtquick-positioning-layouts.html) · [Layouts](https://doc.qt.io/qt-6/qtquicklayouts-index.html) · [Models and Views](https://doc.qt.io/qt-6/qtquick-modelviewsdata-modelview.html) · [ListView](https://doc.qt.io/qt-6/qml-qtquick-listview.html) · [GridView](https://doc.qt.io/qt-6/qml-qtquick-gridview.html) · [TableView](https://doc.qt.io/qt-6/qml-qtquick-tableview.html) · [Repeater](https://doc.qt.io/qt-6/qml-qtquick-repeater.html).
- Local source exercises: [`OnSession/session_3/Positioners/`](../OnSession/session_3/Positioners/README.md) and [`OnSession/session_4/view/`](../OnSession/session_4/view/README.md).

---

**Previous chapter:** [07 — QML Custom Elements](../07.QML_CustomElements/README.md)  
**Next chapter:** [09 — Qt Quick Controls](../09.QuickControls/README.md)
