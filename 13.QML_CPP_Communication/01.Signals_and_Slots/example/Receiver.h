// Receiver.h — a minimal C++ QObject whose slot receives Sender's signal.

#ifndef RECEIVER_H
#define RECEIVER_H

#include <QObject>

class Receiver : public QObject
{
    Q_OBJECT

public:
    explicit Receiver(QObject *parent = nullptr);

public slots:
    // Slot: a normal C++ function declared so Qt's meta-object system knows
    // it can be connected to signals. QObject::connect in main.cpp wires
    // Sender::valueSent to this function.
    void receiveValue(int value);

signals:
    // Secondary signal emitted after the slot runs, so the QML UI can show
    // what the C++ side received (this is also a C++ → QML notification).
    void received(int value);
};

#endif // RECEIVER_H
