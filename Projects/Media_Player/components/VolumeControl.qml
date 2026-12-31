// ============================================================================
// VolumeControl.qml — the volume row of the media-player screenshot.
//
// Public API:
//   property int valuePercent         : current volume (0–100), kept in sync
//   readonly property int percent     : current slider value
//   signal volumeChanged(int percent) : emitted while the user drags
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."

RowLayout {
    id: root

    property int valuePercent: 60
    readonly property int percent: Math.round(volumeSlider.value)

    signal volumeChanged(int percent)

    spacing: Theme.spacingSmall

    Label {
        text: "Vol"
        color: Theme.textSecondary
        font.pixelSize: Theme.fontSmall
    }

    Slider {
        id: volumeSlider

        Layout.fillWidth: true
        from: 0
        to: 100
        stepSize: 1

        Binding on value {
            when: !volumeSlider.pressed
            value: root.valuePercent
            restoreMode: Binding.RestoreNone
        }

        onMoved: root.volumeChanged(root.percent)
        onPressedChanged: {
            if (!pressed)
                root.volumeChanged(root.percent)
        }
    }

    Label {
        Layout.preferredWidth: 44
        text: root.percent + "%"
        color: Theme.textPrimary
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignRight
    }
}
