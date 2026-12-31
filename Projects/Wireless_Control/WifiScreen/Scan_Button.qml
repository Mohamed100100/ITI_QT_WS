import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    radius: 12
    color: "#0ea5e9"

    signal scanClicked()
    property bool isScanning: false
    property bool enabled: true

    opacity: enabled ? 1 : 0.5

    function startScan() {
        if (isScanning || !enabled)
            return
        isScanning = true
        scanClicked()
        scanTimerId.restart()
    }

    Row {
        anchors.centerIn: parent
        spacing: 10

        Text {
            id: scanText
            text: root.isScanning ? "Scanning..." : "🔍 Scan WiFi Networks"
            font.pixelSize: 18
            font.weight: Font.Bold
            color: "#ffffff"
            anchors.verticalCenter: parent.verticalCenter
        }

        BusyIndicator {
            id: scanIndicatorId
            width: root.isScanning ? 26 : 0
            height: 26
            running: root.isScanning
            visible: root.isScanning
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: scanMouseArea
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        cursorShape: Qt.PointingHandCursor

        onEntered: parent.color = "#0284c7"
        onExited: parent.color = "#0ea5e9"
        onClicked: root.startScan()
    }

    Behavior on scale {
        NumberAnimation { duration: 100; easing.type: Easing.InOutQuad }
    }

    Behavior on color {
        ColorAnimation { duration: 120 }
    }

    Timer {
        id: scanTimerId
        interval: 2500
        running: false
        repeat: false
        onTriggered: root.isScanning = false
    }
}
