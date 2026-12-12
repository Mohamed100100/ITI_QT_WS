import QtQuick
import QtQuick.Controls

ApplicationWindow {
    width: 640
    height: 480
    visible: true
    title: "Hello Qt 6"

    Text {
        anchors.centerIn: parent
        text: "Hello, Qt 6!"
        font.pixelSize: 32
    }
}
