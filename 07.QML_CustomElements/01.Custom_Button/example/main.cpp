// main.cpp — C++ entry point for the Custom Button example (01.Custom_Button/example).
//
// This file only starts the application and hands control to the QML engine.
// The visible window, the custom MButton component, and all behaviour live in
// Main.qml and MButton.qml.

// QGuiApplication: the event loop and platform integration for a GUI app
// (windows, input events, fonts, screen information, ...).
#include <QGuiApplication>

// QQmlApplicationEngine: loads QML modules/files and owns the QML object tree.
#include <QQmlApplicationEngine>

// QObject / QCoreApplication: used for connecting the failure signal below.
#include <QObject>

int main(int argc, char *argv[])
{
    // Create the GUI application object. There must be exactly one of these,
    // and it must exist before any QML object / window is created.
    QGuiApplication app(argc, argv);

    // Create the QML engine. It loads Main.qml from the "CustomButtonExample"
    // QML module that CMake generates with qt_add_qml_module().
    QQmlApplicationEngine engine;

    // Safety net: if the root QML object cannot be created (syntax error,
    // missing file, missing module, ...), exit the event loop with -1.
    // QueuedConnection is used because the failure is reported from within
    // the load call, after the event loop has started processing events.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Load "Main.qml" from the "CustomButtonExample" module. The first string
    // is the module URI (must match URI in CMakeLists.txt); the second is the
    // QML file name without the .qml extension. MButton.qml is part of the same
    // module, so Main.qml can use MButton directly without an import.
    engine.loadFromModule("CustomButtonExample", "Main");

    // Start the Qt event loop. It keeps running until the last window closes
    // (or Qt.quit() is called), and returns the exit status to the OS.
    return app.exec();
}
