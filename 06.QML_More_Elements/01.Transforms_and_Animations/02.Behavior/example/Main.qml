// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 02.Behavior
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Behavior — implicit animation whenever a property changes.
//
// Each Behavior on <property> wraps an animation that QML runs automatically
// every time that property is assigned or its binding produces a new value.
// Click the stage to move the tile; the buttons change its color and scale.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, MouseArea.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 900
    height: 600
    minimumWidth: 700
    minimumHeight: 520
    visible: true
    title: qsTr("06.02 — Behavior")
    color: "#12141c"

    // Target position of the tile. The stage click updates these values.
    property real targetX: 40
    property real targetY: 40

    // State toggled by the buttons.
    property bool highlight: false
    property bool enlarged: false

    // Move the tile centre towards a point, clamping it inside the stage.
    function moveTo(centerX, centerY) {
        root.targetX = Math.max(16, Math.min(stage.width - movingTile.width - 16,
                                              centerX - movingTile.width / 2))
        root.targetY = Math.max(16, Math.min(stage.height - movingTile.height - 16,
                                              centerY - movingTile.height / 2))
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "Behavior — animate implicitly on change"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "No animation is started by hand here. Every assignment to x, y, color or scale is animated because the tile declares a Behavior on each property."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Stage card: click anywhere to move the tile.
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
                    text: "Click anywhere in the stage — the tile glides there"
                    color: "#7c86a8"
                    font.pixelSize: 12
                }

                // The tile with one Behavior per animated property.
                Rectangle {
                    id: movingTile
                    width: 96
                    height: 96
                    radius: 18
                    x: root.targetX
                    y: root.targetY
                    color: root.highlight ? "#5fd39a" : "#7aa2f7"
                    scale: root.enlarged ? 1.25 : 1.0

                    // Implicit horizontal movement animation.
                    Behavior on x {
                        NumberAnimation {
                            duration: 420
                            easing.type: Easing.OutCubic
                        }
                    }

                    // Implicit vertical movement animation.
                    Behavior on y {
                        NumberAnimation {
                            duration: 420
                            easing.type: Easing.OutCubic
                        }
                    }

                    // Implicit color transition.
                    Behavior on color {
                        ColorAnimation {
                            duration: 500
                        }
                    }

                    // Implicit scale transition.
                    Behavior on scale {
                        NumberAnimation {
                            duration: 260
                            easing.type: Easing.OutBack
                        }
                    }

                    Label {
                        anchors.centerIn: parent
                        text: "tile"
                        color: "#12141c"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                // MouseArea declared last sits on top and receives every click.
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(mouse) {
                        root.moveTo(mouse.x, mouse.y)
                    }
                }
            }

            // Controls card: toggle color/scale and reset.
            Rectangle {
                Layout.preferredWidth: 290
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
                        Layout.fillWidth: true
                        text: "Try each Behavior"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Target: (" + Math.round(root.targetX) + ", "
                              + Math.round(root.targetY) + ")"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    Button {
                        Layout.fillWidth: true
                        text: root.highlight ? "Switch to blue" : "Switch to green"
                        onClicked: root.highlight = !root.highlight
                    }

                    Button {
                        Layout.fillWidth: true
                        text: root.enlarged ? "Shrink tile" : "Enlarge tile"
                        onClicked: root.enlarged = !root.enlarged
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Reset tile"
                        onClicked: {
                            root.highlight = false
                            root.enlarged = false
                            root.targetX = 40
                            root.targetY = 40
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        text: "Behavior on x and y use NumberAnimation, Behavior on color uses ColorAnimation, and Behavior on scale uses NumberAnimation."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
