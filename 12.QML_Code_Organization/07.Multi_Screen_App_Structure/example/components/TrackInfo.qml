// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/TrackInfo.qml
// ----------------------------------------------------------------------------
// The track-metadata block of the Audio Player HomeScreen: title, artist/author
// and a small meta line (type / format / filename).
//
// Matches the screenshot's metadata column next to the audio icon: it starts
// with "Unknown Title" until a track is loaded.
//
// Public API:
//   property string title    : main track title
//   property string subtitle : artist / author line
//   property string meta     : optional third line; hidden when empty
// ============================================================================

// QtQuick: Item.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

ColumnLayout {
    id: root

    property string title: "Unknown Title"
    property string subtitle: "Unknown Artist"
    property string meta: "Unknown Type"

    spacing: 2

    Label {
        Layout.fillWidth: true
        text: root.title
        color: Theme.textPrimary
        font.pixelSize: Theme.fontTitle
        font.bold: true
        elide: Text.ElideRight
    }

    Label {
        Layout.fillWidth: true
        text: root.subtitle
        color: Theme.textSecondary
        font.pixelSize: Theme.fontMedium
        elide: Text.ElideRight
    }

    Label {
        Layout.fillWidth: true
        visible: root.meta.length > 0
        text: root.meta
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        elide: Text.ElideRight
    }
}
