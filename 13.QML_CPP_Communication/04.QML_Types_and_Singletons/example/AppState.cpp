// AppState.cpp — implementation of the QML_SINGLETON AppState type.

#include "AppState.h"

#include <QDebug>

AppState::AppState(QObject *parent)
    : QObject(parent)
{
}

int AppState::counter() const
{
    return m_counter;
}

void AppState::setCounter(int value)
{
    if (m_counter == value)
        return;

    m_counter = value;
    qInfo() << "[AppState] counter →" << m_counter;
    emit counterChanged(m_counter);
}

QString AppState::lastAction() const
{
    return m_lastAction;
}

void AppState::setLastAction(const QString &action)
{
    if (m_lastAction == action)
        return;

    m_lastAction = action;
    emit lastActionChanged(m_lastAction);
}

void AppState::increment()
{
    // setCounter emits counterChanged(), which refreshes every QML binding
    // that reads AppState.counter in any file of the application.
    setCounter(m_counter + 1);
    setLastAction(QStringLiteral("incremented to %1").arg(m_counter));
}

void AppState::reset()
{
    setCounter(0);
    setLastAction(QStringLiteral("reset to 0"));
}
