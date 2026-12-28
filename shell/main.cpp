#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QUrl>
#include <QQmlContext>
#include "../../services/system/SystemBridge.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName("Nexaris");
    QGuiApplication::setApplicationVersion("0.1.0");
    QGuiApplication::setOrganizationName("Nexaris");

    QQuickStyle::setStyle("Basic");

    QQmlApplicationEngine engine;
    SystemBridge systemBridge;
    engine.rootContext()->setContextProperty("SystemBridge", &systemBridge);
    const QUrl mainUrl(u"qrc:/qt/qml/Nexaris/shell/Main.qml"_qs);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(EXIT_FAILURE); },
        Qt::QueuedConnection);

    engine.load(mainUrl);
    return app.exec();
}
