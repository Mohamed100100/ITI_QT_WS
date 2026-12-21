// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / HeavyPage.qml
// ----------------------------------------------------------------------------
// A page meant to represent a heavy view. Toggle "asynchronous" on the main
// window before loading it: Loader creates the item without blocking the UI,
// and status moves through Loader.Loading before becoming Loader.Ready.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: page

    anchors.fill: parent
    color: "transparent"

    // Simple life counter to show this page is alive while it stays loaded.
    property int secondsOpen: 0

    Component.onCompleted: console.log("[HeavyPage] created")
    Component.onDestruction: console.log("[HeavyPage] destroyed")

    // Runs only while this page exists; destroyed with the page.
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: page.secondsOpen += 1
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Label {
            text: "HeavyPage.qml"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "A stand-in for a large, expensive page. Tick 'asynchronous' in the toolbar before pressing Heavy to let the Loader instantiate this file in the background (Loader.status goes Loading → Ready)."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        Label {
            text: "Open for " + page.secondsOpen + " second(s)"
            color: "#7aa2f7"
            font.pixelSize: 18
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "This timer belongs to the page, so it stops when Loader swaps to another page and starts from zero when Heavy is loaded again."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
