// ============================================================================
// 12.QML_Code_Organization / 03.Component_API / example / StatusCard.qml
// ----------------------------------------------------------------------------
// The COMPONENT file: a reusable card with a deliberately small, documented
// public API and a private implementation.
//
// How a component file is read by someone else:
//
//   1. id: root            → the root id, used only inside this file.
//   2. "Public API" block  → properties, signals and functions the caller can
//                             use. Treat everything here as a contract.
//   3. "Private" block     → internal ids, layout, colors. The caller must not
//                             depend on them (they may change or disappear).
//
// The public API demonstrated here:
//   properties : title, value, detail, accent, active
//   alias      : badgeText       (lets the caller set a nested Label's text)
//   readonly   : summary         (computed from other properties)
//   signal     : toggled(bool active)
//   function   : reset()         (restores the default state)
// ============================================================================

// QtQuick: Rectangle, item anchoring.
import QtQuick

// QtQuick.Controls: Label (text), ToolTip not needed.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Root item of the component.
Rectangle {
    id: root

    // ------------------------------------------------------------------------
    // PUBLIC API — properties the caller may set (all have sensible defaults)
    // ------------------------------------------------------------------------

    // Main heading of the card.
    property string title: "Status"

    // Main value displayed in the card.
    property string value: "—"

    // Secondary explanatory line under the value.
    property string detail: "No detail provided"

    // Accent color used for the dot and the active border.
    property color accent: "#7aa2f7"

    // Whether the card is currently "active" (toggled by clicking it).
    property bool active: false

    // Public alias: lets the caller change the badge text without exposing the
    // internal Label. The alias name is part of the API; `badge` is private.
    property alias badgeText: badge.text

    // Readonly, derived property: recomputed automatically whenever `value`
    // or `active` changes. Callers can read it but cannot assign to it.
    readonly property string summary: active ? value + " · online"
                                            : value + " · offline"

    // Signal with a typed parameter: emitted when the user clicks the card.
    signal toggled(bool active)

    // Public method: restores the default state of the card.
    function reset() {
        root.active = false
        root.badgeText = "IDLE"
    }

    // ------------------------------------------------------------------------
    // PRIVATE IMPLEMENTATION — only this file should rely on the ids below
    // ------------------------------------------------------------------------

    radius: 14
    color: "#1c1f2b"
    border.color: root.active ? root.accent : "#2f3547"
    border.width: root.active ? 2 : 1
    implicitHeight: layout.implicitHeight + 36

    // Clicking anywhere on the card toggles `active` and reports the change.
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            root.active = !root.active
            root.toggled(root.active)
        }
    }

    // Content column. Clicks are handled by the MouseArea above, so labels do
    // not need their own input handling.
    ColumnLayout {
        id: layout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.margins: 18
        spacing: 8

        // Top row: accent dot + title + badge
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                id: accentDot
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: 5
                color: root.accent
            }

            Label {
                Layout.fillWidth: true
                text: root.title
                color: "white"
                font.pixelSize: 15
                font.bold: true
                elide: Text.ElideRight
            }

            // Small badge whose text is exposed through the `badgeText` alias.
            Rectangle {
                Layout.preferredWidth: badge.implicitWidth + 16
                Layout.preferredHeight: 22
                radius: 11
                color: root.active ? root.accent : "#2a3042"

                Label {
                    id: badge
                    anchors.centerIn: parent
                    text: "IDLE"
                    color: root.active ? "#12141c" : "#9aa5ce"
                    font.pixelSize: 10
                    font.bold: true
                }
            }
        }

        // The big value
        Label {
            Layout.fillWidth: true
            text: root.value
            color: "white"
            font.pixelSize: 26
            font.bold: true
            elide: Text.ElideRight
        }

        // Derived readonly summary: includes extra state (online/offline).
        Label {
            Layout.fillWidth: true
            text: root.summary
            color: root.accent
            font.pixelSize: 13
            font.bold: true
            elide: Text.ElideRight
        }

        // Detail line
        Label {
            Layout.fillWidth: true
            text: root.detail
            color: "#7c86a8"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }
}
