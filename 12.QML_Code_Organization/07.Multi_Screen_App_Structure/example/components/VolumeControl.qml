// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/VolumeControl.qml
// ----------------------------------------------------------------------------
// The volume row of the media-player screenshot: label, Slider and the live
// percentage ("60%" initially, matching the screenshot).
//
// Public API:
//   property int initialPercent       : starting volume (0–100)
//   readonly property int percent     : current value, derived from the Slider
//   signal volumeChanged(int percent) : emitted while the user drags
// ============================================================================

// QtQuick: Item.
import QtQuick

// QtQuick.Controls: Label, Slider.
import QtQuick.Controls

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme tokens.
import ".."

RowLayout {
    id: root

    property int initialPercent: 60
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
        value: root.initialPercent

        onMoved: root.volumeChanged(root.percent)
    }

    Label {
        Layout.preferredWidth: 44
        text: root.percent + "%"
        color: Theme.textPrimary
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignRight
    }
}
