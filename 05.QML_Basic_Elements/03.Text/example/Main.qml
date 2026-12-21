// ============================================================================
// 05.QML_Basic_Elements / 03.Text / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Text — displaying read-only strings in QML.
// Goal  : demonstrate plain text, font styling (family / size / bold / italic /
//         underline), word wrapping, eliding, rich text, and alignment.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Column, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 700
    height: 460
    visible: true
    title: qsTr("05.03 — Text")

    // Column stacks the Text examples vertically, centered in the window.
    Column {
        anchors.centerIn: parent
        spacing: 20
        // Width of the column = window width minus 40 px on each side.
        // Several Text items below use this as their wrapping width.
        width: parent.width - 80

        // ------------------------------------------------------------------
        // 1. Plain text with a color and a pixel font size.
        //    Without width/height, Text sizes itself to the string (implicit).
        // ------------------------------------------------------------------
        Text {
            text: qsTr("Plain text")
            color: "#1a1a1a"
            font.pixelSize: 26
        }

        // ------------------------------------------------------------------
        // 2. Font styling with the BLOCK syntax of the grouped `font` property.
        //    family + pixelSize + bold + italic + underline.
        // ------------------------------------------------------------------
        Text {
            text: qsTr("Bold · italic · styled")
            color: "dodgerblue"
            font {
                family: "Sans Serif"
                pixelSize: 22
                bold: true
                italic: true
                underline: true
            }
        }

        // ------------------------------------------------------------------
        // 3. Word wrapping:
        //    wrapMode needs a bounded width, otherwise the text just grows.
        //    Column's width is used here (parent.width).
        // ------------------------------------------------------------------
        Text {
            width: parent.width
            text: qsTr("This long line wraps onto several lines because wrapMode is set to WordWrap and the width is limited.")
            wrapMode: Text.WordWrap
            color: "#444"
        }

        // ------------------------------------------------------------------
        // 4. Eliding:
        //    keeps a single line and adds "…" at the right when it overflows.
        //    Also requires an explicit width (260 px here).
        // ------------------------------------------------------------------
        Text {
            width: 260
            text: qsTr("This single long line is elided with an ellipsis instead of wrapping.")
            elide: Text.ElideRight
            color: "#444"
        }

        // ------------------------------------------------------------------
        // 5. Rich text:
        //    textFormat selects the parser. Text.RichText supports HTML tags
        //    such as <b>, <i>, and <font color="...">.
        // ------------------------------------------------------------------
        Text {
            width: parent.width
            text: "<b>Rich text</b> is enabled with <i>textFormat</i> and supports <font color='#c2185b'>HTML tags</font>."
            textFormat: Text.RichText
        }

        // ------------------------------------------------------------------
        // 6. Horizontal alignment inside the Text item.
        //    horizontalAlignment only matters when the item is wider than the
        //    text, so the width is bound to the Column's full width.
        // ------------------------------------------------------------------
        Text {
            width: parent.width
            text: qsTr("Centered horizontally")
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
