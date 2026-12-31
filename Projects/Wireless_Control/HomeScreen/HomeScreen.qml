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
        GradientStop { position: 0.0; color: "#0f172a" }  // dark navy
        GradientStop { position: 0.5; color: "#1a2847" }  // softer blue
        GradientStop { position: 1.0; color: "#0d1321" }  // near black
    }

    // ═══════════════════════════════════════════

    RowLayout{
        id: homeColumn
        // Center the column in the middle of the screen and make it fill the width and height of the parent
        anchors.centerIn: parent
        // make spacing between the buttons
        spacing: 50

        Wifi_Button{
            width:  300
            height: 300
            wifiStatus: wifiManager.wifiEnabled
            wifiName: wifiManager.connectedAccessPointName
            wifiConnected: (wifiManager.connectedAccessPointName !== "Not Connected")
            wifiSignal: (wifiManager.connectedAccessPointStrength)/100
            onPressed: {
                console.log("Wi-Fi button pressed")
                stackView.push("../WifiScreen/WifiScreen.qml")
            }
            onSwitchChecked: {
                console.log(wifiStatus)
                wifiManager.setWifiEnabled(!wifiStatus)
                console.log("Wi-Fi switch pressed   ")
            }
        }
        Bluetooth_Button{
            width:  300
            height: 300
        }
    }



}


