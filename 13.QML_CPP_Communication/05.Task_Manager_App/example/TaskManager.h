// TaskManager.h — the C++ backend of the Task Manager app.
//
// This single class combines the whole chapter:
//   • QML_ELEMENT         → QML creates `TaskManager { id: manager }`
//   • Q_PROPERTY + NOTIFY → totalTasks, completedTasks, tasks update the UI
//   • Q_INVOKABLE         → addTask(), completeTask(), removeTask(), clear...()
//   • signals             → taskAdded(), taskCompleted() report events to QML
//
// The task list itself is exposed as QVariantList (a list of QVariantMap,
// each with "title" and "done"). QML can use it directly as a ListView model.

#ifndef TASKMANAGER_H
#define TASKMANAGER_H

#include <QObject>
#include <QString>
#include <QVariantList>
#include <QVector>
#include <QtQml/qqml.h>

class TaskManager : public QObject
{
    Q_OBJECT

    // Instantiable QML type: `TaskManager { id: manager }` inside Main.qml.
    QML_ELEMENT

    // The list of tasks as an array of { "title": string, "done": bool }.
    // NOTIFY tasksChanged tells QML to rebuild the ListView model and any
    // binding that reads the list.
    Q_PROPERTY(QVariantList tasks READ tasks NOTIFY tasksChanged FINAL)

    // Summary properties for the cards and progress bar. They are read-only
    // (no WRITE) and change whenever tasksChanged is emitted.
    Q_PROPERTY(int totalTasks READ totalTasks NOTIFY tasksChanged FINAL)
    Q_PROPERTY(int completedTasks READ completedTasks NOTIFY tasksChanged FINAL)
    Q_PROPERTY(int remainingTasks READ remainingTasks NOTIFY tasksChanged FINAL)

public:
    explicit TaskManager(QObject *parent = nullptr);

    // READ functions for the properties above.
    QVariantList tasks() const;
    int totalTasks() const;
    int completedTasks() const;
    int remainingTasks() const;

    // Q_INVOKABLE actions callable directly from QML buttons/text fields.
    Q_INVOKABLE void addTask(const QString &title);
    Q_INVOKABLE void completeTask(int index);
    Q_INVOKABLE void removeTask(int index);
    Q_INVOKABLE void clearCompleted();
    Q_INVOKABLE void clearAll();

signals:
    // Property NOTIFY signal: emitted after any change to the task list.
    void tasksChanged();

    // Event signals: emitted after a successful action, useful for status
    // messages and other side effects in QML.
    void taskAdded(const QString &title);
    void taskCompleted(const QString &title);

private:
    // Private storage. QML never sees this struct directly — it reads the
    // QVariantList returned by tasks().
    struct Task {
        QString title;
        bool done = false;
    };

    QVector<Task> m_tasks;
};

#endif // TASKMANAGER_H
