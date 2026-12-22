// Backend.cpp — implementation of the C++ object exposed to QML.

#include "Backend.h"

#include <QDebug>

Backend::Backend(QObject *parent)
    : QObject(parent)
{
}

QString Backend::greet(const QString &name) const
{
    // QString arrives from QML's `string` conversion and is returned back to
    // QML as a JavaScript string. qInfo() proves the C++ side really ran.
    const QString result = QStringLiteral("Hello, %1! Called from C++ via Q_INVOKABLE.")
                               .arg(name.trimmed().isEmpty() ? QStringLiteral("stranger")
                                                             : name.trimmed());
    qInfo() << "[Backend] greet() →" << result;
    return result;
}

int Backend::add(int a, int b) const
{
    qInfo() << "[Backend] add(" << a << "," << b << ")";
    return a + b;
}

void Backend::notify(const QString &message)
{
    // Emitting a signal calls every connected slot/handler. QML's Connections
    // element handles this signal; the C++ side does not need to know about
    // the UI.
    qInfo() << "[Backend] notify() →" << message;
    emit messageLogged(message);
}

void Backend::sayHello()
{
    // A public slot called directly from QML. It reuses notify() so the QML
    // status label shows that the slot actually ran too.
    qInfo() << "[Backend] sayHello() slot called";
    notify(QStringLiteral("sayHello() public slot was called from QML"));
}
