// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition
// example / CounterScreen.qml
// ----------------------------------------------------------------------------
// The SCREEN that composes two child components and owns the state they share.
//
// Pattern (one-way data flow):
//
//        ┌─────────────────────────────┐
//        │ CounterScreen               │
//        │   property int count        │  ← single source of truth
//        └───────┬─────────────▲───────┘
//        props   │             │ signals
//        down    ▼             │ up
//        ┌───────────────┐  ┌───────────────┐
//        │ CounterDisplay│  │CounterControls│
//        │ (read-only)   │  │ (stateless)   │
//        └───────────────┘  └───────────────┘
//
// CounterDisplay cannot change the count; it only shows it.
// CounterControls cannot store the count; it only asks the screen to change it.
// ============================================================================

// QtQuick: Rectangle.
import QtQuick

// QtQuick.Layouts: RowLayout, Layout.* properties.
import QtQuick.Layouts

Rectangle {
    id: screen

    radius: 16
    color: "#171a24"
    border.color: "#2f3547"
    border.width: 1

    // ------------------------------------------------------------------------
    // THE single source of truth for this screen
    // ------------------------------------------------------------------------
    property int count: 0

    // ------------------------------------------------------------------------
    // Layout: display on the left, controls on the right
    // ------------------------------------------------------------------------
    RowLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 24

        // DATA DOWN: `count` is passed as a property. CounterDisplay never
        // modifies it — the binding stays one-way.
        CounterDisplay {
            Layout.fillWidth: true
            Layout.fillHeight: true
            count: screen.count
        }

        // EVENTS UP: CounterControls has no state; it reports what the user did.
        CounterControls {
            Layout.preferredWidth: 240
            Layout.fillHeight: true

            // Props down: the controls only know whether an action is allowed,
            // not what the current count is.
            canDecrement: screen.count > 0
            canReset: screen.count !== 0

            // Signals up: the screen is the only place that mutates `count`.
            onIncrement: screen.count += 1
            onDecrement: screen.count -= 1
            onReset: screen.count = 0
        }
    }
}
