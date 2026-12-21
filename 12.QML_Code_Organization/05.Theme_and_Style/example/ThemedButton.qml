// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / ThemedButton.qml
// ----------------------------------------------------------------------------
// A reusable button styled ONLY with Theme tokens.
//
// Public API:
//   property bool primary : true  → accent button; false → quiet surface button
//   (text, enabled, clicked, ... come from the Qt Quick Controls Button root)
// ============================================================================

// QtQuick: Rectangle (background shape).
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

Button {
    id: root

    // False makes a quieter "secondary" button using surface/border tokens.
    property bool primary: true

    implicitHeight: 44
    leftPadding: Theme.spacingMedium
    rightPadding: Theme.spacingMedium

    // Custom label using theme typography and colors.
    contentItem: Label {
        text: root.text
        color: root.primary ? Theme.textPrimary : Theme.textSecondary
        font.pixelSize: Theme.fontMedium
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Custom background: rounded shape, colors from Theme.
    background: Rectangle {
        radius: Theme.radiusSmall
        color: root.primary
               ? (root.down ? Theme.accentPressed
                            : root.hovered ? Theme.accentHover : Theme.accent)
               : (root.down ? Theme.surfaceRaised
                            : root.hovered ? Theme.surfaceRaised : Theme.surface)
        border.color: root.primary ? Theme.accentHover : Theme.border
        border.width: 1
    }
}
