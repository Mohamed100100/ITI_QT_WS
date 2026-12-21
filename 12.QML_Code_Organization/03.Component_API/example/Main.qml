// ============================================================================
// 12.QML_Code_Organization / 03.Component_API / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Component API — how a component exposes a small, documented surface
//         to the rest of the application.
//
// StatusCard.qml defines the API; this file is a CALLER. It only uses the
// documented API:
//   - sets public properties (title, value, detail, accent, badgeText)
//   - reads the readonly derived property (summary)
//   - listens to signals (onToggled)
//   - calls a public method (reset())
//
// Run : build with CMake (see example/CMakeLists.txt), or `qml Main.qml`.
// ============================================================================

// QtQuick: Window, Item, anchors.
import QtQuick

// QtQuick.Controls: Label, Button.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    width: 860
    height: 560
    minimumWidth: 600
    minimumHeight: 460
    visible: true
    title: qsTr("12.03 — Component API")
    color: "#12141c"

    // ------------------------------------------------------------------------
    // Screen-level state: the last signal received from a card.
    // ------------------------------------------------------------------------
    property string lastEvent: "No card clicked yet"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // Header
        Label {
            Layout.fillWidth: true
            text: "Component API — StatusCard.qml"
            color: "white"
            font.pixelSize: 22
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Click a card: it toggles `active`, emits `toggled(bool)`, and the screen reacts. Both cards receive all their data through properties — they have no hidden coupling to the screen."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // Two instances of the same component with different API values.
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 16

            // First card: every property set explicitly, badgeText via alias.
            StatusCard {
                id: wifiCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.maximumHeight: 230

                title: "Wi-Fi"
                value: "HomeWiFi_5G"
                detail: "Channel 36 · 5 GHz · strong signal"
                accent: "#5fd39a"
                badgeText: "WIFI"

                // Signal handler: parameter is the new `active` value.
                onToggled: function(active) {
                    root.lastEvent = "Wi-Fi toggled → " + (active ? "ON" : "OFF")
                }
            }

            // Second card: uses default `active` and `badgeText` initially,
            // and a different accent color.
            StatusCard {
                id: bluetoothCard

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.maximumHeight: 230

                title: "Bluetooth"
                value: "AirPods Pro"
                detail: "Battery 82% · connected"
                accent: "#7aa2f7"
                badgeText: "BT"

                onToggled: function(active) {
                    root.lastEvent = "Bluetooth toggled → " + (active ? "ON" : "OFF")
                }
            }
        }

        // Live readout of the readonly `summary` property of both cards.
        Label {
            Layout.fillWidth: true
            text: "Readonly summaries → Wi-Fi: " + wifiCard.summary
                  + "  |  Bluetooth: " + bluetoothCard.summary
            color: "#c0caf5"
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        // Bottom row: last signal + reset button calling the public method.
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                Layout.fillWidth: true
                text: root.lastEvent
                color: "#e79ac4"
                font.pixelSize: 13
                elide: Text.ElideRight
            }

            Button {
                text: "Call reset() on both cards"

                // A public function is called like any other method.
                onClicked: {
                    wifiCard.reset()
                    bluetoothCard.reset()
                    root.lastEvent = "reset() called on both cards"
                }
            }
        }
    }
}
