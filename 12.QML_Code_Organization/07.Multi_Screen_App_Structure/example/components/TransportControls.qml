// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/TransportControls.qml
// ----------------------------------------------------------------------------
// The playback buttons from the media-player screenshot:
//   Open / Previous / Play-Pause / Stop / Next
//
// It is a stateless control component: it receives booleans (hasTrack, playing)
// and emits signals for what the user wants. HomeScreen owns the real state.
//
// Public API:
//   property bool hasTrack : enables Previous / Play / Stop / Next
//   property bool playing  : switches the middle button between Play and Pause
//   signals: openRequested(), radioRequested(), previousRequested(),
//            playPauseRequested(), stopRequested(), nextRequested()
// ============================================================================

// QtQuick: base QML types.
import QtQuick

// QtQuick.Controls: Button, RoundButton.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

ColumnLayout {
    id: root

    property bool hasTrack: false
    property bool playing: false

    signal openRequested()
    signal radioRequested()
    signal previousRequested()
    signal playPauseRequested()
    signal stopRequested()
    signal nextRequested()

    spacing: Theme.spacingSmall

    // Source buttons (the blue folder/radio buttons in the screenshot).
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.spacingSmall

        Button {
            text: "Open…"
            highlighted: true
            onClicked: root.openRequested()
        }

        Button {
            text: "Radio"
            highlighted: true
            onClicked: root.radioRequested()
        }
    }

    // Circular transport buttons: Previous · Play/Pause · Stop · Next.
    RowLayout {
        Layout.alignment: Qt.AlignHCenter
        spacing: Theme.spacingMedium

        RoundButton {
            implicitWidth: 46
            implicitHeight: 46
            text: "◀◀"
            enabled: root.hasTrack
            onClicked: root.previousRequested()
        }

        RoundButton {
            implicitWidth: 54
            implicitHeight: 54
            text: root.playing ? "II" : "▶"
            highlighted: true
            enabled: root.hasTrack
            onClicked: root.playPauseRequested()
        }

        RoundButton {
            implicitWidth: 46
            implicitHeight: 46
            text: "■"
            enabled: root.hasTrack
            onClicked: root.stopRequested()
        }

        RoundButton {
            implicitWidth: 46
            implicitHeight: 46
            text: "▶▶"
            enabled: root.hasTrack
            onClicked: root.nextRequested()
        }
    }
}
