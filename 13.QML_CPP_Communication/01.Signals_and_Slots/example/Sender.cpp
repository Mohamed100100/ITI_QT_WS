// Sender.cpp — implementation of the Sender QObject.

#include "Sender.h"

#include <QDebug>

// Pass the parent to QObject so the object can be owned by a parent QObject.
Sender::Sender(QObject *parent)
    : QObject(parent)
{
}

// Emit the signal. `emit` is just a marker for humans (it expands to nothing),
// but it makes the intent obvious: every connected slot/handler will now run.
void Sender::sendValue(int value)
{
    qInfo() << "[Sender] emitting valueSent(" << value << ")";
    emit valueSent(value);
}
