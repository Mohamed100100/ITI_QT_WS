// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 06.Reusable_AutoSizing
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — reusable components that size themselves correctly.
// Goal  : show two complementary patterns for custom QML components:
//           1. Pill.qml     → content-sized: implicitWidth/implicitHeight from
//                             its Label; never stretches; wraps in a Flow
//           2. FlexCard.qml → flexible: gives a natural implicit size but
//                             accepts Layout.fillWidth/fillHeight from its user
//         Main.qml places both in responsive containers (Flow + GridLayout)
//         and shows a compact/wide breakpoint (1 or 2 grid columns).
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, GridLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 1000
    height: 760
    visible: true
    minimumWidth: 440
    minimumHeight: 600
    title: qsTr("11.06 — Reusable Auto-Sizing Components")
    color: "#12141c"

    // Compact breakpoint: one grid column and smaller margins below 760 px.
    readonly property bool compact: root.width < 760

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.compact ? 12 : 20
        spacing: root.compact ? 10 : 14

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Reusable components — content-sized vs layout-flexible"
            color: "white"
            font.pixelSize: root.compact ? 19 : 23
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "A good reusable component exposes its natural size (implicitWidth / implicitHeight) and lets the consumer decide whether to stretch it with Layout.fillWidth / Layout.fillHeight. Text inside elides or wraps instead of overflowing."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // 1 · CONTENT-SIZED PILLS — Pill.qml
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "1 · Content-sized — Pill.qml (width = text + padding, never stretches)"
            color: "white"
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Pill.qml sets implicitWidth from its Label and copies it to width/height. Flow places the pills left to right and wraps them onto new lines when the window gets narrow; each pill keeps its own size."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        // Flow is not a Layout: it uses each child's width/height and wraps.
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Pill { text: "QML"; accent: "#7aa2f7" }
            Pill { text: "Qt 6"; accent: "#5fd39a" }
            Pill { text: "Layouts"; accent: "#b79cff" }
            Pill { text: "Anchors"; accent: "#e79ac4" }
            Pill { text: "implicitWidth"; accent: "#7aa2f7" }
            Pill { text: "Responsive"; accent: "#5fd39a" }
            Pill { text: "Flow wrapping"; accent: "#b79cff" }
        }

        // --------------------------------------------------------------------
        // 2 · FLEXIBLE CARDS — FlexCard.qml
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "2 · Flexible — FlexCard.qml (implicit 240 × 150, fills its grid cell)"
            color: "white"
            font.pixelSize: 15
            font.bold: true
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Each FlexCard has a natural implicit size, but here the GridLayout is told to fill the available space. Cards stretch with their cells; titles/footers elide and body text wraps. The grid uses 2 columns on wide windows and 1 column when compact."
            color: "#9aa5ce"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }

        GridLayout {
            id: cardGrid

            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: root.compact ? 1 : 2
            rowSpacing: 12
            columnSpacing: 12

            FlexCard {
                id: firstCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Content-sized"
                body: "Pill.qml derives its width from its Label's implicitWidth. It ignores the parent width, so it stays compact and predictable — ideal for tags, chips and badges."
                footer: "implicitWidth: label.implicitWidth + 24"
                accent: "#7aa2f7"
            }

            FlexCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Layout-flexible"
                body: "FlexCard.qml provides a preferred implicit size (240 × 150) and anchors its inner ColumnLayout to its own edges. The user of the component decides with Layout.fillWidth / fillHeight whether it grows."
                footer: "Layout.fillWidth: true · Layout.fillHeight: true"
                accent: "#5fd39a"
            }

            FlexCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Text that shrinks well"
                body: "Single-line titles use elide: Text.ElideRight; paragraphs use wrapMode: Text.WordWrap. Both prevent text from forcing a minimum width larger than the available cell."
                footer: "elide vs wrapMode"
                accent: "#b79cff"
            }

            FlexCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 180
                Layout.minimumHeight: 104
                title: "Responsive grid"
                body: "The grid switches between 1 and 2 columns based on the window width. Because cards fill their cells, they automatically resize with the window and with each other."
                footer: "columns: root.compact ? 1 : 2"
                accent: "#e79ac4"
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — live read-out
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Window " + root.width + " × " + root.height
                  + "  ·  " + (root.compact ? "compact (1 column)" : "wide (2 columns)")
                  + "  ·  first card: " + Math.round(firstCard.width) + " × "
                  + Math.round(firstCard.height)
                  + "  ·  grid columns: " + cardGrid.columns
            color: "#7c86a8"
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Tip: a fixed-size component sets implicit size (or Layout.preferredWidth/maximumWidth) and keeps fillWidth false; a flexible component exposes implicit size and lets the parent layout fill it."
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
