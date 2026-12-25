/*
 * morfDesktop
 * Copyright (C) 2026 morfredus
 * SPDX-License-Identifier: GPL-3.0-only
 */

#include "Backend.h"
#include <morfbeacon/PresenceService.h>

#include <QCommandLineParser>
#include <QGuiApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QQuickStyle>
#include <QTimer>

int main(int argc, char** argv) {
#ifdef Q_OS_ANDROID
    // Pas de programmes graphiques gardes sur le disque : relus au lancement suivant, ils ont
    // donne un affichage illisible (GPU PowerVR du Pixel 10 Pro). Les recompiler coute peu.
    qputenv("QSG_RHI_DISABLE_DISK_CACHE", "1");
    qputenv("QT_DISABLE_SHADER_DISK_CACHE", "1");
#endif
    QGuiApplication app(argc, argv);
    app.setOrganizationName(QStringLiteral("morfredus"));
    app.setApplicationName(QStringLiteral("morfDesktop"));
    app.setApplicationVersion(QStringLiteral(MORFDESKTOP_VERSION));
    app.setWindowIcon(QIcon(QStringLiteral(":/morfdesktop.png")));
    app.setDesktopFileName(QStringLiteral("morfdesktop"));
    QQuickStyle::setStyle(QStringLiteral("Material"));

    QCommandLineParser parser;
    parser.addHelpOption();
    parser.addVersionOption();
    const QCommandLineOption kiosk(QStringLiteral("fullscreen"),
                                   QStringLiteral("Plein ecran (terminal dedie)."));
    parser.addOption(kiosk);
    const QCommandLineOption address(QStringLiteral("address"),
        QStringLiteral("Adresse de morfIoT, memorisee (vide : decouverte)."), QStringLiteral("hote:port"));
    const QCommandLineOption capture(QStringLiteral("capture"),
        QStringLiteral("Enregistre une image de la fenetre puis quitte (documentation)."),
        QStringLiteral("fichier.png"));
    parser.addOptions({address, capture});
    parser.process(app);

    // Presence sur le LAN, comme les autres applications du parc.
    morfbeacon::PresenceConfig beacon;
    beacon.appName = QStringLiteral("morfDesktop");
    beacon.version = QStringLiteral(MORFDESKTOP_VERSION);
    beacon.statusPort = 8884;   // appRange ; un autre port est pris s'il est occupe
    beacon.capabilities = {QStringLiteral("iot_terminal")};
    morfbeacon::PresenceService presence(beacon);
    presence.start();

    Backend backend;
    if (parser.isSet(address))
        backend.setAddress(parser.value(address));
    QQmlApplicationEngine engine;
    // Paquet Windows : les modules QML sont a cote de l'executable, ou le Qt de MSYS2
    // (relocalisable) ne les cherche pas.
    engine.addImportPath(QCoreApplication::applicationDirPath() + QStringLiteral("/qml"));
    engine.rootContext()->setContextProperty(QStringLiteral("backend"), &backend);
    engine.rootContext()->setContextProperty(QStringLiteral("startFullScreen"), parser.isSet(kiosk));
    engine.load(QUrl(QStringLiteral("qrc:/qml/Main.qml")));
    if (engine.rootObjects().isEmpty())
        return 1;
    if (parser.isSet(capture)) {
        auto* window = qobject_cast<QQuickWindow*>(engine.rootObjects().first());
        QTimer::singleShot(4000, &app, [&app, window, file = parser.value(capture)]() {
            app.exit(window && window->grabWindow().save(file) ? 0 : 1);
        });
    }
    return app.exec();
}
