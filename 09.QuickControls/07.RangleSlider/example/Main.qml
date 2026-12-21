// ============================================================================
// 09.QuickControls / 07.RangleSlider / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — RangeSlider.
// Goal  : show the two-handle slider used to pick a range:
//           • from / to / stepSize set the scale and the snapping
//           • first.value and second.value are the two handles
//           • orientation: Qt.Vertical turns it upright
//           • the handles cannot cross each other
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: RangeSlider, Button, Label.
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
    title: qsTr("09.07 — RangeSlider")

    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "RangeSlider — pick a minimum and a maximum"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "RangeSlider is a Slider with two handles: `first.value` and `second.value` bound the selected range. `from` and `to` set the outer limits, `stepSize` snaps the values, and the handles stop when they meet."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD ROW
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 360
            spacing: 16

            // ================================================================
            // CARD 1 — horizontal price range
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
                    text: "1 · Horizontal range — price filter"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 14

                    Label {
                        text: "Select a price range:"
                        color: "#c0caf5"
                        font.pixelSize: 14
                    }

                    // Two handles on one track.
                    // first.value = left handle, second.value = right handle.
                    RangeSlider {
                        id: priceSlider
                        Layout.fillWidth: true

                        from: 0
                        to: 1000
                        stepSize: 10
                        first.value: 200
                        second.value: 800
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: "$" + Math.round(priceSlider.first.value)
                              + "  –  $" + Math.round(priceSlider.second.value)
                        color: "#7aa2f7"
                        font.pixelSize: 22
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Range width: $" + Math.round(priceSlider.second.value
                                                           - priceSlider.first.value)
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 10

                        Button {
                            text: "Reset"
                            onClicked: {
                                priceSlider.first.value = 200
                                priceSlider.second.value = 800
                            }
                        }

                        Button {
                            text: "Select all"
                            onClicked: {
                                priceSlider.first.value = priceSlider.from
                                priceSlider.second.value = priceSlider.to
                            }
                        }
                    }
                }
            }

            // ================================================================
            // CARD 2 — vertical range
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
                    text: "2 · Vertical range — orientation"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    anchors.topMargin: 54
                    spacing: 24

                    RangeSlider {
                        id: verticalSlider
                        Layout.preferredWidth: 70
                        Layout.preferredHeight: 200
                        Layout.alignment: Qt.AlignVCenter

                        orientation: Qt.Vertical
                        from: 0
                        to: 100
                        stepSize: 1
                        first.value: 25
                        second.value: 75
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter
                        spacing: 10

                        Label {
                            text: "Low:  " + Math.round(verticalSlider.first.value)
                            color: "#7aa2f7"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        Label {
                            text: "High: " + Math.round(verticalSlider.second.value)
                            color: "#7aa2f7"
                            font.pixelSize: 16
                            font.bold: true
                        }

                        Label {
                            Layout.fillWidth: true
                            text: "On a vertical RangeSlider `first` is the lower value and `second` the upper value, just like the horizontal one."
                            color: "#7c86a8"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER NOTE
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Tips: stepSize: 0 makes the range continuous; set first.value > second.value and the control swaps them. RangeSlider lives in QtQuick.Controls alongside Slider."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
