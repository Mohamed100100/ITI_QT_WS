import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    visible: true
    color: "#0f172a"  // Dark professional background

    // ─────────────────────────────────────────────
    // HEADER
    // ─────────────────────────────────────────────

    Header{
        height: 100
        mainTitle: "Wi-Fi Networks"
        subTitle: "Manage your wireless connections"

        switchStatus: wifiManager.wifiEnabled
        onBackClicked: {
            stackView.pop()
        }

        onSwitchClicked: {
            if(!wifiManager.wifiEnabled){
                scanButton.isScanning = true
            }
            wifiManager.setWifiEnabled(!wifiManager.wifiEnabled)

        }
    }


    // ─────────────────────────────────────────────
    // MAIN CONTENT
    // ─────────────────────────────────────────────

    property var wifiList: []
    property bool isScanning: false

    ColumnLayout {
        anchors.fill: parent
        anchors.topMargin: 120
        anchors.margins: 20
        spacing: 20


        // ─── Scan Button ───

        Scan_Button {
            id: scanButton
            Layout.preferredHeight: 40
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignCenter

            onScanClicked: {
                wifiManager.scan()
            }
        }

        // ─── Networks Count Badge ───
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 40
            radius: 8
            color: "#1e293b"
            border.color: "#334155"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                Rectangle {
                    width: 24
                    height: 24
                    radius: 12
                    color: "#06b6d4"

                    Text {
                        anchors.centerIn: parent
                        text: wifiList.length
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        color: "#ffffff"
                    }
                }

                Text {
                    text: wifiList.length + " network" + (wifiList.length !== 1 ? "s" : "") + " available"
                    font.pixelSize: 13
                    color: "#cbd5e1"
                    font.weight: Font.Medium
                    Layout.fillWidth: true
                }

                Text {
                    text: wifiList.filter(w => w.active).length > 0 ? "✓ Connected" : "✗ Disconnected"
                    font.pixelSize: 12
                    color: wifiList.filter(w => w.active).length > 0 ? "#10b981" : "#ef4444"
                    font.weight: Font.Bold
                }
            }
        }

        // ─── WiFi Networks List ───
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true

            model: wifiList
            spacing: 12
            clip: true

            // Scrollbar
            ScrollBar.vertical: ScrollBar {
                active: true
                policy: ScrollBar.AsNeeded

                background: Rectangle {
                    color: "#1e293b"
                    radius: 6
                }

                contentItem: Rectangle {
                    radius: 6
                    color: "#334155"

                    Behavior on color {
                        ColorAnimation { duration: 200 }
                    }
                }
            }

            delegate: Rectangle {
                width: ListView.view.width
                height: 120
                radius: 12

                color: "#1e293b"
                border.color: modelData.active ? "#10b981" : "#334155"
                border.width: modelData.active ? 2 : 1

                // Hover effect
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onEntered: {
                        parent.color = "#243047"
                        parent.border.color = "#475569"
                    }

                    onExited: {
                        parent.color = modelData.active ? "#1e293b" : "#1e293b"
                        parent.border.color = modelData.active ? "#10b981" : "#334155"
                    }
                }

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 16

                    // ─── Active Indicator ───
                    Rectangle {
                        Layout.preferredWidth: 6
                        Layout.fillHeight: true
                        radius: 3

                        color: modelData.active ? "#10b981" : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: 200 }
                        }
                    }

                    // ─── WiFi Icon ───
                    Rectangle {
                        Layout.preferredWidth: 50
                        Layout.preferredHeight: 50
                        radius: 8

                        color: modelData.secure ? "#1a6d6620" : "#3b82f620"
                        border.color: modelData.secure ? "#10b981" : "#3b82f6"
                        border.width: 1

                        Text {
                            anchors.centerIn: parent
                            text: "📶"
                            font.pixelSize: 24
                        }
                    }

                    // ─── Network Info ───
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        // Name
                        RowLayout {
                            spacing: 8

                            Text {
                                text: modelData.ssid || "(Hidden)"
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                color: "#f1f5f9"
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                visible: modelData.active
                                Layout.preferredWidth: 70
                                Layout.preferredHeight: 24
                                radius: 4
                                color: "#10b98120"
                                border.color: "#10b981"
                                border.width: 1

                                Text {
                                    anchors.centerIn: parent
                                    text: "Connected"
                                    font.pixelSize: 11
                                    color: "#10b981"
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        // MAC + Security
                        RowLayout {
                            spacing: 12

                            Text {
                                text: "MAC: " + modelData.bssid
                                font.pixelSize: 11
                                color: "#94a3b8"
                                font.family: "Courier"
                            }

                            Rectangle {
                                Layout.preferredWidth: 60
                                Layout.preferredHeight: 20
                                radius: 4
                                color: modelData.secure ? "#059669" : "#94a3b8"

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.secure ? "🔒 Secure" : "🔓 Open"
                                    font.pixelSize: 10
                                    color: "#ffffff"
                                    font.weight: Font.Bold
                                }
                            }
                        }

                        // Signal & Frequency
                        RowLayout {
                            spacing: 20

                            // Signal Strength
                            ColumnLayout {
                                spacing: 4

                                Text {
                                    text: "Signal"
                                    font.pixelSize: 10
                                    color: "#64748b"
                                    font.weight: Font.Medium
                                }

                                RowLayout {
                                    spacing: 6

                                    Rectangle {
                                        Layout.preferredWidth: 80
                                        Layout.preferredHeight: 6
                                        radius: 3
                                        color: "#334155"

                                        Rectangle {
                                            height: parent.height
                                            radius: 3
                                            width: parent.width * (modelData.strength / 100)

                                            color: {
                                                if (modelData.strength >= 75) return "#10b981"
                                                if (modelData.strength >= 50) return "#f59e0b"
                                                return "#ef4444"
                                            }

                                            Behavior on width {
                                                NumberAnimation { duration: 400 }
                                            }
                                        }
                                    }

                                    Text {
                                        text: modelData.strength + "%"
                                        font.pixelSize: 11
                                        color: "#cbd5e1"
                                        font.weight: Font.Bold
                                    }
                                }
                            }

                            // Frequency
                            ColumnLayout {
                                spacing: 4

                                Text {
                                    text: "Frequency"
                                    font.pixelSize: 10
                                    color: "#64748b"
                                    font.weight: Font.Medium
                                }

                                Text {
                                    text: (modelData.frequency < 3000 ? "2.4GHz" : "5GHz") + " • " + modelData.frequency + "MHz"
                                    font.pixelSize: 11
                                    color: "#cbd5e1"
                                    font.family: "Courier"
                                }
                            }

                            Item { Layout.fillWidth: true }
                        }
                    }
                }
            }

            // Empty state
            Rectangle {
                anchors.centerIn: parent
                width: 300
                height: 200
                color: "transparent"
                visible: wifiList.length === 0

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 12
                    anchors.margins: 20

                    Text {
                        text: "📡"
                        font.pixelSize: 60
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "No Networks Found"
                        font.pixelSize: 18
                        font.weight: Font.Bold
                        color: "#f1f5f9"
                        Layout.alignment: Qt.AlignHCenter
                    }

                    Text {
                        text: "Click 'Scan WiFi Networks' to discover available networks"
                        font.pixelSize: 12
                        color: "#94a3b8"
                        Layout.alignment: Qt.AlignHCenter
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }
}
