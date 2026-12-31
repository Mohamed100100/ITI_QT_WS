#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "WifiScreen/WifiManager.h"
#include "BluetoothScreen/BluetoothManager.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    // Backends live in main() and stay alive until the QML engine is torn down.
    WifiManager wifiManager;
    BluetoothManager bluetoothManager;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("wifiManager", &wifiManager);
    engine.rootContext()->setContextProperty("bluetoothManager", &bluetoothManager);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);

    engine.loadFromModule("Wireless_Control", "Main");

    return app.exec();
}
