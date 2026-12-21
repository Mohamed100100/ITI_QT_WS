# 03 — Model/View

> **Goal:** understand the QML **Model → View → Delegate** pattern using `ListView`, `GridView`, `TableView`, and `Repeater` — and see how one `ListModel` can feed several views at once.

**The one-sentence version:**

> A **model** holds the data, a **view** decides how the data is laid out and scrolled, and a **delegate** is the visual template created for each model item.

This topic is part of [chapter 08 — Positioners, Layouts and Model/View](../README.md).

---

## Table of contents

1. [What Model/View means](#1-what-modelview-means)
2. [Model → View → Delegate](#2-model--view--delegate)
3. [The four data-driven types](#3-the-four-data-driven-types)
4. [Models and roles](#4-models-and-roles)
5. [How the example is built](#5-how-the-example-is-built)
6. [Example in this folder](#6-example-in-this-folder)
7. [Line by line](#7-line-by-line)
8. [Changing the model at runtime](#8-changing-the-model-at-runtime)
9. [Delegates and role access](#9-delegates-and-role-access)
10. [Performance and recycling](#10-performance-and-recycling)
11. [Model/View vs positioners and layouts](#11-modelview-vs-positioners-and-layouts)
12. [Common mistakes](#12-common-mistakes)
13. [Exercise](#13-exercise)
14. [Quick Q&A](#14-quick-qa)

---

## 1. What Model/View means

Positioners and layouts assume **you write every child by hand**. Model/View is for the opposite situation: the number of items comes from **data**, and the same visual template must be repeated for every item.

```text
Without Model/View                         With Model/View
────────────────────                       ────────────────
Rectangle { text: "Alice" }                ListModel { ListElement { name: "Alice" } ... }
Rectangle { text: "Bob" }                  ListView {
Rectangle { text: "Charlie" }                  model: contacts
// copy/paste for every item                   delegate: Text { text: model.name }
// no scrolling, no updates                   }
```

With Model/View:

- Adding or removing a model item automatically adds or removes its visual item.
- Views scroll and can **recycle** delegates, so a list of 10,000 items does not create 10,000 objects.
- The same model can be displayed by multiple views with different delegates (list, grid, table).
- The data and the presentation stay separate: the model does not know how it is drawn, and the delegate does not own the data.

---

## 2. Model → View → Delegate

```text
┌──────────────┐       ┌──────────────────┐       ┌────────────────────┐
│    MODEL     │──────►│       VIEW       │──────►│      DELEGATE      │
│  (the data)  │       │ (layout + scroll)│       │ (visual template)  │
└──────────────┘       └──────────────────┘       └────────────────────┘
 ListModel              ListView                  Rectangle / Item
 JS array               GridView                  Text / Image / Row
 C++ model              TableView                 anything visual
                        Repeater (no scrolling)
```

| Layer | Responsibility | Examples |
|---|---|---|
| **Model** | Stores items and exposes roles | `ListModel` + `ListElement`, JavaScript array, number, C++ `QAbstractItemModel` |
| **View** | Creates/positions/recycles delegates, handles scrolling and current item | `ListView`, `GridView`, `TableView`; `Repeater` repeats delegates but is not a scrolling view |
| **Delegate** | Draws one item and can react to clicks | Any QML component; reads `model.<role>` and `index` |

The binding is literally the `model` property:

```qml
ListView {
    model: contacts          // data
    delegate: Rectangle {    // one visual per item
        width: ListView.view.width
        height: 48
        Text { text: model.name }
    }
}
```

---

## 3. The four data-driven types

| Type | How it lays items out | Scrolls? | Recycles delegates? | Sizing | Best for |
|---|---|---|---|---|---|
| **`ListView`** | Vertical or horizontal list | ✅ | ✅ | Delegate sets its own size; width often `ListView.view.width` | Contacts, chat messages, menus, settings rows |
| **`GridView`** | Grid of cells | ✅ | ✅ | `cellWidth` / `cellHeight` on the view | Photo galleries, app launchers, dashboards |
| **`TableView`** | Rows × columns | ✅ | ✅ | `rowHeightProvider` / `columnWidthProvider` | Tabular data, spreadsheets, data grids |
| **`Repeater`** | Whatever surrounds it (`Row`, `Column`, `Grid`, `Flow`, …) | ❌ | ❌ (creates every delegate immediately) | Delegate sets its own size | Small fixed sets, chips, repeated static content |

Important details:

- **`ListView`, `GridView`, and `TableView` are views**: they have their own scrolling (they are `Flickable`-based), clip content, and create only the delegates needed for the visible area (plus a small cache).
- **`Repeater` is not a view**: it is a helper that instantiates a delegate for every model entry. It has no scrolling and no recycling. It is still model-driven, which is why it belongs in this topic.
- **`PathView`** is another view (items follow a `Path`); it is not used in this example but follows the same model/delegate idea.

---

## 4. Models and roles

### `ListModel` + `ListElement`

`ListModel` is QML's built-in list data container. Each `ListElement` defines the **roles** (named fields) that delegates can read:

```qml
ListModel {
    id: contacts

    ListElement { name: "Alice"; phone: "555-0101"; color: "#e05d44" }
    ListElement { name: "Bob";   phone: "555-0102"; color: "#4f8cff" }
}
```

- `name`, `phone`, and `color` are roles.
- In a delegate they are available as `model.name`, `model.phone`, `model.color` (or unqualified `name`, `phone`, `color` when there is no name clash).
- `index` is the item's position (`0`, `1`, …).
- `contacts.count` is the number of items.

### Other model types

| Model value | What the delegate receives |
|---|---|
| `ListModel` | Roles as `model.<role>` |
| JavaScript array, e.g. `model: ["Qt", "QML"]` | Current value as `modelData`, position as `index` |
| Number, e.g. `model: 5` | `index` from `0` to `4` |
| C++ `QAbstractItemModel` (later chapter) | Roles exposed by the C++ model |

```qml
Repeater {
    model: ["Qt", "QML", "C++"]

    Rectangle {
        width: 80; height: 30
        Text { anchors.centerIn: parent; text: modelData }   // "Qt", "QML", ...
    }
}
```

---

## 5. How the example is built

The example uses **one** `ListModel` named `contacts` and feeds it to **four** data-driven types:

```text
ListModel { id: contacts }   ← one source of truth
        │
        ├──► ListView  (top-left)   delegate: avatar + name + phone row
        ├──► GridView  (top-right)  delegate: colored tile with initial + name
        ├──► TableView (bottom-left) delegate: one full-width row cell
        └──► Repeater  (bottom-right) delegate: small colored chip in a Flow

Toolbar: [Add item] [Remove last]  Items: N
```

- All four use `model: contacts`.
- Each has its own **delegate**, so the same data looks different in each view.
- The toolbar calls `contacts.append(...)` and `contacts.remove(...)`; all four update automatically because they are bound to the model.
- `ListView` and `GridView` keep a `currentIndex` and highlight the selected item.
- `TableView` with a plain `ListModel` sees **one column**, so its delegate draws the row's fields inside that single full-width cell. For true multi-column data, use a model that exposes columns (`QAbstractTableModel`, or Qt Labs `TableModel` where available).
- `Repeater` creates all delegates immediately and places them in a `Flow`; it has no scrolling or recycling.

---

## 6. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#6-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 08.Positioners_Layouts_ModelView / 03.ModelView / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Model/View — ListView, GridView, TableView and Repeater.
// Goal  : show one ListModel feeding four data-driven views:
//           • ListView  — vertical, scrollable, virtualised rows
//           • GridView  — scrollable tiles, virtualised
//           • TableView — scrollable row/column view (one cell per row here)
//           • Repeater  — creates every delegate immediately, no scrolling
//         Each view has its own delegate, and all update automatically when
//         the model gains or loses items.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Rectangle, Text, Row, Column, Grid, Flow,
// ListView, GridView, TableView, Repeater, ListModel, ListElement, MouseArea.
import QtQuick

// Root OS window of the example.
Window {
    width: 1280
    height: 840
    visible: true
    minimumWidth: 960
    minimumHeight: 780
    title: qsTr("08.03 — Model/View")

    // Dark background.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // ========================================================================
    // THE MODEL — one source of truth for all four views.
    // ListModel stores a list of ListElement objects. Each property in a
    // ListElement (name, phone, color) becomes a role that delegates can read.
    // ========================================================================
    ListModel {
        id: contacts

        ListElement { name: "Alice Johnson";  phone: "555-0101"; color: "#e05d44" }
        ListElement { name: "Bob Brown";      phone: "555-0102"; color: "#4f8cff" }
        ListElement { name: "Charlie Davis";  phone: "555-0103"; color: "#37b26c" }
        ListElement { name: "Diana Evans";    phone: "555-0104"; color: "#bb9af7" }
        ListElement { name: "Eve Wilson";     phone: "555-0105"; color: "#e0af68" }
        ListElement { name: "Frank Miller";   phone: "555-0106"; color: "#2ac3de" }
        ListElement { name: "Grace Lee";      phone: "555-0107"; color: "#f7768e" }
        ListElement { name: "Henry Taylor";   phone: "555-0108"; color: "#9ece6a" }
    }

    // Outer Column stacks the header and the 2x2 grid of demo cards.
    Column {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 14

        // --------------------------------------------------------------------
        // HEADER — title, explanation, and two actions that mutate the model.
        // --------------------------------------------------------------------
        Column {
            id: header
            width: parent.width
            spacing: 8

            Text {
                text: "Model → View → Delegate"
                color: "white"
                font.pixelSize: 24
                font.bold: true
            }

            Text {
                width: parent.width
                text: "One ListModel feeds four views. ListView, GridView and TableView recycle delegates and scroll; Repeater creates every delegate immediately. Each view has its own delegate, and all update when the model changes."
                color: "#9aa5ce"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }

            // Toolbar. Plain Rectangles + MouseArea are used as lightweight
            // buttons so the example stays inside QtQuick (no Controls import).
            Row {
                spacing: 10

                // Add a new item to the end of the model.
                Rectangle {
                    width: 140
                    height: 34
                    radius: 8
                    color: "#2e7d32"

                    Text {
                        anchors.centerIn: parent
                        text: "Add item"
                        color: "white"
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            // append() adds one object; every view bound to
                            // `contacts` refreshes automatically.
                            contacts.append({
                                name: "Person " + (contacts.count + 1),
                                phone: "555-01" + (10 + contacts.count),
                                color: ["#e05d44", "#4f8cff", "#37b26c",
                                        "#bb9af7", "#e0af68", "#2ac3de"][contacts.count % 6]
                            })
                        }
                    }
                }

                // Remove the last item (no-op when the model is empty).
                Rectangle {
                    width: 140
                    height: 34
                    radius: 8
                    color: "#b03a48"

                    Text {
                        anchors.centerIn: parent
                        text: "Remove last"
                        color: "white"
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (contacts.count > 0)
                                contacts.remove(contacts.count - 1)
                        }
                    }
                }

                // Binding: count changes when append/remove is called.
                Text {
                    height: 34
                    verticalAlignment: Text.AlignVCenter
                    text: "Items: " + contacts.count
                    color: "#c0caf5"
                    font.pixelSize: 13
                }
            }
        }

        // --------------------------------------------------------------------
        // 2x2 CARD GRID
        // The cards use fixed height 290; their width is half of the grid width
        // so the demo still fits when the window is resized.
        // --------------------------------------------------------------------
        Grid {
            width: parent.width
            columns: 2
            spacing: 16

            // ================================================================
            // 1. LISTVIEW — vertical, virtualised, scrollable
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "ListView — vertical rows"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                ListView {
                    id: listView
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    clip: true
                    spacing: 6

                    model: contacts

                    // One delegate is created per visible item; roles are
                    // available as model.name / model.phone / model.color.
                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 48
                        radius: 8
                        color: listView.currentIndex === index ? "#313a52" : "#252a3a"

                        Row {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            Rectangle {
                                width: 30
                                height: 30
                                radius: 15
                                anchors.verticalCenter: parent.verticalCenter
                                color: model.color

                                Text {
                                    anchors.centerIn: parent
                                    text: model.name.charAt(0)
                                    color: "white"
                                    font.bold: true
                                }
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1

                                Text {
                                    text: model.name
                                    color: "white"
                                    font.pixelSize: 13
                                    font.bold: true
                                }

                                Text {
                                    text: model.phone
                                    color: "#9aa5ce"
                                    font.pixelSize: 11
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                listView.currentIndex = index
                                console.log("ListView selected:", model.name)
                            }
                        }
                    }
                }
            }

            // ================================================================
            // 2. GRIDVIEW — same model, tile layout
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "GridView — tiles"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                GridView {
                    id: gridView
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    clip: true
                    cellWidth: 110
                    cellHeight: 100
                    flow: GridView.FlowLeftToRight

                    model: contacts

                    delegate: Item {
                        width: 100
                        height: 90

                        Rectangle {
                            width: 92
                            height: 82
                            anchors.centerIn: parent
                            radius: 10
                            color: model.color
                            border.color: gridView.currentIndex === index ? "white" : "transparent"
                            border.width: 2

                            Column {
                                anchors.centerIn: parent
                                spacing: 3

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: model.name.charAt(0)
                                    color: "white"
                                    font.pixelSize: 20
                                    font.bold: true
                                }

                                Text {
                                    width: 78
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: model.name
                                    color: "white"
                                    font.pixelSize: 11
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    gridView.currentIndex = index
                                    console.log("GridView selected:", model.name)
                                }
                            }
                        }
                    }
                }
            }

            // ================================================================
            // 3. TABLEVIEW — row/column view.
            // With a plain ListModel the TableView sees one column, so each
            // row cell draws the row's fields in a horizontal Row. For real
            // multi-column data, use a model that exposes columns
            // (QAbstractTableModel / Qt Labs TableModel).
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "TableView — virtualised rows"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                TableView {
                    id: tableView
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    clip: true
                    model: contacts

                    // TableView asks these functions for the size of every
                    // row/column. One ListModel column → one full-width column.
                    rowHeightProvider: function(row) { return 44 }
                    columnWidthProvider: function(column) { return tableView.width }

                    delegate: Rectangle {
                        implicitWidth: 500
                        implicitHeight: 44
                        color: row % 2 === 0 ? "#202433" : "#252a3a"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            Rectangle {
                                width: 26
                                height: 26
                                radius: 13
                                anchors.verticalCenter: parent.verticalCenter
                                color: model.color

                                Text {
                                    anchors.centerIn: parent
                                    text: model.name.charAt(0)
                                    color: "white"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }

                            Text {
                                width: 180
                                anchors.verticalCenter: parent.verticalCenter
                                text: model.name
                                color: "white"
                                font.pixelSize: 13
                                elide: Text.ElideRight
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: model.phone
                                color: "#9aa5ce"
                                font.pixelSize: 12
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: console.log("TableView selected:", model.name)
                        }
                    }
                }
            }

            // ================================================================
            // 4. REPEATER — not a view: creates all delegates immediately.
            // Good for small, fixed collections; no recycling, no scrolling.
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "Repeater — all delegates created"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                // Flow arranges the repeated chips; Repeater itself is not a
                // visual element and does not position anything.
                Flow {
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    spacing: 8

                    Repeater {
                        model: contacts

                        delegate: Rectangle {
                            width: 130
                            height: 48
                            radius: 8
                            color: model.color

                            Column {
                                anchors.centerIn: parent
                                spacing: 1

                                Text {
                                    width: 112
                                    text: model.name
                                    color: "white"
                                    font.pixelSize: 12
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: model.phone
                                    color: "white"
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
```

---

## 7. Line by line

| Construct | What it does |
|---|---|
| `ListModel { id: contacts ... }` | The model: eight `ListElement` objects with `name`, `phone`, `color` roles |
| `ListView { model: contacts; delegate: ... }` | Creates one delegate per visible contact, vertically, with scrolling |
| `delegate: Rectangle { width: ListView.view.width }` | The delegate fills the list width; `ListView.view` refers to the enclosing view |
| `listView.currentIndex === index` | Highlights the selected delegate; `index` is the model position |
| `GridView { cellWidth: 110; cellHeight: 100 }` | Lays delegates out as tiles; the view, not the model, controls the cell size |
| `GridView.view` / `gridView.currentIndex` | Same current-item idea as `ListView`, adapted to tiles |
| `TableView { rowHeightProvider / columnWidthProvider }` | Tells the table how tall each row and how wide each column should be |
| `row % 2 === 0` in the TableView delegate | Alternating row colors; `row` is provided by `TableView` |
| `Repeater { model: contacts; delegate: ... }` | Creates a delegate for every contact immediately; no scrolling/recycling |
| `Flow { ... }` around the Repeater | Positions the repeated chips and wraps them |
| `contacts.append({ ... })` | Adds a model item; every view bound to `contacts` updates |
| `contacts.remove(contacts.count - 1)` | Removes the last item; every view updates |
| `Text { text: "Items: " + contacts.count }` | A binding that re-evaluates when the model count changes |

---

## 8. Changing the model at runtime

A `ListModel` is mutable. Changes are broadcast to every view bound to it:

| Method | What it does |
|---|---|
| `append(object)` | Add an item at the end |
| `insert(index, object)` | Insert an item at a position |
| `remove(index, count)` | Remove one or more items |
| `move(from, to, count)` | Move items within the model |
| `set(index, object)` | Replace the item at an index |
| `setProperty(index, role, value)` | Change one role of one item |
| `get(index)` | Read the item object at an index |
| `clear()` | Remove all items |
| `count` | Number of items (read-only property) |

Example from this project:

```qml
contacts.append({
    name: "Person " + (contacts.count + 1),
    phone: "555-01" + (10 + contacts.count),
    color: "#4f8cff"
})

if (contacts.count > 0)
    contacts.remove(contacts.count - 1)
```

The views do not need to be refreshed manually — their `model` binding is enough.

> **Caution:** mutating a model while iterating it in JavaScript can invalidate indices. Remove from the end, or collect indices first and remove in descending order.

---

## 9. Delegates and role access

Inside a delegate, several context properties are available:

| Name | Meaning | Available in |
|---|---|---|
| `index` | Position of the item in the model | `ListView`, `GridView`, `TableView`, `Repeater` |
| `model` | The model item / role accessor | All model-driven delegates |
| `model.<role>` | A named role from `ListModel` | `ListModel` delegates |
| `modelData` | The current value | JS array / simple list models |
| `ListView.view`, `GridView.view`, `PathView.view` | The enclosing view (for width, currentIndex, …) | Respective views |
| `row`, `column` | Current cell coordinates | `TableView` delegate |

Common patterns:

```qml
// Fill the list width from inside the delegate
width: ListView.view.width

// Highlight the current item
color: listView.currentIndex === index ? "#313a52" : "#252a3a"

// Use a model role
text: model.name
```

> **IDs and scope:** a delegate is its own component instance. The view's `id` (e.g. `listView`) is accessible from the delegate because the delegate is declared inside the view's file, but the delegate should not rely on private internals of the view. Prefer attached properties such as `ListView.view` when the delegate is moved to a separate file.

---

## 10. Performance and recycling

Views are built for large data sets:

- `ListView`, `GridView`, and `TableView` create delegates **lazily** for the visible area (plus a small cache) and **reuse** them while scrolling.
- `cacheBuffer` controls how much extra content is kept ready around the viewport.
- `Repeater` creates **all** delegates immediately. It is fine for 10–50 small chips; it is a bad choice for 10,000 rows.
- Delegates should be lightweight. Avoid heavy JavaScript or expensive image loading in a delegate that is created/reused often.
- Give views a real size (`anchors.fill`, `Layout.fillWidth/fillHeight`, or explicit width/height). A view with zero size cannot lay out or scroll anything.

```text
ListView/GridView/TableView:       Repeater:
visible items only                 every item at once
delegates recycled                 no recycling
built-in scrolling                 no scrolling
best for large/dynamic data        best for small fixed sets
```

---

## 11. Model/View vs positioners and layouts

| | Positioners | Layouts | Model/View |
|---|---|---|---|
| Children come from | hand-written declarations | hand-written declarations | a model |
| Number of items | small, fixed | small, fixed | any size, often dynamic |
| Resizes children | ❌ | ✅ | views manage delegate/cell size |
| Scrolling | ❌ | ❌ | ✅ for `ListView`/`GridView`/`TableView` |
| Recycling | ❌ | ❌ | ✅ for views (not `Repeater`) |
| Use when | fixed toolbar/row/grid | responsive forms/dashboards | repeated data, lists, grids, tables |

The full comparison and decision guide is in the [chapter index](../README.md#2-the-difference).

---

## 12. Common mistakes

- ❌ **Forgetting `model`.** A view without a model shows nothing.
- ❌ **Forgetting `delegate`.** A view with a model but no delegate creates no visuals.
- ❌ **Delegate has no size.** A `ListView` delegate with no `width`/`height` is invisible; set them explicitly (often `width: ListView.view.width`).
- ❌ **View has no size.** `ListView` / `GridView` / `TableView` need a width and height (anchors, layout fill, or explicit values) to lay out and scroll.
- ❌ **Using `parent.width` inside a delegate when the parent is the view's content item.** Prefer `ListView.view.width` (or the corresponding attached property) for predictable results.
- ❌ **Expecting `Repeater` to scroll or recycle.** It creates every delegate at once; use a real view for large data.
- ❌ **Expecting a `ListModel` to give `TableView` multiple columns.** A plain `ListModel` is one column; use a model that exposes columns for a real table.
- ❌ **Role name clashes.** A role called `color` can collide with the delegate's `color` property; use `model.color` to be explicit.
- ❌ **Changing model data outside the model API.** Use `set`, `setProperty`, `append`, etc., so views receive the change notifications.
- ❌ **Using `index` after the model changes.** Indices shift; store stable IDs or re-query with `get(index)` when needed.

---

## 13. Exercise

1. Add a `status` role to every `ListElement` (`"online"` / `"offline"`) and show it in the ListView delegate with a small colored dot.
2. Change `GridView`'s `cellWidth` / `cellHeight` to `160` / `140` and observe the reflow. Then change `flow` to `GridView.FlowTopToBottom`.
3. Add a `TableView` header row above the table using a `Row` with three labels, and align them with the delegate's fields.
4. Add a `Clear all` button that calls `contacts.clear()`. Confirm all four views empty.
5. Change the `Repeater` model to `model: 100` with a tiny rectangle delegate, then replace it with a `ListView` and compare the startup behavior.
6. **Stretch challenge:** create a second `ListModel` with different roles and bind it to a new `ListView`; verify that each view can have its own model and delegate.
7. **Stretch challenge:** add a `PathView` using the same `contacts` model (items follow a `Path`), to see that the model/delegate pattern is independent of the view type.

---

## 14. Quick Q&A

| Question | Answer |
|---|---|
| **What are the three parts of Model/View?** | Model (data), view (layout/scrolling), delegate (visual template for one item). |
| **What is the difference between `ListView` and `Repeater`?** | `ListView` is a scrollable, recycling view; `Repeater` creates every delegate immediately and does not scroll or recycle. |
| **What is `modelData`?** | The current value when the model is a simple JS array or list (not a `ListModel` with named roles). |
| **What is `index`?** | The position of the current item in the model, starting at `0`. |
| **How do I access a named role?** | `model.name` (or unqualified `name` if there is no clash). |
| **How do I fill the list width from a delegate?** | `width: ListView.view.width` (or `GridView.view.width`). |
| **How do I react to a click?** | Put a `MouseArea` in the delegate and use `index` / `model.<role>` to know which item was clicked. |
| **How do I add an item?** | `listModel.append({ role1: value1, role2: value2 })`. |
| **How do I remove an item?** | `listModel.remove(index, count)`. |
| **Do all views update when the model changes?** | Yes — every view bound to that model receives the change notifications. |
| **Why is my TableView one column wide?** | A plain `ListModel` exposes one column. Use `QAbstractTableModel` (or another column-aware model) for a multi-column table. |
| **When should I use Model/View instead of a layout?** | When the children represent data, especially when the count is large, dynamic, scrollable, or reused. Use layouts/positioners for a fixed hand-written UI structure. |

---

**Previous:** [02 — Layouts](../02.Layouts/README.md)  
**Next:** see the [roadmap](../../ROADMAP.md) for the next chapter
