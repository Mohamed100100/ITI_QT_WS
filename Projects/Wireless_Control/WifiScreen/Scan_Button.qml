import QtQuick
import QtQuick.Controls

Rectangle {
    radius: 12
    color : "#0ea5e9"

    signal scanClicked()
    property bool isScanning: false

    Text{
        id: scanText
        text: isScanning ? "Scanning..." : "🔍 Scan WiFi Networks"
        font.pixelSize: 20
        font.weight: Font.Bold

        anchors.centerIn: parent
    }

    BusyIndicator{
        id: scanIndicatorId
        anchors.left:scanText.right
        anchors.leftMargin: 10
        running: isScanning
    }


    MouseArea{
        id:scanMouseArea
        anchors.fill: parent
        hoverEnabled: true
        // Show pointing hand cursor
        cursorShape: Qt.PointingHandCursor

        onEntered: {
            parent.color = "#0ea5e9"
        }
        onExited: {
            parent.color = "#06b6d4"
        }
        onPressed: {
            parent.scale *= 0.95
        }
        onReleased: {
            parent.scale /= 0.95
        }
        onClicked: {
            isScanning = true
            scanTimerId.start()  // Start the timer to reset scanning state after 3 seconds
            scanClicked()
        }
    }
    onIsScanningChanged: {
        if (isScanning) {
            scanTimerId.start()
            scanClicked()
        }
    }



    // =========================================================
    // ANIMATIONS
    // =========================================================

    // Smooth scale animation when card is pressed/released
    Behavior on scale {
        NumberAnimation {
            duration: 100
            easing.type: Easing.InOutQuad
        }
    }

    // Smooth background color transition on hover
    Behavior on color {
        ColorAnimation {
            duration: 120
        }
    }

    Timer{
        id: scanTimerId
        interval: 3000  // 3 seconds
        running: flase   // Start immediately when screen loads
        repeat: false   // Only fire once

        onTriggered: {
            isScanning = false
        }
    }

}
