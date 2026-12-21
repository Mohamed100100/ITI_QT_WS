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
