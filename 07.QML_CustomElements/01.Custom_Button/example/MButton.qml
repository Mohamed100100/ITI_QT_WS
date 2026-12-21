// ============================================================================
// 07.QML_CustomElements / 01.Custom_Button / example / MButton.qml
// ----------------------------------------------------------------------------
// MButton — a reusable custom button component written in pure QML.
//
// A file named MButton.qml automatically declares a QML type called `MButton`.
// Any other QML file in the same QML module can create it with `MButton { ... }`.
//
// Public interface exposed to users of the component:
//   Properties:
//     btnText       → alias to the internal Text.text (read / write)
//     btnColor      → background colour of the button
//     btnTextColor  → colour of the label
//   Signal:
//     btnClicked()  → emitted when the internal MouseArea is clicked
//
// Everything else (the Rectangle, Text, MouseArea and their ids) is an
// implementation detail and stays private inside this component.
// ============================================================================

// import QtQuick gives us Item, Rectangle, Text and MouseArea.
import QtQuick

// Root element: an invisible Item that groups and sizes the visible children.
// The file name (MButton.qml) is the public type name used by other QML files.
Item {
    // Root id used inside this file to reach the public properties and signal.
    id: rootId

    // The root Item has no visual appearance of its own. Its implicit size is
    // taken from the inner Rectangle so layouts and anchors get a sensible
    // default size. If a user sets `width` / `height` on an MButton instance,
    // that explicit value wins and the Rectangle stretches to fill it because
    // of `anchors.fill: parent` below.
    implicitWidth: buttonId.implicitWidth
    implicitHeight: buttonId.implicitHeight

    // ------------------------------------------------------------------------
    // PUBLIC INTERFACE — everything a user of MButton may set or connect to.
    // ------------------------------------------------------------------------

    // Custom signal: emitted when the button is clicked. Users connect to it
    // with the handler `onBtnClicked: { ... }` on each MButton instance.
    signal btnClicked()

    // Property alias: re-exposes the internal label's `text` property under
    // the public name `btnText`. Reading or writing `btnText` on an instance
    // reads/writes `btnTxtId.text` directly — it is the same property, not a
    // copy, so changes are reflected in both directions automatically.
    property alias btnText: btnTxtId.text

    // Custom properties with default values. The user can override them on an
    // instance; bindings inside this file keep the visuals in sync whenever
    // they change.
    property color btnColor: "#ffd54f"       // normal background colour
    property color btnTextColor: "#1e1e2e"   // label colour

    // ------------------------------------------------------------------------
    // VISUAL IMPLEMENTATION — private children of the root Item.
    // ------------------------------------------------------------------------

    // The visible button surface.
    Rectangle {
        id: buttonId

        // Stretch to the root Item's size. When the root uses its implicit
        // size, that equals implicitWidth/implicitHeight below; when the user
        // sets width/height explicitly, the button follows those values.
        anchors.fill: parent

        // Size requested by the content: label size + padding on each side.
        // `implicitWidth`/`implicitHeight` on Text are computed from the text
        // and font; adding padding guarantees the label always fits.
        implicitWidth: btnTxtId.implicitWidth + 32
        implicitHeight: btnTxtId.implicitHeight + 20
        radius: 8

        // Binding: the colour reacts to mouse state automatically —
        // darker while pressed, slightly lighter while hovered, normal otherwise.
        color: mouseAreaId.pressed
               ? Qt.darker(rootId.btnColor, 1.2)
               : mouseAreaId.containsMouse
                 ? Qt.lighter(rootId.btnColor, 1.08)
                 : rootId.btnColor

        // Thin darker border so light buttons stay visible on light windows.
        border.width: 1
        border.color: Qt.darker(rootId.btnColor, 1.35)

        // Label centred inside the rectangle.
        Text {
            id: btnTxtId
            anchors.centerIn: parent
            text: "Button"                    // default label; change via btnText
            color: rootId.btnTextColor
            font.pixelSize: 16
        }

        // MouseArea makes the rectangle clickable. It is invisible and fills
        // the whole button so every pixel inside accepts clicks and hover.
        MouseArea {
            id: mouseAreaId
            anchors.fill: parent

            // Required for `containsMouse` (used in the colour binding above)
            // and for hover feedback.
            hoverEnabled: true

            // Show a pointing-hand cursor while the pointer is over the button.
            cursorShape: Qt.PointingHandCursor

            // On click emit the component's public signal. The file using
            // MButton decides what happens by writing `onBtnClicked: ...`.
            onClicked: rootId.btnClicked()
        }
    }
}
