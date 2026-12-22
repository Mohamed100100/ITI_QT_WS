// ============================================================================
// 13.QML_CPP_Communication / 04.QML_Types_and_Singletons / example / SingletonReader.qml
// ----------------------------------------------------------------------------
// A second QML component that reads the C++ singleton AppState.
// It never receives AppState through properties — QML_SINGLETON makes the same
// engine-owned instance reachable by type name in every QML file.
// ============================================================================

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import QmlTypesExample

Rectangle {
    id: root
    radius: 12
    color: "#1c1f2b"
    border.color: "#2f3547"
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 6

        Label {
            text: "SingletonReader.qml"
            color: "#7c86a8"
            font.pixelSize: 11
        }

        Label {
            text: "AppState.counter = " + AppState.counter
            color: "#7aa2f7"
            font.pixelSize: 20
            font.bold: true
        }

        Label {
            Layout.fillWidth: true
            text: "A separate QML file reading the same C++ singleton. It needs no property wiring — the binding refreshes when AppState increments."
            color: "#c0caf5"
            font.pixelSize: 11
            wrapMode: Text.WordWrap
        }

        Item { Layout.fillHeight: true }
    }
}
