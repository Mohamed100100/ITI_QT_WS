// ============================================================================
// 08.Positioners_Layouts_ModelView / 02.Layouts / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Layouts — RowLayout, ColumnLayout, GridLayout.
// Goal  : show that layouts both arrange AND resize children. The attached
//         Layout.* properties decide which children stretch, which stay fixed,
//         and how the whole layout adapts when the window is resized.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick provides the basic items (Window, Rectangle, Text).
import QtQuick

// QtQuick.Layouts adds RowLayout, ColumnLayout, GridLayout and Layout.*.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    width: 1000
    height: 720
    visible: true
    title: qsTr("08.02 — Layouts")

    // Dark background.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // The root layout fills the window. Resize the window to see children
    // stretch according to their Layout.* properties.
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADING
        // --------------------------------------------------------------------
        Text {
            Layout.fillWidth: true
            text: "Layouts — arrange AND resize"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Text {
            Layout.fillWidth: true
            text: "Layout.* properties tell the layout which children may grow, which stay fixed, and what their minimum / maximum size is."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD 1 — RowLayout: fixed + stretch + min/max
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 160
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "RowLayout — fixed widths, stretch, and constraints"
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    // Fixed: preferredWidth asks for 120 px, no fillWidth.
                    Rectangle {
                        Layout.preferredWidth: 120
                        Layout.preferredHeight: 56
                        radius: 8
                        color: "#e05d44"

                        Text {
                            anchors.centerIn: parent
                            text: "fixed\n120 px"
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }

                    // Stretch: fillWidth takes all remaining horizontal space.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        radius: 8
                        color: "#4f8cff"

                        Text {
                            anchors.centerIn: parent
                            text: "Layout.fillWidth: true\ntakes the remaining space"
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }

                    // Bounded stretch: grows, but never beyond maximumWidth.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 90
                        Layout.maximumWidth: 220
                        Layout.preferredHeight: 56
                        radius: 8
                        color: "#37b26c"

                        Text {
                            anchors.centerIn: parent
                            text: "fillWidth\nmin 90 / max 220"
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 2 — GridLayout: cells, spans, row/column spacing
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 230
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "GridLayout — 3 columns, row/column spans"
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    rowSpacing: 8
                    columnSpacing: 8

                    // Row 0: three normal cells.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#e05d44"
                        Text {
                            anchors.centerIn: parent
                            text: "(0,0)"
                            color: "white"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#4f8cff"
                        Text {
                            anchors.centerIn: parent
                            text: "(0,1)"
                            color: "white"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#37b26c"
                        Text {
                            anchors.centerIn: parent
                            text: "(0,2)"
                            color: "white"
                        }
                    }

                    // Row 1: first item spans two columns.
                    Rectangle {
                        Layout.columnSpan: 2
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#bb9af7"
                        Text {
                            anchors.centerIn: parent
                            text: "Layout.columnSpan: 2"
                            color: "white"
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#e0af68"
                        Text {
                            anchors.centerIn: parent
                            text: "(1,2)"
                            color: "white"
                        }
                    }

                    // Row 2: one item spans the full three-column width.
                    Rectangle {
                        Layout.columnSpan: 3
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: 8
                        color: "#2ac3de"
                        Text {
                            anchors.centerIn: parent
                            text: "Layout.columnSpan: 3 — full row"
                            color: "#10121a"
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // CARD 3 — ColumnLayout: fixed header/footer, flexible content
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                Text {
                    text: "ColumnLayout — header and footer fixed, content fills"
                    color: "white"
                    font.pixelSize: 18
                    font.bold: true
                }

                // Fixed-height header.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    radius: 8
                    color: "#2f3547"

                    Text {
                        anchors.centerIn: parent
                        text: "header — Layout.preferredHeight: 40"
                        color: "white"
                        font.pixelSize: 12
                    }
                }

                // Flexible middle: takes all vertical space left over.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 8
                    color: "#4f8cff"

                    Text {
                        anchors.centerIn: parent
                        text: "content — Layout.fillHeight: true"
                        color: "white"
                        font.pixelSize: 14
                    }
                }

                // Fixed-height footer.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 8
                    color: "#2f3547"

                    Text {
                        anchors.centerIn: parent
                        text: "footer — Layout.preferredHeight: 34"
                        color: "white"
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
