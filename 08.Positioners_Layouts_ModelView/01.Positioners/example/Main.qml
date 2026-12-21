// ============================================================================
// 08.Positioners_Layouts_ModelView / 01.Positioners / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Positioners — Row, Column, Grid, Flow.
// Goal  : show that positioners arrange their children but NEVER resize them.
//         Every child below sets its own width/height; the positioner only
//         decides x/y positions (and wraps in the case of Flow).
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Rectangle, Text, Row, Column, Grid, Flow, Repeater.
import QtQuick

// Root OS window of the example.
Window {
    width: 960
    height: 680
    visible: true
    title: qsTr("08.01 — Positioners")

    // Dark background for the whole window.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // Outer Column is only used to stack the heading, the four demo cards,
    // and the footer. The real lesson is inside the cards.
    Column {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Heading.
        Text {
            width: parent.width
            text: "Positioners — arrange only, never resize"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        // One-line explanation of the golden rule.
        Text {
            width: parent.width
            text: "Each child sets its own width and height. Row, Column, Grid and Flow only decide where those fixed-size children go."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // FOUR DEMO CARDS
        // The outer Grid is itself a positioner: it places the four cards in
        // two columns, but it does not stretch them. Every card is 445 x 235.
        // --------------------------------------------------------------------
        Grid {
            columns: 2
            columnSpacing: 18
            rowSpacing: 18

            // ================================================================
            // 1. ROW — horizontal positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Row"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "Horizontal · children keep their own size"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Row places the four 52x52 children side by side.
                    // Repeater is not a positioner; it just creates children.
                    Row {
                        spacing: 8

                        Repeater {
                            model: 4

                            Rectangle {
                                width: 52
                                height: 52
                                radius: 8
                                // index comes from Repeater (0..3).
                                color: Qt.hsla(index / 4, 0.65, 0.6, 1.0)

                                Text {
                                    anchors.centerIn: parent
                                    text: index + 1
                                    color: "white"
                                    font.bold: true
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 8  ·  each child is 52 × 52"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }

            // ================================================================
            // 2. COLUMN — vertical positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Column"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "Vertical · children keep their own size"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Inner Column stacks four 150x24 bars vertically.
                    Column {
                        spacing: 6

                        Repeater {
                            model: 4

                            Rectangle {
                                width: 150
                                height: 24
                                radius: 6
                                color: Qt.hsla(0.55 + index / 12, 0.55, 0.62, 1.0)

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    x: 10
                                    text: "item " + (index + 1)
                                    color: "white"
                                    font.pixelSize: 12
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 6  ·  each child is 150 × 24"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }

            // ================================================================
            // 3. GRID — fixed matrix positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Grid"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "columns: 3 · children keep their own size"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Grid places nine 44x44 children in three columns.
                    // It does NOT make the children fill the available width.
                    Grid {
                        columns: 3
                        spacing: 6

                        Repeater {
                            model: 9

                            Rectangle {
                                width: 44
                                height: 44
                                radius: 6
                                color: Qt.hsla(index / 9, 0.65, 0.62, 1.0)

                                Text {
                                    anchors.centerIn: parent
                                    text: index + 1
                                    color: "white"
                                    font.pixelSize: 12
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 6  ·  each cell child is 44 × 44"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }

            // ================================================================
            // 4. FLOW — wrapping positioner
            // ================================================================
            Rectangle {
                width: 445
                height: 235
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Column {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    Text {
                        text: "Flow"
                        color: "white"
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        text: "Like Row, but wraps when it runs out of width"
                        color: "#9aa5ce"
                        font.pixelSize: 13
                    }

                    // Flow is given a fixed width (410 px) so the wrapping is
                    // visible. Children keep their own width; Flow just moves
                    // them to the next line when they no longer fit.
                    Rectangle {
                        width: 410
                        height: 108
                        radius: 8
                        color: "#151822"

                        Flow {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            Repeater {
                                model: [
                                    "Qt", "QML", "C++", "JavaScript",
                                    "Positioners", "Layouts", "Views",
                                    "Models", "Delegates", "Repeater"
                                ]

                                Rectangle {
                                    // Chip width follows its label's natural width.
                                    width: tag.implicitWidth + 18
                                    height: 26
                                    radius: 13
                                    color: Qt.hsla(index / 10, 0.6, 0.68, 1.0)

                                    Text {
                                        id: tag
                                        anchors.centerIn: parent
                                        text: modelData
                                        color: "#10121a"
                                        font.pixelSize: 12
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        text: "spacing: 6  ·  each chip has its own width"
                        color: "#7f8aa3"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // Footer: the key takeaway.
        Text {
            width: parent.width
            text: "No Layout.* properties here: positioners place fixed-size children; they never stretch them."
            color: "#7f8aa3"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
