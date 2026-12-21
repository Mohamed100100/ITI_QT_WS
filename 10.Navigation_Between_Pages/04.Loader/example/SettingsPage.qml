// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / SettingsPage.qml
// ----------------------------------------------------------------------------
// A second page loaded by Loader. Its checkbox and slider are local state that
// is recreated from scratch every time Loader reloads the file.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: page

    anchors.fill: parent
    color: "transparent"

    // Local state — reset every time Loader creates the page again.
    property bool notifications: true

    Component.onCompleted: console.log("[SettingsPage] created")
    Component.onDestruction: console.log("[SettingsPage] destroyed")

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Label {
            text: "SettingsPage.qml"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Loaded with source: \"SettingsPage.qml\". This page is a sibling file of Main.qml inside the same QML module."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        CheckBox {
            text: "Enable notifications"
            checked: page.notifications
            onClicked: page.notifications = checked
            palette.windowText: "white"
            palette.text: "white"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                text: "Volume: " + Math.round(volumeSlider.value)
                color: "#c0caf5"
                font.pixelSize: 14
                Layout.preferredWidth: 120
            }

            Slider {
                id: volumeSlider
                Layout.fillWidth: true
                from: 0
                to: 100
                value: 35
                stepSize: 1
            }
        }

        Label {
            Layout.fillWidth: true
            text: "Change the checkbox or slider, then visit another page and come back: Loader recreated this file, so you see the defaults again."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
