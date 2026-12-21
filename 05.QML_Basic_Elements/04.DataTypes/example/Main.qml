// ============================================================================
// 05.QML_Basic_Elements / 04.DataTypes / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : QML data types.
// Goal  : declare one property of every common QML type (primitives, value
//         types, and JavaScript `var`), then display and log their values.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Rectangle, Column, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 720
    height: 600
    visible: true
    title: qsTr("05.04 — Data Types")

    // ========================================================================
    // BASIC (PRIMITIVE) TYPES
    // Syntax: property <type> <name>: <initial value>
    // ========================================================================

    // Boolean: true / false.
    property bool   isReady: true

    // Integer: whole number.
    property int    counter: 42

    // Double: double-precision floating point.
    property double ratio: 3.14159

    // Real: alias of `double` in QML (same underlying type).
    property real   opacityValue: 0.75

    // String: text.
    property string appName: "QML Data Types"

    // URL: a link / file path; relative paths resolve against the QML file.
    property url    homepage: "https://github.com/anaskhamees/Qt6_QML"

    // ========================================================================
    // VALUE TYPES
    // Structured values; constructed with literals or Qt.* helper functions.
    // ========================================================================

    // Color: named, "#RRGGBB", "#AARRGGBB", or Qt.rgba()/Qt.hsla().
    property color  accent: "#ff6a00"

    // Date: holds both date and time (JavaScript Date object).
    property date   today: new Date()

    // Point: x, y components -> Qt.point(x, y).
    property point  corner: Qt.point(10, 20)

    // Size: width, height components -> Qt.size(width, height).
    property size   cardSize: Qt.size(300, 120)

    // Rect: x, y, width, height -> Qt.rect(x, y, width, height).
    property rect   frame: Qt.rect(8, 8, 120, 60)

    // Font: grouped typography value built from a JS object via Qt.font().
    property font   titleFont: Qt.font({ family: "Sans Serif", pointSize: 20, bold: true })

    // ========================================================================
    // JAVASCRIPT / DYNAMIC TYPE
    // ========================================================================

    // var can hold any JavaScript value. The object literal is wrapped in
    // parentheses so QML parses it as an expression, not a binding block.
    property var    config: ({ build: "Qt 6", items: [1, 2, 3] })

    // Dark background so the white/coloured text is readable.
    Rectangle {
        anchors.fill: parent
        color: "#181a20"
    }

    // Column stacks one Text line per property, centered in the window.
    Column {
        anchors.centerIn: parent
        spacing: 10
        width: parent.width - 80

        // String concatenation ("..." + value) triggers QML's implicit
        // conversion of the property value to a displayable string.
        // `font: titleFont` reuses the font value declared above.
        Text { text: "bool: " + isReady; font: titleFont; color: "white" }

        // Multiple values on one line: int, double and real.
        Text { text: "int: " + counter + "    double: " + ratio + "    real: " + opacityValue; color: "#c0caf5" }

        // String value.
        Text { text: "string: " + appName; color: "#c0caf5" }

        // URL value, painted blue like a link.
        Text { text: "url: " + homepage; color: "#7aa2f7" }

        // Color value: its text is painted with the very color it describes.
        Text { text: "color: " + accent; color: accent }

        // Date value formatted for display with a Qt global-object helper.
        Text { text: "date: " + Qt.formatDateTime(today, "yyyy-MM-dd HH:mm:ss"); color: "#c0caf5" }

        // Point value: read its x and y sub-properties.
        Text { text: "point: (" + corner.x + ", " + corner.y + ")"; color: "#c0caf5" }

        // Size value: read its width and height sub-properties.
        Text { text: "size: " + cardSize.width + " × " + cardSize.height; color: "#c0caf5" }

        // Rect value: read x, y, width and height.
        Text { text: "rect: " + frame.width + " × " + frame.height + " at (" + frame.x + ", " + frame.y + ")"; color: "#c0caf5" }

        // Font value: read family, pointSize and bold.
        Text { text: "font: " + titleFont.family + " " + titleFont.pointSize + "pt, bold=" + titleFont.bold; color: "#c0caf5" }

        // var value: JSON.stringify turns the JS object into readable text.
        Text { text: "var: " + JSON.stringify(config); color: "#9ece6a" }
    }

    // Log the raw values once the tree is ready — inspect them in the console.
    Component.onCompleted: {
        console.log("int:", counter, "| double:", ratio, "| real:", opacityValue)
        console.log("string:", appName, "| url:", homepage)
        console.log("color:", accent, "| date:", today)
        console.log("point:", corner.x, corner.y, "| size:", cardSize.width, cardSize.height)
        console.log("rect:", frame.x, frame.y, frame.width, frame.height)
        console.log("font:", titleFont.family, titleFont.pointSize, titleFont.bold)
        console.log("var:", JSON.stringify(config))
    }
}
