import QtQuick
import QtQuick.Controls

Window {
    id: mainWindow
    width: 1080
    height: 760
    minimumWidth: 760
    minimumHeight: 580
    visible: true
    title: qsTr("Wireless Control")

    StackView {
        id: stackView
        anchors.fill: parent
        initialItem: Splash {}
    }
}
