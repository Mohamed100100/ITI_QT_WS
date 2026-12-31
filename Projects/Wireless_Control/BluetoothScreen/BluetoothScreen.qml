import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts

Rectangle {
    id: bluetoothRoot

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f172a" }
        GradientStop { position: 0.5; color: "#1a2847" }
        GradientStop { position: 1.0; color: "#0d1321" }
    }

    function iconForType(type) {
        if (type === "Headphones" || type === "Earbuds") return "🎧"
        if (type === "Phone") return "📱"
        if (type === "Mouse") return "🖱️"
        return "🔵"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ─────────────────────────────────────────────
        // Header
        // ─────────────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 100
            color: "#14ffffff"

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: "#33ffffff"
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 12

                RoundButton {
                    text: "↩"
                    font.pixelSize: 20
                    onClicked: stackView.pop()
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "Bluetooth"
                        font.pixelSize: 28
                        font.bold: true
                        color: "#f1f5f9"
                        font.letterSpacing: 1
                    }

                    Text {
                        text: "Paired devices and connection state"
                        font.pixelSize: 12
                        color: "#94a3b8"
                    }
                }

                Switch {
                    checked: bluetoothManager.bluetoothEnabled
                    Material.accent: "#3b82f6"
                    onClicked: bluetoothManager.setBluetoothEnabled(checked)
                }
            }
        }

        // ─────────────────────────────────────────────
        // Status strip
        // ─────────────────────────────────────────────
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 56
            Layout.margins: 20
            Layout.bottomMargin: 0
            radius: 12
            color: "#1e293b"
            border.color: "#334155"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                spacing: 12

                Rectangle {
                    width: 12
                    height: 12
                    radius: 6
                    color: bluetoothManager.bluetoothEnabled
                           ? (bluetoothManager.connectedDeviceName !== "Not Connected"
                              ? "#10b981" : "#3b82f6")
                           : "#ef4444"
                }

                Text {
                    Layout.fillWidth: true
                    text: bluetoothManager.bluetoothEnabled
                          ? (bluetoothManager.connectedDeviceName !== "Not Connected"
                             ? "Connected to " + bluetoothManager.connectedDeviceName
                             : "Bluetooth is on — no device connected")
                          : "Bluetooth is off"
                    font.pixelSize: 13
                    color: "#cbd5e1"
                    font.weight: Font.Medium
                }

                Text {
                    text: bluetoothManager.devices.length + " paired"
                    font.pixelSize: 12
                    color: "#64748b"
                }
            }
        }

        // ─────────────────────────────────────────────
        // Paired device list
        // ─────────────────────────────────────────────
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 20
            clip: true
            spacing: 12
            model: bluetoothManager.devices
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
            }

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: ListView.view.width
                height: 108
                radius: 14
                color: modelData.connected ? "#1e3a5f" : "#1e293b"
                border.color: modelData.connected ? "#10b981" : "#334155"
                border.width: modelData.connected ? 2 : 1
                opacity: bluetoothManager.bluetoothEnabled ? 1 : 0.55

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16

                    Rectangle {
                        Layout.preferredWidth: 52
                        Layout.preferredHeight: 52
                        radius: 12
                        color: modelData.connected ? "#10b98133" : "#3b82f633"
                        border.color: modelData.connected ? "#10b981" : "#3b82f6"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: bluetoothRoot.iconForType(modelData.type)
                            font.pixelSize: 24
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Text {
                            Layout.fillWidth: true
                            text: modelData.name
                            font.pixelSize: 16
                            font.bold: true
                            color: "#f1f5f9"
                            elide: Text.ElideRight
                        }

                        Text {
                            text: modelData.type + " · " + modelData.mac
                            font.pixelSize: 11
                            color: "#94a3b8"
                            font.family: "Courier"
                        }

                        Text {
                            visible: modelData.connected
                            text: "✓ Connected"
                            font.pixelSize: 11
                            color: "#10b981"
                            font.bold: true
                        }
                    }

                    Button {
                        id: deviceActionButton

                        Layout.preferredWidth: 132
                        Layout.preferredHeight: 40
                        text: modelData.connected ? "Disconnect" : "Connect"
                        enabled: bluetoothManager.bluetoothEnabled
                        onClicked: bluetoothManager.toggleDevice(index)

                        contentItem: Text {
                            text: deviceActionButton.text
                            color: deviceActionButton.enabled ? "#f8fafc" : "#94a3b8"
                            font.pixelSize: 13
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: 10
                            color: !deviceActionButton.enabled ? "#334155"
                                   : deviceActionButton.down ? "#1d4ed8"
                                   : deviceActionButton.hovered ? "#3b82f6"
                                   : "#2563eb"
                            border.width: 1
                            border.color: deviceActionButton.enabled ? "#60a5fa" : "#475569"
                        }
                    }
                }
            }
        }

        // Empty/disabled hint
        Text {
            visible: !bluetoothManager.bluetoothEnabled
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 24
            text: "Turn Bluetooth on to connect a paired device"
            font.pixelSize: 12
            color: "#94a3b8"
        }
    }
}
