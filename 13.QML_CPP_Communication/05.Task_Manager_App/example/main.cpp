// main.cpp — C++ entry point for the Task Manager App example
// (13.QML_CPP_Communication/05.Task_Manager_App/example).
//
// Unlike topics 02 and 03, there is no setContextProperty() here. TaskManager
// is a QML_ELEMENT type, so QML creates its instance with:
//
//     import TaskManagerExample
//     TaskManager { id: manager }
//
// QQmlApplicationEngine owns that instance and destroys it with the QML tree.

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>

int main(int argc, char *argv[])
{
    // Optional: pick a Qt Quick Controls style. Must be called before the QML
    // engine loads any QML. "Basic" gives us full control over custom colors
    // in Main.qml (the styled controls stay out of the way).
    QQuickStyle::setStyle("Basic");

    // The GUI application object owns the event loop and platform setup.
    QGuiApplication app(argc, argv);

    // QQmlApplicationEngine loads QML and owns the QML object tree,
    // including the TaskManager instance created in Main.qml.
    QQmlApplicationEngine engine;

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Load "Main.qml" from the module URI declared in CMakeLists.txt.
    engine.loadFromModule("TaskManagerExample", "Main");

    // Start the Qt event loop.
    return app.exec();
}
