// ============================================================================
// 09.QuickControls / 01.BusyIndicator / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — BusyIndicator.
// Goal  : show the spinning "busy" control:
//           • running: true / false starts and stops the animation
//           • size is controlled with width / height
//           • a simulated load that starts and finishes on a Timer
//         Use BusyIndicator when the duration is UNKNOWN; use ProgressBar when
//         you can report a percentage.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Timer, ...
import QtQuick

// QtQuick.Controls: BusyIndicator, Button, Label.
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
    title: qsTr("09.01 — BusyIndicator")

    color: "#12141c"

    // True while the simulated load is running.
    property bool loading: false

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "BusyIndicator — a spinner for unknown durations"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "BusyIndicator shows that work is happening when you cannot say how long it will take. Bind its `running` property to your loading state; it spins while true and stops when set to false."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW — main toggle and size variants
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 300
            spacing: 16

            // ================================================================
            // CARD 1 — run / stop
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
                    text: "running = true / false"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 14

                    BusyIndicator {
                        id: busy
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 96
                        Layout.preferredHeight: 96
                        running: root.loading
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: busy.running ? "Loading…" : "Idle"
                        color: busy.running ? "#7aa2f7" : "#7c86a8"
                        font.pixelSize: 15
                        font.bold: true
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 10

                        Button {
                            text: "Start"
                            enabled: !root.loading
                            onClicked: root.loading = true
                        }

                        Button {
                            text: "Stop"
                            enabled: root.loading
                            onClicked: root.loading = false
                        }
                    }
                }
            }

            // ================================================================
            // CARD 2 — sizes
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
                    text: "Sizes — width and height"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 18

                    ColumnLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        BusyIndicator { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 32; Layout.preferredHeight: 32; running: true }
                        Label { Layout.alignment: Qt.AlignHCenter; text: "32 px"; color: "#7c86a8"; font.pixelSize: 11 }
                    }

                    ColumnLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        BusyIndicator { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 56; Layout.preferredHeight: 56; running: true }
                        Label { Layout.alignment: Qt.AlignHCenter; text: "56 px"; color: "#7c86a8"; font.pixelSize: 11 }
                    }

                    ColumnLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 6
                        BusyIndicator { Layout.alignment: Qt.AlignHCenter; Layout.preferredWidth: 84; Layout.preferredHeight: 84; running: true }
                        Label { Layout.alignment: Qt.AlignHCenter; text: "84 px"; color: "#7c86a8"; font.pixelSize: 11 }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 2 — a simulated load that finishes
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 170
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "Simulated load — the spinner stops when the Timer fires"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                spacing: 16

                BusyIndicator {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 42
                    running: root.loading
                }

                Label {
                    Layout.fillWidth: true
                    text: root.loading
                          ? "Fetching data… (2 seconds)"
                          : "Result: 42 items loaded"
                    color: "#c0caf5"
                    font.pixelSize: 14
                }

                Button {
                    text: root.loading ? "Loading…" : "Reload"
                    enabled: !root.loading
                    onClicked: {
                        root.loading = true
                        loadTimer.restart()
                    }
                }
            }
        }

        // Spacer so the cards stay at the top.
        Item { Layout.fillHeight: true }
    }

    // One-shot timer: after 2 seconds the fake load finishes.
    Timer {
        id: loadTimer
        interval: 2000
        repeat: false
        onTriggered: root.loading = false
    }
}
