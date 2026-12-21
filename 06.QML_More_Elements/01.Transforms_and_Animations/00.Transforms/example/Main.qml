// ============================================================================
// 06.QML_More_Elements / 01.Transforms_and_Animations / 00.Transforms
//   / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Transforms — how Item transforms work without animation.
//
// The blue box uses the convenience properties rotation, scale and
// transformOrigin. The green box uses the generic transform list with a
// Rotation and a Scale object, both pivoting around the top-left corner.
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Rectangle, Label, transforms.
import QtQuick

// QtQuick.Controls: Label, Button, Slider, ComboBox.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    // Window size and dark background shared by the chapter examples.
    width: 960
    height: 620
    minimumWidth: 780
    minimumHeight: 560
    visible: true
    title: qsTr("06.00 — Transforms")
    color: "#12141c"

    // State driven by the controls below. Both boxes read these values.
    property real rotationValue: 0
    property real scaleValue: 1.0
    property int originIndex: 0

    // Restore every control and transform to its starting value.
    function resetTransforms() {
        rotationSlider.value = 0
        scaleSlider.value = 1.0
        originCombo.currentIndex = 0
        root.rotationValue = 0
        root.scaleValue = 1.0
        root.originIndex = 0
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header.
        Label {
            Layout.fillWidth: true
            text: "Transforms — rotate, scale and pivot points"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Changes here are instant. The blue box uses Item properties (rotation, scale, transformOrigin); the green box uses a transform list with Rotation and Scale objects."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // Stage card: two boxes side by side for comparison.
            Rectangle {
                id: stage
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1
                clip: true

                // Faint centre guides so the pivot point is easy to imagine.
                Rectangle {
                    anchors.centerIn: parent
                    width: 1
                    height: parent.height - 48
                    color: "#2f3547"
                }

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 48
                    height: 1
                    color: "#2f3547"
                }

                Label {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "Stage — direct Item properties (blue) vs transform list (green)"
                    color: "#7c86a8"
                    font.pixelSize: 12
                }

                // Blue box: direct properties on the Item.
                Rectangle {
                    id: directBox
                    width: 120
                    height: 120
                    radius: 16
                    color: "#7aa2f7"
                    y: parent.height / 2 - height / 2
                    x: parent.width / 2 - width / 2 - 130

                    // Direct convenience properties.
                    rotation: root.rotationValue
                    scale: root.scaleValue

                    // Pivot point for rotation and scale.
                    transformOrigin: root.originIndex === 0 ? Item.Center
                                   : root.originIndex === 1 ? Item.TopLeft
                                   : Item.BottomRight

                    Label {
                        anchors.centerIn: parent
                        text: "rotation\nscale\norigin"
                        horizontalAlignment: Text.AlignHCenter
                        color: "#12141c"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }

                // Green box: generic transform list around its top-left corner.
                Rectangle {
                    id: listBox
                    width: 120
                    height: 120
                    radius: 16
                    color: "#5fd39a"
                    y: parent.height / 2 - height / 2
                    x: parent.width / 2 - width / 2 + 130

                    transform: [
                        Rotation {
                            origin.x: 0
                            origin.y: 0
                            angle: root.rotationValue
                        },
                        Scale {
                            origin.x: 0
                            origin.y: 0
                            xScale: root.scaleValue
                            yScale: root.scaleValue
                        }
                    ]

                    Label {
                        anchors.centerIn: parent
                        text: "transform:\n[Rotation,\nScale]"
                        horizontalAlignment: Text.AlignHCenter
                        color: "#12141c"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }

            // Controls card: sliders, origin selector and reset.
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
                    spacing: 10

                    Label {
                        Layout.fillWidth: true
                        text: "Controls"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        text: "Rotation: " + Math.round(root.rotationValue) + "°"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    Slider {
                        id: rotationSlider
                        Layout.fillWidth: true
                        from: -180
                        to: 180
                        stepSize: 1
                        value: 0
                        onValueChanged: root.rotationValue = value
                    }

                    Label {
                        text: "Scale: " + root.scaleValue.toFixed(2) + "×"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    Slider {
                        id: scaleSlider
                        Layout.fillWidth: true
                        from: 0.5
                        to: 1.6
                        stepSize: 0.05
                        value: 1.0
                        onValueChanged: root.scaleValue = value
                    }

                    Label {
                        Layout.topMargin: 4
                        text: "transformOrigin (blue box)"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    ComboBox {
                        id: originCombo
                        Layout.fillWidth: true
                        model: ["Center", "TopLeft", "BottomRight"]
                        currentIndex: 0
                        onActivated: function(index) {
                            root.originIndex = index
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Button {
                            Layout.fillWidth: true
                            text: "Rotate +15°"
                            onClicked: rotationSlider.value = Math.max(-180, Math.min(180, rotationSlider.value + 15))
                        }

                        Button {
                            Layout.fillWidth: true
                            text: "Scale +0.1×"
                            onClicked: scaleSlider.value = Math.min(1.6, scaleSlider.value + 0.1)
                        }
                    }

                    Button {
                        Layout.fillWidth: true
                        text: "Reset transforms"
                        onClicked: root.resetTransforms()
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        text: "The convenience properties use transformOrigin; the transform list objects define their own origin."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
