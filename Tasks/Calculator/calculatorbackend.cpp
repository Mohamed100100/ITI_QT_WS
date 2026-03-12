#include "calculatorbackend.hpp"
#include <QJSEngine>
#include "iostream"

CalculatorBackend::CalculatorBackend(QObject *parent)
    : QObject(parent)
{
}

QString CalculatorBackend::processExpression(QString expr)
{
    // this class provides a JavaScript engine that can evaluate JavaScript code
    // also it can be used to evaluate mathematical expressions using JavaScript syntax
    QJSEngine engine;
    // evaluate the expression using the JavaScript engine and get the result as a QJSValue
    QJSValue result = engine.evaluate(expr);

    // print the expression and the result to the console for debugging purposes
    std::cout << expr.toStdString() << std::endl;
    std::cout << result.toString().toStdString() << std::endl;

    // return the result as a QString to be used in QML
    return result.toString();
}
