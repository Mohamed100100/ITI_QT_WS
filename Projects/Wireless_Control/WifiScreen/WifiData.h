#ifndef WIFIDATA_H
#define WIFIDATA_H

#include <QString>

struct WifiData
{
    QString ssid;
    QString bssid;
    int strength;
    int frequency;
    bool secure;
    bool active;
};

#endif // WIFIDATA_H
