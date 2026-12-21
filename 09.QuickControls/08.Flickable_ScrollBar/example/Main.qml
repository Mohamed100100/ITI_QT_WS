// ============================================================================
// 09.QuickControls / 08.Flickable_ScrollBar / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — Flickable + ScrollBar.
// Goal  : show how to scroll content larger than its viewport:
//           • Flickable: contentWidth / contentHeight + clip: true
//           • ScrollBar.vertical / ScrollBar.horizontal attached to a Flickable
//           • ScrollBar policy: AlwaysOn / AsNeeded / AlwaysOff
//           • reading contentY and scrolling programmatically
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Column, Row, Repeater, Flickable.
import QtQuick

// QtQuick.Controls: ScrollBar, Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 800
    visible: true
    minimumWidth: 860
    minimumHeight: 720
    title: qsTr("09.08 — Flickable + ScrollBar")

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
            text: "Flickable + ScrollBar — scroll content larger than the view"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Flickable is the scrolling surface underneath every view. Set contentWidth / contentHeight to the size of the content, enable clip, and attach a ScrollBar to show where you are."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — vertical Flickable
        // --------------------------------------------------------------------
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
                text: "1 · Vertical flick — 30 rows with an always-visible scroll bar"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            // Flickable fills the card below the title.
            Flickable {
                id: verticalFlick
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                clip: true

                // Content size: width follows the viewport, height is the
                // natural height of the Column inside.
                contentWidth: width
                contentHeight: listColumn.implicitHeight

                Column {
                    id: listColumn
                    width: verticalFlick.width

                    Repeater {
                        model: 30

                        Rectangle {
                            width: listColumn.width
                            height: 48
                            color: index % 2 === 0 ? "#252a3a" : "#202433"

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                text: "Row " + (index + 1)
                                color: "#c0caf5"
                                font.pixelSize: 13
                            }
                        }
                    }
                }

                // Attached vertical scroll bar: Flickable positions it at its
                // right edge and links it to contentY automatically.
                ScrollBar.vertical: ScrollBar {
                    policy: ScrollBar.AlwaysOn
                }
            }

            // Read-out row overlaid at the bottom of the card.
            RowLayout {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 16
                spacing: 10

                Label {
                    text: "contentY: " + Math.round(verticalFlick.contentY)
                          + " / " + Math.round(Math.max(0, verticalFlick.contentHeight
                                                         - verticalFlick.height))
                    color: "#7c86a8"
                    font.pixelSize: 12
                }

                Item { Layout.fillWidth: true }

                Button {
                    text: "Top"
                    onClicked: verticalFlick.contentY = 0
                }

                Button {
                    text: "Bottom"
                    onClicked: verticalFlick.contentY =
                               Math.max(0, verticalFlick.contentHeight - verticalFlick.height)
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 2 — horizontal Flickable
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 190
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 16
                text: "2 · Horizontal flick — chips with an as-needed scroll bar"
                color: "white"
                font.pixelSize: 16
                font.bold: true
            }

            Flickable {
                id: horizontalFlick
                anchors.fill: parent
                anchors.margins: 16
                anchors.topMargin: 54
                clip: true
                contentWidth: chipRow.implicitWidth
                contentHeight: height

                Row {
                    id: chipRow
                    spacing: 10

                    Repeater {
                        model: 15

                        Rectangle {
                            width: 150
                            height: 72
                            radius: 10
                            color: Qt.hsla(index / 15, 0.55, 0.55, 1)

                            Label {
                                anchors.centerIn: parent
                                text: "Chip " + (index + 1)
                                color: "white"
                                font.pixelSize: 14
                                font.bold: true
                            }
                        }
                    }
                }

                // Attached horizontal scroll bar: appears only when needed.
                ScrollBar.horizontal: ScrollBar {
                    policy: ScrollBar.AsNeeded
                }
            }
        }
    }
}
