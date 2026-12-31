import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// ═══════════════════════════════════════════
// HOME SCREEN (MAIN DASHBOARD)
// ═══════════════════════════════════════════
// This is the main screen after splash
// It shows WiFi and Bluetooth status cards
// Users can toggle ON/OFF and navigate to detail screens

Rectangle {
    id: homeRoot

    // ═══════════════════════════════════════════
    // BACKGROUND GRADIENT
    // ═══════════════════════════════════════════
    // Same gradient as splash for consistency
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f0c29" }
        GradientStop { position: 0.5; color: "#302b63" }
        GradientStop { position: 1.0; color: "#24243e" }
    }

    // ═══════════════════════════════════════════
    // HEADER SECTION
    // ═══════════════════════════════════════════
    // Contains app title and about button
    Rectangle {
        id: header
        width: parent.width
        height: 70
        color: "#20ffffff"
        anchors.top: parent.top

        // App Title
        Text {
            text: "📶 Wireless Control"
            font.pixelSize: 24
            font.bold: true
            color: "#ffffff"
            anchors.centerIn: parent
        }

        // About Button (top right)
        Rectangle {
            width: 40
            height: 40
            radius: 20
            color: aboutMouse.containsMouse ? "#3b82f6" : "#20ffffff"
            anchors.right: parent.right
            anchors.rightMargin: 15
            anchors.verticalCenter: parent.verticalCenter

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            Text {
                text: "ℹ️"
                font.pixelSize: 20
                anchors.centerIn: parent
            }

            MouseArea {
                id: aboutMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    console.log("About clicked")
                    stackView.push(Qt.createComponent("About.qml"))
                }
            }
        }
    }

    // ═══════════════════════════════════════════
    // MAIN CONTENT - Cards Container
    // ═══════════════════════════════════════════
    // Column layout holding WiFi and Bluetooth cards
    ColumnLayout {
        id: cardsContainer
        anchors.top: header.bottom
        anchors.topMargin: 30
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 25
        width: parent.width - 40

        // ═══════════════════════════════════════════
        // WIFI STATUS CARD
        // ═══════════════════════════════════════════
        // Shows WiFi status, network name, and toggle
        // Tap to go to WiFi detail screen
        Rectangle {
            id: wifiCard
            width: parent.width
            height: 140
            radius: 20
            color: wifiCardMouse.containsMouse ? "#30ffffff" : "#20ffffff"
            border.color: wifiEnabled ? "#22c55e" : "#40ffffff"
            border.width: 2

            // Property to track WiFi ON/OFF state
            property bool wifiEnabled: true
            // Property to store connected network name
            property string networkName: "HomeWiFi_5G"

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            Behavior on border.color {
                ColorAnimation { duration: 200 }
            }

            Row {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 15

                // WiFi Icon Container
                Rectangle {
                    width: 60
                    height: 60
                    radius: 15
                    color: wifiCard.wifiEnabled ? "#22c55e" : "#ef4444"
                    anchors.verticalCenter: parent.verticalCenter

                    Behavior on color {
                        ColorAnimation { duration: 200 }
                    }

                    Text {
                        text: "📶"
                        font.pixelSize: 30
                        anchors.centerIn: parent
                    }
                }

                // WiFi Info Column
                Column {
                    spacing: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 160

                    Text {
                        text: "WiFi"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#ffffff"
                    }

                    Text {
                        text: wifiCard.wifiEnabled ? wifiCard.networkName : "Disconnected"
                        font.pixelSize: 14
                        color: "#94a3b8"
                    }

                    // Status Row
                    Row {
                        spacing: 8

                        // Status Dot
                        Rectangle {
                            width: 10
                            height: 10
                            radius: 5
                            color: wifiCard.wifiEnabled ? "#22c55e" : "#ef4444"
                            anchors.verticalCenter: parent.verticalCenter

                            Behavior on color {
                                ColorAnimation { duration: 200 }
                            }
                        }

                        Text {
                            text: wifiCard.wifiEnabled ? "Connected" : "Off"
                            font.pixelSize: 12
                            color: wifiCard.wifiEnabled ? "#22c55e" : "#ef4444"

                            Behavior on color {
                                ColorAnimation { duration: 200 }
                            }
                        }
                    }
                }

                // WiFi Toggle Switch
                Rectangle {
                    width: 60
                    height: 30
                    radius: 15
                    color: wifiCard.wifiEnabled ? "#22c55e" : "#475569"
                    anchors.verticalCenter: parent.verticalCenter

                    Behavior on color {
                        ColorAnimation { duration: 200 }
                    }

                    // Toggle Knob
                    Rectangle {
                        width: 26
                        height: 26
                        radius: 13
                        color: "#ffffff"
                        anchors.verticalCenter: parent.verticalCenter
                        x: wifiCard.wifiEnabled ? parent.width - width - 2 : 2

                        Behavior on x {
                            NumberAnimation { duration: 200 }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            wifiCard.wifiEnabled = !wifiCard.wifiEnabled
                            console.log("WiFi toggled:", wifiCard.wifiEnabled)
                        }
                    }
                }
            }

            // Card Click Area (navigate to WiFi screen)
            MouseArea {
                id: wifiCardMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                // Only navigate if not clicking on toggle
                onClicked: {
                    if (mouse.x < parent.width - 80) {
                        console.log("Navigate to WiFi Screen")
                        stackView.push(Qt.createComponent("WiFiScreen.qml"))
                    }
                }
            }

            // Arrow indicator (shows it's clickable)
            Text {
                text: "›"
                font.pixelSize: 24
                color: "#64748b"
                anchors.right: parent.right
                anchors.rightMargin: 80
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // ═══════════════════════════════════════════
        // BLUETOOTH STATUS CARD
        // ═══════════════════════════════════════════
        // Shows Bluetooth status, device name, and toggle
        // Tap to go to Bluetooth detail screen
        Rectangle {
            id: bluetoothCard
            width: parent.width
            height: 140
            radius: 20
            color: bluetoothCardMouse.containsMouse ? "#30ffffff" : "#20ffffff"
            border.color: bluetoothEnabled ? "#3b82f6" : "#40ffffff"
            border.width: 2

            // Property to track Bluetooth ON/OFF state
            property bool bluetoothEnabled: true
            // Property to store connected device name
            property string deviceName: "AirPods Pro"

            Behavior on color {
                ColorAnimation { duration: 200 }
            }

            Behavior on border.color {
                ColorAnimation { duration: 200 }
            }

            Row {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 15

                // Bluetooth Icon Container
                Rectangle {
                    width: 60
                    height: 60
                    radius: 15
                    color: bluetoothCard.bluetoothEnabled ? "#3b82f6" : "#ef4444"
                    anchors.verticalCenter: parent.verticalCenter

                    Behavior on color {
                        ColorAnimation { duration: 200 }
                    }

                    Text {
                        text: "🔵"
                        font.pixelSize: 30
                        anchors.centerIn: parent
                    }
                }

                // Bluetooth Info Column
                Column {
                    spacing: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 160

                    Text {
                        text: "Bluetooth"
                        font.pixelSize: 20
                        font.bold: true
                        color: "#ffffff"
                    }

                    Text {
                        text: bluetoothCard.bluetoothEnabled ? bluetoothCard.deviceName : "Disconnected"
                        font.pixelSize: 14
                        color: "#94a3b8"
                    }

                    // Status Row
                    Row {
                        spacing: 8

                        // Status Dot
                        Rectangle {
                            width: 10
                            height: 10
                            radius: 5
                            color: bluetoothCard.bluetoothEnabled ? "#3b82f6" : "#ef4444"
                            anchors.verticalCenter: parent.verticalCenter

                            Behavior on color {
                                ColorAnimation { duration: 200 }
                            }
                        }

                        Text {
                            text: bluetoothCard.bluetoothEnabled ? "Connected" : "Off"
                            font.pixelSize: 12
                            color: bluetoothCard.bluetoothEnabled ? "#3b82f6" : "#ef4444"

                            Behavior on color {
                                ColorAnimation { duration: 200 }
                            }
                        }
                    }
                }

                // Bluetooth Toggle Switch
                Rectangle {
                    width: 60
                    height: 30
                    radius: 15
                    color: bluetoothCard.bluetoothEnabled ? "#3b82f6" : "#475569"
                    anchors.verticalCenter: parent.verticalCenter

                    Behavior on color {
                        ColorAnimation { duration: 200 }
                    }

                    // Toggle Knob
                    Rectangle {
                        width: 26
                        height: 26
                        radius: 13
                        color: "#ffffff"
                        anchors.verticalCenter: parent.verticalCenter
                        x: bluetoothCard.bluetoothEnabled ? parent.width - width - 2 : 2

                        Behavior on x {
                            NumberAnimation { duration: 200 }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            bluetoothCard.bluetoothEnabled = !bluetoothCard.bluetoothEnabled
                            console.log("Bluetooth toggled:", bluetoothCard.bluetoothEnabled)
                        }
                    }
                }
            }

            // Card Click Area (navigate to Bluetooth screen)
            MouseArea {
                id: bluetoothCardMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (mouse.x < parent.width - 80) {
                        console.log("Navigate to Bluetooth Screen")
                        stackView.push(Qt.createComponent("BluetoothScreen.qml"))
                    }
                }
            }

            // Arrow indicator
            Text {
                text: "›"
                font.pixelSize: 24
                color: "#64748b"
                anchors.right: parent.right
                anchors.rightMargin: 80
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // ═══════════════════════════════════════════
        // QUICK INFO TEXT
        // ═══════════════════════════════════════════
        Text {
            text: "Tap card to see details"
            font.pixelSize: 12
            color: "#64748b"
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 10
        }
    }

    // ═══════════════════════════════════════════
    // FOOTER
    // ═══════════════════════════════════════════
    Text {
        text: "Wireless Control v1.0.0"
        font.pixelSize: 12
        color: "#475569"
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 20
        anchors.horizontalCenter: parent.horizontalCenter
    }
}
