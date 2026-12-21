// ============================================================================
// 12.QML_Code_Organization / 05.Theme_and_Style / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Theme and style system.
// Goal  : every color, spacing, radius and font size comes from Theme.qml
//         (a QML singleton). Components read semantic token names, so the whole
//         application can be restyled by editing one file.
//
// Run : build with CMake (see example/CMakeLists.txt), or from this folder:
//         qml Main.qml
//       (the local `qmldir` file registers `singleton Theme 1.0 Theme.qml`).
// ============================================================================

// QtQuick: Window, Rectangle, anchors.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Own directory import: resolves the Theme singleton from the local qmldir
// when previewing with `qml Main.qml`. In the CMake build the types are in the
// same QML module, so this import is harmless there as well.
import "."

Window {
    id: root

    width: 900
    height: 620
    minimumWidth: 640
    minimumHeight: 500
    visible: true
    title: qsTr("12.05 — Theme and Style System")
    color: Theme.bg

    // Small piece of local state so the buttons do something visible.
    property int actionCount: 0

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: Theme.spacingLarge
        spacing: Theme.spacingMedium

        // --------------------------------------------------------------------
        // Header using theme typography and colors
        // --------------------------------------------------------------------
        Label {
            Layout.fillWidth: true
            text: "Theme and Style — Theme.qml singleton"
            color: Theme.textPrimary
            font.pixelSize: Theme.fontLarge
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "No component below contains a raw color or spacing value. Edit Theme.qml once and every screen, card and button follows."
            color: Theme.textSecondary
            font.pixelSize: Theme.fontSmall
            wrapMode: Text.WordWrap
        }

        // --------------------------------------------------------------------
        // Color token swatches (each one reads Theme.<token>)
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingSmall

            Repeater {
                model: [
                    { name: "accent", color: Theme.accent },
                    { name: "success", color: Theme.success },
                    { name: "surface", color: Theme.surface },
                    { name: "surfaceRaised", color: Theme.surfaceRaised },
                    { name: "border", color: Theme.border }
                ]

                delegate: ColumnLayout {
                    id: swatch

                    required property var modelData

                    Layout.fillWidth: true
                    spacing: 4

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 42
                        radius: Theme.radiusSmall
                        color: swatch.modelData.color
                        border.color: Theme.border
                        border.width: 1
                    }

                    Label {
                        Layout.fillWidth: true
                        text: swatch.modelData.name
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSmall
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Two reusable themed components
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.spacingMedium

            // Card with buttons added as default-property children.
            ThemedCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "ThemedCard + ThemedButton"
                body: "The card, its border, padding, radius and typography all come from Theme. The buttons below use the primary and secondary variants of the same component."

                RowLayout {
                    spacing: Theme.spacingSmall

                    ThemedButton {
                        text: "Primary action"
                        onClicked: root.actionCount += 1
                    }

                    ThemedButton {
                        text: "Secondary"
                        primary: false
                        onClicked: root.actionCount = 0
                    }
                }
            }

            // A second card proving the same tokens style a different content.
            ThemedCard {
                Layout.fillWidth: true
                Layout.fillHeight: true
                title: "Live state"
                body: "state owned by Main.qml: actionCount = " + root.actionCount

                Label {
                    Layout.fillWidth: true
                    text: root.actionCount === 0
                          ? "Click the primary button to increment."
                          : "Primary button clicked " + root.actionCount + " time"
                            + (root.actionCount === 1 ? "" : "s") + "."
                    color: Theme.success
                    font.pixelSize: Theme.fontSmall
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
