#include "Application.h"
#include "brightness/BrightnessController.h"

#include <QApplication>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QIcon>
#include <QLocalServer>
#include <QLocalSocket>
#include <QLockFile>
#include <QMenu>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QQuickWindow>
#include <QSystemTrayIcon>

namespace {
QString dataDir()
{
    return qEnvironmentVariable("LOCALAPPDATA") + "/ClearOSD";
}

void logMessage(QtMsgType type, const QMessageLogContext &, const QString &message)
{
    QFile file(dataDir() + "/app.log");
    if (file.open(QIODevice::Append)) {
        file.write((QDateTime::currentDateTime().toString(Qt::ISODate) + " "
                    + QString::number(type) + " " + message + "\n").toUtf8());
    }
}
}

int Application::run(int argc, char **argv)
{
    QQuickWindow::setGraphicsApi(QSGRendererInterface::Software);
    QApplication app(argc, argv);
    app.setApplicationName("ClearOSD");
    app.setApplicationDisplayName(QStringLiteral("FuFu屏幕调节"));
    app.setOrganizationName("ClearOSD");
    app.setQuitOnLastWindowClosed(false);
    QDir().mkpath(dataDir());
    qInstallMessageHandler(logMessage);
    QQuickStyle::setStyle("Basic");

    const QString serverName = QStringLiteral("ClearOSD.Native.Control");
    const bool quit = app.arguments().contains("--quit");
    QLocalSocket existing;
    existing.connectToServer(serverName);
    if (existing.waitForConnected(200)) {
        existing.write(quit ? "quit" : "show");
        existing.waitForBytesWritten(300);
        return 0;
    }
    if (quit)
        return 0;

    QLockFile lock(dataDir() + "/instance.lock");
    if (!lock.tryLock(0))
        return 0;
    QLocalServer server;
    QLocalServer::removeServer(serverName);
    server.listen(serverName);

    app.setWindowIcon(QIcon(QStringLiteral(":/app.ico")));
    BrightnessController brightness;
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("brightnessBackend", &brightness);
    engine.load(QUrl("qrc:/Main.qml"));
    auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().value(0));
    if (!window)
        return 1;
    if (app.arguments().contains("--background"))
        window->hide();

    const auto openSettings = [window] {
        window->showNormal();
        window->raise();
        window->requestActivate();
    };
    QObject::connect(&server, &QLocalServer::newConnection, window, [&] {
        while (auto *socket = server.nextPendingConnection()) {
            QObject::connect(socket, &QLocalSocket::readyRead, window, [&, socket] {
                if (socket->readAll() == "quit")
                    app.quit();
                else
                    openSettings();
                socket->disconnectFromServer();
            });
            QObject::connect(socket, &QLocalSocket::disconnected, socket, &QObject::deleteLater);
        }
    });

    QMenu menu;
    menu.addAction(QStringLiteral("打开设置"), window, openSettings);
    menu.addAction(QStringLiteral("恢复全部显示器亮度"), &brightness, &BrightnessController::resetAll);
    menu.addSeparator();
    menu.addAction(QStringLiteral("退出 FuFu屏幕调节"), &app, &QApplication::quit);
    QSystemTrayIcon tray(app.windowIcon());
    tray.setContextMenu(&menu);
    tray.setToolTip(app.applicationDisplayName());
    QObject::connect(&tray, &QSystemTrayIcon::activated, window, [openSettings](auto reason) {
        if (reason == QSystemTrayIcon::DoubleClick)
            openSettings();
    });
    tray.show();
    return app.exec();
}
