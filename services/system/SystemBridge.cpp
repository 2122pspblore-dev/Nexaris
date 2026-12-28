#include "SystemBridge.h"
#include <QFile>
#include <QTextStream>
#include <QStorageInfo>
#include <QSysInfo>
#include <QProcess>
#include <QStandardPaths>
#include <QDir>
#include <QRegularExpression>
#include <QFileInfo>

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
    if (commandExists("nmcli")) {
        const QString wifi = runReadOnly(QStandardPaths::findExecutable("nmcli"), {"radio", "wifi"});
        result.insert("wifiEnabled", wifi.trimmed().compare("enabled", Qt::CaseInsensitive) == 0);
    } else result.insert("wifiEnabled", false);
    if (commandExists("bluetoothctl")) {
        const QString bluetooth = runReadOnly(QStandardPaths::findExecutable("bluetoothctl"), {"show"});
        result.insert("bluetoothPowered", bluetooth.contains("Powered: yes", Qt::CaseInsensitive));
    } else result.insert("bluetoothPowered", false);
    if (commandExists("powerprofilesctl"))
        result.insert("powerProfile", runReadOnly(QStandardPaths::findExecutable("powerprofilesctl"), {"get"}).trimmed());
    else result.insert("powerProfile", QStringLiteral("unavailable"));
    result.insert("session", qEnvironmentVariable("XDG_SESSION_TYPE", "unknown"));
    result.insert("desktop", qEnvironmentVariable("XDG_CURRENT_DESKTOP", "unknown"));
    return result;
}

bool SystemBridge::runUserCommand(const QString &program, const QStringList &arguments) const
{
    if (program.isEmpty()) return false;
    QProcess process;
    process.setProgram(program);
    process.setArguments(arguments);
    process.start();
    if (!process.waitForStarted(1500)) return false;
    if (!process.waitForFinished(4000)) {
        process.kill();
        process.waitForFinished();
        return false;
    }
    return process.exitStatus() == QProcess::NormalExit && process.exitCode() == 0;
}

bool SystemBridge::setWifiEnabled(bool enabled)
{
    if (!commandExists("nmcli")) return false;
    const bool ok = runUserCommand(QStandardPaths::findExecutable("nmcli"),
                                   {"radio", "wifi", enabled ? "on" : "off"});
    if (ok) refresh();
    return ok;
}

bool SystemBridge::setBluetoothEnabled(bool enabled)
{
    if (!commandExists("bluetoothctl")) return false;
    const bool ok = runUserCommand(QStandardPaths::findExecutable("bluetoothctl"),
                                   {"power", enabled ? "on" : "off"});
    if (ok) refresh();
    return ok;
}

bool SystemBridge::setPowerProfile(const QString &profile)
{
    static const QStringList allowed = {"power-saver", "balanced", "performance"};
    if (!allowed.contains(profile) || !commandExists("powerprofilesctl")) return false;
    const bool ok = runUserCommand(QStandardPaths::findExecutable("powerprofilesctl"),
                                   {"set", profile});
    if (ok) refresh();
    return ok;
}

bool SystemBridge::createDirectory(const QUrl &folderUrl, const QString &name)
{
    const QString clean = name.trimmed();
    if (clean.isEmpty() || clean == QStringLiteral(".") || clean == QStringLiteral("..") ||
        clean.contains('/') || clean.contains(QChar(0x005c)) || clean.contains(QChar::Null)) return false;
    const QString folder = folderUrl.toLocalFile();
    QDir directory(folder);
    if (!directory.exists() || directory.exists(clean)) return false;
    return directory.mkdir(clean);
}

bool SystemBridge::renamePath(const QUrl &sourceUrl, const QString &newName)
{
    const QString clean = newName.trimmed();
    if (clean.isEmpty() || clean == QStringLiteral(".") || clean == QStringLiteral("..") ||
        clean.contains('/') || clean.contains(QChar(0x005c)) || clean.contains(QChar::Null)) return false;
    const QString source = sourceUrl.toLocalFile();
    const QFileInfo info(source);
    if (!info.exists() || info.fileName().isEmpty()) return false;
    QDir parent(info.absolutePath());
    if (parent.exists(clean)) return false;
    return parent.rename(info.fileName(), clean);
}

QString SystemBridge::steamLibraryInventory() const
{
    const QString home = QDir::homePath();
    QStringList roots = {
        home + QStringLiteral("/.steam/steam"),
        home + QStringLiteral("/.local/share/Steam"),
        home + QStringLiteral("/.var/app/com.valvesoftware.Steam/.local/share/Steam")
    };
    const QStringList candidates = roots;
    const QRegularExpression pathPattern(QStringLiteral("\\\"path\\\"\\s+\\\"([^\\\"]+)\\\""));
    for (const QString &root : candidates) {
        QFile libraries(root + QStringLiteral("/steamapps/libraryfolders.vdf"));
        if (!libraries.open(QIODevice::ReadOnly | QIODevice::Text)) continue;
        QTextStream stream(&libraries);
        while (!stream.atEnd()) {
            const auto match = pathPattern.match(stream.readLine());
            if (match.hasMatch() && match.captured(1).startsWith('/')) roots.append(QDir::cleanPath(match.captured(1)));
        }
    }
    roots.removeDuplicates();
    QStringList games;
    const QRegularExpression idPattern(QStringLiteral("\\\"appid\\\"\\s+\\\"([0-9]+)\\\""));
    const QRegularExpression namePattern(QStringLiteral("\\\"name\\\"\\s+\\\"([^\\\"]+)\\\""));
    for (const QString &root : roots) {
        QDir apps(root + QStringLiteral("/steamapps"));
        const QStringList manifests = apps.entryList({QStringLiteral("appmanifest_*.acf")}, QDir::Files, QDir::Name);
        for (const QString &manifest : manifests) {
            QFile file(apps.filePath(manifest));
            if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) continue;
            const QString data = QString::fromUtf8(file.readAll());
            const auto id = idPattern.match(data);
            const auto name = namePattern.match(data);
            if (id.hasMatch() && name.hasMatch()) games.append(name.captured(1) + QStringLiteral(" (AppID ") + id.captured(1) + QStringLiteral(")"));
            if (games.size() >= 30) break;
        }
        if (games.size() >= 30) break;
    }
    if (games.isEmpty()) return QStringLiteral("No Steam library games found. Steam may be missing, unconfigured, or contain no installed games.");
    return QStringLiteral("Installed Steam games (first 30):\\n") + games.join(QChar(10));
}

QString SystemBridge::processInventory() const
{
    if (!commandExists("ps")) return QStringLiteral("The ps utility is not available.");
    const QString output = runReadOnly(QStandardPaths::findExecutable("ps"),
        {"-eo", "pid,comm,%cpu,%mem", "--sort=-%cpu", "--no-headers"});
    if (output == QStringLiteral("Unavailable") || output == QStringLiteral("Timed out") ||
        output == QStringLiteral("Not available")) return output;
    const QStringList rows = output.split(QChar(10), Qt::SkipEmptyParts);
    const QString top = rows.mid(0, 12).join(QChar(10));
    return top.isEmpty() ? QStringLiteral("No process data returned.") : QStringLiteral("PID   PROCESS   CPU%   MEM%\n") + top;
}
QString SystemBridge::flatpakInventory() const
{
    if (!commandExists("flatpak")) return QStringLiteral("Flatpak is not installed.");
    return runReadOnly(QStandardPaths::findExecutable("flatpak"), {"list", "--app", "--columns=application,name,version"});
}

bool SystemBridge::startFlatpakProcess(const QStringList &arguments, const QString &operation)
{
    if (!commandExists("flatpak") || m_packageProcess) return false;
    m_packageProcess = new QProcess(this);
    m_packageOperation = operation;
    m_packageProcess->setProgram(QStandardPaths::findExecutable("flatpak"));
    m_packageProcess->setArguments(arguments);
    connect(m_packageProcess, qOverload<int, QProcess::ExitStatus>(&QProcess::finished), this, [this](int code, QProcess::ExitStatus status) {
        const QString output = QString::fromLocal8Bit(m_packageProcess->readAllStandardOutput()).trimmed();
        const QString error = QString::fromLocal8Bit(m_packageProcess->readAllStandardError()).trimmed();
        const QString op = m_packageOperation;
        const bool success = status == QProcess::NormalExit && code == 0;
        m_packageProcess->deleteLater(); m_packageProcess = nullptr; m_packageOperation.clear();
        if (op == QStringLiteral("search")) emit flatpakSearchFinished(output, success ? QString() : error);
        else emit flatpakOperationFinished(op, success, (success ? output : error).left(1600));
        if (success && op != QStringLiteral("search")) refresh();
    });
    connect(m_packageProcess, &QProcess::errorOccurred, this, [this](QProcess::ProcessError error) {
        if (error != QProcess::FailedToStart || !m_packageProcess) return;
        const QString op = m_packageOperation;
        m_packageProcess->deleteLater(); m_packageProcess = nullptr; m_packageOperation.clear();
        if (op == QStringLiteral("search")) emit flatpakSearchFinished(QString(), QStringLiteral("Could not start Flatpak."));
        else emit flatpakOperationFinished(op, false, QStringLiteral("Could not start Flatpak."));
    });
    m_packageProcess->start();
    return true;
}

bool SystemBridge::searchFlatpak(const QString &query)
{
    const QString q = query.trimmed();
    if (q.size() < 2 || q.size() > 80 || q.contains(QRegularExpression("[\\r\\n]"))) return false;
    return startFlatpakProcess({"search", "--columns=application,name,description,version,branch,remotes", q}, QStringLiteral("search"));
}

bool SystemBridge::installFlatpak(const QString &appId)
{
    static const QRegularExpression id("^[A-Za-z0-9_]+(\\.[A-Za-z0-9_]+)+$");
    if (!id.match(appId).hasMatch()) return false;
    return startFlatpakProcess({"install", "--user", "--noninteractive", appId}, QStringLiteral("install"));
}

bool SystemBridge::updateFlatpak(const QString &appId)
{
    static const QRegularExpression id("^[A-Za-z0-9_]+(\\.[A-Za-z0-9_]+)+$");
    if (!id.match(appId).hasMatch()) return false;
    return startFlatpakProcess({"update", "--user", "--noninteractive", appId}, QStringLiteral("update"));
}

bool SystemBridge::uninstallFlatpak(const QString &appId)
{
    static const QRegularExpression id("^[A-Za-z0-9_]+(\\.[A-Za-z0-9_]+)+$");
    if (!id.match(appId).hasMatch()) return false;
    return startFlatpakProcess({"uninstall", "--user", "--noninteractive", appId}, QStringLiteral("uninstall"));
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
