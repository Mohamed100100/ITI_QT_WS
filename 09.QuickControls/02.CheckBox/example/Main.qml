// ============================================================================
// 09.QuickControls / 02.CheckBox / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — CheckBox.
// Goal  : show the three checkbox patterns:
//           • independent on/off options (checked, onCheckedChanged)
//           • an exclusive group (ButtonGroup.group) — like radio buttons
//           • a tristate "Select all" box (Qt.Unchecked / Qt.PartiallyChecked /
//             Qt.Checked)
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: CheckBox, ButtonGroup, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 720
    visible: true
    minimumWidth: 860
    minimumHeight: 660
    title: qsTr("09.02 — CheckBox")

    color: "#12141c"

    // Number of checked fruits; drives the tristate "Select all" box.
    property int checkedCount: 0
    // Status line text.
    property string status: "Ready"

    // Recompute the tristate checkbox from the three child checkboxes.
    function syncSelection() {
        let n = 0
        if (apple.checked) n += 1
        if (pear.checked) n += 1
        if (plum.checked) n += 1
        root.checkedCount = n

        if (n === 0)
            allBox.checkState = Qt.Unchecked
        else if (n === 3)
            allBox.checkState = Qt.Checked
        else
            allBox.checkState = Qt.PartiallyChecked
    }

    Component.onCompleted: syncSelection()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "CheckBox — a boolean option"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "CheckBox holds a checked state and, optionally, a tristate. Independent boxes let the user pick any combination; a ButtonGroup makes them exclusive like radio buttons."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — independent checkboxes
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "Independent checkboxes"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 4

                CheckBox {
                    text: "Enable notifications"
                    checked: true
                    onCheckedChanged: root.status = "notifications: " + (checked ? "on" : "off")
                }

                CheckBox {
                    text: "Dark mode"
                    onCheckedChanged: root.status = "dark mode: " + (checked ? "on" : "off")
                }

                CheckBox {
                    text: "Disabled option"
                    checked: true
                    enabled: false
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW — exclusive group and tristate
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 280
            spacing: 16

            // ================================================================
            // CARD 2 — exclusive group
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 16
                    text: "Exclusive group — one choice only"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                // ButtonGroup is exclusive by default: only one member can be
                // checked at a time. Assign a box to it with the attached
                // property ButtonGroup.group.
                ButtonGroup {
                    id: sizeGroup
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 4

                    CheckBox {
                        text: "Small"
                        checked: true
                        ButtonGroup.group: sizeGroup
                        onCheckedChanged: if (checked) root.status = "size: Small"
                    }

                    CheckBox {
                        text: "Medium"
                        ButtonGroup.group: sizeGroup
                        onCheckedChanged: if (checked) root.status = "size: Medium"
                    }

                    CheckBox {
                        text: "Large"
                        ButtonGroup.group: sizeGroup
                        onCheckedChanged: if (checked) root.status = "size: Large"
                    }
                }
            }

            // ================================================================
            // CARD 3 — tristate "Select all"
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 16
                    text: "Tristate — Select all"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 4

                    // tristate: true lets the box show three states.
                    // Qt.Unchecked, Qt.PartiallyChecked, Qt.Checked.
                    CheckBox {
                        id: allBox
                        text: "Select all (" + root.checkedCount + " / 3)"
                        tristate: true
                        onClicked: {
                            // Decide from the children, not from the click,
                            // so the parent stays a pure summary.
                            const turnOn = root.checkedCount < 3
                            apple.checked = turnOn
                            pear.checked = turnOn
                            plum.checked = turnOn
                            root.status = turnOn ? "selected all fruits" : "cleared all fruits"
                        }
                    }

                    CheckBox {
                        id: apple
                        text: "Apple"
                        onCheckedChanged: {
                            root.syncSelection()
                            root.status = "apple: " + (checked ? "on" : "off")
                        }
                    }

                    CheckBox {
                        id: pear
                        text: "Pear"
                        onCheckedChanged: {
                            root.syncSelection()
                            root.status = "pear: " + (checked ? "on" : "off")
                        }
                    }

                    CheckBox {
                        id: plum
                        text: "Plum"
                        onCheckedChanged: {
                            root.syncSelection()
                            root.status = "plum: " + (checked ? "on" : "off")
                        }
                    }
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
    }
}
