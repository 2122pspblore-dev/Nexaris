#include <QtTest>
#include <QTemporaryDir>
#include <QFile>
#include <QDir>
#include "SystemBridge.h"

class SystemBridgeTests final : public QObject
{
    Q_OBJECT
private slots:
    void createsDirectory()
    {
        QTemporaryDir temp;
        QVERIFY(temp.isValid());
        SystemBridge bridge;
        QVERIFY(bridge.createDirectory(QUrl::fromLocalFile(temp.path()), QStringLiteral("NewFolder")));
        QVERIFY(QDir(temp.path()).exists(QStringLiteral("NewFolder")));
    }

    void rejectsNonLocalFileUrls()
    {
        SystemBridge bridge;
        QVERIFY(!bridge.createDirectory(QUrl(QStringLiteral("https://example.com/")), QStringLiteral("Bad")));
        QVERIFY(!bridge.createDirectory(QUrl(), QStringLiteral("Bad")));
        QVERIFY(!bridge.renamePath(QUrl(QStringLiteral("https://example.com/file.txt")), QStringLiteral("renamed.txt")));
    }

    void rejectsTraversalNames()
    {
        QTemporaryDir temp;
        QVERIFY(temp.isValid());
        SystemBridge bridge;
        QVERIFY(!bridge.createDirectory(QUrl::fromLocalFile(temp.path()), QStringLiteral("../outside")));
        QVERIFY(!bridge.createDirectory(QUrl::fromLocalFile(temp.path()), QStringLiteral("nested/name")));
    }

    void renamesSiblingFile()
    {
        QTemporaryDir temp;
        QVERIFY(temp.isValid());
        QFile original(temp.filePath(QStringLiteral("before.txt")));
        QVERIFY(original.open(QIODevice::WriteOnly));
        original.write("test");
        original.close();
        SystemBridge bridge;
        QVERIFY(bridge.renamePath(QUrl::fromLocalFile(original.fileName()), QStringLiteral("after.txt")));
        QVERIFY(QFile::exists(temp.filePath(QStringLiteral("after.txt"))));
        QVERIFY(!QFile::exists(temp.filePath(QStringLiteral("before.txt"))));
    }

    void rejectsOutOfRangeHardwareControls()
    {
        SystemBridge bridge;
        QVERIFY(!bridge.setAudioVolume(-1));
        QVERIFY(!bridge.setAudioVolume(101));
        QVERIFY(!bridge.setBrightnessPercent(0));
        QVERIFY(!bridge.setBrightnessPercent(101));
    }

    void rejectsRenameTraversal()
    {
        QTemporaryDir temp;
        QVERIFY(temp.isValid());
        QFile original(temp.filePath(QStringLiteral("before.txt")));
        QVERIFY(original.open(QIODevice::WriteOnly));
        original.close();
        SystemBridge bridge;
        QVERIFY(!bridge.renamePath(QUrl::fromLocalFile(original.fileName()), QStringLiteral("../outside.txt")));
    }
};

QTEST_GUILESS_MAIN(SystemBridgeTests)
#include "SystemBridgeTests.moc"
