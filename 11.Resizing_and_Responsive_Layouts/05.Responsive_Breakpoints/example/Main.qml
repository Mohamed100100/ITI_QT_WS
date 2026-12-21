// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 05.Responsive_Breakpoints
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — responsive breakpoints (compact / medium / wide).
// Goal  : change the layout as the window crosses width thresholds:
//           • < 680 px        → "compact": 1 card column, sidebar hidden,
//                                smaller margins and title
//           • 680 .. 1039 px  → "medium": 2 card columns, sidebar hidden
//           • >= 1040 px      → "wide": sidebar shown + 3 card columns
//           Also shows:
//           • Flow wrapping chips when the width gets tight
//           • GridLayout.columns driven by the current breakpoint
//           • elide (single line) and wrapMode (paragraph) for shrinking text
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

    width: 1100
    height: 760
    visible: true
    minimumWidth: 420
    minimumHeight: 600
    title: qsTr("11.05 — Responsive Breakpoints")
    color: "#12141c"

    // Breakpoint: 0 = compact, 1 = medium, 2 = wide.
    // Every responsive decision below binds to this single property.
    readonly property int breakpoint: root.width < 680 ? 0
                                      : root.width < 1040 ? 1 : 2

    // Human-readable breakpoint name for the badge and status line.
    readonly property string breakpointName: root.breakpoint === 0 ? "compact"
                                            : root.breakpoint === 1 ? "medium" : "wide"

    // Card columns per breakpoint (1 / 2 / 3).
    readonly property int columns: root.breakpoint === 0 ? 1
                                   : root.breakpoint === 1 ? 2 : 3

    ColumnLayout {
        anchors.fill: parent

        // Margins and spacing also shrink a little on compact screens.
        anchors.margins: root.breakpoint === 0 ? 12
                         : root.breakpoint === 1 ? 16 : 20
        spacing: root.breakpoint === 0 ? 10 : 14

        // --------------------------------------------------------------------
        // HEADER — flexible title (elides) + fixed content-sized badge.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: "Responsive breakpoints — resize the window"
                color: "white"
                font.pixelSize: root.breakpoint === 0 ? 19 : 24
                font.bold: true
                elide: Text.ElideRight
            }

            Rectangle {
                Layout.fillWidth: false
                implicitWidth: breakpointBadge.implicitWidth + 22
                implicitHeight: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: breakpointBadge
                    anchors.centerIn: parent
                    text: root.breakpointName + " · " + root.width + "px"
                    color: "#7aa2f7"
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }

        // --------------------------------------------------------------------
        // EXPLANATION — wraps on narrow windows.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Breakpoints: compact < 680 px (1 column, sidebar hidden)  ·  medium 680–1039 px (2 columns)  ·  wide ≥ 1040 px (sidebar + 3 columns). Drag the window edge to cross the thresholds."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // FLOW — chips wrap onto as many rows as needed automatically.
        // --------------------------------------------------------------------
        Flow {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                width: chip1.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip1
                    anchors.centerIn: parent
                    text: "QML"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip2.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip2
                    anchors.centerIn: parent
                    text: "Layouts"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip3.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip3
                    anchors.centerIn: parent
                    text: "Anchors"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip4.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip4
                    anchors.centerIn: parent
                    text: "Responsive"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip5.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip5
                    anchors.centerIn: parent
                    text: "Breakpoints"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }

            Rectangle {
                width: chip6.implicitWidth + 22
                height: 28
                radius: 14
                color: "#202433"
                border.color: "#2f3547"

                Label {
                    id: chip6
                    anchors.centerIn: parent
                    text: "Fill & stretch"
                    color: "#c0caf5"
                    font.pixelSize: 12
                }
            }
        }

        // --------------------------------------------------------------------
        // BODY ROW — sidebar appears only on wide screens; content always fills.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // Sidebar: visible only at the wide breakpoint. Because `visible`
            // is false on narrower widths, RowLayout ignores it and the content
            // column gets all the width — no manual width arithmetic needed.
            Rectangle {
                id: sidebar

                visible: root.breakpoint === 2
                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.preferredWidth: 220
                Layout.maximumWidth: 220
                Layout.minimumWidth: 180

                radius: 12
                color: "#1f2a44"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    Label {
                        text: "Sidebar"
                        color: "white"
                        font.pixelSize: 17
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Shown only at the wide breakpoint (window ≥ 1040 px)."
                        color: "#7aa2f7"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Fixed width 220 px · fills the body height."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "At medium and compact widths this item is invisible, so the cards below automatically get the extra space."
                        color: "#7c86a8"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // Content column: always flexible in both directions.
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Label {
                    Layout.fillWidth: true
                    text: "Cards — " + root.columns + " column(s) at this width"
                    color: "white"
                    font.pixelSize: 16
                    font.bold: true
                    elide: Text.ElideRight
                }

                Label {
                    Layout.fillWidth: true
                    text: "GridLayout.columns is bound to the breakpoint. Each card uses Layout.fillWidth so the cards share whatever width the content column has."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }

                // The grid reflows when `columns` changes (1 / 2 / 3).
                GridLayout {
                    id: cardsGrid

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: root.columns
                    rowSpacing: 10
                    columnSpacing: 10

                    Repeater {
                        model: 4

                        delegate: Rectangle {
                            id: tile

                            required property int index

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumWidth: 120
                            Layout.minimumHeight: 56

                            radius: 10
                            color: tile.index % 3 === 0 ? "#203a32"
                                   : tile.index % 3 === 1 ? "#2d2a4a" : "#3a2735"
                            border.color: "#2f3547"
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Label {
                                    Layout.fillWidth: true
                                    text: "Card " + (tile.index + 1)
                                    color: "white"
                                    font.pixelSize: 15
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "cell: " + Math.round(tile.width) + " × "
                                          + Math.round(tile.height)
                                    color: "#c0caf5"
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: tile.index % 3 === 0 ? "Fluid width"
                                          : tile.index % 3 === 1 ? "Fills the cell"
                                          : "Reflows on resize"
                                    color: "#9aa5ce"
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — live summary of the responsive state.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "breakpoint: " + root.breakpointName
                  + "  ·  columns: " + root.columns
                  + "  ·  sidebar: " + (sidebar.visible ? "shown (220 px)" : "hidden")
                  + "  ·  window: " + root.width + " × " + root.height
            color: "#7c86a8"
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }
}
