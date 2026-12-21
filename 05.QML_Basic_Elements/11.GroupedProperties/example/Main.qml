// ============================================================================
// 05.QML_Basic_Elements / 11.GroupedProperties / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Grouped properties — dot notation, block syntax, inline syntax.
// Goal  : style three rectangles with the grouped `border` property and a
//         caption with the grouped `font` property, showing that all three
//         syntaxes set the same sub-properties.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Row, Rectangle, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 720
    height: 440
    visible: true
    title: qsTr("05.11 — Grouped Properties")

    // Row lays the three styled rectangles side by side, centered.
    Row {
        anchors.centerIn: parent
        spacing: 24

        // --------------------------------------------------------------------
        // SYNTAX 1 — DOT NOTATION
        // Each sub-property is addressed as group.subProperty.
        // `border` is the group; `color` and `width` are its sub-properties.
        // --------------------------------------------------------------------
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"

            border.color: "dodgerblue"   // border -> color sub-property
            border.width: 6              // border -> width sub-property

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "dot notation"
            }
        }

        // --------------------------------------------------------------------
        // SYNTAX 2 — BLOCK SYNTAX
        // The group name followed by { ... } containing its sub-properties.
        // Equivalent to the dot-notation form above.
        // --------------------------------------------------------------------
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"

            border {
                color: "orange"
                width: 6
            }

            Text {
                anchors.centerIn: parent
                color: "white"
                text: "block syntax"
            }
        }

        // --------------------------------------------------------------------
        // SYNTAX 3 — INLINE
        // Several sub-property assignments on one line, separated by `;`.
        // Mostly useful in compact examples; not recommended for production.
        // --------------------------------------------------------------------
        Rectangle {
            width: 180
            height: 150
            radius: 12
            color: "#1e1e2e"
            border.color: "limegreen"; border.width: 6

            // `font` is also a grouped property; inline dot notation here:
            Text {
                anchors.centerIn: parent
                color: "white"
                text: "Hello, QML"
                font.family: "Sans Serif"; font.pixelSize: 16; font.bold: true
            }
        }
    }

    // Caption using the BLOCK syntax of the grouped `font` property and DOT
    // notation for the grouped `anchors` property.
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        color: "#555"
        text: "Three border syntaxes, same result — font block below"

        font {
            family: "Sans Serif"
            pixelSize: 14
            italic: true
        }
    }
}
