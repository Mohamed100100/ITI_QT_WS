#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>   // 🔥 THIS IS REQUIRED

#include "WifiScreen/WifiManager.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // 🔥 THIS IS THE IMPORTANT LINE

    WifiManager wifiManager;

    engine.rootContext()->setContextProperty("wifiManager", &wifiManager);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("Wireless_Control", "Main");

    return app.exec();
}
