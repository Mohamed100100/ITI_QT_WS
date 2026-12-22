// Counter.cpp — implementation of the QML_ELEMENT Counter type.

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

void Counter::setValue(int value)
{
    if (m_value == value)
        return;

    m_value = value;
    qInfo() << "[Counter] value →" << m_value;
    emit valueChanged(m_value);
}

void Counter::increment()
{
    setValue(m_value + 1);
}
