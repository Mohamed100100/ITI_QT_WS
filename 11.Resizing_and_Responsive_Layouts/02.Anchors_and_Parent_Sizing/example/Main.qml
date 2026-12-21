// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 02.Anchors_and_Parent_Sizing
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — parent-relative sizing with anchors.
// Goal  : show how anchors make children follow their parent (and each other):
//           • anchors.fill: parent            → child fills its parent
//           • anchors.left + anchors.right    → width follows the parent
//           • anchors.top + anchors.bottom    → height follows the parent
//           • anchors.centerIn: parent        → stays centered at any size
//           • left/right/top/bottom between sibling anchors
//           • fixed width or height where the item should NOT stretch
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 1000
    height: 720
    visible: true
    minimumWidth: 620
    minimumHeight: 500
    title: qsTr("11.02 — Anchors and Parent Sizing")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // STAGE — fills the window content area minus a 24 px margin.
    // Resize the window and stage.width / stage.height change with it.
    // ------------------------------------------------------------------------
    Rectangle {
        id: stage

        anchors.fill: parent
        anchors.margins: 24
        radius: 14
        color: "#1c1f2b"
        border.color: "#2f3547"
        border.width: 1

        // --------------------------------------------------------------------
        // HEADER — pinned to the top, left and right of the stage.
        // Width follows the stage; height is fixed at 60 px.
        // --------------------------------------------------------------------
        Rectangle {
            id: header

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14
            height: 60
            radius: 10
            color: "#202433"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10

                Label {
                    Layout.fillWidth: true
                    text: "Header — anchored left + right, fixed height 60"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                    elide: Text.ElideRight
                }

                Button {
                    text: "Compact 680 × 560"
                    onClicked: {
                        root.width = 680
                        root.height = 560
                    }
                }

                Button {
                    text: "Wide 1150 × 760"
                    onClicked: {
                        root.width = 1150
                        root.height = 760
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // SIDEBAR — fixed 200 px width, height follows top/bottom anchors.
        // --------------------------------------------------------------------
        Rectangle {
            id: sidebar

            anchors.top: header.bottom
            anchors.topMargin: 12
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.bottom: footer.top
            anchors.bottomMargin: 12
            width: 200
            radius: 10
            color: "#1f2a44"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10

                Label {
                    text: "Sidebar"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "width: " + Math.round(sidebar.width) + " px (fixed)"
                    color: "#7aa2f7"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "height: " + Math.round(sidebar.height)
                          + " px (follows top/bottom anchors)"
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: "Anchoring both top and bottom makes the height track the space between the header and the footer."
                    color: "#7c86a8"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }

        // --------------------------------------------------------------------
        // MAIN AREA — anchored between sidebar and right edge, header and footer.
        // Both width and height follow the available space.
        // --------------------------------------------------------------------
        Rectangle {
            id: mainArea

            anchors.top: header.bottom
            anchors.topMargin: 12
            anchors.left: sidebar.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.bottom: footer.top
            anchors.bottomMargin: 12
            radius: 10
            color: "#181b26"
            border.color: "#2f3547"
            border.width: 1

            // Title stretches across the main area's top.
            Label {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 16
                text: "Main area — anchored on all four sides\n(size follows sidebar, header and footer)"
                color: "white"
                font.pixelSize: 17
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            // A fixed-size card that stays centered in the main area.
            Rectangle {
                id: centeredCard

                anchors.centerIn: parent
                width: 240
                height: 120
                radius: 12
                color: "#203a32"
                border.color: "#5fd39a"
                border.width: 1

                Label {
                    anchors.centerIn: parent
                    width: parent.width - 24
                    text: "Fixed 240 × 120\nanchors.centerIn: parent"
                    color: "#5fd39a"
                    font.pixelSize: 14
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.WordWrap
                }
            }

            // Fixed-size badge pinned to the bottom-right corner.
            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 12
                width: 190
                height: 30
                radius: 8
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    anchors.centerIn: parent
                    text: "main: " + Math.round(mainArea.width)
                          + " × " + Math.round(mainArea.height)
                    color: "#7aa2f7"
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — pinned to the bottom, left and right of the stage.
        // --------------------------------------------------------------------
        Rectangle {
            id: footer

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 14
            height: 44
            radius: 10
            color: "#202433"

            Label {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                verticalAlignment: Text.AlignVCenter
                text: "stage: " + Math.round(stage.width) + " × " + Math.round(stage.height)
                      + "  ·  header width: " + Math.round(header.width)
                      + "  ·  sidebar: 200 fixed  ·  main: "
                      + Math.round(mainArea.width) + " × " + Math.round(mainArea.height)
                color: "#c0caf5"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
    }
}
