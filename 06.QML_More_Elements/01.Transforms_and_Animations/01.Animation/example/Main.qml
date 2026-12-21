// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 01.Animation
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Animation — explicit QML animation types driven by a running flag.
//
// Three animations affect the same box:
//   NumberAnimation on x          -> moves left/right
//   RotationAnimation on rotation -> spins it
//   PropertyAnimation on scale    -> pulses its size
// Start, Stop and Reset buttons toggle `root.running` and restore values.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, animations.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 920
    height: 580
    minimumWidth: 720
    minimumHeight: 500
    visible: true
    title: qsTr("06.01 — Animation")
    color: "#12141c"

    // Single switch that starts or stops all three animations.
    property bool running: false

    // Start all animations together.
    function startAnimation() {
        root.running = true
    }

    // Stop them wherever they currently are.
    function stopAnimation() {
        root.running = false
    }

    // Stop and restore the box's starting position, rotation and scale.
    function resetAnimation() {
        root.running = false
        movingBox.x = 48
        movingBox.rotation = 0
        movingBox.scale = 1.0
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "Animation — drive properties over time"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "NumberAnimation on x moves the box, RotationAnimation on rotation spins it, and PropertyAnimation on scale makes it pulse. All three bind their running property to root.running."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // Stage card: the animated box.
        Rectangle {
            id: stage
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1
            clip: true

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 14
                text: "Explicit animations on x, rotation and scale"
                color: "#7c86a8"
                font.pixelSize: 12
            }

            Rectangle {
                id: movingBox
                y: 190
                x: 48
                width: 96
                height: 96
                radius: 20
                color: "#7aa2f7"
                border.color: "#bb9af7"
                border.width: 2

                Label {
                    anchors.centerIn: parent
                    text: "animate"
                    color: "#12141c"
                    font.pixelSize: 12
                    font.bold: true
                }

                // NumberAnimation is the specialised numeric property animation.
                NumberAnimation on x {
                    from: 48
                    to: Math.max(48, stage.width - movingBox.width - 48)
                    duration: 2400
                    loops: Animation.Infinite
                    easing.type: Easing.InOutQuad
                    running: root.running
                }

                // RotationAnimation handles angles and spin direction.
                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 2400
                    loops: Animation.Infinite
                    direction: RotationAnimation.Clockwise
                    running: root.running
                }

                // PropertyAnimation can animate any property by name/on syntax.
                PropertyAnimation on scale {
                    from: 1.0
                    to: 1.25
                    duration: 1200
                    loops: Animation.Infinite
                    easing.type: Easing.InOutSine
                    running: root.running
                }
            }
        }

        // Controls card: start / stop / reset + status.
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 132
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Start animation"
                        enabled: !root.running
                        onClicked: root.startAnimation()
                    }

                    Button {
                        text: "Stop animation"
                        enabled: root.running
                        onClicked: root.stopAnimation()
                    }

                    Button {
                        text: "Reset animation"
                        onClicked: root.resetAnimation()
                    }

                    Label {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignRight
                        text: root.running ? "● Running" : "■ Stopped"
                        color: root.running ? "#5fd39a" : "#9aa5ce"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "loops: Animation.Infinite makes each animation repeat until running becomes false. Reset stops the animations and restores x, rotation and scale."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
