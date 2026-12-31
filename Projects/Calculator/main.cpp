#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include "calculatorbackend.hpp"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // Create an instance of the backend and expose it to QML
    //this will be passed to the qml as a context property named "backend"
    CalculatorBackend backend;

    // Expose the backend to QML with the name "backend"
    // This allows us to call backend.processExpression() from QML
    engine.rootContext()->setContextProperty("backend", &backend);

    // Load the main QML file
    engine.loadFromModule("Calculator", "Main");

    // Check if the QML file was loaded successfully
    // start the event loop
    return app.exec();
}
