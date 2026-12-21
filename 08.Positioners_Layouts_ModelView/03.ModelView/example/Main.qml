// ============================================================================
// 08.Positioners_Layouts_ModelView / 03.ModelView / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : Model/View — ListView, GridView, TableView and Repeater.
// Goal  : show one ListModel feeding four data-driven views:
//           • ListView  — vertical, scrollable, virtualised rows
//           • GridView  — scrollable tiles, virtualised
//           • TableView — scrollable row/column view (one cell per row here)
//           • Repeater  — creates every delegate immediately, no scrolling
//         Each view has its own delegate, and all update automatically when
//         the model gains or loses items.
// Run   : build the example/ folder with CMake (see example/CMakeLists.txt), or:
//           qml Main.qml
// ============================================================================

// QtQuick provides Window, Rectangle, Text, Row, Column, Grid, Flow,
// ListView, GridView, TableView, Repeater, ListModel, ListElement, MouseArea.
import QtQuick

// Root OS window of the example.
Window {
    width: 1280
    height: 840
    visible: true
    minimumWidth: 960
    minimumHeight: 780
    title: qsTr("08.03 — Model/View")

    // Dark background.
    Rectangle {
        anchors.fill: parent
        color: "#12141c"
    }

    // ========================================================================
    // THE MODEL — one source of truth for all four views.
    // ListModel stores a list of ListElement objects. Each property in a
    // ListElement (name, phone, color) becomes a role that delegates can read.
    // ========================================================================
    ListModel {
        id: contacts

        ListElement { name: "Alice Johnson";  phone: "555-0101"; color: "#e05d44" }
        ListElement { name: "Bob Brown";      phone: "555-0102"; color: "#4f8cff" }
        ListElement { name: "Charlie Davis";  phone: "555-0103"; color: "#37b26c" }
        ListElement { name: "Diana Evans";    phone: "555-0104"; color: "#bb9af7" }
        ListElement { name: "Eve Wilson";     phone: "555-0105"; color: "#e0af68" }
        ListElement { name: "Frank Miller";   phone: "555-0106"; color: "#2ac3de" }
        ListElement { name: "Grace Lee";      phone: "555-0107"; color: "#f7768e" }
        ListElement { name: "Henry Taylor";   phone: "555-0108"; color: "#9ece6a" }
    }

    // Outer Column stacks the header and the 2x2 grid of demo cards.
    Column {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 14

        // --------------------------------------------------------------------
        // HEADER — title, explanation, and two actions that mutate the model.
        // --------------------------------------------------------------------
        Column {
            id: header
            width: parent.width
            spacing: 8

            Text {
                text: "Model → View → Delegate"
                color: "white"
                font.pixelSize: 24
                font.bold: true
            }

            Text {
                width: parent.width
                text: "One ListModel feeds four views. ListView, GridView and TableView recycle delegates and scroll; Repeater creates every delegate immediately. Each view has its own delegate, and all update when the model changes."
                color: "#9aa5ce"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }

            // Toolbar. Plain Rectangles + MouseArea are used as lightweight
            // buttons so the example stays inside QtQuick (no Controls import).
            Row {
                spacing: 10

                // Add a new item to the end of the model.
                Rectangle {
                    width: 140
                    height: 34
                    radius: 8
                    color: "#2e7d32"

                    Text {
                        anchors.centerIn: parent
                        text: "Add item"
                        color: "white"
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            // append() adds one object; every view bound to
                            // `contacts` refreshes automatically.
                            contacts.append({
                                name: "Person " + (contacts.count + 1),
                                phone: "555-01" + (10 + contacts.count),
                                color: ["#e05d44", "#4f8cff", "#37b26c",
                                        "#bb9af7", "#e0af68", "#2ac3de"][contacts.count % 6]
                            })
                        }
                    }
                }

                // Remove the last item (no-op when the model is empty).
                Rectangle {
                    width: 140
                    height: 34
                    radius: 8
                    color: "#b03a48"

                    Text {
                        anchors.centerIn: parent
                        text: "Remove last"
                        color: "white"
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (contacts.count > 0)
                                contacts.remove(contacts.count - 1)
                        }
                    }
                }

                // Binding: count changes when append/remove is called.
                Text {
                    height: 34
                    verticalAlignment: Text.AlignVCenter
                    text: "Items: " + contacts.count
                    color: "#c0caf5"
                    font.pixelSize: 13
                }
            }
        }

        // --------------------------------------------------------------------
        // 2x2 CARD GRID
        // The cards use fixed height 290; their width is half of the grid width
        // so the demo still fits when the window is resized.
        // --------------------------------------------------------------------
        Grid {
            width: parent.width
            columns: 2
            spacing: 16

            // ================================================================
            // 1. LISTVIEW — vertical, virtualised, scrollable
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "ListView — vertical rows"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                ListView {
                    id: listView
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    clip: true
                    spacing: 6

                    model: contacts

                    // One delegate is created per visible item; roles are
                    // available as model.name / model.phone / model.color.
                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 48
                        radius: 8
                        color: listView.currentIndex === index ? "#313a52" : "#252a3a"

                        Row {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 8

                            Rectangle {
                                width: 30
                                height: 30
                                radius: 15
                                anchors.verticalCenter: parent.verticalCenter
                                color: model.color

                                Text {
                                    anchors.centerIn: parent
                                    text: model.name.charAt(0)
                                    color: "white"
                                    font.bold: true
                                }
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 1

                                Text {
                                    text: model.name
                                    color: "white"
                                    font.pixelSize: 13
                                    font.bold: true
                                }

                                Text {
                                    text: model.phone
                                    color: "#9aa5ce"
                                    font.pixelSize: 11
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                listView.currentIndex = index
                                console.log("ListView selected:", model.name)
                            }
                        }
                    }
                }
            }

            // ================================================================
            // 2. GRIDVIEW — same model, tile layout
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "GridView — tiles"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                GridView {
                    id: gridView
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    clip: true
                    cellWidth: 110
                    cellHeight: 100
                    flow: GridView.FlowLeftToRight

                    model: contacts

                    delegate: Item {
                        width: 100
                        height: 90

                        Rectangle {
                            width: 92
                            height: 82
                            anchors.centerIn: parent
                            radius: 10
                            color: model.color
                            border.color: gridView.currentIndex === index ? "white" : "transparent"
                            border.width: 2

                            Column {
                                anchors.centerIn: parent
                                spacing: 3

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: model.name.charAt(0)
                                    color: "white"
                                    font.pixelSize: 20
                                    font.bold: true
                                }

                                Text {
                                    width: 78
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: model.name
                                    color: "white"
                                    font.pixelSize: 11
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    gridView.currentIndex = index
                                    console.log("GridView selected:", model.name)
                                }
                            }
                        }
                    }
                }
            }

            // ================================================================
            // 3. TABLEVIEW — row/column view.
            // With a plain ListModel the TableView sees one column, so each
            // row cell draws the row's fields in a horizontal Row. For real
            // multi-column data, use a model that exposes columns
            // (QAbstractTableModel / Qt Labs TableModel).
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "TableView — virtualised rows"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                TableView {
                    id: tableView
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    clip: true
                    model: contacts

                    // TableView asks these functions for the size of every
                    // row/column. One ListModel column → one full-width column.
                    rowHeightProvider: function(row) { return 44 }
                    columnWidthProvider: function(column) { return tableView.width }

                    delegate: Rectangle {
                        implicitWidth: 500
                        implicitHeight: 44
                        color: row % 2 === 0 ? "#202433" : "#252a3a"

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            spacing: 10

                            Rectangle {
                                width: 26
                                height: 26
                                radius: 13
                                anchors.verticalCenter: parent.verticalCenter
                                color: model.color

                                Text {
                                    anchors.centerIn: parent
                                    text: model.name.charAt(0)
                                    color: "white"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }

                            Text {
                                width: 180
                                anchors.verticalCenter: parent.verticalCenter
                                text: model.name
                                color: "white"
                                font.pixelSize: 13
                                elide: Text.ElideRight
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: model.phone
                                color: "#9aa5ce"
                                font.pixelSize: 12
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: console.log("TableView selected:", model.name)
                        }
                    }
                }
            }

            // ================================================================
            // 4. REPEATER — not a view: creates all delegates immediately.
            // Good for small, fixed collections; no recycling, no scrolling.
            // ================================================================
            Rectangle {
                width: (parent.width - 16) / 2
                height: 290
                radius: 14
                color: "#1c1f2b"
                border.color: "#2f3547"
                border.width: 1

                Text {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.margins: 14
                    text: "Repeater — all delegates created"
                    color: "white"
                    font.pixelSize: 17
                    font.bold: true
                }

                // Flow arranges the repeated chips; Repeater itself is not a
                // visual element and does not position anything.
                Flow {
                    anchors.fill: parent
                    anchors.margins: 14
                    anchors.topMargin: 42
                    spacing: 8

                    Repeater {
                        model: contacts

                        delegate: Rectangle {
                            width: 130
                            height: 48
                            radius: 8
                            color: model.color

                            Column {
                                anchors.centerIn: parent
                                spacing: 1

                                Text {
                                    width: 112
                                    text: model.name
                                    color: "white"
                                    font.pixelSize: 12
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    text: model.phone
                                    color: "white"
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
