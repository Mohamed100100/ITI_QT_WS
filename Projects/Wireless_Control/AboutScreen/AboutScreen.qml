import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: aboutRoot

    gradient: Gradient {
        GradientStop { position: 0.0; color: "#0f172a" }
        GradientStop { position: 0.5; color: "#1a2847" }
        GradientStop { position: 1.0; color: "#0d1321" }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 96
            color: "#14ffffff"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 16

                RoundButton {
                    text: "↩"
                    font.pixelSize: 20
                    onClicked: stackView.pop()
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "About Wireless Control"
                        font.pixelSize: 24
                        font.bold: true
                        color: "#ffffff"
                    }

                    Text {
                        text: "A Qt 6 Quick project for managing wireless connections"
                        font.pixelSize: 12
                        color: "#94a3b8"
                    }
                }
            }
        }

        // Content
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 32
            spacing: 18

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 120
                radius: 16
                color: "#14ffffff"
                border.color: "#33ffffff"
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 18

                    Image {
                        source: "qrc:/images/wireless.png"
                        Layout.preferredWidth: 64
                        Layout.preferredHeight: 64
                        fillMode: Image.PreserveAspectFit
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Text {
                            text: "Wireless Control v1.0.0"
                            font.pixelSize: 18
                            font.bold: true
                            color: "#ffffff"
                        }

                        Text {
                            Layout.fillWidth: true
                            text: "Toggle Wi-Fi through NetworkManager over Qt DBus, scan nearby access points, and review signal strength/security details. Bluetooth uses a small simulated backend with paired devices so the UI works on any machine."
                            font.pixelSize: 12
                            color: "#94a3b8"
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 18
                rowSpacing: 18

                Repeater {
                    model: [
                        { "icon": "📶", "title": "Wi-Fi scan", "body": "Scans NetworkManager AccessPoints and shows SSID, MAC, signal, frequency and security." },
                        { "icon": "🔌", "title": "Wi-Fi toggle", "body": "Reads and changes the NetworkManager WirelessEnabled property over D-Bus." },
                        { "icon": "🔵", "title": "Bluetooth devices", "body": "Lists paired devices, connects/disconnects them and mirrors the state on the Home cards." },
                        { "icon": "🧩", "title": "QML structure", "body": "Main.qml is the StackView shell; each screen composes smaller components in its folder." }
                    ]

                    delegate: Rectangle {
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 112
                        radius: 14
                        color: "#14ffffff"
                        border.color: "#33ffffff"
                        border.width: 1

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 4

                            Text {
                                text: modelData.icon + "  " + modelData.title
                                font.pixelSize: 14
                                font.bold: true
                                color: "#ffffff"
                            }

                            Text {
                                Layout.fillWidth: true
                                text: modelData.body
                                font.pixelSize: 12
                                color: "#94a3b8"
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }

            Text {
                Layout.fillWidth: true
                text: "Built with Qt Quick, Qt Quick Controls, Qt Quick Layouts and Qt DBus"
                font.pixelSize: 11
                color: "#64748b"
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
