// ============================================================================
// 05.QML_Basic_Elements / 09.Item / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Item as a container.
// Goal  : show that Item is invisible itself, positions its children in its
//         own coordinate system, can clip overflowing children, and exposes
//         its children list.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or run:
//           qml Main.qml
// ============================================================================

// Brings Window, Item, Rectangle, Text into scope.
import QtQuick

// Root OS window of the example.
Window {
    width: 640
    height: 480
    visible: true
    title: qsTr("05.09 — Item as a Container")

    // ------------------------------------------------------------------------
    // CONTAINER ITEM
    // Item has no color, border, or radius — it only provides geometry,
    // parenting, anchors, clipping and z-order for its children.
    // ------------------------------------------------------------------------
    Item {
        id: container
        anchors.centerIn: parent
        width: 400
        height: 250

        // clip: true cuts every child that extends beyond the Item's
        // 400 x 250 bounds. Try false to let the pink circle overflow.
        // Clipping is rectangular (Item has no rounded shape).
        clip: true

        // Background: a child Rectangle fills the container.
        // anchors.fill: parent = 400 x 250 (the Item's size).
        Rectangle {
            anchors.fill: parent
            color: "#1e1e2e"
            radius: 16
        }

        // --------------------------------------------------------------------
        // CHILDREN POSITIONED RELATIVE TO THE ITEM'S TOP-LEFT CORNER (0, 0).
        // They are not window coordinates; moving `container` moves them all.
        // --------------------------------------------------------------------
        Rectangle {
            x: 20
            y: 20
            width: 110
            height: 90
            radius: 8
            color: "#7aa2f7"
        }

        Rectangle {
            x: 150
            y: 20
            width: 110
            height: 90
            radius: 8
            color: "#9ece6a"
        }

        Rectangle {
            x: 20
            y: 130
            width: 110
            height: 90
            radius: 8
            color: "#e0af68"
        }

        // This circle extends past the Item's right/bottom edges
        // (x: 300 + width: 180 = 480 > 400), so clip: true cuts part of it.
        Rectangle {
            x: 300
            y: 100
            width: 180
            height: 180
            radius: width / 2
            color: "#f7768e"
        }

        // Text child inside the container, wrapped to 160 px.
        Text {
            x: 150
            y: 140
            width: 160
            wrapMode: Text.WordWrap
            color: "white"
            text: "Item is invisible itself — these children are positioned relative to it."
        }

        // Component.onCompleted: log how many visual children the Item has.
        // `children` lists background + 3 boxes + circle + text = 6.
        Component.onCompleted: console.log("container has", children.length, "children")
    }
}
