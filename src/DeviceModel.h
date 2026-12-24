/*
 * morfDesktop
 * Copyright (C) 2026 morfredus
 * SPDX-License-Identifier: GPL-3.0-only
 */

#pragma once
#include <QAbstractListModel>
#include <QJsonArray>
#include <QJsonObject>
#include <QVariantMap>

// -----------------------------------------------------------------------------
// Liste des equipements affiches. Une relecture met les lignes a jour EN PLACE :
// reconstruire la liste couperait le curseur que le doigt est en train de tirer.
// -----------------------------------------------------------------------------
class DeviceModel : public QAbstractListModel {
    Q_OBJECT
public:
    using QAbstractListModel::QAbstractListModel;

    enum { DeviceRole = Qt::UserRole + 1 };

    int rowCount(const QModelIndex& parent = QModelIndex()) const override {
        return parent.isValid() ? 0 : m_rows.size();
    }
    QVariant data(const QModelIndex& index, int role) const override {
        if (role != DeviceRole || index.row() < 0 || index.row() >= m_rows.size())
            return {};
        return m_rows.at(index.row());
    }
    QHash<int, QByteArray> roleNames() const override { return {{DeviceRole, "device"}}; }

    // room vide : toutes les pieces.
    void update(const QJsonArray& devices, const QString& room) {
        QVector<QVariantMap> next;
        for (const QJsonValue v : devices) {
            const QVariantMap d = v.toObject().toVariantMap();
            if (room.isEmpty() || d.value("room").toString() == room)
                next.push_back(d);
        }
        bool sameShape = next.size() == m_rows.size();
        for (int i = 0; sameShape && i < next.size(); ++i)
            sameShape = next[i].value("id") == m_rows[i].value("id")
                        && next[i].value("capabilities") == m_rows[i].value("capabilities");
        if (!sameShape) {
            beginResetModel();
            m_rows = next;
            endResetModel();
            return;
        }
        for (int i = 0; i < next.size(); ++i) {
            if (next[i] == m_rows[i])
                continue;
            m_rows[i] = next[i];
            emit dataChanged(index(i), index(i), {DeviceRole});
        }
    }

private:
    QVector<QVariantMap> m_rows;
};
