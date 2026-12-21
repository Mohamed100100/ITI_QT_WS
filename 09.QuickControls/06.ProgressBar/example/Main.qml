// ============================================================================
// 09.QuickControls / 06.ProgressBar / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — ProgressBar.
// Goal  : show determinate and indeterminate progress:
//           • from / to / value → a bar that reports a percentage
//           • indeterminate: true → a busy bar when the duration is unknown
//           • a Timer drives a fake download, with Start / Pause / Reset
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Timer.
import QtQuick

// QtQuick.Controls: ProgressBar, Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 760
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("09.06 — ProgressBar")

    color: "#12141c"

    // Current progress value (0–100) for the determinate bar.
    property real progress: 0
    // True while the fake download timer is running.
    property bool running: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "ProgressBar — show how much is done"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "When you know the total, set from, to and value (determinate). When you do not, set `indeterminate: true` and the bar animates to show activity."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — determinate progress with controls
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 260
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "Determinate — from 0 to 100"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 12

                ProgressBar {
                    id: progressBar
                    Layout.fillWidth: true
                    from: 0
                    to: 100
                    value: root.progress
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Label {
                        text: Math.round(progressBar.value) + "%"
                        color: "#7aa2f7"
                        font.pixelSize: 20
                        font.bold: true
                        Layout.preferredWidth: 70
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: root.running ? "Pause" : "Start"
                        onClicked: root.running = !root.running
                    }

                    Button {
                        text: "Reset"
                        onClicked: {
                            root.running = false
                            root.progress = 0
                        }
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "The Timer below adds 1 to the value every 50 ms while running."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD ROW — indeterminate and custom range
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            spacing: 16

            // ================================================================
            // CARD 2 — indeterminate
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
                    text: "Indeterminate — unknown duration"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    ProgressBar {
                        Layout.fillWidth: true
                        indeterminate: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "An interpolating bar with no percentage. Use when a task is running but you cannot report progress."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // ================================================================
            // CARD 3 — custom from / to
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
                    text: "Custom range — from 0 to 250"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 12

                    ProgressBar {
                        Layout.fillWidth: true
                        from: 0
                        to: 250
                        value: 125
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "125 / 250 — value does not have to be a percentage; from/to define the scale."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
    }

    // Fake download: adds 1 to progress every 50 ms while running.
    Timer {
        interval: 50
        repeat: true
        running: root.running
        onTriggered: {
            if (root.progress < 100) {
                root.progress += 1
            } else {
                root.running = false
            }
        }
    }
}
