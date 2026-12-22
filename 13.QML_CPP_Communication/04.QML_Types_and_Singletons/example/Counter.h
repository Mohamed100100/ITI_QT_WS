// Counter.h — a C++ QObject registered as an instantiable QML type.
//
// QML_ELEMENT tells Qt's build system (via qt_add_qml_module and the QML
// import scanner) to register this class as a type in the current QML module.
// After importing the module, QML can create instances just like any built-in:
//
//     import QmlTypesExample
//     Counter { id: first }
//     Counter { id: second }   // independent instance and state
//
// Compare with topic 02: there was one C++ object injected as a context
// property; here QML itself owns and creates Counter instances.

#ifndef COUNTER_H
#define COUNTER_H

#include <QObject>
#include <QtQml/qqml.h>

class Counter : public QObject
{
    Q_OBJECT

    // Registers Counter as an instantiable QML type in the module.
    QML_ELEMENT

    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)

public:
    explicit Counter(QObject *parent = nullptr);

    int value() const;
    void setValue(int value);

    // Callable from QML as counter.increment().
    Q_INVOKABLE void increment();

signals:
    void valueChanged(int value);

private:
    int m_value = 0;
};

#endif // COUNTER_H
