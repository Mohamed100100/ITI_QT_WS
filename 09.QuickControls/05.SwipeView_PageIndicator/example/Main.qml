// ============================================================================
// 09.QuickControls / 05.SwipeView_PageIndicator / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Qt Quick Controls — SwipeView + PageIndicator.
// Goal  : show how to page through full-screen content:
//           • SwipeView holds pages; only the current one is shown
//           • count / currentIndex track the pages
//           • PageIndicator draws dots and can be made interactive
//           • Previous / Next buttons drive the same currentIndex
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle.
import QtQuick

// QtQuick.Controls: SwipeView, PageIndicator, Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 740
    visible: true
    minimumWidth: 860
    minimumHeight: 680
    title: qsTr("09.05 — SwipeView + PageIndicator")

    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "SwipeView + PageIndicator — swipe between pages"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "SwipeView displays one child page at a time and lets the user swipe (or flick) horizontally between them. PageIndicator mirrors the page count and current index as a row of dots."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // MAIN CARD — the page area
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
                spacing: 12

                // SwipeView: every direct child is one page. It sizes each
                // child to fill its own area automatically.
                SwipeView {
                    id: swipeView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    // Each child is a page.
                    Rectangle {
                        color: "#e05d44"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 1 · Red"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }

                    Rectangle {
                        color: "#37b26c"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 2 · Green"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }

                    Rectangle {
                        color: "#4f8cff"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 3 · Blue"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }

                    Rectangle {
                        color: "#bb9af7"
                        radius: 10
                        Label {
                            anchors.centerIn: parent
                            text: "Page 4 · Purple"
                            color: "white"
                            font.pixelSize: 28
                            font.bold: true
                        }
                    }
                }

                // PageIndicator: one dot per page. interactive: true lets the
                // user click a dot to jump to that page.
                PageIndicator {
                    id: indicator
                    Layout.alignment: Qt.AlignHCenter
                    count: swipeView.count
                    currentIndex: swipeView.currentIndex
                    interactive: true

                    // When the user clicks a dot the indicator changes its
                    // index; push that change back into the SwipeView.
                    onCurrentIndexChanged: swipeView.currentIndex = currentIndex
                }

                // Buttons that drive the same currentIndex.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "‹ Previous"
                        enabled: swipeView.currentIndex > 0
                        onClicked: swipeView.currentIndex -= 1
                    }

                    Button {
                        text: "Next ›"
                        enabled: swipeView.currentIndex < swipeView.count - 1
                        onClicked: swipeView.currentIndex += 1
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "Page " + (swipeView.currentIndex + 1) + " of " + swipeView.count
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // FOOTER TIP
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "SwipeView pages are all created up front; only the current page is visible. For many pages use a StackView or load pages with a Loader."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
