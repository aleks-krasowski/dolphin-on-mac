// SPDX-FileCopyrightText: 2026 Sebastian Lapuschkin
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <KIO/ThumbnailCreator>

// KIO thumbnailer that asks macOS Quick Look for a thumbnail, so Dolphin shows
// the same previews as Finder for formats KDE has no thumbnailer for on macOS.
class QuickLookCreator : public KIO::ThumbnailCreator
{
    Q_OBJECT

public:
    QuickLookCreator(QObject *parent, const QVariantList &args);

    KIO::ThumbnailResult create(const KIO::ThumbnailRequest &request) override;
};
