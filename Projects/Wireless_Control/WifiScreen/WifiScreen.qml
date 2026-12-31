import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: wifiRoot

    color: "#0f172a"

    property var wifiList: []
    property string scanNote: "Click “Scan WiFi Networks” to discover nearby networks"

    function refreshNetworks() {
        wifiList = wifiManager.scan()
        scanNote = wifiList.length === 0
                   ? "No networks returned. Make sure NetworkManager is running and Wi-Fi is enabled."
                   : "Select Scan again to refresh the list"
    }

    function activeCount() {
        var count = 0
        for (var i = 0; i < wifiList.length; ++i) {
            if (wifiList[i].active)
                count += 1
        }
        return count
    }

    // Populate the list as soon as the screen opens.
    Timer {
        interval: 350
        running: true
        repeat: false
        onTriggered: {
            if (wifiManager.wifiEnabled)
                scanButton.startScan()
            else
                wifiList = []
        }
    }

    Connections {
        target: wifiManager
        function onWifiEnabledChanged() {
            if (wifiManager.wifiEnabled) {
                scanButton.startScan()
            } else {
                wifiList = []
                scanNote = "Wi-Fi is off — turn it on to scan networks"
            }
        }
    }

    // ─────────────────────────────────────────────
    // HEADER + CONTENT
    // ─────────────────────────────────────────────
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Header {
            Layout.fillWidth: true
            Layout.preferredHeight: 100
            mainTitle: "Wi-Fi Networks"
            subTitle: "Manage your wireless connections"
            switchStatus: wifiManager.wifiEnabled

            onBackClicked: stackView.pop()

            onSwitchClicked: {
                var enabled = !wifiManager.wifiEnabled
                wifiManager.setWifiEnabled(enabled)
                if (!enabled) {
                    wifiList = []
                    scanNote = "Wi-Fi is off — turn it on to scan networks"
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 20
            spacing: 16

            // ─── Scan Button ───
            Scan_Button {
                id: scanButton
                Layout.preferredHeight: 48
                Layout.fillWidth: true
                enabled: wifiManager.wifiEnabled

                onScanClicked: wifiRoot.refreshNetworks()
            }

            // ─── Networks Count Badge ───
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 44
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
                            text: wifiRoot.wifiList.length
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            color: "#ffffff"
                        }
                    }

                    Text {
                        text: wifiRoot.wifiList.length + " network"
                              + (wifiRoot.wifiList.length !== 1 ? "s" : "") + " available"
                        font.pixelSize: 13
                        color: "#cbd5e1"
                        font.weight: Font.Medium
                        Layout.fillWidth: true
                    }

                    Text {
                        text: wifiRoot.activeCount() > 0 ? "✓ Connected" : "✗ Disconnected"
                        font.pixelSize: 12
                        color: wifiRoot.activeCount() > 0 ? "#10b981" : "#ef4444"
                        font.weight: Font.Bold
                    }
                }
            }

            // ─── Wi-Fi Networks List ───
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 12
                color: "#111a2e"
                border.color: "#22314d"
                border.width: 1

                ListView {
                    id: wifiListView
                    anchors.fill: parent
                    anchors.margins: 8
                    model: wifiRoot.wifiList
                    spacing: 10
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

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
                        required property var modelData
                        required property int index

                        width: ListView.view.width
                        height: 112
                        radius: 12
                        color: "#1e293b"
                        border.color: modelData.active ? "#10b981" : "#334155"
                        border.width: modelData.active ? 2 : 1

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: parent.color = "#243047"
                            onExited: parent.color = "#1e293b"
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 16

                            // Active indicator
                            Rectangle {
                                Layout.preferredWidth: 6
                                Layout.fillHeight: true
                                radius: 3
                                color: modelData.active ? "#10b981" : "transparent"

                                Behavior on color {
                                    ColorAnimation { duration: 200 }
                                }
                            }

                            // Wi-Fi icon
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

                            // Network info
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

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
                                        Layout.preferredWidth: 78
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

                                RowLayout {
                                    spacing: 12

                                    Text {
                                        text: "MAC: " + modelData.bssid
                                        font.pixelSize: 11
                                        color: "#94a3b8"
                                        font.family: "Courier"
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 74
                                        Layout.preferredHeight: 20
                                        radius: 4
                                        color: modelData.secure ? "#059669" : "#64748b"

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.secure ? "🔒 Secure" : "🔓 Open"
                                            font.pixelSize: 10
                                            color: "#ffffff"
                                            font.weight: Font.Bold
                                        }
                                    }
                                }

                                RowLayout {
                                    spacing: 20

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
                                                Layout.preferredWidth: 90
                                                Layout.preferredHeight: 6
                                                radius: 3
                                                color: "#334155"

                                                Rectangle {
                                                    height: parent.height
                                                    radius: 3
                                                    width: parent.width
                                                           * Math.max(0, Math.min(1, modelData.strength / 100))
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

                                    ColumnLayout {
                                        spacing: 4

                                        Text {
                                            text: "Frequency"
                                            font.pixelSize: 10
                                            color: "#64748b"
                                            font.weight: Font.Medium
                                        }

                                        Text {
                                            text: (modelData.frequency < 3000 ? "2.4GHz" : "5GHz")
                                                  + " • " + modelData.frequency + "MHz"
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
                    Item {
                        anchors.centerIn: parent
                        width: 360
                        height: 200
                        visible: wifiRoot.wifiList.length === 0

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "📡"
                                font.pixelSize: 56
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: wifiManager.wifiEnabled ? "No Networks Found" : "Wi-Fi is Off"
                                font.pixelSize: 18
                                font.weight: Font.Bold
                                color: "#f1f5f9"
                            }

                            Text {
                                Layout.fillWidth: true
                                text: wifiRoot.scanNote
                                font.pixelSize: 12
                                color: "#94a3b8"
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                            }

                            Button {
                                Layout.alignment: Qt.AlignHCenter
                                visible: wifiManager.wifiEnabled && !scanButton.isScanning
                                text: "Scan now"
                                onClicked: scanButton.startScan()
                            }
                        }
                    }
                }
            }
        }
    }
}
