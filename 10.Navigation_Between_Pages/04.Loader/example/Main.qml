// ============================================================================
// 10.Navigation_Between_Pages / 04.Loader / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Navigation — Loader (lazy / swap-in-place pages).
// Goal  : show Loader as a lightweight single-page router:
//           • source: "HomePage.qml" loads a page and creates its item
//           • changing source destroys the old page and creates the new one
//           • setting source to "" (or active: false) unloads the page
//           • asynchronous: true loads without blocking the first frame
//           • status: Null / Loading / Ready / Error
//         Whereas StackLayout keeps pages alive, Loader trades state for
//         memory: pages are created on demand and freed when swapped out.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick: Window, Rectangle, Item.
import QtQuick

// QtQuick.Controls: Loader, Button, CheckBox, Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root OS window of the example.
Window {
    id: root

    width: 980
    height: 780
    visible: true
    minimumWidth: 860
    minimumHeight: 700
    title: qsTr("10.04 — Loader")

    color: "#12141c"

    // Short message describing the last action.
    property string status: "HomePage.qml is loaded from the start."

    // Human-readable names for Loader.status (an int enum).
    function loaderStatusName(s) {
        if (s === Loader.Null) return "Null (unloaded)"
        if (s === Loader.Loading) return "Loading…"
        if (s === Loader.Ready) return "Ready"
        if (s === Loader.Error) return "Error"
        return "Unknown"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // HEADER
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Loader — swap pages in place and free hidden ones"
            color: "white"
            font.pixelSize: 24
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "Loader creates a single item from a URL (source) or a Component (sourceComponent). Changing the source destroys the old page and instantiates the new one; setting source to an empty string unloads it completely."
            color: "#9aa5ce"
            font.pixelSize: 14
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // CARD — toolbar + Loader viewport
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 14
            color: "#1c1f2b"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                // Toolbar: one button per page, plus unload and async switch.
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        text: "Home"
                        onClicked: {
                            contentLoader.source = "HomePage.qml"
                            root.status = "Requested HomePage.qml"
                        }
                    }

                    Button {
                        text: "Settings"
                        onClicked: {
                            contentLoader.source = "SettingsPage.qml"
                            root.status = "Requested SettingsPage.qml"
                        }
                    }

                    Button {
                        text: "Heavy"
                        onClicked: {
                            contentLoader.source = "HeavyPage.qml"
                            root.status = "Requested HeavyPage.qml"
                        }
                    }

                    // Unload: source = "" sets status to Loader.Null and
                    // destroys the current item, freeing its memory.
                    Button {
                        text: "Unload"
                        enabled: contentLoader.status !== Loader.Null
                        onClicked: {
                            contentLoader.source = ""
                            root.status = "Unloaded — the page was destroyed."
                        }
                    }

                    Item { Layout.fillWidth: true }

                    // asyncCheck controls Loader.asynchronous on the fly.
                    CheckBox {
                        id: asyncCheck
                        text: "asynchronous"
                        checked: false
                    }
                }

                // Thin divider.
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#2f3547"
                }

                // ------------------------------------------------------------
                // VIEWPORT — the Loader fills this rectangle.
                // ------------------------------------------------------------
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    color: "#181b26"
                    border.color: "#2f3547"
                    border.width: 1

                    Loader {
                        id: contentLoader
                        anchors.fill: parent
                        anchors.margins: 8

                        // The initial page; Fun fact: the URL is relative to
                        // Main.qml and resolved inside the QML module.
                        source: "HomePage.qml"

                        // When true, the page is created asynchronously and
                        // Loader.status moves through Loader.Loading first.
                        asynchronous: asyncCheck.checked

                        // Log the lifecycle so you can watch it in the console.
                        onLoaded: console.log("[Loader] loaded:", source)
                        onStatusChanged: {
                            if (status === Loader.Error)
                                root.status = "Failed to load: " + source
                        }
                    }

                    // Shown only when nothing is loaded (status === Null).
                    Label {
                        anchors.centerIn: parent
                        visible: contentLoader.status === Loader.Null
                        text: "Nothing loaded.\nClick Home, Settings or Heavy above."
                        color: "#7c86a8"
                        font.pixelSize: 15
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                // ------------------------------------------------------------
                // LOADER READ-OUT
                // ------------------------------------------------------------
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Label {
                        text: "Loader.status = " + root.loaderStatusName(contentLoader.status)
                              + "  ·  item " + (contentLoader.item ? "alive" : "null")
                        color: "#7aa2f7"
                        font.pixelSize: 13
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Label {
                        text: "active: " + contentLoader.active
                        color: "#7c86a8"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // STATUS + TIP
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: root.status
            color: "#c0caf5"
            font.pixelSize: 13
            elide: Text.ElideRight
        }

        Label {
            Layout.fillWidth: true
            text: "Tip: press Tap me on HomePage, switch to Settings, then return to Home — the counter starts over, because Loader destroyed the old page."
            color: "#7c86a8"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }
    }
}
