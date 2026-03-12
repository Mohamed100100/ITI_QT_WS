#ifndef CALCULATORBACKEND_H
#define CALCULATORBACKEND_H

#include <QObject>

// This class serves as the backend for the calculator application.
// It inherits from QObject, which allows it to use Qt's signal and slot mechanism and be exposed to QML.
// The class contains a constructor and a method to process mathematical expressions.
class CalculatorBackend : public QObject
{
    // the Q_OBJECT macro is necessary for any class that defines signals, slots, or properties and enables the meta-object features of Qt
    Q_OBJECT

public:
    // constructor for the CalculatorBackend class, it takes an optional parent QObject pointer and initializes the base class with it
    explicit CalculatorBackend(QObject *parent = nullptr);

    // this method takes a QString representing a mathematical expression, evaluates it using a JavaScript engine, and returns the result as a QString
    Q_INVOKABLE QString processExpression(QString expr);
};

#endif
