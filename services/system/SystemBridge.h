#pragma once
#include <QObject>
#include <QVariantMap>
#include <QVariantList>
#include <QTimer>
#include <QProcess>
#include <QStringList>
#include <QUrl>

class SystemBridge final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap metrics READ metrics NOTIFY metricsChanged)
public:
    explicit SystemBridge(QObject *parent = nullptr);
    QVariantMap metrics() const;
    Q_INVOKABLE QVariantMap integrations() const;
    Q_INVOKABLE QString flatpakInventory() const;
    Q_INVOKABLE QString processInventory() const;
    Q_INVOKABLE QString gpuInventory() const;
    Q_INVOKABLE QString controllerInventory() const;
    Q_INVOKABLE QVariantMap audioStatus() const;
    Q_INVOKABLE QVariantMap brightnessStatus() const;
    Q_INVOKABLE bool setAudioVolume(int percent);
    Q_INVOKABLE bool setAudioMuted(bool muted);
    Q_INVOKABLE bool setBrightnessPercent(int percent);
    Q_INVOKABLE QString steamLibraryInventory() const;
    Q_INVOKABLE bool createDirectory(const QUrl &folderUrl, const QString &name);
    Q_INVOKABLE bool renamePath(const QUrl &sourceUrl, const QString &newName);
    Q_INVOKABLE bool searchFlatpak(const QString &query);
    Q_INVOKABLE bool installFlatpak(const QString &appId);
    Q_INVOKABLE bool updateFlatpak(const QString &appId);
    Q_INVOKABLE bool uninstallFlatpak(const QString &appId);
    Q_INVOKABLE QString firewallStatus() const;
    Q_INVOKABLE QString snapshotStatus() const;
    Q_INVOKABLE bool setWifiEnabled(bool enabled);
    Q_INVOKABLE bool setBluetoothEnabled(bool enabled);
    Q_INVOKABLE bool setPowerProfile(const QString &profile);
    Q_INVOKABLE bool launchDesktopTool(const QString &action);
    Q_INVOKABLE QVariantList diskDevices() const;
    Q_INVOKABLE QString diskInventory() const;
    Q_INVOKABLE bool launchBrowser(const QString &address);
    Q_INVOKABLE QString networkStatus() const;
    Q_INVOKABLE QString systemInformation() const;
    Q_INVOKABLE void refresh();
signals:
    void metricsChanged();
    void flatpakSearchFinished(const QString &output, const QString &error);
    void flatpakOperationFinished(const QString &operation, bool success, const QString &details);
private:
    QVariantMap m_metrics;
    QTimer m_timer;
    QProcess *m_packageProcess = nullptr;
    QString m_packageOperation;
    bool startFlatpakProcess(const QStringList &arguments, const QString &operation);
    quint64 m_previousTotal = 0;
    quint64 m_previousIdle = 0;
    double readCpuUsage();
    QVariantMap collectMetrics();
    bool commandExists(const QString &command) const;
    QString runReadOnly(const QString &program, const QStringList &arguments) const;
    bool runUserCommand(const QString &program, const QStringList &arguments) const;
};
