#pragma once
#include <QObject>
#include <QVariantMap>
#include <QTimer>

class SystemBridge final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap metrics READ metrics NOTIFY metricsChanged)
public:
    explicit SystemBridge(QObject *parent = nullptr);
    QVariantMap metrics() const;
    Q_INVOKABLE QVariantMap integrations() const;
    Q_INVOKABLE QString flatpakInventory() const;
    Q_INVOKABLE QString firewallStatus() const;
    Q_INVOKABLE QString snapshotStatus() const;
    Q_INVOKABLE bool setWifiEnabled(bool enabled);
    Q_INVOKABLE bool setBluetoothEnabled(bool enabled);
    Q_INVOKABLE bool setPowerProfile(const QString &profile);
    Q_INVOKABLE void refresh();
signals:
    void metricsChanged();
private:
    QVariantMap m_metrics;
    QTimer m_timer;
    quint64 m_previousTotal = 0;
    quint64 m_previousIdle = 0;
    double readCpuUsage();
    QVariantMap collectMetrics();
    bool commandExists(const QString &command) const;
    QString runReadOnly(const QString &program, const QStringList &arguments) const;
    bool runUserCommand(const QString &program, const QStringList &arguments) const;
};
