#include "brightness/services/StartupManager.h"

#include <QCoreApplication>
#include <QDir>
#include <QProcess>
#include <QSettings>
#include <QXmlStreamReader>
#include <windows.h>

namespace {

constexpr auto registryPath =
    "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run";
constexpr auto valueName = "ClearOSD";

bool scheduledTask(const QStringList &arguments, QByteArray *output = nullptr)
{
    QProcess process;
    process.setCreateProcessArgumentsModifier([](QProcess::CreateProcessArguments *args) {
        args->flags |= CREATE_NO_WINDOW;
    });
    process.start(QStringLiteral("schtasks.exe"), arguments);
    if (!process.waitForFinished(10000)) {
        process.kill();
        process.waitForFinished();
        return false;
    }
    if (output)
        *output = process.readAllStandardOutput();
    return process.exitStatus() == QProcess::NormalExit && process.exitCode() == 0;
}

bool hasLegacyStartupTask()
{
    QByteArray output;
    if (!scheduledTask({"/Query", "/TN", "ClearOSD", "/XML"}, &output))
        return false;

    // schtasks writes local-codepage text to stdout despite the XML declaration.
    QXmlStreamReader xml(QString::fromLocal8Bit(output));
    while (!xml.atEnd()) {
        xml.readNext();
        if (!xml.isStartElement() || xml.name() != u"Command")
            continue;
        const QString command = QDir::fromNativeSeparators(xml.readElementText().trimmed().remove('"'));
        const QDir directory(QCoreApplication::applicationDirPath());
        return command.compare(QCoreApplication::applicationFilePath(), Qt::CaseInsensitive) == 0
            || command.compare(directory.filePath("ClearOSD.exe"), Qt::CaseInsensitive) == 0;
    }
    return false;
}

QSettings startupSettings()
{
    return QSettings(QString::fromLatin1(registryPath), QSettings::NativeFormat);
}

} // namespace

bool StartupManager::isEnabled()
{
    return startupSettings().contains(valueName) || hasLegacyStartupTask();
}

bool StartupManager::setEnabled(bool enabled)
{
    auto settings = startupSettings();
    if (enabled) {
        const auto executable = QDir::toNativeSeparators(QCoreApplication::applicationFilePath());
        settings.setValue(valueName, QStringLiteral("\"%1\" --background").arg(executable));
    } else {
        // Older installations used a scheduled task. Only remove it on explicit opt-out.
        if (hasLegacyStartupTask() && !scheduledTask({"/Delete", "/TN", "ClearOSD", "/F"}))
            return false;
        settings.remove(valueName);
    }
    settings.sync();
    return settings.status() == QSettings::NoError;
}
