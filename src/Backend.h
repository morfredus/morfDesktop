/*
 * morfDesktop
 * Copyright (C) 2026 morfredus
 * SPDX-License-Identifier: GPL-3.0-only
 */

#pragma once
#include <QDateTime>
#include <QJSValue>
#include <QJsonArray>
#include <QObject>
#include <QStringList>
#include "DeviceModel.h"

class QNetworkAccessManager;
class QUdpSocket;

// -----------------------------------------------------------------------------
// Backend : tout ce que le terminal sait faire. Client PUR de morfIoT : il le
// trouve par sa capacite "iot_control" (ou a l'adresse saisie), lit les
// equipements et envoie les commandes. Aucun protocole d'objet connecte ici.
// -----------------------------------------------------------------------------
class Backend : public QObject {
    Q_OBJECT
    Q_PROPERTY(DeviceModel* devices READ devices CONSTANT)
    Q_PROPERTY(QStringList rooms READ rooms NOTIFY roomsChanged)
    Q_PROPERTY(QString room READ room WRITE setRoom NOTIFY roomChanged)
    Q_PROPERTY(QString address READ address WRITE setAddress NOTIFY addressChanged)
    Q_PROPERTY(QString status READ status NOTIFY statusChanged)
    Q_PROPERTY(bool connected READ connected NOTIFY statusChanged)

public:
    // beaconPort = 0 : pas d'ecoute (tests).
    explicit Backend(quint16 beaconPort = 45454, QObject* parent = nullptr);

    DeviceModel* devices() { return &m_model; }
    QStringList  rooms() const { return m_rooms; }
    QString      room() const { return m_room; }
    QString      address() const { return m_address; }
    QString      status() const { return m_status; }
    bool         connected() const { return m_connected; }
    QString      baseUrl() const;

    void setRoom(const QString& room);
    void setAddress(const QString& address);

    Q_INVOKABLE void refresh();
    // Le direct d'une camera se lit dans le navigateur : Qt Quick n'a pas de WebRTC.
    Q_INVOKABLE QString liveUrl(const QString& ref) const {
        return baseUrl() + "/live.html#" + ref;
    }
    Q_INVOKABLE void command(const QString& ref, const QString& capability, const QVariant& value);

    // Exposee pour les tests : traite un datagramme morfBeacon.
    void onHeartbeat(const QByteArray& datagram, const QString& fromIp);

signals:
    void roomsChanged();
    void roomChanged();
    void addressChanged();
    void statusChanged();

private:
    void setStatus(const QString& text, bool connected);
    void apply(const QJsonArray& devices);

    DeviceModel            m_model;
    QNetworkAccessManager* m_nam;
    QUdpSocket*            m_socket = nullptr;
    QJsonArray             m_all;
    QStringList            m_rooms;
    QString                m_room, m_address, m_discovered, m_status;
    QDateTime              m_heard;
    bool                   m_connected = false;
    bool                   m_reading = false;
};
