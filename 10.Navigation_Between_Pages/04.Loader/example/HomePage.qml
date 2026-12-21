// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / HomePage.qml
// ----------------------------------------------------------------------------
// A page loaded by Loader from a separate QML file. Loader anchors.fill's the
// page area and destroys this item as soon as the source changes.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Root item of the page: fills the Loader that created it.
Rectangle {
    id: page

    anchors.fill: parent
    color: "transparent"

    // Local state — intentionally lost when Loader swaps this page away.
    property int clicks: 0

    // Lifecycle logs: watch the terminal to see the page created and destroyed.
    Component.onCompleted: console.log("[HomePage] created")
    Component.onDestruction: console.log("[HomePage] destroyed")

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 14

        Label {
            text: "HomePage.qml"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "This page lives in its own QML file and was created by Loader from source: \"HomePage.qml\". The Loader owns it: changing the source destroys it (Component.onDestruction) and creates the next page."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                text: "Tap me (+1)"
                onClicked: page.clicks += 1
            }

            Label {
                text: "Local counter: " + page.clicks
                color: "#7aa2f7"
                font.pixelSize: 16
                font.bold: true
            }

            Item { Layout.fillWidth: true }
        }

        Label {
            Layout.fillWidth: true
            text: "Switch to Settings, then come back here: the counter is 0 again because Loader unloaded this page. Use StackLayout or StackView if state has to survive."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
