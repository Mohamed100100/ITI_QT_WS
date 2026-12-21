// ============================================================================
// 12.QML_Code_Organization / 02.Files_and_Naming
// example / components/PrimaryButton.qml
// ----------------------------------------------------------------------------
// Shared styled button used by both screens.
//
// The root is a Qt Quick Controls Button, so it already exposes the Button
// API (text, enabled, clicked, ...) — we only customize its look.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Controls: Button, Label.
import QtQuick.Controls

Button {
    id: root

    // Fixed comfortable height; width comes from the text (Button computes it).
    implicitHeight: 44

    // ------------------------------------------------------------------------
    // Custom content item: white centered text
    // ------------------------------------------------------------------------
    contentItem: Label {
        text: root.text
        color: "white"
        font.pixelSize: 14
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // ------------------------------------------------------------------------
    // Custom background: rounded blue rectangle with hover/pressed states
    // ------------------------------------------------------------------------
    background: Rectangle {
        radius: 10
        color: root.down ? "#1d4ed8" : root.hovered ? "#3b82f6" : "#2563eb"
        border.color: "#60a5fa"
        border.width: 1
    }
}
