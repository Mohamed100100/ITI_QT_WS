// ============================================================================
// 11.Resizing_and_Responsive_Layouts / 03.Layouts_Fill_and_Stretch
// example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Resizing — RowLayout / ColumnLayout with fill, preferred sizes and
//         stretch factors.
// Goal  : build a classic "app shell" that reflows as the window resizes:
//           • root ColumnLayout fills the window
//           • header card: Layout.fillWidth (full width), fixed preferredHeight
//           • middle RowLayout: Layout.fillHeight (fills remaining height)
//             ├─ sidebar:  Layout.preferredWidth: 200, fillWidth: false
//             ├─ content:  Layout.fillWidth: true, fillHeight: true
//             │    ├─ left/right panels: fillWidth + horizontalStretchFactor
//             │    └─ bottom banner: fixed preferredHeight
//             └─ inspector: Layout.preferredWidth: 220, fillWidth: false
//           • hiding a panel (visible: false) removes it from the layout, so
//             its neighbours automatically get the freed space
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: CheckBox, Label.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, ColumnLayout, Layout.* attached properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 1120
    height: 780
    visible: true
    minimumWidth: 760
    minimumHeight: 560
    title: qsTr("11.03 — Layouts: Fill and Stretch")
    color: "#12141c"

    // The root layout fills the window automatically (no manual resize code).
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 12

        // --------------------------------------------------------------------
        // HEADER — full width, fixed height.
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 62
            radius: 12
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                Label {
                    Layout.fillWidth: true
                    text: "Layouts — fill, preferred size and stretch"
                    color: "white"
                    font.pixelSize: 20
                    font.bold: true
                    elide: Text.ElideRight
                }

                Label {
                    text: "Window: " + root.width + " × " + root.height
                    color: "#7aa2f7"
                    font.pixelSize: 13
                    font.bold: true
                }
            }
        }

        // --------------------------------------------------------------------
        // CONTROLS — toggle panels and stretch without changing layout code.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            CheckBox {
                id: showSidebar
                text: "Sidebar"
                checked: true
            }

            CheckBox {
                id: showInspector
                text: "Inspector"
                checked: true
            }

            CheckBox {
                id: stretch2x
                text: "Left panel ×2 stretch"
                checked: true
            }

            Item { Layout.fillWidth: true }

            Label {
                visible: root.width >= 900
                text: "Hide a panel — the remaining items take its space."
                color: "#7c86a8"
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }

        // --------------------------------------------------------------------
        // MIDDLE ROW — takes all height left by the header and footer.
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12

            // ================================================================
            // SIDEBAR — fixed preferred width, fills the row height.
            // ================================================================
            Rectangle {
                id: sidebar
                visible: showSidebar.checked

                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.preferredWidth: 200
                Layout.minimumWidth: 150
                Layout.maximumWidth: 200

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
                        text: "Layout.preferredWidth: 200\nLayout.fillWidth: false\nLayout.fillHeight: true"
                        color: "#7aa2f7"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Actual: " + Math.round(sidebar.width) + " × "
                              + Math.round(sidebar.height)
                        color: "#5fd39a"
                        font.pixelSize: 13
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Width is fixed; height follows the row. Uncheck 'Sidebar' above: the content card expands into the freed space."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // ================================================================
            // CONTENT — flexible in both directions; contains its own layout.
            // ================================================================
            Rectangle {
                id: contentCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 260

                radius: 12
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        text: "Content — Layout.fillWidth: true · Layout.fillHeight: true"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Actual size: " + Math.round(contentCard.width) + " × "
                              + Math.round(contentCard.height)
                              + " — it takes every pixel left by the fixed sidebar, the inspector and the bottom banner."
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }

                    // Two flexible panels sharing the content width by stretch factor.
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 12

                        Rectangle {
                            id: leftPanel

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumWidth: 120
                            Layout.horizontalStretchFactor: stretch2x.checked ? 2 : 1

                            radius: 10
                            color: "#203a32"
                            border.color: "#5fd39a"
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                Label {
                                    text: "Left panel"
                                    color: "white"
                                    font.pixelSize: 15
                                    font.bold: true
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "Layout.fillWidth: true\nLayout.fillHeight: true\nstretch factor: "
                                          + (stretch2x.checked ? "2" : "1")
                                    color: "#5fd39a"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "width: " + Math.round(leftPanel.width)
                                          + " · height: " + Math.round(leftPanel.height)
                                    color: "#c0caf5"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }

                        Rectangle {
                            id: rightPanel

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.minimumWidth: 120
                            Layout.horizontalStretchFactor: 1

                            radius: 10
                            color: "#2d2a4a"
                            border.color: "#b79cff"
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                Label {
                                    text: "Right panel"
                                    color: "white"
                                    font.pixelSize: 15
                                    font.bold: true
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "Layout.fillWidth: true\nLayout.fillHeight: true\nstretch factor: 1"
                                    color: "#b79cff"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: "width: " + Math.round(rightPanel.width)
                                          + " · height: " + Math.round(rightPanel.height)
                                    color: "#c0caf5"
                                    font.pixelSize: 12
                                    wrapMode: Text.WordWrap
                                }

                                Item { Layout.fillHeight: true }
                            }
                        }
                    }

                    // Fixed-height banner inside the flexible card.
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        radius: 8
                        color: "#202433"

                        Label {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            verticalAlignment: Text.AlignVCenter
                            text: "Bottom banner — Layout.fillWidth: true + Layout.preferredHeight: 38 (height stays fixed)"
                            color: "#c0caf5"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // ================================================================
            // INSPECTOR — fixed preferred width, fills the row height.
            // ================================================================
            Rectangle {
                id: inspector
                visible: showInspector.checked

                Layout.fillWidth: false
                Layout.fillHeight: true
                Layout.preferredWidth: 220
                Layout.minimumWidth: 160
                Layout.maximumWidth: 220

                radius: 12
                color: "#3a2735"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    Label {
                        text: "Inspector"
                        color: "white"
                        font.pixelSize: 17
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Layout.preferredWidth: 220\nLayout.fillWidth: false\nLayout.fillHeight: true"
                        color: "#e79ac4"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Actual: " + Math.round(inspector.width) + " × "
                              + Math.round(inspector.height)
                        color: "#5fd39a"
                        font.pixelSize: 13
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "A fixed side panel: width stays 220 px while the window grows; height follows fillHeight."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER — live read-out of the layout results.
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "content: " + Math.round(contentCard.width) + " × "
                  + Math.round(contentCard.height)
                  + "  ·  left: " + Math.round(leftPanel.width)
                  + "  ·  right: " + Math.round(rightPanel.width)
                  + "  ·  sidebar: " + (sidebar.visible ? Math.round(sidebar.width) + " px" : "hidden")
                  + "  ·  inspector: " + (inspector.visible ? Math.round(inspector.width) + " px" : "hidden")
            color: "#7c86a8"
            font.pixelSize: 12
            elide: Text.ElideRight
        }
    }
}
