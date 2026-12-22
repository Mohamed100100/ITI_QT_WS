// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / components/SeekBar.qml
// ----------------------------------------------------------------------------
// The progress row of the Audio Player screenshot: elapsed time, a Slider and
// the total duration. While the user drags, the elapsed label previews the
// handle position; releasing emits seekRequested(seconds) so the screen can
// move its single `position` state.
//
// Public API:
//   property real position : current playback position in seconds (input)
//   property real duration : total track duration in seconds (input)
//   signal seekRequested(real seconds)
//
// Layout: elapsed time · slider · total time in ONE row, like the screenshot's
// 00:00 ─────●───── 00:00 timeline.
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

    property real position: 0
    property real duration: 0

    signal seekRequested(real seconds)

    // "mm:ss" formatting, shared by both labels.
    function formatTime(seconds) {
        var total = Math.max(0, Math.floor(seconds))
        var minutes = Math.floor(total / 60)
        var secs = total % 60
        return (minutes < 10 ? "0" : "") + minutes + ":" + (secs < 10 ? "0" : "") + secs
    }

    spacing: Theme.spacingSmall

    // Elapsed time on the left (previews the handle while dragging).
    Label {
        Layout.preferredWidth: 40
        text: root.formatTime(slider.pressed ? slider.value : root.position)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignLeft
    }

    Slider {
        id: slider

        Layout.fillWidth: true
        enabled: root.duration > 0
        from: 0
        to: Math.max(1, root.duration)

        // Follow playback only while the user is not dragging. Binding on value
        // keeps the handle in sync after a drag or a keyboard move.
        Binding on value {
            when: !slider.pressed
            value: root.position
            restoreMode: Binding.RestoreNone
        }

        // Seek once, when the handle is released.
        onPressedChanged: {
            if (!pressed && root.duration > 0)
                root.seekRequested(value)
        }

        // Keyboard arrows move without pressing: seek immediately.
        onMoved: {
            if (!pressed && root.duration > 0)
                root.seekRequested(value)
        }
    }

    // Total duration on the right.
    Label {
        Layout.preferredWidth: 40
        text: root.formatTime(root.duration)
        color: Theme.textMuted
        font.pixelSize: Theme.fontSmall
        horizontalAlignment: Text.AlignRight
    }
}
