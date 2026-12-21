// ============================================================================
// 09.QuickControls / 10.Switch / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Switch.
// Goal  : show the on/off switch:
//           • checked is the on/off state, text is the label
//           • onCheckedChanged / onToggled react to changes
//           • a switch can drive other properties (visible, enabled, …)
//           • Switch vs CheckBox: a switch is an action, a checkbox is a choice
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: Switch, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 700
    visible: true
    minimumWidth: 860
    minimumHeight: 640
    title: qsTr("09.10 — Switch")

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
            text: "Switch — a sliding on/off toggle"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Switch is a two-state control with the familiar sliding look. `checked` holds the state; `onCheckedChanged` and `onToggled` tell you when it flips. Use a Switch for settings that take effect immediately."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 320
            spacing: 16

            // ================================================================
            // CARD 1 — settings switches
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
                    text: "1 · Settings — Wi-Fi and Bluetooth"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 6

                    Switch {
                        id: wifiSwitch
                        text: "Wi-Fi"
                        onCheckedChanged: {
                            wifiStatus.text = checked ? "Wi-Fi is ON" : "Wi-Fi is OFF"
                            root.status = "Wi-Fi: " + (checked ? "ON" : "OFF")
                        }
                    }

                    Label {
                        id: wifiStatus
                        text: "Wi-Fi is OFF"
                        color: "#7c86a8"
                        font.pixelSize: 12
                        leftPadding: 16
                    }

                    Switch {
                        id: bluetoothSwitch
                        text: "Bluetooth"
                        onCheckedChanged: {
                            bluetoothStatus.text = checked ? "Bluetooth is ON" : "Bluetooth is OFF"
                            root.status = "Bluetooth: " + (checked ? "ON" : "OFF")
                        }
                    }

                    Label {
                        id: bluetoothStatus
                        text: "Bluetooth is OFF"
                        color: "#7c86a8"
                        font.pixelSize: 12
                        leftPadding: 16
                    }
                }
            }

            // ================================================================
            // CARD 2 — switch driving other properties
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
                    text: "2 · A switch driving other properties"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    Switch {
                        id: secretSwitch
                        text: "Show secret message"
                        onToggled: root.status = "secret message: "
                                               + (checked ? "shown" : "hidden")
                    }

                    // The label's visibility is bound to the switch state.
                    Label {
                        text: "You found the secret!"
                        visible: secretSwitch.checked
                        color: "#7aa2f7"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Switch {
                        text: "Disabled switch"
                        checked: true
                        enabled: false
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Switch also has checked, text and position; the whole control is just a styled AbstractButton, so it works with ButtonGroup too."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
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

        Item { Layout.fillHeight: true }
    }
}
