// Receiver.cpp — implementation of the Receiver QObject.

#include "Receiver.h"

#include <QDebug>

Receiver::Receiver(QObject *parent)
    : QObject(parent)
{
}

// Called automatically when Sender::valueSent(int) fires, because main.cpp
// connected the two with QObject::connect(). The slot then emits its own
// `received` signal for the QML side.
void Receiver::receiveValue(int value)
{
    qInfo() << "[Receiver] slot receiveValue(" << value << ") called";
    emit received(value);
}
