// AppState.h — a C++ QObject registered as a QML singleton.
//
// QML_ELEMENT registers the type, and QML_SINGLETON tells the QML engine to
// create exactly ONE instance and expose it globally under the type name.
// QML never writes `AppState { }`; it simply accesses:
//
//     AppState.counter
//     AppState.increment()
//
// Every QML file in (or importing) the module sees the same instance and the
// same state — ideal for app-wide state such as a session, settings or theme.

#ifndef APPSTATE_H
#define APPSTATE_H

#include <QObject>
#include <QString>
#include <QtQml/qqml.h>

class AppState : public QObject
{
    Q_OBJECT

    // Instantiable type + singleton registration in the current QML module.
    QML_ELEMENT
    QML_SINGLETON

    // Shared counter value. READ/WRITE/NOTIFY works exactly like topic 03.
    Q_PROPERTY(int counter READ counter WRITE setCounter NOTIFY counterChanged FINAL)

    // A second shared property: the last action performed on the singleton.
    Q_PROPERTY(QString lastAction READ lastAction WRITE setLastAction NOTIFY lastActionChanged FINAL)

public:
    // QML_SINGLETON needs a default-constructible type (or a static create()
    // factory function). parent = nullptr matches the default constructor.
    explicit AppState(QObject *parent = nullptr);

    int counter() const;
    void setCounter(int value);

    QString lastAction() const;
    void setLastAction(const QString &action);

    // Q_INVOKABLE methods callable directly on the singleton type name:
    //     AppState.increment()
    Q_INVOKABLE void increment();
    Q_INVOKABLE void reset();

signals:
    void counterChanged(int value);
    void lastActionChanged(const QString &action);

private:
    int m_counter = 0;
    QString m_lastAction = QStringLiteral("Ready");
};

#endif // APPSTATE_H
