// ============================================================================
// 10.Navigation_Between_Pages / 02.SwipeView / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — SwipeView (horizontal paging / onboarding).
// Goal  : show SwipeView + PageIndicator in a small onboarding flow:
//           • pages are direct children; exactly one is visible
//           • currentIndex / count / interactive
//           • PageIndicator with interactive dots, kept in sync both ways
//           • Next / Back / Finish / Restart buttons
//           • locking swipe input with interactive: false
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item, Connections.
import QtQuick

// QtQuick.Controls: SwipeView, PageIndicator, Button, CheckBox, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 780
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("10.02 — SwipeView")

    color: "#12141c"

    // Last action shown in the footer status line.
    property string status: "Swipe or use the buttons to move between pages."

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "SwipeView + PageIndicator — onboarding pages"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "SwipeView holds pages side by side and lets the user swipe horizontally between them. It is a flat pager (no back stack), which makes it ideal for onboarding slides, tutorials and a handful of fixed screens."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — pager + indicator + controls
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
                anchors.margins: 20
                spacing: 14

                // Top line of the card: title + current position read-out.
                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: "Getting started"
                        color: "white"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "Page " + (swipeView.currentIndex + 1) + " of " + swipeView.count
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }
                }

                // ------------------------------------------------------------
                // SWIPE VIEW — every direct child is one page.
                // ------------------------------------------------------------
                SwipeView {
                    id: swipeView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    // Binding: ticking the checkbox enables/disables swiping.
                    interactive: swipeEnabled.checked

                    // Keep the indicator in sync when the page changes from
                    // swiping or from code. See the Connections below for the
                    // reverse direction (clicking an indicator dot).
                    onCurrentIndexChanged: {
                        if (pageIndicator.currentIndex !== currentIndex)
                            pageIndicator.currentIndex = currentIndex
                        root.status = "Now on page " + (currentIndex + 1) + " of " + count
                    }

                    // Page 1 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#1f2a44"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "1"
                                color: "#7aa2f7"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Welcome to your app"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "This is the first onboarding slide. Swipe left to go to page 2, or use the Next button below."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    // Page 2 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#203a32"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "2"
                                color: "#5fd39a"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Organise your work"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "SwipeView keeps every page in memory, so state is preserved when you flip away and back."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    // Page 3 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#3a2735"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "3"
                                color: "#e79ac4"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Share with your team"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "Use interactive: false when you want to force the user to finish the flow with buttons only."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    // Page 4 ---------------------------------------------------
                    Rectangle {
                        radius: 12
                        color: "#2d2a4a"

                        ColumnLayout {
                            anchors.centerIn: parent
                            width: parent.width * 0.72
                            spacing: 14

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "4"
                                color: "#b79cff"
                                font.pixelSize: 56
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "You're ready"
                                color: "white"
                                font.pixelSize: 26
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "This is the last slide. Press Finish to complete the onboarding, or Restart to start again."
                                color: "#9aa5ce"
                                font.pixelSize: 15
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }
                }

                // ------------------------------------------------------------
                // PAGE INDICATOR — dots that mirror the page count.
                // ------------------------------------------------------------
                PageIndicator {
                    id: pageIndicator
                    Layout.alignment: Qt.AlignHCenter
                    count: swipeView.count
                    interactive: true

                    // Clicking a dot changes pageIndicator.currentIndex; push
                    // that choice into the SwipeView.
                    onCurrentIndexChanged: {
                        if (swipeView.currentIndex !== currentIndex)
                            swipeView.currentIndex = currentIndex
                    }
                }

                // Keep the dots in sync when the page changes by swiping or
                // by pressing the buttons (works even after a dot click, when
                // a QML binding on currentIndex would have been overwritten).
                Connections {
                    target: swipeView
                    function onCurrentIndexChanged() {
                        pageIndicator.currentIndex = swipeView.currentIndex
                    }
                }

                // Divider between the pager and the controls.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // CONTROLS — checkbox, page buttons.
                // ------------------------------------------------------------
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    CheckBox {
                        id: swipeEnabled
                        text: "Allow swiping"
                        checked: true
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "Restart"
                        onClicked: {
                            swipeView.currentIndex = 0
                            root.status = "Restarted onboarding."
                        }
                    }

                    Button {
                        text: "‹ Back"
                        enabled: swipeView.currentIndex > 0
                        onClicked: swipeView.currentIndex -= 1
                    }

                    Button {
                        text: swipeView.currentIndex === swipeView.count - 1
                              ? "Finish"
                              : "Next ›"
                        onClicked: {
                            if (swipeView.currentIndex === swipeView.count - 1) {
                                root.status = "Onboarding complete — you reached the last page."
                            } else {
                                swipeView.currentIndex += 1
                            }
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS LINE
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: root.status
            color: "#c0caf5"
            font.pixelSize: 13
            elide: Text.ElideRight
        }
    }
}
