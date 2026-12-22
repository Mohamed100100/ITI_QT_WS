// Counter.cpp — implementation of the Q_PROPERTY-backed Counter.

#include "Counter.h"

#include <QDebug>

Counter::Counter(QObject *parent)
    : QObject(parent)
{
}

int Counter::value() const
{
    return m_value;
}

int Counter::step() const
{
    return m_step;
}

int Counter::doubled() const
{
    // Computed on demand; no separate storage to keep in sync.
    return m_value * 2;
}

void Counter::setValue(int value)
{
    // Guard: emit only on a real change. This avoids infinite loops and
    // unnecessary binding re-evaluations.
    if (m_value == value)
        return;

    m_value = value;
    qInfo() << "[Counter] value →" << m_value;

    // NOTIFY: QML re-evaluates every binding that read `counter.value`
    // (and every binding that read `counter.doubled`, since it uses the same
    // NOTIFY signal).
    emit valueChanged(m_value);
}

void Counter::setStep(int step)
{
    // Keep step positive so buttons never silently invert direction.
    if (step < 1)
        step = 1;

    if (m_step == step)
        return;

    m_step = step;
    qInfo() << "[Counter] step →" << m_step;
    emit stepChanged(m_step);
}

void Counter::increment()
{
    // Reuse setValue() so storage, guard and NOTIFY stay in one place.
    setValue(m_value + m_step);
}

void Counter::decrement()
{
    setValue(m_value - m_step);
}

void Counter::reset()
{
    setValue(0);
    setStep(1);
}
