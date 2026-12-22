// Sender.h — a minimal C++ QObject that declares one custom signal.
//
// In Qt, a class can notify other objects that something happened by
// declaring a signal under the `signals:` label and emitting it with
// `emit signalName(args...)`. Signals have no return value and are generated
// by the moc (Meta-Object Compiler) from the Q_OBJECT macro below.

#ifndef SENDER_H
#define SENDER_H

#include <QObject>

class Sender : public QObject
{
    Q_OBJECT

public:
    // Standard QObject constructor; parent = nullptr means no QObject owner.
    explicit Sender(QObject *parent = nullptr);

public slots:
    // Public slot: callable from C++ AND from QML when the object is exposed
    // to QML. Calling it emits valueSent() below.
    // (For a method that only needs to be callable from QML, Q_INVOKABLE is
    // the lighter, more explicit choice — see topic 02.)
    void sendValue(int value);

signals:
    // Declared signal. QML can listen with `onValueSent:` or `Connections`,
    // and C++ connects to it with QObject::connect(...).
    void valueSent(int value);
};

#endif // SENDER_H
