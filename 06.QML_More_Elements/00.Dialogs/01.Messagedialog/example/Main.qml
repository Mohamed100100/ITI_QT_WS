// ============================================================================
// 06.QML_More_Elements / 00.Dialogs / 01.Messagedialog / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : MessageDialog — a standard message box with a title, main text,
//         optional informative text and a combination of standard buttons.
//
// `open()` shows the dialog. Clicking an accepting button (Ok, Yes, ...) emits
// `accepted`; clicking Cancel/No or closing the dialog emits `rejected`.
// `buttonClicked(button, role)` reports exactly which button was pressed.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// QtQuick.Dialogs: MessageDialog and the other standard dialogs.
import QtQuick.Dialogs

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 860
    height: 560
    minimumWidth: 620
    minimumHeight: 460
    visible: true
    title: qsTr("06.01 — MessageDialog")
    color: "#12141c"

    // Feedback shown in the window after the dialog is used.
    property string status: "No dialog opened yet"
    property string lastButton: "—"
    property int acceptedCount: 0
    property int rejectedCount: 0

    // Shows the pre-configured dialog.
    function openMessageDialog() {
        messageDialog.open()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "MessageDialog — ask the user a question"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "MessageDialog combines a title, main text, informative text and standard button flags. Handle the user's answer with onAccepted and onRejected."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Card: the dialog configuration shown as a readable summary.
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
                    spacing: 12

                    Label {
                        text: "Configured dialog"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "title: \"Confirm action\""
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "text: \"Apply the new Wi-Fi profile?\""
                        color: "#c0caf5"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "informativeText: \"The device will disconnect and reconnect with the updated settings.\""
                        color: "#9aa5ce"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "buttons: MessageDialog.Ok | MessageDialog.Cancel"
                        color: "#5fd39a"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // Card: trigger and live feedback.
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
                    spacing: 12

                    Button {
                        Layout.fillWidth: true
                        text: "Open message dialog"
                        onClicked: root.openMessageDialog()
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        text: "Status: " + root.status
                        color: "#e79ac4"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Last button: " + root.lastButton
                        color: "#c0caf5"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Accepted: " + root.acceptedCount
                        color: "#5fd39a"
                        font.pixelSize: 13
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Rejected: " + root.rejectedCount
                        color: "#f7768e"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }

    // The MessageDialog itself. It is hidden until open() is called.
    MessageDialog {
        id: messageDialog

        // Title shown in the dialog's title bar.
        title: "Confirm action"

        // Main question / message text.
        text: "Apply the new Wi-Fi profile?"

        // Extra explanation shown under the main text.
        informativeText: "The device will disconnect and reconnect with the updated settings."

        // Standard buttons combined with the bitwise OR operator.
        buttons: MessageDialog.Ok | MessageDialog.Cancel

        // Fires for accepting buttons such as Ok or Yes.
        onAccepted: {
            root.acceptedCount += 1
            root.status = "Accepted — OK clicked"
        }

        // Fires for Cancel/No or when the dialog is closed.
        onRejected: {
            root.rejectedCount += 1
            root.status = "Rejected — Cancel clicked or closed"
        }

        // Reports the exact standard button that was pressed.
        onButtonClicked: function(button, role) {
            if (button === MessageDialog.Ok) {
                root.lastButton = "Ok (role " + role + ")"
            } else if (button === MessageDialog.Cancel) {
                root.lastButton = "Cancel (role " + role + ")"
            } else {
                root.lastButton = "Other (role " + role + ")"
            }
        }
    }
}
