// main.cpp — C++ entry point for the Signals and Slots example
// (13.QML_CPP_Communication/01.Signals_and_Slots/example).
//
// This file demonstrates the C++ half of signals and slots:
//   1. Create a Sender and a Receiver.
//   2. Connect Sender::valueSent to Receiver::receiveValue with
//      QObject::connect.
//   3. Expose both objects to QML as context properties so the QML buttons
//      can trigger the C++ signal and listen for the Receiver's signal.
//
// The object tree and all QML-only signal demos live in Main.qml.

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDebug>

#include "Sender.h"
#include "Receiver.h"

int main(int argc, char *argv[])
{
    // The GUI application object owns the event loop and platform setup.
    QGuiApplication app(argc, argv);

    // Backend objects. Declared BEFORE the engine so they outlive the QML
    // engine when the application exits (members are destroyed in reverse
    // declaration order).
    Sender sender;
    Receiver receiver;

    // C++ signal → C++ slot connection.
    // Arguments: sender object, sender's signal, receiver object, receiver's
    // slot. Whenever sender.sendValue(x) emits valueSent(x), Qt calls
    // receiver.receiveValue(x).
    QObject::connect(&sender, &Sender::valueSent,
                     &receiver, &Receiver::receiveValue);

    // QQmlApplicationEngine loads QML and owns the QML object tree.
    QQmlApplicationEngine engine;

    // Expose the C++ objects to QML under the names "sender" and "receiver".
    // Objects are set on the root context, so every QML file can use them
    // without an import. They are owned in C++ and must outlive the engine.
    engine.rootContext()->setContextProperty("sender", &sender);
    engine.rootContext()->setContextProperty("receiver", &receiver);

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Load "Main.qml" from the module URI declared in CMakeLists.txt.
    engine.loadFromModule("SignalsAndSlotsExample", "Main");

    // Start the Qt event loop.
    return app.exec();
}
