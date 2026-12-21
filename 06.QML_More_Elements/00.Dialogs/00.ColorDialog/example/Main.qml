// ============================================================================
// 06.QML_More_Elements / 00.Dialogs / 00.ColorDialog / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : ColorDialog — Qt Quick Dialogs' built-in colour picker.
//
// The dialog is created once as a child of the window and stays hidden until
// `open()` is called. When the user accepts, read `selectedColor`; when the
// user cancels or closes the dialog, `onRejected` runs and the previous
// colour stays in place.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// QtQuick.Dialogs: ColorDialog, MessageDialog, FileDialog, ...
import QtQuick.Dialogs

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 860
    height: 560
    minimumWidth: 620
    minimumHeight: 460
    visible: true
    title: qsTr("06.00 — ColorDialog")
    color: "#12141c"

    // Previewed colour (starts with the chapter's accent blue).
    property color selectedColor: "#7aa2f7"

    // Human-readable status of the last dialog interaction.
    property string status: "No dialog opened yet"

    // Count accepted choices (a tiny bit of observable state).
    property int acceptedCount: 0

    // Opens the dialog with the colour that is currently previewed.
    function openColorDialog() {
        colorDialog.selectedColor = root.selectedColor
        colorDialog.open()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "ColorDialog — pick a colour"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "import QtQuick.Dialogs gives you platform-native dialogs. Create the dialog once, call open() from a button, and read selectedColor in onAccepted."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Card: live colour preview.
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    Label {
                        text: "Current colour"
                        color: "#c0caf5"
                        font.pixelSize: 14
                        font.bold: true
                    }

                    // The swatch always shows root.selectedColor.
                    Rectangle {
                        id: swatch
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: 12
                        color: root.selectedColor
                        border.color: "#2f3547"
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: root.selectedColor.toString()
                            color: "#12141c"
                            font.pixelSize: 14
                            font.bold: true
                        }
                    }
                }
            }

            // Card: controls and feedback.
            Rectangle {
                Layout.preferredWidth: 320
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    Label {
                        Layout.fillWidth: true
                        text: "Try the dialog"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Open color dialog"
                        onClicked: root.openColorDialog()
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Reset to default blue"
                        onClicked: {
                            root.selectedColor = "#7aa2f7"
                            root.status = "Reset to default blue"
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        text: "Status: " + root.status
                        color: "#e79ac4"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Accepted: " + root.acceptedCount
                        color: "#5fd39a"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    // The ColorDialog itself. It is invisible until open() is called.
    ColorDialog {
        id: colorDialog

        title: "Choose a colour"

        // Runs when the user confirms with OK / Choose.
        onAccepted: {
            root.selectedColor = colorDialog.selectedColor
            root.acceptedCount += 1
            root.status = "Accepted → " + colorDialog.selectedColor
        }

        // Runs when the user cancels or closes the dialog.
        onRejected: {
            root.status = "Rejected — colour unchanged"
        }
    }
}
