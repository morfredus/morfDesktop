/*
 * morfDesktop
 * Copyright (C) 2026 morfredus
 * SPDX-License-Identifier: GPL-3.0-only
 */

#include "Backend.h"

#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonValue>
#include <QNetworkAccessManager>
#include <QNetworkDatagram>
#include <QNetworkReply>
#include <QSettings>
#include <QTimer>
#include <QUdpSocket>
#include <QUrl>

Backend::Backend(quint16 beaconPort, QObject* parent)
    : QObject(parent), m_nam(new QNetworkAccessManager(this)) {
    QSettings s;
    m_room = s.value("room").toString();
    m_address = s.value("address").toString();
    // Dernier morfIoT qui a repondu : essaye tout de suite, sans attendre son annonce. La
    // premiere annonce entendue le remplace (le serveur a pu changer d'adresse).
    m_discovered = s.value("last_url").toString();
    m_status = tr("Recherche de morfIoT...");

    if (beaconPort != 0) {
        m_socket = new QUdpSocket(this);
        if (m_socket->bind(QHostAddress::AnyIPv4, beaconPort,
                           QUdpSocket::ShareAddress | QUdpSocket::ReuseAddressHint)) {
            connect(m_socket, &QUdpSocket::readyRead, this, [this]() {
                while (m_socket->hasPendingDatagrams()) {
                    const QNetworkDatagram dg = m_socket->receiveDatagram();
                    onHeartbeat(dg.data(), dg.senderAddress().toString());
                }
            });
        }
    }
    auto* timer = new QTimer(this);
    connect(timer, &QTimer::timeout, this, &Backend::refresh);
    timer->start(3000);
    QTimer::singleShot(0, this, &Backend::refresh);
}

void Backend::onHeartbeat(const QByteArray& datagram, const QString& fromIp) {
    const QJsonObject o = QJsonDocument::fromJson(datagram).object();
    const int port = o.value("status_port").toInt();
    if (o.value("proto").toString() != QLatin1String("morfbeacon/1") || port <= 0 || port > 65535
        || !o.value("capabilities").toArray().contains(QJsonValue("iot_control")))
        return;
    QString ip = fromIp;
    if (ip.startsWith(QLatin1String("::ffff:")))
        ip = ip.mid(7);
    const QString url = QStringLiteral("http://%1:%2").arg(ip).arg(port);
    // Garder le premier morfIoT entendu tant qu'il parle : passer de l'un a
    // l'autre a chaque annonce ferait clignoter la liste.
    if (!m_discovered.isEmpty() && url != m_discovered && m_heard.isValid()
        && m_heard.secsTo(QDateTime::currentDateTime()) < 40)
        return;
    const bool first = m_discovered != url || !m_heard.isValid();
    m_discovered = url;
    m_heard = QDateTime::currentDateTime();
    if (first)
        refresh();
}

// L'adresse saisie l'emporte sur la decouverte.
QString Backend::baseUrl() const {
    if (m_address.isEmpty())
        return m_discovered;
    QString a = m_address.contains("://") ? m_address : "http://" + m_address;
    if (QUrl(a).port() < 0)
        a += ":8796";
    return a;
}

void Backend::setStatus(const QString& text, bool connected) {
    if (text == m_status && connected == m_connected)
        return;
    m_status = text;
    m_connected = connected;
    emit statusChanged();
}

void Backend::apply(const QJsonArray& devices) {
    m_all = devices;
    QStringList rooms;
    for (const QJsonValue v : devices) {
        const QString room = v.toObject().value("room").toString();
        if (!room.isEmpty() && !rooms.contains(room))
            rooms << room;
    }
    rooms.sort(Qt::CaseInsensitive);
    if (rooms != m_rooms) {
        m_rooms = rooms;
        emit roomsChanged();
    }
    m_model.update(m_all, m_room);
}

void Backend::refresh() {
    const QString base = baseUrl();
    if (base.isEmpty() || m_reading)
        return;
    m_reading = true;
    QNetworkRequest req{QUrl(base + "/api/v1/devices")};
    req.setTransferTimeout(4000);
    QNetworkReply* reply = m_nam->get(req);
    connect(reply, &QNetworkReply::finished, this, [this, reply, base]() {
        reply->deleteLater();
        m_reading = false;
        const QJsonDocument doc = QJsonDocument::fromJson(reply->readAll());
        if (reply->error() != QNetworkReply::NoError || !doc.object().contains("devices")) {
            setStatus(tr("morfIoT injoignable"), false);
            return;
        }
        if (m_address.isEmpty() && QSettings().value("last_url").toString() != base)
            QSettings().setValue("last_url", base);
        apply(doc.object().value("devices").toArray());
        if (!m_connected)
            setStatus(QString(), true);
    });
}

void Backend::command(const QString& ref, const QString& capability, const QVariant& value) {
    const QString base = baseUrl();
    if (base.isEmpty())
        return;
    QNetworkRequest req{QUrl(base + "/api/v1/devices/" + QUrl::toPercentEncoding(ref) + "/commands")};
    req.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");
    req.setTransferTimeout(12000);
    // Une valeur nulle en QML (retour au programme) doit partir en JSON null.
    QJsonValue json = value.isNull() ? QJsonValue(QJsonValue::Null) : QJsonValue::fromVariant(value);
    if (value.userType() == qMetaTypeId<QJSValue>())
        json = QJsonValue::fromVariant(value.value<QJSValue>().toVariant());
    QNetworkReply* reply = m_nam->post(req, QJsonDocument(QJsonObject{
        {"capability", capability}, {"value", json}}).toJson(QJsonDocument::Compact));
    connect(reply, &QNetworkReply::finished, this, [this, reply]() {
        reply->deleteLater();
        const QString error = QJsonDocument::fromJson(reply->readAll()).object()
                                  .value("error").toString();
        if (reply->error() != QNetworkReply::NoError)
            setStatus(error.isEmpty() ? reply->errorString() : error, m_connected);
        else
            setStatus(QString(), true);
        refresh();
    });
}

void Backend::setRoom(const QString& room) {
    if (room == m_room)
        return;
    m_room = room;
    QSettings().setValue("room", room);
    m_model.update(m_all, m_room);
    emit roomChanged();
}

void Backend::setAddress(const QString& address) {
    if (address.trimmed() == m_address)
        return;
    m_address = address.trimmed();
    QSettings().setValue("address", m_address);
    setStatus(tr("Recherche de morfIoT..."), false);
    emit addressChanged();
    refresh();
}
