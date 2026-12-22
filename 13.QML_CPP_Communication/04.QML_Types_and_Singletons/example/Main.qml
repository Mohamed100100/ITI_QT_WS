// ============================================================================
// 13.QML_CPP_Communication / 04.QML_Types_and_Singletons / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Modern QML type registration — QML_ELEMENT and QML_SINGLETON.
// Goal  : use C++ classes as first-class QML types:
//           • Counter { id: ... }  → a QML-created instance (QML_ELEMENT)
//           • two Counters are independent objects with separate state
//           • AppState.counter / AppState.increment() → one global singleton
//             shared by this file and SingletonReader.qml
// Run   : built with CMake. The QmlTypesExample module is compiled in, so
//         `qml Main.qml` from source cannot resolve the C++ types.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Import the QML module that contains the C++ types Counter and AppState.
// The module URI matches qt_add_qml_module(URI QmlTypesExample).
import QmlTypesExample

Window {
    id: root
    width: 960
    height: 800
    minimumWidth: 780
    minimumHeight: 680
    visible: true
    title: qsTr("QML_ELEMENT & QML_SINGLETON")
    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // Header
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 6
                Layout.preferredHeight: 48
                radius: 3
                color: "#5fd39a"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Label {
                    text: "QML_ELEMENT & QML_SINGLETON"
                    color: "#ffffff"
                    font.pixelSize: 24
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "C++ classes become QML types without setContextProperty(): QML_ELEMENT creates normal instances, QML_SINGLETON exposes one shared global object."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                text: "import QmlTypesExample"
                color: "#5fd39a"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // --------------------------------------------------------------------
        // Card 1 — QML_ELEMENT: QML creates ordinary instances
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Label {
                    text: "1 · QML_ELEMENT — two independent Counter instances"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "`Counter` is a C++ QObject marked QML_ELEMENT. Each `Counter { }` declared below is a separate C++ object owned by QML; incrementing one does not affect the other."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    // First QML-created C++ Counter instance.
                    Counter {
                        id: leftCounter
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 100
                        radius: 12
                        color: "#1c1f2b"
                        border.color: "#2f3547"
                        border.width: 1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "leftCounter.value"
                                color: "#7c86a8"
                                font.pixelSize: 11
                            }

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: leftCounter.value
                                color: "#5fd39a"
                                font.pixelSize: 28
                                font.bold: true
                            }

                            Button {
                                Layout.alignment: Qt.AlignHCenter
                                text: "leftCounter.increment()"
                                onClicked: leftCounter.increment()
                            }
                        }
                    }

                    // Second, independent QML-created C++ Counter instance.
                    Counter {
                        id: rightCounter
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 100
                        radius: 12
                        color: "#1c1f2b"
                        border.color: "#2f3547"
                        border.width: 1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "rightCounter.value"
                                color: "#7c86a8"
                                font.pixelSize: 11
                            }

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: rightCounter.value
                                color: "#7aa2f7"
                                font.pixelSize: 28
                                font.bold: true
                            }

                            Button {
                                Layout.alignment: Qt.AlignHCenter
                                text: "rightCounter.increment()"
                                onClicked: rightCounter.increment()
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // --------------------------------------------------------------------
        // Card 2 — QML_SINGLETON: one shared global instance
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 280
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Label {
                    text: "2 · QML_SINGLETON — one AppState shared everywhere"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "`QML_SINGLETON` creates one C++ AppState when the engine needs it and exposes it under the type name. No `AppState { }` declaration exists; every file reads the same `AppState.counter`."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 150
                        radius: 12
                        color: "#1c1f2b"
                        border.color: "#2f3547"
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 14
                            spacing: 6

                            Label {
                                text: "AppState (owned by the QML engine)"
                                color: "#7c86a8"
                                font.pixelSize: 11
                            }

                            Label {
                                text: "counter = " + AppState.counter
                                color: "#5fd39a"
                                font.pixelSize: 24
                                font.bold: true
                            }

                            Label {
                                Layout.fillWidth: true
                                text: "lastAction: " + AppState.lastAction
                                color: "#c0caf5"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }

                            RowLayout {
                                spacing: 10

                                Button {
                                    text: "AppState.increment()"
                                    onClicked: AppState.increment()
                                }

                                Button {
                                    text: "AppState.reset()"
                                    onClicked: AppState.reset()
                                }
                            }
                        }
                    }

                    // A second QML component reads the SAME singleton. Its
                    // binding updates whenever AppState.counter changes.
                    SingletonReader {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 150
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: "Both boxes read AppState.counter. Clicking increment/reset proves the state is shared — the same C++ object is behind both bindings."
                    color: "#7c86a8"
                    font.pixelSize: 11
                    wrapMode: Text.WordWrap
                }

                Item { Layout.fillHeight: true }
            }
        }

        // --------------------------------------------------------------------
        // Footer hint
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "QML_ELEMENT → `Counter { }` (new instance)        QML_SINGLETON → `AppState.counter` (one global instance)"
            color: "#7c86a8"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
