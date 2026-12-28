#include "SystemBridge.h"
#include <QFile>
#include <QTextStream>
#include <QStorageInfo>
#include <QSysInfo>
#include <QProcess>
#include <QStandardPaths>
#include <QDir>
#include <QRegularExpression>

SystemBridge::SystemBridge(QObject *parent) : QObject(parent)
{
    refresh();
    connect(&m_timer, &QTimer::timeout, this, &SystemBridge::refresh);
    m_timer.start(2000);
}

QVariantMap SystemBridge::metrics() const { return m_metrics; }

double SystemBridge::readCpuUsage()
{
    QFile file("/proc/stat");
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) return -1.0;
    const QByteArray line = file.readLine();
    const QList<QByteArray> fields = line.simplified().split(' ');
    if (fields.size() < 5) return -1.0;
    quint64 total = 0;
    for (int i = 1; i < fields.size(); ++i) total += fields[i].toULongLong();
    const quint64 idle = fields[4].toULongLong() + (fields.size() > 5 ? fields[5].toULongLong() : 0);
    if (m_previousTotal == 0) {
        m_previousTotal = total; m_previousIdle = idle; return 0.0;
    }
    const quint64 totalDelta = total - m_previousTotal;
    const quint64 idleDelta = idle - m_previousIdle;
    m_previousTotal = total; m_previousIdle = idle;
    if (totalDelta == 0) return 0.0;
    return 100.0 * (1.0 - double(idleDelta) / double(totalDelta));
}

QVariantMap SystemBridge::collectMetrics()
{
    QVariantMap result;
    result.insert("cpuPercent", readCpuUsage());
    QFile mem("/proc/meminfo");
    quint64 totalKb = 0, availableKb = 0;
    if (mem.open(QIODevice::ReadOnly | QIODevice::Text)) {
        while (!mem.atEnd()) {
            const QByteArray line = mem.readLine();
            if (line.startsWith("MemTotal:")) totalKb = line.split(':').value(1).simplified().split(' ').value(0).toULongLong();
            if (line.startsWith("MemAvailable:")) availableKb = line.split(':').value(1).simplified().split(' ').value(0).toULongLong();
        }
    }
    result.insert("memoryTotalMb", totalKb / 1024);
    result.insert("memoryUsedMb", totalKb > availableKb ? (totalKb - availableKb) / 1024 : 0);
    result.insert("memoryPercent", totalKb ? 100.0 * double(totalKb - qMin(totalKb, availableKb)) / double(totalKb) : 0.0);
    QStorageInfo storage(QDir::homePath());
    if (storage.isValid() && storage.isReady() && storage.bytesTotal() > 0) {
        result.insert("diskTotalGb", double(storage.bytesTotal()) / 1073741824.0);
        result.insert("diskUsedGb", double(storage.bytesTotal() - storage.bytesAvailable()) / 1073741824.0);
        result.insert("diskPercent", 100.0 * double(storage.bytesTotal() - storage.bytesAvailable()) / double(storage.bytesTotal()));
    } else {
        result.insert("diskTotalGb", 0); result.insert("diskUsedGb", 0); result.insert("diskPercent", 0);
    }
    result.insert("hostname", QSysInfo::machineHostName());
    result.insert("kernel", QSysInfo::kernelVersion());
    result.insert("prettyProduct", QSysInfo::prettyProductName());
    return result;
}

void SystemBridge::refresh()
{
    m_metrics = collectMetrics();
    emit metricsChanged();
}

bool SystemBridge::commandExists(const QString &command) const
{
    return !QStandardPaths::findExecutable(command).isEmpty();
}

QString SystemBridge::runReadOnly(const QString &program, const QStringList &arguments) const
{
    QProcess process;
    process.setProgram(program);
    process.setArguments(arguments);
    process.start();
    if (!process.waitForStarted(1200)) return QStringLiteral("Unavailable");
    if (!process.waitForFinished(2500)) { process.kill(); process.waitForFinished(); return QStringLiteral("Timed out"); }
    const QString output = QString::fromLocal8Bit(process.readAllStandardOutput()).trimmed();
    const QString error = QString::fromLocal8Bit(process.readAllStandardError()).trimmed();
    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0)
        return error.isEmpty() ? QStringLiteral("Not available") : error.left(240);
    return output.isEmpty() ? QStringLiteral("Available; no details returned") : output.left(1200);
}

QVariantMap SystemBridge::integrations() const
{
    QVariantMap result;
    const QStringList commands = {"nmcli", "wpctl", "bluetoothctl", "brightnessctl", "powerprofilesctl",
                                  "flatpak", "steam", "gamescope", "gamemoderun", "ufw",
                                  "firewall-cmd", "snapper", "rsync", "kscreen-doctor"};
    for (const QString &command : commands) result.insert(command, commandExists(command));
    result.insert("session", qEnvironmentVariable("XDG_SESSION_TYPE", "unknown"));
    result.insert("desktop", qEnvironmentVariable("XDG_CURRENT_DESKTOP", "unknown"));
    return result;
}

QString SystemBridge::flatpakInventory() const
{
    if (!commandExists("flatpak")) return QStringLiteral("Flatpak is not installed.");
    return runReadOnly(QStandardPaths::findExecutable("flatpak"), {"list", "--app", "--columns=application,name,version"});
}

QString SystemBridge::firewallStatus() const
{
    if (commandExists("ufw"))
        return runReadOnly(QStandardPaths::findExecutable("ufw"), {"status"});
    if (commandExists("firewall-cmd"))
        return runReadOnly(QStandardPaths::findExecutable("firewall-cmd"), {"--state"});
    return QStringLiteral("No supported firewall command was detected. This does not prove the system has no firewall.");
}

QString SystemBridge::snapshotStatus() const
{
    if (!commandExists("snapper")) return QStringLiteral("Snapper is not installed or configured.");
    return runReadOnly(QStandardPaths::findExecutable("snapper"), {"list", "--columns", "number,date,description"});
}
