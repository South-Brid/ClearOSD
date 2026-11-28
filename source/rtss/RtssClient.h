#pragma once
#include <QByteArray>
#include <QString>
struct Game { quint32 pid=0; double fps=-1; QString name; };
class RtssClient {
public:
    void start();
    static Game foregroundGame();
    static bool isConnected();
    static bool clearLegacyOsd();
    void resetRetries();
private:
    unsigned long long lastLaunch=0;
    int attempts=0;
};
