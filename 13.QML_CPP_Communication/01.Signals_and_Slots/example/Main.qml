// ============================================================================
// 13.QML_CPP_Communication / 01.Signals_and_Slots / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Signals and slots — QML handlers and C++ QObject connections.
// Goal  : show the same "something happened → run a handler" idea on both
//         sides of a Qt Quick application:
//           • built-in QML signals and their parameters (MouseArea)
//           • property-change signals (onWidthChanged, onColorChanged, ...)
//           • Connections { target: ...; function onSignal(...) { } }
//           • custom QML signals, direct handlers, and signal.connect(method)
//           • a C++ signal connected to a C++ slot with QObject::connect,
//             whose resulting signal is observed from QML with Connections
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt).
//         This example has a C++ backend, so it must be built and run — a
//         plain `qml Main.qml` preview has no `sender` / `receiver` objects.
// ============================================================================

// QtQuick: Window, Rectangle, Text, MouseArea, Item, Component.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

// QtQuick.Layouts: column/row/grid layouts and Layout.* attached properties.
import QtQuick.Layouts

Window {
    id: root
    width: 1080
    height: 840
    minimumWidth: 820
    minimumHeight: 700
    visible: true
    title: qsTr("Signals & Slots — QML and C++")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Custom QML signal.
    // Declaration: `signal name(parameters)`.
    // Qt automatically creates the handler `onGreeting`; the signal can also
    // be connected to a function with `root.greeting.connect(root.handleGreeting)`.
    // ------------------------------------------------------------------------
    signal greeting(string message)

    // State that drives the labels in the four demo cards.
    property string eventText: "Move, click, double-click or hold inside the area."
    property string customText: "No greeting emitted yet."
    property string methodText: "handleGreeting() is connected by name."
    property bool methodConnected: true
    property string propertyText: "Click the panel to change height, color and description."
    property string cppText: "No value received from C++ yet."
    property int cppValue: 10

    // ------------------------------------------------------------------------
    // Direct handler for our custom signal (automatic naming: on + Signal).
    // ------------------------------------------------------------------------
    onGreeting: function(message) {
        root.customText = "onGreeting handler received: " + message
    }

    // A plain QML function we connect/disconnect to the custom signal below.
    function handleGreeting(message) {
        root.methodText = "handleGreeting() method received: " + message
    }

    // Helpers that update one status label from any handler.
    function recordEvent(line) {
        root.eventText = line
    }

    function recordProperty(line) {
        root.propertyText = line
    }

    // Component.onCompleted runs once after the root object is created.
    // Here we connect the custom signal to a named function, demonstrating
    // `signal.connect(slotFunction)`. (A direct `onGreeting` handler is also
    // present above — both listeners run when the signal is emitted.)
    Component.onCompleted: {
        root.greeting.connect(root.handleGreeting)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 14

        // --------------------------------------------------------------------
        // Header
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 6
                Layout.preferredHeight: 44
                radius: 3
                color: "#7aa2f7"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Label {
                    text: "Signals & Slots"
                    color: "#ffffff"
                    font.pixelSize: 26
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "QML handlers, custom signals and Connections — plus a C++ signal connected to a C++ slot with QObject::connect."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                text: "QML  ↔  C++"
                color: "#7aa2f7"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // --------------------------------------------------------------------
        // Four demo cards in a 2 × 2 grid.
        // --------------------------------------------------------------------
        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 2
            columnSpacing: 14
            rowSpacing: 14

            // ================================================================
            // CARD 1 — Built-in input signals and signal parameters.
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#171a24"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 10

                    Label {
                        text: "1 · Built-in signals and parameters"
                        color: "#ffffff"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "MouseArea emits signals such as clicked, doubleClicked, entered, exited, positionChanged and pressAndHold. Direct handlers receive the signal parameters (for example the mouse object)."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        id: eventArea
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 100
                        radius: 12
                        color: "#1c1f2b"
                        border.color: mouseArea.containsMouse ? "#7aa2f7" : "#2f3547"
                        border.width: 1

                        Label {
                            anchors.centerIn: parent
                            text: "interactive MouseArea"
                            color: "#7c86a8"
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true // required for entered/exited/hover moves

                            // Signal parameter in arrow-function form.
                            onClicked: mouse => {
                                root.recordEvent("onClicked — x=" + Math.round(mouse.x)
                                                 + ", y=" + Math.round(mouse.y))
                            }

                            onDoubleClicked: mouse => {
                                root.recordEvent("onDoubleClicked — x=" + Math.round(mouse.x)
                                                 + ", y=" + Math.round(mouse.y))
                            }

                            onEntered: {
                                root.recordEvent("onEntered — pointer entered the MouseArea")
                            }

                            onExited: {
                                root.recordEvent("onExited — pointer left the MouseArea")
                            }

                            onPositionChanged: mouse => {
                                root.recordEvent("onPositionChanged — x=" + Math.round(mouse.x)
                                                 + ", y=" + Math.round(mouse.y))
                            }

                            onPressAndHold: mouse => {
                                root.recordEvent("onPressAndHold — wasHeld=" + mouse.wasHeld)
                            }
                        }

                        // Connections is a separate object that listens to a
                        // target's signal. It is useful when the listener is
                        // outside the emitter or should be enabled conditionally.
                        Connections {
                            target: mouseArea
                            function onReleased(mouse) {
                                root.recordEvent("Connections.onReleased — x="
                                                 + Math.round(mouse.x) + ", y="
                                                 + Math.round(mouse.y))
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.eventText
                        color: "#5fd39a"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // ================================================================
            // CARD 2 — Custom signal + connect-to-method.
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#171a24"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 10

                    Label {
                        text: "2 · Custom signal: handler + connect()"
                        color: "#ffffff"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "The root declares `signal greeting(string message)`. Emitting it runs the automatic `onGreeting` handler and any function connected with `greeting.connect(...)`."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.customText
                        color: "#5fd39a"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.methodText
                        color: "#7aa2f7"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            text: "Emit greeting()"
                            onClicked: root.greeting("Hello from QML")
                        }

                        Button {
                            text: root.methodConnected
                                  ? "Disconnect handleGreeting()"
                                  : "Connect handleGreeting()"
                            onClicked: {
                                if (root.methodConnected) {
                                    root.greeting.disconnect(root.handleGreeting)
                                    root.methodConnected = false
                                    root.methodText = "handleGreeting() is disconnected."
                                } else {
                                    root.greeting.connect(root.handleGreeting)
                                    root.methodConnected = true
                                    root.methodText = "handleGreeting() is connected again."
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // ================================================================
            // CARD 3 — Property-change signals.
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#171a24"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 10

                    Label {
                        text: "3 · Property-change signals"
                        color: "#ffffff"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Every QML property gets an automatic `propertyNameChanged` signal. For a property `height` the handler is `onHeightChanged`; custom properties such as `description` get one too."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    // A non-layout Item owns the sizing: pulseBox itself is
                    // centered inside it, so setting width/height on pulseBox is
                    // safe (an item managed directly by a layout must not set
                    // explicit width/height; layouts use implicit/Layout sizes).
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 96

                        // height drives width through a binding: width: height + 80.
                        // The click changes height, color and description — never
                        // width directly — so the binding recomputes width and
                        // triggers onWidthChanged as a side effect.
                        Rectangle {
                            id: pulseBox
                            anchors.centerIn: parent
                            height: 64
                            width: height + 80
                            radius: 10
                            color: "#2b3550"
                            border.color: "#4b5878"
                            border.width: 1

                            property string description: "initial"

                            onWidthChanged: {
                                root.recordProperty("onWidthChanged — width is now "
                                                    + Math.round(width) + " (height "
                                                    + Math.round(height) + ")")
                            }

                            onHeightChanged: {
                                root.recordProperty("onHeightChanged — height is now "
                                                    + Math.round(height))
                            }

                            onColorChanged: {
                                root.recordProperty("onColorChanged — color changed")
                            }

                            onDescriptionChanged: {
                                root.recordProperty("onDescriptionChanged — description is now \""
                                                    + description + "\"")
                            }

                            Label {
                                anchors.centerIn: parent
                                text: "h " + Math.round(pulseBox.height)
                                      + " · w " + Math.round(pulseBox.width)
                                color: "#ffffff"
                                font.pixelSize: 13
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    pulseBox.height = pulseBox.height === 64 ? 84 : 64
                                    pulseBox.color = pulseBox.color === "#2b3550"
                                                     ? "#3a4a6a" : "#2b3550"
                                    pulseBox.description = pulseBox.description === "initial"
                                                           ? "mutated" : "initial"
                                }
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.propertyText
                        color: "#5fd39a"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // ================================================================
            // CARD 4 — C++ signal → C++ slot → signal observed in QML.
            // ================================================================
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: "#171a24"
                border.color: "#2f3547"
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 10

                    Label {
                        text: "4 · C++ signal → C++ slot → QML"
                        color: "#ffffff"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Button calls sender.sendValue(n). Sender emits valueSent(n); QObject::connect in main.cpp forwards it to Receiver::receiveValue(n); that slot emits received(n), which this Connections block listens to."
                        color: "#9aa5ce"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            text: "Send " + root.cppValue + " to C++"
                            onClicked: {
                                sender.sendValue(root.cppValue) // QML → C++ slot
                                root.cppValue += 10
                            }
                        }

                        Label {
                            text: "next: " + root.cppValue
                            color: "#7c86a8"
                            font.pixelSize: 12
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: root.cppText
                        color: "#5fd39a"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Also watch the terminal: Sender and Receiver print qInfo() messages for each step."
                        color: "#7c86a8"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }

                // QML listening to the C++ Receiver's signal.
                // No import is needed: `receiver` is the context property
                // registered in main.cpp.
                Connections {
                    target: receiver
                    function onReceived(value) {
                        root.cppText = "C++ slot received " + value
                                       + " → QML Connections.onReceived()"
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Footer hint
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "QML: built-in handlers · property-change handlers · Connections · custom signals · signal.connect(method)        C++: signals · slots · QObject::connect"
            color: "#7c86a8"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
