import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: homeRoot

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f172a" }
        GradientStop { position: 0.5; color: "#1a2847" }
        GradientStop { position: 1.0; color: "#0d1321" }
    }

    // ─────────────────────────────────────────────
    // Header
    // ─────────────────────────────────────────────
    Rectangle {
        id: header
        width: parent.width
        height: 72
        color: "#14ffffff"

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: "#33ffffff"
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 8
                Layout.preferredHeight: 40
                radius: 4
                color: "#3b82f6"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: "Wireless Control"
                    font.pixelSize: 22
                    font.bold: true
                    color: "#ffffff"
                }

                Text {
                    text: "Manage Wi-Fi, Bluetooth and your paired devices"
                    font.pixelSize: 12
                    color: "#94a3b8"
                }
            }

            RoundButton {
                text: "ℹ"
                font.pixelSize: 18
                onClicked: stackView.push(Qt.resolvedUrl("../AboutScreen/AboutScreen.qml"))
            }
        }
    }

    // ─────────────────────────────────────────────
    // Main content — Wi-Fi and Bluetooth cards
    // ─────────────────────────────────────────────
    RowLayout {
        anchors.top: header.bottom
        anchors.topMargin: 40
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 40
        anchors.rightMargin: 40
        spacing: 48

        Item { Layout.fillWidth: true }

        Wifi_Button {
            Layout.preferredWidth: 310
            Layout.preferredHeight: 340

            wifiStatus: wifiManager.wifiEnabled
            wifiName: wifiManager.connectedAccessPointName
            wifiConnected: wifiManager.wifiEnabled
                           && wifiManager.connectedAccessPointName !== "Not Connected"
            wifiSignal: Math.max(0, Math.min(1,
                            wifiManager.connectedAccessPointStrength / 100))

            onPressed: stackView.push(Qt.resolvedUrl("../WifiScreen/WifiScreen.qml"))
            onSwitchChecked: (checked) => wifiManager.setWifiEnabled(checked)
        }

        Bluetooth_Button {
            Layout.preferredWidth: 310
            Layout.preferredHeight: 340

            bluetoothStatus: bluetoothManager.bluetoothEnabled
            bluetoothName: bluetoothManager.connectedDeviceName
            bluetoothConnected: bluetoothManager.bluetoothEnabled
                                && bluetoothManager.connectedDeviceName !== "Not Connected"

            onPressed: stackView.push(Qt.resolvedUrl("../BluetoothScreen/BluetoothScreen.qml"))
            onSwitchChecked: (checked) => bluetoothManager.setBluetoothEnabled(checked)
        }

        Item { Layout.fillWidth: true }
    }

    // ─────────────────────────────────────────────
    // Footer
    // ─────────────────────────────────────────────
    Text {
        text: "Wireless Control v1.0.0 · Wi-Fi via NetworkManager DBus · Bluetooth demo backend"
        font.pixelSize: 11
        color: "#64748b"
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
