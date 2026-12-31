import QtQuick
import QtQuick.Layouts


Rectangle{
    id: homeRoot
    // ═══════════════════════════════════════════
    // BACKGROUND GRADIENT
    // ═══════════════════════════════════════════
    // Dark purple/blue gradient for modern look
    // Three color stops create smooth transition from top to bottom
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f0c29" }  // Dark purple at top
        GradientStop { position: 0.5; color: "#302b63" }  // Medium purple in middle
        GradientStop { position: 1.0; color: "#24243e" }  // Dark blue at bottom
    }

    // ═══════════════════════════════════════════

    ColumnLayout{
        id: homeColumn
        anchors.centerIn: parent
        Layout.fillWidth: true

        Rectangle{
            id:homeScreenHeader
            width: parent.width
            height: 50
            color: "#3b82f6"
            Text{
                text: "Home Screen"
                anchors.centerIn: parent
                font.pixelSize: 20
                font.bold: true
            }
        }

    }



}


