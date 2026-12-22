// TaskManager.cpp — implementation of the Task Manager C++ backend.

#include "TaskManager.h"

#include <QDebug>
#include <QVariantMap>

#include <algorithm>

TaskManager::TaskManager(QObject *parent)
    : QObject(parent)
{
    // A few starter tasks so the app opens with something to look at.
    m_tasks = {
        { QStringLiteral("Review signals and slots"), false },
        { QStringLiteral("Expose properties with Q_PROPERTY"), true },
        { QStringLiteral("Call Q_INVOKABLE methods from QML"), false },
    };
}

QVariantList TaskManager::tasks() const
{
    // Convert the internal Task vector to a QVariantList of maps that QML
    // understands. Each map becomes one delegate's modelData.
    QVariantList result;
    result.reserve(m_tasks.size());

    for (const Task &task : m_tasks) {
        QVariantMap map;
        map.insert(QStringLiteral("title"), task.title);
        map.insert(QStringLiteral("done"), task.done);
        result.append(map);
    }

    return result;
}

int TaskManager::totalTasks() const
{
    return m_tasks.size();
}

int TaskManager::completedTasks() const
{
    int completed = 0;
    for (const Task &task : m_tasks) {
        if (task.done)
            ++completed;
    }
    return completed;
}

int TaskManager::remainingTasks() const
{
    return totalTasks() - completedTasks();
}

void TaskManager::addTask(const QString &title)
{
    const QString trimmed = title.trimmed();
    if (trimmed.isEmpty()) {
        // Ignore whitespace-only input: the UI also disables the button, but
        // the backend must stay safe when called from anywhere else.
        qInfo() << "[TaskManager] addTask() ignored empty title";
        return;
    }

    m_tasks.append({ trimmed, false });
    qInfo() << "[TaskManager] addTask() →" << trimmed;

    // First notify bindings/properties, then report the semantic event.
    emit tasksChanged();
    emit taskAdded(trimmed);
}

void TaskManager::completeTask(int index)
{
    // QML delegates pass their `index` role here; always bounds-check input
    // coming from the UI.
    if (index < 0 || index >= m_tasks.size())
        return;

    Task &task = m_tasks[index];
    if (task.done)
        return;

    task.done = true;
    qInfo() << "[TaskManager] completeTask(" << index << ") →" << task.title;

    emit tasksChanged();
    emit taskCompleted(task.title);
}

void TaskManager::removeTask(int index)
{
    if (index < 0 || index >= m_tasks.size())
        return;

    const QString removed = m_tasks[index].title;
    m_tasks.removeAt(index);
    qInfo() << "[TaskManager] removeTask(" << index << ") →" << removed;

    emit tasksChanged();
}

void TaskManager::clearCompleted()
{
    const int before = m_tasks.size();
    m_tasks.erase(
        std::remove_if(m_tasks.begin(), m_tasks.end(),
                       [](const Task &task) { return task.done; }),
        m_tasks.end());

    if (m_tasks.size() != before) {
        qInfo() << "[TaskManager] clearCompleted() removed" << (before - m_tasks.size())
                << "task(s)";
        emit tasksChanged();
    }
}

void TaskManager::clearAll()
{
    if (m_tasks.isEmpty())
        return;

    m_tasks.clear();
    qInfo() << "[TaskManager] clearAll()";
    emit tasksChanged();
}
