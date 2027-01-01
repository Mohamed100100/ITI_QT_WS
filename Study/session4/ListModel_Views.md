
# Qt QML ListModel and View Types

> **Where this fits:** study note for [08 — Positioners, Layouts and Model/View](../../08.Positioners_Layouts_ModelView/README.md), with examples in the [To-Do List](../../Projects/To_Do_List/README.md) and [Gallery App](../../Projects/Gallery_APP/README.md) projects.

## Introduction

Qt QML provides a powerful **Model–View architecture** that separates:

```
Data  →  Model
Display  →  View
Rendering of each item  →  Delegate
```

This architecture allows the same **data model** to be displayed using different **views**, such as:

* **ListView**
* **GridView**
* **TableView**
* **PathView**
* **Repeater**

In this example, we use:

```
ListModel + GridView
```

to display a collection of contacts.

---

# Model–View–Delegate Architecture

Qt uses the following structure:

```
Data
 ↓
Model
 ↓
View
 ↓
Delegate
 ↓
UI
```

### Model

Stores the **data**.

### View

Controls **how data is arranged**.

### Delegate

Defines **how each item is drawn**.

---

# Example Architecture in Our Code

```
ListModel
   ↓
GridView
   ↓
Rectangle Delegate
   ↓
Text displaying name and number
```

---

# Full Code

Below is your code with **detailed explanations**.

```qml
import QtQuick

// Main application window
Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("Hello World")

    // -----------------------------
    // MODEL SECTION
    // -----------------------------

    // ListModel is used to store a list of data elements.
    // Each element is represented by a ListElement.

    ListModel {
        id: listModel

        // Each ListElement represents one item in the model.
        // These properties will be available inside the delegate.

        ListElement {
            number:1
            name: "John Doe"
            mycolor: "red"
        }

        ListElement {
            number:2
            name: "Jane Smith"
            mycolor: "blue"
        }

        ListElement {
            number:3
            name: "Alice Johnson"
            mycolor: "green"
        }

        ListElement {
            number:4
            name: "Bob Brown"
            mycolor: "yellow"
        }

        ListElement {
            number:5
            name: "Charlie Davis"
            mycolor: "orange"
        }

        ListElement {
            number:6
            name: "Eve Wilson"
            mycolor: "purple"
        }

        ListElement {
            number:7
            name: "Frank Miller"
            mycolor: "pink"
        }

        ListElement {
            number:8
            name: "Grace Lee"
            mycolor: "cyan"
        }

        ListElement {
            number:9
            name: "Hank Taylor"
            mycolor: "magenta"
        }

        ListElement {
            number:10
            name: "Ivy Anderson"
            mycolor: "lime"
        }
    }

    // -----------------------------
    // VIEW SECTION
    // -----------------------------

    // GridView is used to display items in a grid layout.
    // Each element of the model will be displayed using the delegate.

    GridView {

        id: gridViewId

        // The model provides the data
        model: listModel

        // The view fills the entire window
        anchors.fill: parent

        // This determines the direction of item placement
        // FlowTopToBottom means items fill vertically first
        flow: GridView.FlowTopToBottom

        // -----------------------------
        // DELEGATE SECTION
        // -----------------------------

        // The delegate defines how each model item appears.

        delegate: Rectangle {

            // Each item in the grid is displayed as a rectangle

            width: 100
            height: 100

            // "mycolor" is a property coming from the ListElement
            // Each rectangle will get its color from the model
            color: mycolor

            border.color: "black"
            border.width: 1

            radius: 10

            // Display the text inside the rectangle
            Text {

                anchors.centerIn: parent

                // name and number come from the model
                text: name + "_" + number

                color: "white"

                font.bold: true
                font.pointSize: 20
            }
        }
    }
}
```

---

# Understanding ListModel

`ListModel` stores structured data inside QML (it act as a container of the data and it isn't displayed in the UI , it is just container)

Example:

```
ListModel
   ├── ListElement
   ├── ListElement
   ├── ListElement
```

Each `ListElement` represents **one item in the model**.

Example:

```
name = John Doe
number = 1
color = red
```

These properties become **available inside the delegate**.

---

# What is a Delegate?

The **delegate defines how each item appears in the UI**.

Example:

```
Delegate = Rectangle
```

Each element of the model creates a new delegate instance.

So if the model has:

```
10 elements
```

Qt will create:

```
10 rectangles
```

---

# What is GridView?

`GridView` displays items in a **grid layout**.

Example layout:

```
[Item] [Item] [Item]
[Item] [Item] [Item]
[Item] [Item] [Item]
```

Each cell uses the **delegate** to display the data.

---

# GridView Flow

```
flow: GridView.FlowTopToBottom
```

This means items are filled **vertically first**.

Example:

```
Column 1:
1
2
3

Column 2:
4
5
6
```

Other option:

```
GridView.FlowLeftToRight
```

Which fills **row first**.

---

# How Data Reaches the Delegate

For each `ListElement`, Qt automatically passes properties to the delegate.

Example element:

```
ListElement {
    number:1
    name:"John Doe"
    mycolor:"red"
}
```

Inside delegate we can directly use:

```
name
number
mycolor
```

---

# Other View Types in QML

The same `ListModel` can be used with multiple views.

---

# 1 ListView

Displays items vertically.

Example:

```
Item1
Item2
Item3
Item4
```

Example:

```qml
ListView{
    model:listModel

    delegate: Text{
        text:name
    }
}
```

---

# 2 GridView

Displays items in a grid.

Example:

```
[1] [2] [3]
[4] [5] [6]
```

Used when displaying:

* images
* contact cards
* app icons

---

# 3 TableView

Displays data in rows and columns.

Example:

```
Name        Number
John        1
Jane        2
Alice       3
```

Used for:

* spreadsheets
* data tables

---

# 4 PathView

Displays items along a **custom path**.

Example:

```
Carousel UI
Cover Flow UI
```

Items move along a defined curve.

---

# 5 Repeater

Creates multiple components based on a model.

Example:

```
Repeater{
    model:10

    Rectangle{
        width:50
        height:50
    }
}
```

Repeater **does not handle scrolling** like ListView.

---

# Execution Flow of the Example

```
Application starts
        ↓
ListModel created
        ↓
GridView reads the model
        ↓
For each ListElement
        ↓
GridView creates delegate
        ↓
Rectangle displayed
        ↓
Text uses model properties
```

---

# Resulting UI

Your UI will look like a **colored grid of rectangles**:

```
[John_1]   [Jane_2]   [Alice_3]
[Bob_4]    [Charlie_5] [Eve_6]
[Frank_7]  [Grace_8]  [Hank_9]
[Ivy_10]
```

Each rectangle:

* has different **color**
* shows **name and number**

---

# Key Concepts Learned

From this example you learned:

* ListModel
* ListElement
* Model–View architecture
* Delegate concept
* GridView layout
* Data binding in QML

---

# Summary

The Qt Model–View architecture works as follows:

```
ListModel (Data)
       ↓
GridView (Layout)
       ↓
Delegate (Visual Representation)
       ↓
UI Elements
```

This architecture makes Qt applications:

* scalable
* modular
* easy to maintain

---


