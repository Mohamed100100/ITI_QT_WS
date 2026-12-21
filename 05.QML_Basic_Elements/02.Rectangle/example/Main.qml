// ============================================================================
// 05.QML_Basic_Elements / 02.Rectangle / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Rectangle — the basic painted box in Qt Quick.
// Goal  : show the four fundamental Rectangle styles side by side:
//           1. solid fill
//           2. rounded corners + border
//           3. circle (radius = half of the side)
//           4. gradient fill
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Rectangle, Row, Gradient, GradientStop, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 760
    height: 420
    visible: true
    title: qsTr("05.02 — Rectangle")

    // Row lays the four demo rectangles out horizontally with equal spacing
    // and centers the whole row inside the window.
    Row {
        anchors.centerIn: parent
        spacing: 24

        // ------------------------------------------------------------------
        // 1. Solid fill: the simplest Rectangle (width + height + color).
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            color: "tomato" // named color
        }

        // ------------------------------------------------------------------
        // 2. Rounded corners + border.
        //    - radius rounds all four corners.
        //    - antialiasing smooths the curves.
        //    - border.color / border.width are grouped sub-properties.
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            color: "#2a2f3a"      // hex #RRGGBB fill color
            radius: 24            // corner radius in pixels
            antialiasing: true    // smoother curved edges
            border.color: "dodgerblue"
            border.width: 6       // border is drawn inside the rectangle bounds
        }

        // ------------------------------------------------------------------
        // 3. Circle: when radius reaches half of the shorter side, the rounded
        //    corners meet and the rectangle becomes a circle (Qt clamps larger
        //    radius values automatically).
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            color: "orange"
            radius: width / 2     // 70 px => perfect circle
            antialiasing: true
        }

        // ------------------------------------------------------------------
        // 4. Gradient fill inside a rounded rectangle.
        //    A Gradient is a list of GradientStop objects; position is 0.0..1.0.
        //    When gradient is set, color is ignored for the fill.
        // ------------------------------------------------------------------
        Rectangle {
            width: 140
            height: 140
            radius: 16
            antialiasing: true

            // orientation defaults to Gradient.Vertical (top -> bottom).
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#7aa2f7" } // top color
                GradientStop { position: 1.0; color: "#bb9af7" } // bottom color
            }
        }
    }

    // Caption describing the four styles.
    // anchors.* is a grouped property using dot notation.
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        color: "#555"
        text: qsTr("solid  ·  rounded + border  ·  circle  ·  gradient")
    }
}
