// main.cpp — C++ entry point for the Context Property & Q_INVOKABLE example
// (13.QML_CPP_Communication/02.Context_Property_and_Invokable/example).
//
// How a C++ object becomes reachable from QML:
//   1. Create the object (Backend backend).
//   2. Ask the engine for its root context: engine.rootContext().
//   3. Inject the object under a QML name: setContextProperty("backend", &backend).
//   4. Load the QML module; every QML file can now use `backend`.

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDebug>

#include "Backend.h"

int main(int argc, char *argv[])
{
    // The GUI application object owns the event loop and platform setup.
    QGuiApplication app(argc, argv);

    // The C++ backend object. Declared BEFORE the engine so it outlives the
    // QML engine when the application exits (stack objects are destroyed in
    // reverse declaration order: engine first, then backend). If the engine
    // were declared first, QML could still hold a dangling `backend` while
    // shutting down.
    Backend backend;

    // QQmlApplicationEngine loads QML and owns the QML object tree.
    QQmlApplicationEngine engine;

    // Expose the C++ object to QML.
    //
    // rootContext() returns the engine's root QQmlContext — the QML "global
    // scope" shared by every QML file loaded by this engine. setContextProperty
    // injects an object under a name, so Main.qml can call:
    //     backend.greet("Sara")
    //     backend.sayHello()
    // and listen with Connections { target: backend; ... }.
    //
    // Context properties are handy for quick prototypes, but they are strings
    // at runtime (no compile-time checking) and must be set before loading QML.
    // Topic 04 shows the modern, type-safe alternative (QML_ELEMENT).
    engine.rootContext()->setContextProperty("backend", &backend);

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Load "Main.qml" from the module URI declared in CMakeLists.txt.
    engine.loadFromModule("ContextPropertyInvokableExample", "Main");

    // Start the Qt event loop.
    return app.exec();
}
