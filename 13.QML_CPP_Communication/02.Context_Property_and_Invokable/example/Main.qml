// ============================================================================
// 13.QML_CPP_Communication / 02.Context_Property_and_Invokable / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Exposing a C++ object to QML with setContextProperty(), then calling
//         Q_INVOKABLE methods and public slots, and receiving a C++ signal.
// Goal  : prove that the object registered in main.cpp as "backend" is a live
//         C++ QObject:
//           • backend.greet(name)       → Q_INVOKABLE, returns a string
//           • backend.add(a, b)         → Q_INVOKABLE, returns a number
//           • backend.notify(text)      → Q_INVOKABLE, emits a C++ signal
//           • backend.sayHello()        → public slot, callable from QML
//           • Connections { target: backend } listens to messageLogged()
// Run   : built with CMake; `qml Main.qml` alone has no `backend` object.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 900
    height: 720
    minimumWidth: 720
    minimumHeight: 620
    visible: true
    title: qsTr("Context Property & Q_INVOKABLE")
    color: "#12141c"

    // Local UI state (not backend state — this demo is about calling methods).
    property string name: nameField.text
    property string greetResult: "Press the button to call backend.greet()."
    property string addResult: "—"
    property string logText: "No C++ signal received yet."

    // Helpers keeping the QML concise.
    function callGreet() {
        // Direct JavaScript-style call into a C++ Q_INVOKABLE method.
        root.greetResult = backend.greet(root.name)
    }

    function callAdd() {
        // Numbers cross the boundary as int and the int return comes back as
        // a JavaScript number.
        root.addResult = "2 + 3 = " + backend.add(2, 3)
    }

    function callNotify() {
        // The call itself returns immediately; C++ emits messageLogged(),
        // which the Connections block below handles.
        backend.notify("Notification sent from QML at "
                       + new Date().toLocaleTimeString())
    }

    function callSlot() {
        // Public slots are callable from QML exactly like Q_INVOKABLE methods.
        backend.sayHello()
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
                color: "#7aa2f7"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Label {
                    text: "Context Property & Q_INVOKABLE"
                    color: "#ffffff"
                    font.pixelSize: 24
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "main.cpp registers the C++ Backend as the QML name `backend` with setContextProperty(); QML calls its methods and listens to its signal."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                text: "QML → C++"
                color: "#7aa2f7"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // --------------------------------------------------------------------
        // Card 1 — Q_INVOKABLE with arguments and a return value
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 190
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Label {
                    text: "1 · Q_INVOKABLE — arguments and return value"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "`Q_INVOKABLE QString greet(const QString &name)` is marked for QML. The string argument and return value are converted automatically."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Label {
                        text: "Name:"
                        color: "#c0caf5"
                        font.pixelSize: 13
                    }

                    TextField {
                        id: nameField
                        Layout.preferredWidth: 280
                        placeholderText: "Type a name..."
                        text: "Sara"
                        selectByMouse: true

                        // Pressing Enter is a convenient shortcut to the same call.
                        onAccepted: root.callGreet()
                    }

                    Button {
                        text: "Call backend.greet()"
                        onClicked: root.callGreet()
                    }
                }

                Label {
                    Layout.fillWidth: true
                    text: root.greetResult
                    color: "#5fd39a"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        // --------------------------------------------------------------------
        // Card 2 — Q_INVOKABLE returning a number, and a public slot
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 170
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 10

                Label {
                    text: "2 · Q_INVOKABLE number + public slot"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "`add()` returns an int that QML treats as a JavaScript number. `sayHello()` is declared under `public slots:` — slots are also callable from QML."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Button {
                        text: "Call backend.add(2, 3)"
                        onClicked: root.callAdd()
                    }

                    Label {
                        text: root.addResult
                        color: "#5fd39a"
                        font.pixelSize: 14
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Button {
                        text: "Call backend.sayHello() slot"
                        onClicked: root.callSlot()
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Card 3 — C++ → QML signal observed with Connections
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
                    text: "3 · C++ signal → QML Connections"
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "`notify()`, `sayHello()` and `greet()` run in C++. When C++ calls `emit messageLogged(text)`, this Connections block receives the text and updates the label."
                    color: "#9aa5ce"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Button {
                    text: "Call backend.notify() → emit messageLogged()"
                    onClicked: root.callNotify()
                }

                Label {
                    Layout.fillWidth: true
                    text: root.logText
                    color: "#7aa2f7"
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

        // The listener for the C++ signal. `backend` is the context property
        // injected in main.cpp; no import is needed for it.
        Connections {
            target: backend
            function onMessageLogged(message) {
                root.logText = "C++ signal received: " + message
            }
        }

        // --------------------------------------------------------------------
        // Footer hint
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Watch the terminal for qInfo() lines from Backend.cpp — every QML call runs real C++ code."
            color: "#7c86a8"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
