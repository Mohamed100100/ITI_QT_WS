// ============================================================================
// 13.QML_CPP_Communication / 05.Task_Manager_App / example / Main.qml
// ----------------------------------------------------------------------------
// Topic : End-to-end Task Manager — a complete C++ ↔ QML mini application.
// Goal  : combine every technique from chapter 13 in one small app:
//           • QML_ELEMENT      → `TaskManager { id: manager }`
//           • Q_PROPERTY       → totalTasks, completedTasks, remainingTasks, tasks
//           • Q_INVOKABLE      → addTask(), completeTask(), removeTask(), clear...
//           • C++ signals      → taskAdded(), taskCompleted() and tasksChanged()
//           • QML binding      → cards + ProgressBar update automatically
//           • ListView model   → manager.tasks (QVariantList)
// Run   : built with CMake. The C++ backend is compiled into the executable.
// ============================================================================

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// QML module that registers the C++ TaskManager QML_ELEMENT type.
import TaskManagerExample

Window {
    id: root
    width: 1060
    height: 860
    minimumWidth: 820
    minimumHeight: 700
    visible: true
    title: qsTr("Task Manager — C++ backend, QML frontend")
    color: "#12141c"

    // Last event reported by a C++ signal (shown in the status line).
    property string lastEvent: "Backend ready — 3 starter tasks loaded."

    // Shared submit action for the Add button and the TextField's Enter key.
    // Validation happens both here (UI feedback / disabled button) and in
    // C++ (TaskManager::addTask trims and rejects empty titles).
    function submitTask() {
        if (titleField.text.trim().length === 0)
            return
        manager.addTask(titleField.text)
        titleField.clear()
    }

    // Convenience binding for the progress bar value (0..1).
    readonly property real progress: manager.totalTasks === 0
                                     ? 0
                                     : manager.completedTasks / manager.totalTasks

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 16

        // --------------------------------------------------------------------
        // Header
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 6
                Layout.preferredHeight: 52
                radius: 3
                color: "#7aa2f7"
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Label {
                    text: "Task Manager"
                    color: "#ffffff"
                    font.pixelSize: 26
                    font.bold: true
                }

                Label {
                    Layout.fillWidth: true
                    text: "A C++ TaskManager QObject drives a QML screen: properties update the cards, invokable methods change state, signals report what happened."
                    color: "#9aa5ce"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Label {
                text: "C++ backend · QML UI"
                color: "#7aa2f7"
                font.pixelSize: 13
                font.bold: true
            }
        }

        // The C++ backend instance — QML_ELEMENT lets QML create it directly.
        // Every binding below reads properties or calls methods on this object.
        TaskManager {
            id: manager
        }

        // --------------------------------------------------------------------
        // Summary cards + progress bar
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 150
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    // Three read-only Q_PROPERTY values from C++.
                    Repeater {
                        model: [
                            { "label": "Total tasks", "value": manager.totalTasks, "color": "#7aa2f7" },
                            { "label": "Completed", "value": manager.completedTasks, "color": "#5fd39a" },
                            { "label": "Remaining", "value": manager.remainingTasks, "color": "#e0af68" }
                        ]

                        Rectangle {
                            id: summaryCard
                            required property var modelData

                            Layout.fillWidth: true
                            Layout.preferredHeight: 72
                            radius: 12
                            color: "#1c1f2b"
                            border.color: "#2f3547"
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 10

                                Rectangle {
                                    Layout.preferredWidth: 8
                                    Layout.preferredHeight: 32
                                    radius: 4
                                    color: summaryCard.modelData.color
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Label {
                                        text: summaryCard.modelData.label
                                        color: "#7c86a8"
                                        font.pixelSize: 11
                                    }

                                    Label {
                                        text: summaryCard.modelData.value
                                        color: "#ffffff"
                                        font.pixelSize: 24
                                        font.bold: true
                                    }
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    Label {
                        text: "Progress"
                        color: "#c0caf5"
                        font.pixelSize: 12
                    }

                    ProgressBar {
                        Layout.fillWidth: true
                        from: 0
                        to: 1
                        value: root.progress

                        background: Rectangle {
                            implicitHeight: 12
                            radius: 6
                            color: "#1c1f2b"
                            border.color: "#2f3547"
                            border.width: 1
                        }

                        contentItem: Item {
                            implicitHeight: 12

                            Rectangle {
                                width: parent.width * Math.max(0, Math.min(1, root.progress))
                                height: parent.height
                                radius: 6
                                color: "#7aa2f7"

                                Behavior on width {
                                    NumberAnimation { duration: 180 }
                                }
                            }
                        }
                    }

                    Label {
                        text: manager.completedTasks + " / " + manager.totalTasks
                        color: "#7c86a8"
                        font.pixelSize: 12
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Add-task row
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 84
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                TextField {
                    id: titleField
                    Layout.fillWidth: true
                    placeholderText: "What needs to be done?"
                    selectByMouse: true

                    // Enter submits the task, same as clicking Add.
                    onAccepted: root.submitTask()
                }

                Button {
                    id: addButton
                    text: "Add Task"
                    enabled: titleField.text.trim().length > 0
                    onClicked: {
                        // QML → C++ Q_INVOKABLE call (inside root.submitTask()).
                        // The backend emits tasksChanged() and taskAdded();
                        // bindings refresh and Connections shows the event.
                        root.submitTask()
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Task list — manager.tasks as the ListView model
        // --------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 220
            radius: 14
            color: "#171a24"
            border.color: "#2f3547"
            border.width: 1

            Label {
                anchors.centerIn: parent
                visible: manager.totalTasks === 0
                text: "No tasks yet — type one above and press Add Task."
                color: "#7c86a8"
                font.pixelSize: 13
            }

            ListView {
                id: taskList
                anchors.fill: parent
                anchors.margins: 14
                spacing: 10
                clip: true
                model: manager.tasks

                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                delegate: Rectangle {
                    id: taskRow
                    required property int index
                    required property var modelData

                    width: taskList.width
                    height: 62
                    radius: 12
                    color: taskRow.modelData.done ? "#1a2a24" : "#1c1f2b"
                    border.color: taskRow.modelData.done ? "#2f6b52" : "#2f3547"
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 10
                        spacing: 10

                        CheckBox {
                            checked: taskRow.modelData.done
                            enabled: !taskRow.modelData.done
                            onClicked: {
                                // QML delegate index + C++ Q_INVOKABLE method.
                                manager.completeTask(taskRow.index)
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Label {
                                Layout.fillWidth: true
                                text: taskRow.modelData.title
                                color: taskRow.modelData.done ? "#6f8f82" : "#ffffff"
                                font.pixelSize: 14
                                font.bold: !taskRow.modelData.done
                                font.strikeout: taskRow.modelData.done
                                elide: Text.ElideRight
                            }

                            Label {
                                text: taskRow.modelData.done ? "Completed" : "Open"
                                color: taskRow.modelData.done ? "#5fd39a" : "#9aa5ce"
                                font.pixelSize: 11
                            }
                        }

                        Button {
                            text: "Remove"
                            flat: true
                            onClicked: manager.removeTask(taskRow.index)
                        }
                    }
                }
            }
        }

        // --------------------------------------------------------------------
        // Bottom bar — bulk actions + last C++ signal
        // --------------------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Button {
                text: "Clear Completed"
                enabled: manager.completedTasks > 0
                onClicked: manager.clearCompleted()
            }

            Button {
                text: "Clear All"
                enabled: manager.totalTasks > 0
                onClicked: manager.clearAll()
            }

            Item { Layout.fillWidth: true }

            Label {
                Layout.fillWidth: true
                Layout.maximumWidth: 460
                text: root.lastEvent
                color: "#5fd39a"
                font.pixelSize: 12
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
            }
        }

        // Listen to the C++ event signals to show what the backend reported.
        // tasksChanged (the NOTIFY signal) already drives every binding above.
        Connections {
            target: manager

            function onTaskAdded(title) {
                root.lastEvent = "taskAdded(\"" + title + "\") — tasksChanged() refreshed the UI"
            }

            function onTaskCompleted(title) {
                root.lastEvent = "taskCompleted(\"" + title + "\") — progress updated"
            }
        }

        // Footer hint
        Label {
            Layout.fillWidth: true
            text: "QML_ELEMENT · Q_PROPERTY(READ, NOTIFY) · Q_INVOKABLE methods · C++ signals · QVariantList as ListView model"
            color: "#7c86a8"
            font.pixelSize: 11
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
