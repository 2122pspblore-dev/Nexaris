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
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <functional>

SystemBridge::SystemBridge(QObject *parent) : QObject(parent)
{
    refresh();
    connect(&m_timer, &QTimer::timeout, this, &SystemBridge::refresh);
    m_timer.start(1000);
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
    result.insert("audioAvailable", commandExists("wpctl"));
    result.insert("brightnessAvailable", commandExists("brightnessctl"));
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
    if (!folderUrl.isLocalFile()) return false;
    const QString folder = folderUrl.toLocalFile();
    if (folder.isEmpty()) return false;
    QDir directory(folder);
    if (!directory.exists() || directory.exists(clean)) return false;
    return directory.mkdir(clean);
}

bool SystemBridge::renamePath(const QUrl &sourceUrl, const QString &newName)
{
    const QString clean = newName.trimmed();
    if (clean.isEmpty() || clean == QStringLiteral(".") || clean == QStringLiteral("..") ||
        clean.contains('/') || clean.contains(QChar(0x005c)) || clean.contains(QChar::Null)) return false;
    if (!sourceUrl.isLocalFile()) return false;
    const QString source = sourceUrl.toLocalFile();
    if (source.isEmpty()) return false;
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

QVariantMap SystemBridge::audioStatus() const
{
    QVariantMap result;
    result.insert("available", commandExists("wpctl"));
    result.insert("volumePercent", -1);
    result.insert("muted", false);
    if (!commandExists("wpctl")) {
        result.insert("message", QStringLiteral("PipeWire's wpctl utility is unavailable."));
        return result;
    }
    const QString output = runReadOnly(QStandardPaths::findExecutable("wpctl"),
                                       {"get-volume", "@DEFAULT_AUDIO_SINK@"});
    static const QRegularExpression volumePattern(QStringLiteral("Volume:\\s*([0-9]+(?:\\.[0-9]+)?)(?:\\s+\\[(MUTED)\\])?"));
    const auto match = volumePattern.match(output);
    if (!match.hasMatch()) {
        result.insert("message", output.left(240));
        return result;
    }
    result.insert("volumePercent", qBound(0, qRound(match.captured(1).toDouble() * 100.0), 150));
    result.insert("muted", !match.captured(2).isEmpty());
    result.insert("message", QStringLiteral("Default PipeWire audio sink"));
    return result;
}

QVariantMap SystemBridge::brightnessStatus() const
{
    QVariantMap result;
    result.insert("available", commandExists("brightnessctl"));
    result.insert("percent", -1);
    if (!commandExists("brightnessctl")) {
        result.insert("message", QStringLiteral("brightnessctl is unavailable."));
        return result;
    }
    const QString output = runReadOnly(QStandardPaths::findExecutable("brightnessctl"), {"-m"});
    const QStringList fields = output.split(',');
    if (fields.size() < 5) {
        result.insert("message", output.left(240));
        return result;
    }
    QString percent = fields.at(4).trimmed();
    percent.remove('%');
    bool ok = false;
    const int value = percent.toInt(&ok);
    if (ok) result.insert("percent", qBound(0, value, 100));
    result.insert("device", fields.at(0).left(80));
    result.insert("message", ok ? QStringLiteral("Detected backlight device") : output.left(240));
    return result;
}

bool SystemBridge::setAudioVolume(int percent)
{
    if (percent < 0 || percent > 100 || !commandExists("wpctl")) return false;
    return runUserCommand(QStandardPaths::findExecutable("wpctl"),
                          {"set-volume", "@DEFAULT_AUDIO_SINK@", QString::number(percent / 100.0, 'f', 2)});
}

bool SystemBridge::setAudioMuted(bool muted)
{
    if (!commandExists("wpctl")) return false;
    return runUserCommand(QStandardPaths::findExecutable("wpctl"),
                          {"set-mute", "@DEFAULT_AUDIO_SINK@", muted ? "1" : "0"});
}

bool SystemBridge::setBrightnessPercent(int percent)
{
    if (percent < 1 || percent > 100 || !commandExists("brightnessctl")) return false;
    return runUserCommand(QStandardPaths::findExecutable("brightnessctl"),
                          {"set", QString::number(percent) + "%"});
}

QString SystemBridge::gpuInventory() const
{
    QDir drm(QStringLiteral("/sys/class/drm"));
    const QStringList cards = drm.entryList({QStringLiteral("card[0-9]*")}, QDir::Dirs | QDir::NoDotAndDotDot, QDir::Name);
    QStringList lines;
    for (const QString &card : cards) {
        const QString base = drm.filePath(card + QStringLiteral("/device"));
        QFile vendor(base + QStringLiteral("/vendor"));
        QFile device(base + QStringLiteral("/device"));
        if (!vendor.open(QIODevice::ReadOnly) || !device.open(QIODevice::ReadOnly)) continue;
        const QString vendorId = QString::fromLatin1(vendor.readAll()).trimmed();
        const QString deviceId = QString::fromLatin1(device.readAll()).trimmed();
        if (!vendorId.startsWith(QStringLiteral("0x")) || !deviceId.startsWith(QStringLiteral("0x"))) continue;
        lines.append(card + QStringLiteral(": PCI vendor ") + vendorId + QStringLiteral(", device ") + deviceId);
    }
    return lines.isEmpty() ? QStringLiteral("No DRM graphics devices detected through /sys/class/drm.") : lines.join(QChar(10));
}

QString SystemBridge::controllerInventory() const
{
    QDir input(QStringLiteral("/dev/input"));
    QStringList devices = input.entryList({QStringLiteral("js*")}, QDir::System | QDir::Files | QDir::NoDotAndDotDot, QDir::Name);
    QDir byId(QStringLiteral("/dev/input/by-id"));
    devices.append(byId.entryList({QStringLiteral("*joystick*"), QStringLiteral("*event-joystick*")}, QDir::System | QDir::Files | QDir::NoDotAndDotDot, QDir::Name));
    devices.removeDuplicates();
    return devices.isEmpty()
        ? QStringLiteral("No joystick device nodes detected. Controllers may still be exposed through other input interfaces.")
        : QStringLiteral("Detected joystick device nodes:\\n") + devices.join(QChar(10));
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


QVariantList SystemBridge::diskDevices() const
{
    QVariantList devices;
    if (!commandExists("lsblk")) return devices;

    QProcess process;
    process.setProgram(QStandardPaths::findExecutable("lsblk"));
    process.setArguments({"--json", "--bytes", "--paths",
                          "--output", "NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS,LABEL,MODEL,RM"});
    process.start();
    if (!process.waitForStarted(1200) || !process.waitForFinished(3500)) {
        process.kill();
        process.waitForFinished();
        return devices;
    }
    if (process.exitStatus() != QProcess::NormalExit || process.exitCode() != 0)
        return devices;

    QJsonParseError parseError;
    const QJsonDocument document = QJsonDocument::fromJson(process.readAllStandardOutput(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !document.isObject())
        return devices;

    std::function<void(const QJsonObject &, int)> appendDevice;
    appendDevice = [&](const QJsonObject &node, int depth) {
        const QString path = node.value("name").toString();
        if (path.isEmpty()) return;
        const QString type = node.value("type").toString();
        const QString model = node.value("model").toString().trimmed();
        const quint64 bytes = node.value("size").toVariant().toULongLong();
        QString sizeLabel;
        if (bytes >= 1073741824ULL)
            sizeLabel = QString::number(double(bytes) / 1073741824.0, 'f', 1) + " GiB";
        else if (bytes >= 1048576ULL)
            sizeLabel = QString::number(double(bytes) / 1048576.0, 'f', 0) + " MiB";
        else
            sizeLabel = QString::number(bytes / 1024ULL) + " KiB";

        QStringList mounts;
        const QJsonValue mountValue = node.value("mountpoints");
        if (mountValue.isArray()) {
            for (const QJsonValue &mount : mountValue.toArray()) {
                const QString value = mount.toString().trimmed();
                if (!value.isEmpty()) mounts.append(value);
            }
        } else if (mountValue.isString() && !mountValue.toString().trimmed().isEmpty()) {
            mounts.append(mountValue.toString().trimmed());
        }

        QVariantMap item;
        item.insert("path", path);
        item.insert("name", QFileInfo(path).fileName());
        item.insert("displayName", type == "disk" && !model.isEmpty() ? model : QFileInfo(path).fileName());
        item.insert("model", model);
        item.insert("type", type);
        item.insert("filesystem", node.value("fstype").toString());
        item.insert("label", node.value("label").toString());
        item.insert("sizeBytes", QVariant::fromValue<qulonglong>(bytes));
        item.insert("sizeLabel", sizeLabel);
        item.insert("mountPoints", mounts.join(", "));
        item.insert("primaryMount", mounts.isEmpty() ? QString() : mounts.first());
        item.insert("removable", node.value("rm").toVariant().toInt() != 0);
        item.insert("indent", depth);
        devices.append(item);

        const QJsonArray children = node.value("children").toArray();
        for (const QJsonValue &child : children) {
            if (child.isObject()) appendDevice(child.toObject(), depth + 1);
        }
    };

    const QJsonArray blockDevices = document.object().value("blockdevices").toArray();
    for (const QJsonValue &device : blockDevices) {
        if (device.isObject()) appendDevice(device.toObject(), 0);
    }
    return devices;
}

QString SystemBridge::diskInventory() const
{
    if (!commandExists("lsblk")) return QStringLiteral("lsblk is not installed.");
    return runReadOnly(QStandardPaths::findExecutable("lsblk"),
                       {"--list", "--output", "NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS"});
}

QString SystemBridge::networkStatus() const
{
    if (!commandExists("nmcli")) return QStringLiteral("NetworkManager's nmcli utility is not installed.");
    return runReadOnly(QStandardPaths::findExecutable("nmcli"),
                       {"--terse", "--fields", "DEVICE,TYPE,STATE,CONNECTION", "device", "status"});
}

QString SystemBridge::systemInformation() const
{
    QStringList lines;
    lines << QStringLiteral("Host: ") + QSysInfo::machineHostName();
    lines << QStringLiteral("OS: ") + QSysInfo::prettyProductName();
    lines << QStringLiteral("Kernel: ") + QSysInfo::kernelVersion();
    lines << QStringLiteral("Architecture: ") + QSysInfo::currentCpuArchitecture();
    lines << QStringLiteral("Desktop: ") + qEnvironmentVariable("XDG_CURRENT_DESKTOP", "unknown");
    lines << QStringLiteral("Session: ") + qEnvironmentVariable("XDG_SESSION_TYPE", "unknown");
    lines << QStringLiteral("Memory: ") + QString::number(m_metrics.value("memoryUsedMb").toULongLong())
           + QStringLiteral(" / ") + QString::number(m_metrics.value("memoryTotalMb").toULongLong()) + QStringLiteral(" MiB");
    return lines.join(QChar(10));
}

bool SystemBridge::launchBrowser(const QString &address)
{
    QString input = address.trimmed();
    if (input.isEmpty() || input.size() > 2048 || input.contains(QChar::Null))
        return false;

    if (!input.startsWith("http://", Qt::CaseInsensitive) &&
        !input.startsWith("https://", Qt::CaseInsensitive)) {
        if (input.contains("://") || input.contains(':'))
            return false;
        input = "https://" + input;
    }

    const QUrl url(input, QUrl::StrictMode);
    const QString scheme = url.scheme().toLower();
    if (!url.isValid() || url.host().isEmpty() ||
        (scheme != "http" && scheme != "https"))
        return false;

    QString browser = QStandardPaths::findExecutable("firefox");
    if (browser.isEmpty())
        browser = QStandardPaths::findExecutable("xdg-open");
    if (browser.isEmpty()) return false;
    return QProcess::startDetached(browser, {url.toString(QUrl::FullyEncoded)});
}

bool SystemBridge::launchDesktopTool(const QString &action)
{
    // Fixed allowlist only: no arbitrary shell command or user-supplied arguments.
    QString program;
    QStringList arguments;
    auto systemSettings = [&](const QString &module = QString()) {
        program = QStandardPaths::findExecutable("systemsettings");
        if (!module.isEmpty()) arguments << module;
    };
    if (action == "settings" || action == "clipboard") systemSettings();
    else if (action == "display") systemSettings("kcm_kscreen");
    else if (action == "network") {
        program = QStandardPaths::findExecutable("nm-connection-editor");
        if (program.isEmpty()) systemSettings("kcm_networkmanagement");
    }
    else if (action == "bluetooth") {
        program = QStandardPaths::findExecutable("blueman-manager");
        if (program.isEmpty()) systemSettings("kcm_bluetooth");
    }
    else if (action == "power") systemSettings("kcm_powerdevil");
    else if (action == "sound") {
        program = QStandardPaths::findExecutable("pavucontrol");
        if (program.isEmpty()) systemSettings("kcm_pulseaudio");
    }
    else if (action == "keyboard") systemSettings("kcm_keyboard");
    else if (action == "mouse") systemSettings("kcm_mouse");
    else if (action == "screenshot") program = QStandardPaths::findExecutable("spectacle");
    else if (action == "record") {
        program = QStandardPaths::findExecutable("kooha");
        if (program.isEmpty()) program = QStandardPaths::findExecutable("obs");
    }
    else if (action == "archive") program = QStandardPaths::findExecutable("ark");
    else if (action == "terminal") program = QStandardPaths::findExecutable("konsole");
    else if (action == "files") program = QStandardPaths::findExecutable("dolphin");
    else if (action == "monitor" || action == "inventory") program = QStandardPaths::findExecutable("plasma-systemmonitor");
    else if (action == "partition") program = QStandardPaths::findExecutable("partitionmanager");
    else if (action == "appearance" || action == "wallpaper") systemSettings("kcm_lookandfeel");
    else if (action == "accessibility") systemSettings("kcm_access");
    else if (action == "notifications") systemSettings("kcm_notifications");
    else if (action == "kwin" || action == "overview") systemSettings("kcm_kwin_effects");
    else if (action == "updates") {
        program = QStandardPaths::findExecutable("konsole");
        arguments << "-e" << "nexaris-update" << "check";
    }
    else if (action == "compat-detect") {
        program = QStandardPaths::findExecutable("konsole");
        arguments << "-e" << "nexaris-compat" << "detect";
    }
    else if (action == "compat-docs" || action == "docs") {
        program = QStandardPaths::findExecutable("xdg-open");
        arguments << "https://github.com/2122pspblore-dev/Nexaris/blob/main/docs/COMPATIBILITY.md";
    }
    else if (action == "netstatus") {
        program = QStandardPaths::findExecutable("konsole");
        arguments << "-e" << "nmcli" << "device" << "status";
    }
    else if (action == "disks") {
        program = QStandardPaths::findExecutable("konsole");
        arguments << "-e" << "lsblk" << "--list" << "--output" << "NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS";
    }
    else if (action == "recovery") {
        program = QStandardPaths::findExecutable("konsole");
        arguments << "-e" << "snapper" << "list";
    }
    else if (action == "firewall") {
        program = QStandardPaths::findExecutable("konsole");
        if (QStandardPaths::findExecutable("ufw").isEmpty()) arguments << "-e" << "firewall-cmd" << "--state";
        else arguments << "-e" << "ufw" << "status";
    }
    else if (action == "gaming") {
        program = QStandardPaths::findExecutable("konsole");
        arguments << "-e" << "nexaris-compat" << "detect";
    }
    else if (action == "control") systemSettings("kcm_powerdevil");
    else if (action == "controller-settings") systemSettings("kcm_input");
    else return false;

    if (program.isEmpty()) return false;
    return QProcess::startDetached(program, arguments);
}
