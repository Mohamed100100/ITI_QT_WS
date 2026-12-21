// ============================================================================
// 05.QML_Basic_Elements / 07.QtGlobalObject / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : The Qt global object (singleton available in every QML file).
// Goal  : use Qt.platform, Qt.locale(), Qt.application, Qt.formatDateTime(),
//         Qt.md5(), Qt.rgba()/Qt.darker(), and Qt.createQmlObject().
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Item, Rectangle, Column, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 700
    height: 560
    visible: true
    title: qsTr("05.07 — Qt Global Object")

    // A plain Item acts as the container / parent for the dynamically created
    // rectangle. Item is visible only through its children.
    Item {
        id: container
        anchors.fill: parent

        // Dark background for the whole window.
        Rectangle {
            anchors.fill: parent
            color: "#181a20"
        }

        // Column with one line per Qt function/property demonstrated.
        Column {
            anchors.centerIn: parent
            spacing: 14

            // Qt.application is a sub-object; .active tells whether the app has
            // focus. In a binding it would update automatically on focus change.
            Text {
                color: "white"
                font.bold: true
                font.pixelSize: 18
                text: "Application active: " + Qt.application.active
            }

            // Qt.platform.os returns the OS name ("linux", "windows", ...).
            Text {
                color: "#c0caf5"
                text: "Platform: " + Qt.platform.os
            }

            // Qt.locale() returns the current locale object; .name is e.g. en_US.
            Text {
                color: "#c0caf5"
                text: "Locale: " + Qt.locale().name
            }

            // Qt.formatDateTime formats a JS Date using Qt date/time tokens.
            Text {
                color: "#c0caf5"
                text: "Now: " + Qt.formatDateTime(new Date(), "yyyy-MM-dd HH:mm:ss")
            }

            // Qt.md5() computes the MD5 hash of a string (hex string result).
            Text {
                color: "#c0caf5"
                text: "MD5('Hello, World!'): " + Qt.md5("Hello, World!")
            }

            // Color helpers: Qt.rgba() builds a red color, Qt.darker() darkens it.
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 260
                height: 60
                radius: 10
                color: Qt.darker(Qt.rgba(1, 0, 0, 1), 1.5)

                Text {
                    anchors.centerIn: parent
                    color: "white"
                    text: "Qt.darker(Qt.rgba(1, 0, 0, 1), 1.5)"
                }
            }
        }

        // Hint explaining the orange square added at runtime (see below).
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            color: "#9ece6a"
            text: "The orange square at (30, 30) was created with Qt.createQmlObject()"
        }

        // Component.onCompleted runs once the object tree is built.
        // Create a new QML object at runtime from a QML string and parent it
        // to `container`. The parent owns the new object (destroyed with it).
        Component.onCompleted: {
            const dynamicRect = Qt.createQmlObject(
                'import QtQuick; Rectangle { width: 90; height: 90; radius: 10; color: "orange" }',
                container)

            // Position the dynamically created rectangle in container coordinates.
            dynamicRect.x = 30
            dynamicRect.y = 30
        }
    }
}
