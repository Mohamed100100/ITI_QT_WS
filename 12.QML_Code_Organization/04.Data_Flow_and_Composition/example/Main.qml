// ============================================================================
// 12.QML_Code_Organization / 04.Data_Flow_and_Composition / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Data flow and composition.
// Goal  : show the one-way data flow pattern used in organized QML:
//
//        CounterScreen owns the state (`count`).
//          ├── CounterDisplay  ← receives `count` as a property (data goes DOWN)
//          └── CounterControls → emits increment/decrement/reset (events go UP)
//
//        CounterDisplay and CounterControls never reference each other. They
//        only talk to their parent screen. This makes the two components easy
//        to test, move or reuse independently.
// ============================================================================

// QtQuick: Window.
import QtQuick

// QtQuick.Controls: Label.
import QtQuick.Controls

// QtQuick.Layouts: ColumnLayout, Layout.* properties.
import QtQuick.Layouts

Window {
    id: root

    width: 760
    height: 520
    minimumWidth: 520
    minimumHeight: 440
    visible: true
    title: qsTr("12.04 — Data Flow and Composition")
    color: "#12141c"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        Label {
            Layout.fillWidth: true
            text: "Data flow — state lives in the screen"
            color: "white"
            font.pixelSize: 21
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "CounterScreen owns `count`. CounterDisplay receives it as a property; CounterControls only emits signals. No sibling reaches into another sibling's id."
            color: "#9aa5ce"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
        }

        // The screen fills the remaining space and is the only owner of state.
        CounterScreen {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
