// main.cpp — C++ entry point for the Q_PROPERTY & Bindings example
// (13.QML_CPP_Communication/03.Q_PROPERTY_and_Bindings/example).
//
// This file injects the Counter into the QML root context as `counter`.
// QML can then:
//   • read  counter.value / counter.step / counter.doubled (READ + NOTIFY)
//   • write counter.value = 25                            (WRITE + NOTIFY)
//   • call  counter.increment() / reset()                 (Q_INVOKABLE)

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDebug>

#include "Counter.h"

int main(int argc, char *argv[])
{
    // The GUI application object owns the event loop and platform setup.
    QGuiApplication app(argc, argv);

    // Declared BEFORE the engine so it outlives the QML engine on shutdown.
    Counter counter;

    // QQmlApplicationEngine loads QML and owns the QML object tree.
    QQmlApplicationEngine engine;

    // Expose the Counter under the QML name "counter". Every QML file loaded
    // by this engine can read/write its properties and call its invokables.
    engine.rootContext()->setContextProperty("counter", &counter);

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Load "Main.qml" from the module URI declared in CMakeLists.txt.
    engine.loadFromModule("QPropertyBindingsExample", "Main");

    // Start the Qt event loop.
    return app.exec();
}
