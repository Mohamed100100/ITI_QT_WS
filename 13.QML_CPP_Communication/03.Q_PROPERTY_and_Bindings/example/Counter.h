// Counter.h — a C++ QObject whose properties are visible and reactive in QML.
//
// The Q_PROPERTY macro registers a property in Qt's meta-object system:
//
//   Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)
//                    │    │         │              │
//                    │    │         │              └─ signal emitted when it changes
//                    │    │         └─ setter called by QML writes (counter.value = 10)
//                    │    └─ getter called by QML reads (counter.value)
//                    └─ property name and C++ type
//
// Why NOTIFY matters: QML tracks which bindings read `counter.value`. When
// setValue() emits valueChanged(), every binding that read the property is
// re-evaluated automatically. Without NOTIFY, QML shows stale values.

#ifndef COUNTER_H
#define COUNTER_H

#include <QObject>

class Counter : public QObject
{
    Q_OBJECT

    // Read/write property. FINAL prevents derived classes from overriding it
    // (a small performance/clarity win recommended by Qt 6).
    Q_PROPERTY(int value READ value WRITE setValue NOTIFY valueChanged FINAL)

    // A second read/write property: how much each increment() adds.
    Q_PROPERTY(int step READ step WRITE setStep NOTIFY stepChanged FINAL)

    // A read-only computed property: no WRITE, no setter. QML gets the value
    // through doubled() and refreshes when valueChanged() is emitted.
    Q_PROPERTY(int doubled READ doubled NOTIFY valueChanged FINAL)

public:
    explicit Counter(QObject *parent = nullptr);

    // Getters (the READ functions) — called when QML reads the property.
    int value() const;
    int step() const;
    int doubled() const;

    // Setters (the WRITE functions) — called when QML assigns to the property.
    // They compare old vs new value, update storage, then emit the NOTIFY
    // signal. Guarding against equal values avoids needless UI updates.
    void setValue(int value);
    void setStep(int step);

    // Callable from QML buttons: counter.increment() / counter.reset().
    Q_INVOKABLE void increment();
    Q_INVOKABLE void decrement();
    Q_INVOKABLE void reset();

signals:
    // NOTIFY signals for the properties above.
    void valueChanged(int value);
    void stepChanged(int step);

private:
    int m_value = 0;
    int m_step = 1;
};

#endif // COUNTER_H
