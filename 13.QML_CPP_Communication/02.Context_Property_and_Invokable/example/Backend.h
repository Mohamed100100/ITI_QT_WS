// Backend.h — a C++ QObject exposed to QML through a context property.
//
// Methods become callable from QML in two ways:
//   • Q_INVOKABLE — the explicit way to mark one method callable from QML.
//   • public slots  — slots are always callable from QML too.
// Signals declared under `signals:` can be observed from QML with Connections.

#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include <QString>

class Backend : public QObject
{
    Q_OBJECT

public:
    explicit Backend(QObject *parent = nullptr);

    // Q_INVOKABLE: this method is registered in Qt's meta-object system and
    // can be called directly from QML: backend.greet("Sara").
    // Arguments and return values cross the boundary as QML-compatible types
    // (QString ↔ string, int ↔ number, bool ↔ bool, ...).
    Q_INVOKABLE QString greet(const QString &name) const;

    // Another invokable, returning a number so QML can use the result in a
    // binding or assign it to a property: backend.add(2, 3).
    Q_INVOKABLE int add(int a, int b) const;

    // Q_INVOKABLE with void return: emits a C++ signal so every QML
    // Connections listening for `messageLogged` runs its handler.
    Q_INVOKABLE void notify(const QString &message);

public slots:
    // A public slot is callable from QML just like a Q_INVOKABLE method, and
    // it can also be connected to any Qt signal with QObject::connect().
    // This one demonstrates a slot that takes no arguments.
    void sayHello();

signals:
    // Signal emitted from C++ and observed in QML.
    // QML handler form: function onMessageLogged(message) { ... }
    void messageLogged(const QString &message);
};

#endif // BACKEND_H
