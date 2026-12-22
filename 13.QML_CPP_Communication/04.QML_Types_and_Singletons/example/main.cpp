// main.cpp — C++ entry point for the QML Types & Singletons example
// (13.QML_CPP_Communication/04.QML_Types_and_Singletons/example).
//
// Notice there is NO setContextProperty() and no manual registration call.
// The QML_ELEMENT / QML_SINGLETON macros plus qt_add_qml_module() generate
// the registration code at build time, so loading the module is enough.
//
// Older Qt 5 / early Qt 6 code registered types imperatively in main.cpp:
//     qmlRegisterType<Counter>("QmlTypesExample", 1, 0, "Counter");
//     qmlRegisterSingletonType<AppState>("QmlTypesExample", 1, 0, "AppState",
//                                        [](QQmlEngine *, QJSEngine *) {
//                                            return new AppState;
//                                        });
// Those calls still work, but QML_ELEMENT / QML_SINGLETON are the modern
// declarative replacement and integrate with CMake, qmllint and tooling.

#include <QGuiApplication>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    // The GUI application object owns the event loop and platform setup.
    QGuiApplication app(argc, argv);

    // QQmlApplicationEngine loads QML and owns the QML object tree (including
    // any QML-created Counter instances and the AppState singleton).
    QQmlApplicationEngine engine;

    // Exit with -1 if Main.qml fails to load/create the root object.
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    // Load "Main.qml" from the module URI declared in CMakeLists.txt. The
    // module's generated registration exposes Counter and AppState to QML.
    engine.loadFromModule("QmlTypesExample", "Main");

    // Start the Qt event loop.
    return app.exec();
}
