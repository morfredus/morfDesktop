// Le terminal face a un faux morfIoT sur la boucle locale.
#include "Backend.h"
#include <QCoreApplication>
#include <QElapsedTimer>
#include <QSettings>
#include <QTcpServer>
#include <QTcpSocket>
#include <QTemporaryDir>
#include <cstdio>

#define CHECK(c) do { if (!(c)) { std::printf("FAIL line %d: %s\n", __LINE__, #c); return 1; } } while (0)

template <typename F> static bool waitFor(F done) {
    QElapsedTimer t;
    t.start();
    while (!done()) {
        if (t.elapsed() > 8000)
            return false;
        QCoreApplication::processEvents(QEventLoop::AllEvents, 50);
    }
    return true;
}

int main(int argc, char** argv) {
    QCoreApplication app(argc, argv);
    app.setOrganizationName("morfredus-test");
    app.setApplicationName("morfDesktop-test");
    QTemporaryDir dir;
    QSettings::setDefaultFormat(QSettings::IniFormat);
    QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, dir.path());

    QByteArray posted;
    QTcpServer server;
    CHECK(server.listen(QHostAddress::LocalHost));
    QObject::connect(&server, &QTcpServer::newConnection, [&]() {
        QTcpSocket* s = server.nextPendingConnection();
        QObject::connect(s, &QTcpSocket::readyRead, [&, s]() {
            const QByteArray buf = s->property("buf").toByteArray() + s->readAll();
            s->setProperty("buf", buf);
            if (!buf.contains("\r\n\r\n") || (buf.startsWith("POST") && !buf.endsWith('}')))
                return;
            QByteArray body = R"({"ok":true})";
            if (buf.startsWith("GET"))
                body = R"({"devices":[{"id":"1","ref":"salon.lampe","name":"Lampe","room":"Salon",)"
                       R"("capabilities":["switch"],"state":{"on":false},"reachable":true},)"
                       R"({"id":"2","ref":"cuisine.prise","name":"Prise","room":"Cuisine",)"
                       R"("capabilities":["switch"],"state":{"on":true},"reachable":true}]})";
            else
                posted = buf;
            s->write("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: "
                     + QByteArray::number(body.size()) + "\r\nConnection: close\r\n\r\n" + body);
            s->disconnectFromHost();
        });
    });

    Backend backend(0);
    // Annonce sans la capacite : ignoree. Avec : adresse de l'emetteur et status_port.
    const QByteArray beat = R"({"proto":"morfbeacon/1","app":"X","status_port":)"
                            + QByteArray::number(server.serverPort()) + R"(,"capabilities":)";
    backend.onHeartbeat(beat + R"(["web_ui"]})", "127.0.0.1");
    CHECK(backend.baseUrl().isEmpty());
    backend.onHeartbeat(beat + R"(["iot_control"]})", "::ffff:127.0.0.1");
    CHECK(backend.baseUrl() == "http://127.0.0.1:" + QString::number(server.serverPort()));

    CHECK(waitFor([&]() { return backend.connected(); }));
    CHECK(backend.rooms() == QStringList({"Cuisine", "Salon"}));
    CHECK(backend.devices()->rowCount() == 2);
    backend.setRoom("Salon");
    CHECK(backend.devices()->rowCount() == 1);
    backend.command("salon.lampe", "switch", true);
    CHECK(waitFor([&]() { return !posted.isEmpty(); }));
    CHECK(posted.startsWith("POST /api/v1/devices/salon.lampe/commands"));
    CHECK(posted.contains(R"({"capability":"switch","value":true})"));

    // Adresse retenue au lancement suivant, et remplacee par la premiere annonce entendue.
    {
        Backend again(0);
        CHECK(again.baseUrl() == backend.baseUrl());
        again.onHeartbeat(beat + R"(["iot_control"]})", "127.0.0.2");
        CHECK(again.baseUrl() == "http://127.0.0.2:" + QString::number(server.serverPort()));
    }

    backend.setAddress("monserveur");
    CHECK(backend.baseUrl() == "http://monserveur:8796");
    std::printf("backend: OK\n");
    return 0;
}
