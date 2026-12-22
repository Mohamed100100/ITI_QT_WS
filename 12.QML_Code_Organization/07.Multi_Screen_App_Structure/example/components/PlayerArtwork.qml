// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/PlayerArtwork.qml
// ----------------------------------------------------------------------------
// The album-art / waveform block of the Audio Player HomeScreen.
//
// In the reference media-player screenshot this is the big audio icon next to
// the track metadata. The example has no image assets, so it draws a vinyl-like
// disc, a music note and a small waveform from rectangles.
//
// Public API:
//   property bool playing : tints the artwork and waveform with the accent
//   property string glyph : center symbol (default "♪")
// ============================================================================

// Bound behavior: the Repeater delegate below reads the outer `root.playing`.
pragma ComponentBehavior: Bound

// QtQuick: Rectangle, Row, Repeater.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// Parent directory: Theme tokens.
import ".."

Rectangle {
    id: root

    property bool playing: false
    property string glyph: "♪"

    implicitWidth: 180
    implicitHeight: 180
    radius: Theme.radiusLarge
    color: Theme.artworkBg
    border.width: root.playing ? 2 : 1
    border.color: root.playing ? Theme.accent : Theme.border

    // Inner disc.
    Rectangle {
        anchors.centerIn: parent
        width: parent.width * 0.68
        height: width
        radius: width / 2
        color: Theme.surfaceRaised
        border.width: 1
        border.color: Theme.border

        Label {
            anchors.centerIn: parent
            text: root.glyph
            color: root.playing ? Theme.accent : Theme.textSecondary
            font.pixelSize: parent.height * 0.36
            font.bold: true
        }
    }

    // Small waveform strip near the bottom edge.
    Row {
        id: waveRow
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.spacingMedium
        height: 30
        spacing: 4

        Repeater {
            // Fixed bar heights (in px) so the component stays asset-free.
            model: [10, 20, 30, 16, 26, 12, 22, 12, 18, 8]

            delegate: Rectangle {
                required property int modelData

                width: 4
                height: modelData
                radius: 2
                y: waveRow.height - height
                color: root.playing ? Theme.accent : Theme.textMuted
            }
        }
    }
}
