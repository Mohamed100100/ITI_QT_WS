# 03 — ComboBox

> **Goal:** show a dropdown selector, bind it to simple or structured models, and handle user selection.

**The one-sentence version:**

> `ComboBox` displays the current item and opens a popup list; `model`, `currentIndex` and `currentText` are its core API.

This topic is part of [chapter 09 — Qt Quick Controls](../README.md).

![Screenshot of the example app showing a string-array ComboBox, a ListModel ComboBox and an editable ComboBox.](images/combobox.png)

*Screenshot of the [`example/`](example) app — a string-array model, a `ListModel` with a custom delegate, and an editable ComboBox.*

---

## Table of contents

1. [What it is](#1-what-it-is)
2. [Key properties](#2-key-properties)
3. [Signals and handlers](#3-signals-and-handlers)
4. [How the example is built](#4-how-the-example-is-built)
5. [Example in this folder](#5-example-in-this-folder)
6. [Line by line](#6-line-by-line)
7. [Common mistakes](#7-common-mistakes)
8. [Exercise](#8-exercise)
9. [Quick Q&A](#9-quick-qa)

---

## 1. What it is

`ComboBox` lets the user pick **one** item from a list. The list comes from `model` and can be:

- a JavaScript array of strings — e.g. `["Apple", "Banana"]`
- a `ListModel` with named roles — e.g. `ListElement { text: "Cairo"; location: "Egypt" }`
- any Qt model (a C++ `QAbstractItemModel` or `QStringList`)

```qml
import QtQuick
import QtQuick.Controls

ComboBox {
    model: ["Apple", "Banana", "Cherry"]
    onActivated: console.log(currentIndex, currentText)
}
```

Two properties distinguish **display** from **selection**:

- `currentText` is the selected item's text (`textRole` decides which role that is).
- `displayText` is what the **closed** box shows — override it to combine roles.

Set `editable: true` to let the user type a value that is not in the list.

---

## 2. Key properties

| Property | Type | What it does |
|---|---|---|
| `model` | `var` | Array, `ListModel`, or Qt model |
| `textRole` | `string` | Which model role becomes `currentText` (for `ListModel`) |
| `currentIndex` | `int` | Index of the selected item |
| `currentText` | `string` | Text of the selected item |
| `displayText` | `string` | Text shown in the closed box (defaults to `currentText`) |
| `count` | `int` (read-only) | Number of items |
| `editable` | `bool` | Allow typing a custom value |
| `editText` | `string` | The text in the editable field |
| `delegate` | `Component` | Item used for each popup row |
| `highlightedIndex` | `int` | Row highlighted in the popup |
| `popup` | `Popup` | The dropdown popup itself |

---

## 3. Signals and handlers

| Signal / handler | When it fires |
|---|---|
| `activated(int index)` → `onActivated` | The **user** picked an item |
| `accepted()` → `onAccepted` | Enter pressed in editable mode |
| `currentIndexChanged()` → `onCurrentIndexChanged` | Selection index changed (user or code) |
| `currentTextChanged()` → `onCurrentTextChanged` | Selected text changed |
| `editTextChanged()` → `onEditTextChanged` | The editable field text changed |
| `activated()` also fires | When an item is chosen from the popup |

**Rule of thumb:** react to `onActivated` when you care about *the user's choice*; use `onCurrentIndexChanged` when you also want programmatic changes to update your UI.

---

## 4. How the example is built

The example stacks three cards:

```text
Window
└── ColumnLayout
    ├── Label (title) + Label (explanation)
    ├── Card 1: Array model
    │   ├── ComboBox (Apple, Banana, Cherry, …)
    │   └── Label showing currentIndex / currentText / count
    ├── Card 2: ListModel + delegate + displayText
    │   ├── ListModel (text, location)
    │   └── ComboBox
    │       ├── textRole: "text"
    │       ├── delegate: ItemDelegate showing text + location
    │       └── displayText: "City (Country)"
    ├── Card 3: Editable ComboBox
    │   ├── ComboBox (editable: true)
    │   └── Label showing editText
    └── Status bar
```

`onActivated` on each combo writes the picked item into the status bar.

---

## 5. Example in this folder

The [`example/`](example) folder is a complete CMake project — [`CMakeLists.txt`](example/CMakeLists.txt), [`main.cpp`](example/main.cpp), and the fully commented [`Main.qml`](example/Main.qml):

> **Build & run:** the self-contained project is in [`example/`](example) — open `example/CMakeLists.txt` in Qt Creator, or follow [How to run the examples](../README.md#4-how-to-run-the-examples). For a quick preview without building: `cd example && qml Main.qml`.

```qml
// ============================================================================
// 09.QuickControls / 03.ComboBox / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — ComboBox.
// Goal  : show the three common models and the selection API:
//           • simple string array (currentIndex / currentText)
//           • ListModel with roles + custom delegate + textRole
//           • editable ComboBox (editText, accepted)
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, ListModel/ListElement.
import QtQuick

// QtQuick.Controls: ComboBox, ItemDelegate, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 820
    visible: true
    minimumWidth: 860
    minimumHeight: 760
    title: qsTr("09.03 — ComboBox")

    color: "#12141c"

    // Status line text.
    property string status: "Ready"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "ComboBox — pick one item from a list"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "ComboBox shows the current item and opens a popup list of choices. Its model can be a JavaScript array, a ListModel, or any Qt model; `currentIndex` and `currentText` describe the selection."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — simple array model
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 210
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "1 · Array model — string list"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 16

                ComboBox {
                    id: fruitCombo
                    Layout.preferredWidth: 260
                    model: ["Apple", "Banana", "Cherry", "Date", "Elderberry"]

                    // `activated` fires only when the USER picks an item;
                    // `currentIndexChanged` fires for any change (code too).
                    onActivated: {
                        root.status = "activated [" + currentIndex + "] " + currentText
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "currentIndex = " + fruitCombo.currentIndex
                          + "\ncurrentText  = " + fruitCombo.currentText
                          + "\ncount        = " + fruitCombo.count
                    color: "#c0caf5"
                    font.pixelSize: 13
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 2 — ListModel with roles and a custom delegate
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 250
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "2 · ListModel — roles, custom delegate and displayText"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            // Model with two roles: text and location.
            ListModel {
                id: cityModel
                ListElement { text: "Cairo";      location: "Egypt" }
                ListElement { text: "Alexandria"; location: "Egypt" }
                ListElement { text: "Luxor";      location: "Egypt" }
                ListElement { text: "Paris";      location: "France" }
                ListElement { text: "Tokyo";      location: "Japan" }
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 16

                ComboBox {
                    id: cityCombo
                    Layout.preferredWidth: 300

                    model: cityModel
                    // textRole tells ComboBox which role is `currentText`.
                    textRole: "text"

                    // The popup delegate can draw any role you like.
                    delegate: ItemDelegate {
                        width: cityCombo.width
                        text: model.text + "  ·  " + model.location
                        highlighted: cityCombo.highlightedIndex === index
                    }

                    // displayText controls what the closed box shows.
                    function locationOf(index) {
                        return (index >= 0 && index < cityModel.count)
                                ? cityModel.get(index).location
                                : ""
                    }

                    displayText: currentIndex >= 0
                                 ? currentText + "  (" + locationOf(currentIndex) + ")"
                                 : "Choose a city"

                    onActivated: {
                        root.status = "city [" + currentIndex + "] " + currentText
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Picking an item shows its location in the closed box, while the popup still lists every role."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 3 — editable ComboBox
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 210
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "3 · Editable ComboBox — type your own value"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 16

                ComboBox {
                    id: editableCombo
                    Layout.preferredWidth: 300
                    editable: true
                    model: ["Cairo", "Alexandria", "Luxor", "Aswan"]

                    // In editable mode the user can type text that is not in
                    // the model. `accepted` fires on Enter (or when the popup
                    // selection is accepted).
                    onAccepted: {
                        root.status = "accepted custom value: " + editText
                    }

                    onActivated: {
                        root.status = "picked from list: " + currentText
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "editText = \"" + editableCombo.editText + "\"\nType a city and press Enter."
                    color: "#c0caf5"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS BAR
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            radius: 10
            color: "#202433"
            border.color: "#2f3547"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 16
                verticalAlignment: Text.AlignVCenter
                text: root.status
                color: "#c0caf5"
                font.pixelSize: 14
                elide: Text.ElideRight
            }
        }

        Item { Layout.fillHeight: true }
    }
}
```

---

## 6. Line by line

| Construct | What it does |
|---|---|
| `model: ["Apple", "Banana", ...]` | Simple array model |
| `onActivated: ...` | Runs only when the user picks an item |
| `currentIndex` / `currentText` | Read the selection |
| `ListModel` + `ListElement { text; location }` | Structured model with roles |
| `textRole: "text"` | Chooses the role used for `currentText` |
| `delegate: ItemDelegate { text: model.text + " · " + model.location }` | Custom popup row |
| `displayText: currentText + " (" + locationOf(currentIndex) + ")"` | Custom closed-box text |
| `locationOf(index)` | Helper that calls `cityModel.get(index)` safely |
| `editable: true` | User can type instead of picking |
| `editText` | The typed text in editable mode |
| `onAccepted` | Enter pressed in editable mode |

---

## 7. Common mistakes

- ❌ **Forgetting `textRole` with a `ListModel`.** Without it the combo shows the wrong role (or nothing); set `textRole: "text"` or a role that exists.
- ❌ **Calling `model.get(i)` when `model` is an array.** `get()` exists on `ListModel`; arrays use `model[i]`.
- ❌ **Using `currentIndexChanged` to detect user picks.** It also fires when *you* set `currentIndex`; use `activated` for user intent.
- ❌ **Confusing `currentText` and `editText`.** `editText` is the editable field; `currentText` is the selected item.
- ❌ **Calling `currentIndex` before a model is set.** It is `-1` when nothing is selected — guard before indexing.
- ❌ **Forgetting `import QtQuick.Controls`.** `ComboBox` and `ItemDelegate` are Controls types.

---

## 8. Exercise

1. Change the array model to a `ListModel` with `name` and `capital` roles; show the capital in a `Label` when an item is activated.
2. Use `currentIndex: 2` on the fruit combo and check that the label updates immediately (and that no `activated` fires).
3. Implement `displayText` on the editable combo so it shows `"Type a city…"` when `editText` is empty.
4. Add a `Button` that calls `fruitCombo.incrementCurrentIndex()` and one that calls `fruitCombo.decrementCurrentIndex()`.
5. **Stretch:** populate a second `ComboBox` based on the choice in the first (country → cities).

---

## 9. Quick Q&A

| Question | Answer |
|---|---|
| **How do I get the selected text?** | `currentText` (or `model.get(currentIndex).<role>` for other roles). |
| **How do I react to a user choice?** | `onActivated: ...` — `activated` carries the index. |
| **How do I use a `ListModel`?** | Set `model: myListModel` and `textRole: "roleName"`. |
| **How do I show more than one role in the closed box?** | Override `displayText`. |
| **How do I allow custom values?** | `editable: true`, then read `editText` on `onAccepted`. |
| **How do I know the item count?** | `count` (read-only). |
| **Can I clear the selection?** | Set `currentIndex = -1`; guard code that indexes the model. |
| **What if the popup list is too wide?** | Set `popup.width` or give the combo a fixed width and use `elide` in the delegate. |

---

**Previous:** [02 — CheckBox](../02.CheckBox/README.md)  
**Next:** [04 — Dial / Knob](../04.Dial_Knob/README.md)
