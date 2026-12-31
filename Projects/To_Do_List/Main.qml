pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: window

    width: 560
    height: 720
    minimumWidth: 420
    minimumHeight: 560
    visible: true
    title: qsTr("To-Do List")
    color: "#0f172a"

    // ------------------------------------------------------------------------
    // State
    // ------------------------------------------------------------------------
    property string filterMode: "all"      // "all" | "active" | "done"
    property int totalCount: 0
    property int activeCount: 0
    property int completedCount: 0
    property int visibleCount: 0

    function refreshCounts() {
        var total = 0
        var active = 0
        var done = 0
        var shown = 0
        for (var i = 0; i < todoModel.count; ++i) {
            var item = todoModel.get(i)
            total += 1
            if (item.done)
                done += 1
            else
                active += 1
            if (matchesFilter(item.done))
                shown += 1
        }
        totalCount = total
        activeCount = active
        completedCount = done
        visibleCount = shown
    }

    function matchesFilter(isDone) {
        if (filterMode === "active")
            return !isDone
        if (filterMode === "done")
            return isDone
        return true
    }

    function setFilter(mode) {
        filterMode = mode
        refreshCounts()
    }

    function addTask() {
        var text = taskInput.text.trim()
        if (text.length === 0)
            return
        todoModel.append({ "taskText": text, "done": false })
        taskInput.text = ""
        refreshCounts()
        taskInput.forceActiveFocus()
    }

    function toggleTask(index) {
        var item = todoModel.get(index)
        todoModel.setProperty(index, "done", !item.done)
        refreshCounts()
    }

    function removeTask(index) {
        todoModel.remove(index)
        refreshCounts()
    }

    function clearCompleted() {
        for (var i = todoModel.count - 1; i >= 0; --i) {
            if (todoModel.get(i).done)
                todoModel.remove(i)
        }
        refreshCounts()
    }

    Component.onCompleted: {
        refreshCounts()
        taskInput.forceActiveFocus()
    }

    // ------------------------------------------------------------------------
    // Task model (a few starter items so the app is useful immediately)
    // ------------------------------------------------------------------------
    ListModel {
        id: todoModel

        ListElement { taskText: "Review Qt Quick property bindings"; done: false }
        ListElement { taskText: "Build a reusable QML component"; done: true }
        ListElement { taskText: "Practice XMLHttpRequest with a REST API"; done: false }
    }

    // ------------------------------------------------------------------------
    // UI
    // ------------------------------------------------------------------------
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#111827" }
            GradientStop { position: 0.6; color: "#1e293b" }
            GradientStop { position: 1.0; color: "#0f172a" }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 16

            // Header -----------------------------------------------------------
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Rectangle {
                    Layout.preferredWidth: 56
                    Layout.preferredHeight: 56
                    radius: 16
                    color: "#3b82f6"

                    Text {
                        anchors.centerIn: parent
                        text: "✓"
                        color: "#ffffff"
                        font.pixelSize: 28
                        font.bold: true
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Label {
                        Layout.fillWidth: true
                        text: "To-Do List"
                        color: "#ffffff"
                        font.pixelSize: 26
                        font.bold: true
                    }

                    Label {
                        Layout.fillWidth: true
                        text: "Simple task manager built with Qt Quick and ListModel"
                        color: "#94a3b8"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 96
                    Layout.preferredHeight: 36
                    radius: 18
                    color: "#1d4ed8"

                    Label {
                        anchors.centerIn: parent
                        text: window.activeCount + " active"
                        color: "#ffffff"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }

            // Add-task card ----------------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 68
                radius: 16
                color: "#1e293b"
                border.color: "#334155"
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    TextField {
                        id: taskInput
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        placeholderText: "What needs to be done?"
                        placeholderTextColor: "#64748b"
                        color: "#f8fafc"
                        font.pixelSize: 14
                        selectByMouse: true
                        background: Rectangle {
                            radius: 10
                            color: "#0f172a"
                            border.color: taskInput.activeFocus ? "#3b82f6" : "#334155"
                            border.width: 1
                        }
                        onAccepted: window.addTask()
                    }

                    Button {
                        Layout.preferredWidth: 86
                        Layout.fillHeight: true
                        text: "Add"
                        enabled: taskInput.text.trim().length > 0
                        onClicked: window.addTask()
                    }
                }
            }

            // Filters ----------------------------------------------------------
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        { "label": "All", "mode": "all" },
                        { "label": "Active", "mode": "active" },
                        { "label": "Done", "mode": "done" }
                    ]

                    delegate: Rectangle {
                        id: filterButton
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 38
                        radius: 10
                        color: window.filterMode === filterButton.modelData.mode ? "#3b82f6" : "#1e293b"
                        border.color: window.filterMode === filterButton.modelData.mode ? "#60a5fa" : "#334155"
                        border.width: 1

                        Behavior on color {
                            ColorAnimation { duration: 150 }
                        }

                        Label {
                            anchors.centerIn: parent
                            text: filterButton.modelData.label + " ("
                                  + (filterButton.modelData.mode === "all" ? window.totalCount
                                     : filterButton.modelData.mode === "active" ? window.activeCount
                                     : window.completedCount) + ")"
                            color: window.filterMode === filterButton.modelData.mode ? "#ffffff" : "#cbd5e1"
                            font.pixelSize: 13
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: window.setFilter(filterButton.modelData.mode)
                        }
                    }
                }
            }

            // Task list --------------------------------------------------------
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                color: "#111827"
                border.color: "#334155"
                border.width: 1

                ListView {
                    id: taskList
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    spacing: 0
                    model: todoModel
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Item {
                        id: taskRow
                        required property int index
                        required property string taskText
                        required property bool done

                        width: ListView.view.width
                        height: visible ? 66 : 0
                        visible: window.matchesFilter(done)

                        Rectangle {
                            anchors.fill: parent
                            anchors.topMargin: 4
                            anchors.bottomMargin: 4
                            radius: 12
                            color: rowHover.hovered ? "#1e293b" : "#172033"
                            border.color: taskRow.done ? "#10b98166" : "#334155"
                            border.width: 1

                            HoverHandler {
                                id: rowHover
                            }

                            Behavior on color {
                                ColorAnimation { duration: 120 }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                spacing: 8

                                CheckBox {
                                    checked: taskRow.done
                                    onClicked: window.toggleTask(taskRow.index)
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: taskRow.taskText
                                    color: taskRow.done ? "#64748b" : "#f8fafc"
                                    font.pixelSize: 14
                                    font.strikeout: taskRow.done
                                    elide: Text.ElideRight
                                }

                                ToolButton {
                                    id: deleteButton
                                    text: "✕"
                                    onClicked: window.removeTask(taskRow.index)

                                    contentItem: Text {
                                        text: deleteButton.text
                                        color: "#f87171"
                                        font.pixelSize: 16
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 8
                                        color: deleteButton.hovered ? "#ef444426" : "transparent"
                                    }
                                }
                            }

                        }
                    }
                }

                // Empty state
                ColumnLayout {
                    anchors.centerIn: parent
                    visible: window.visibleCount === 0
                    spacing: 8

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: window.totalCount === 0 ? "📝" : "🔎"
                        font.pixelSize: 40
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: window.totalCount === 0 ? "Your list is empty"
                                                      : "No tasks match this filter"
                        color: "#cbd5e1"
                        font.pixelSize: 16
                        font.bold: true
                    }

                    Label {
                        Layout.alignment: Qt.AlignHCenter
                        text: window.totalCount === 0
                              ? "Add a task above to get started."
                              : "Try another filter or add a new task."
                        color: "#64748b"
                        font.pixelSize: 12
                    }
                }
            }

            // Footer -----------------------------------------------------------
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Label {
                    Layout.fillWidth: true
                    text: window.totalCount + " total · " + window.completedCount + " done"
                    color: "#94a3b8"
                    font.pixelSize: 12
                }

                Button {
                    text: "Clear completed"
                    enabled: window.completedCount > 0
                    onClicked: window.clearCompleted()
                }
            }
        }
    }
}
