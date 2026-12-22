// ============================================================================
// 13.QML_CPP_Communication / 03.Q_PROPERTY_and_Bindings / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Q_PROPERTY with READ / WRITE / NOTIFY — reactive C++ properties.
// Goal  : show that QML bindings update automatically when C++ changes a
//         property, and that writing a property from QML calls the C++ setter.
//           • Label text binds to counter.value and counter.doubled
//           • Slider and C++ buttons both drive the same C++ property
//           • Progress bar width binds to counter.value
// Run   : built with CMake; `qml Main.qml` alone has no `counter` object.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 920
    height: 760
    minimumWidth: 760
    minimumHeight: 640
    visible: true
    title: qsTr("Q_PROPERTY & Property Bindings")
    color: "#12141c"

    // Tracks the most recent NOTIFY signal received, to make the signal
    // observable in the UI (in addition to the automatic binding updates).
    property string eventText: "No valueChanged() received yet."

    // Helper used by the quick-step buttons.
    function setStep(value) {
        counter.step = value
    }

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
                color: "#bb9af7"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Label {
                    text: "Q_PROPERTY & Property Bindings"
                    color: "#ffffff"
                    font.pixelSize: 24
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "Count is stored in C++. QML reads it through READ getters, writes it through WRITE setters, and refreshes through NOTIFY signals."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                text: "C++ property  ↔  QML binding"
                color: "#bb9af7"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // --------------------------------------------------------------------
        // Card 1 — READ + NOTIFY: automatic binding updates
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
                    text: "1 · READ + NOTIFY — every binding that reads a property refreshes itself"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "The three labels below are plain QML bindings. They never update themselves; when Counter::setValue() emits valueChanged(), QML re-evaluates them."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Rectangle {
                        Layout.preferredWidth: 200
                        Layout.preferredHeight: 96
                        radius: 12
                        color: "#1c1f2b"
                        border.color: "#2f3547"
                        border.width: 1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 2

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "counter.value"
                                color: "#7c86a8"
                                font.pixelSize: 11
                            }

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: counter.value
                                color: "#5fd39a"
                                font.pixelSize: 34
                                font.bold: true
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 96
                        radius: 12
                        color: "#1c1f2b"
                        border.color: "#2f3547"
                        border.width: 1

                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 2

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "counter.doubled  (computed READ, same NOTIFY)"
                                color: "#7c86a8"
                                font.pixelSize: 11
                            }

                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: "2 × " + counter.value + " = " + counter.doubled
                                color: "#7aa2f7"
                                font.pixelSize: 20
                                font.bold: true
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // --------------------------------------------------------------------
        // Card 2 — WRITE: QML writes go through the C++ setter
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 240
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Label {
                    text: "2 · WRITE — QML writes call setValue(); C++ methods call the same setter"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "Dragging the slider sets `counter.value` from QML. The buttons call Q_INVOKABLE methods in C++. Both paths go through Counter::setValue(), which updates and emits valueChanged()."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Label {
                        text: "0"
                        color: "#7c86a8"
                        font.pixelSize: 12
                    }

                    Slider {
                        id: valueSlider
                        Layout.fillWidth: true
                        from: 0
                        to: 100
                        stepSize: 1

                        // The Binding element keeps the slider in sync with the
                        // C++ property while still allowing user drags.
                        Binding {
                            target: valueSlider
                            property: "value"
                            value: counter.value
                        }

                        // User drag/wheel/keyboard changes write back to C++.
                        onMoved: counter.value = Math.round(value)
                    }

                    Label {
                        text: "100"
                        color: "#7c86a8"
                        font.pixelSize: 12
                    }
                }

                // Visual proof of the binding: width is a percentage of value.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 14
                    radius: 7
                    color: "#1c1f2b"
                    border.color: "#2f3547"
                    border.width: 1
                    clip: true

                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(100, counter.value)) / 100
                        height: parent.height
                        radius: 7
                        color: "#7aa2f7"

                        Behavior on width {
                            NumberAnimation { duration: 120 }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "− step"
                        onClicked: counter.decrement()
                    }

                    Button {
                        text: "+ step"
                        onClicked: counter.increment()
                    }

                    Button {
                        text: "Reset"
                        onClicked: counter.reset()
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "step = " + counter.step
                        color: "#c0caf5"
                        font.pixelSize: 12
                    }

                    Button {
                        text: "1"
                        checkable: true
                        checked: counter.step === 1
                        onClicked: root.setStep(1)
                    }

                    Button {
                        text: "5"
                        checkable: true
                        checked: counter.step === 5
                        onClicked: root.setStep(5)
                    }

                    Button {
                        text: "10"
                        checkable: true
                        checked: counter.step === 10
                        onClicked: root.setStep(10)
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Card 3 — NOTIFY observed explicitly with Connections
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 150
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Label {
                    text: "3 · NOTIFY signal — what QML listens to under the hood"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "Bindings are automatic, but the NOTIFY signal is still an ordinary Qt signal. A Connections block can listen to `valueChanged` and `stepChanged` directly — useful for logging, sound effects, or triggering other C++ calls."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Label {
                    Layout.fillWidth: true
                    text: root.eventText
                    color: "#bb9af7"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                    padding: 10
                    background: Rectangle {
                        radius: 8
                        color: "#1c1f2b"
                        border.color: "#2f3547"
                        border.width: 1
                    }
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Direct listeners for the NOTIFY signals.
        Connections {
            target: counter

            function onValueChanged(value) {
                root.eventText = "valueChanged(" + value
                                 + ") arrived — bindings above have already refreshed."
            }

            function onStepChanged(step) {
                root.eventText = "stepChanged(" + step + ") arrived."
            }
        }

        // --------------------------------------------------------------------
        // Footer hint
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "C++ setter → emits NOTIFY signal → QML re-evaluates bindings → UI updates. No manual refresh anywhere."
            color: "#7c86a8"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
