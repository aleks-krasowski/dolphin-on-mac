// SPDX-FileCopyrightText: 2026 Sebastian Lapuschkin
// SPDX-License-Identifier: GPL-3.0-or-later

#include "quicklookcreator.h"
#include "quicklook.h"

#include <KPluginFactory>
#include <QImage>
#include <QUrl>

K_PLUGIN_CLASS_WITH_JSON(QuickLookCreator, "quicklookthumbnail.json")

QuickLookCreator::QuickLookCreator(QObject *parent, const QVariantList &args)
    : KIO::ThumbnailCreator(parent, args)
{
}

KIO::ThumbnailResult QuickLookCreator::create(const KIO::ThumbnailRequest &request)
{
    const QUrl url = request.url();
    if (!url.isLocalFile()) {
        return KIO::ThumbnailResult::fail();
    }

    // The thumbnail worker scales the result down if it is larger than requested.
    const QImage image = quickLookThumbnail(url.toLocalFile(), request.targetSize());
    if (image.isNull()) {
        return KIO::ThumbnailResult::fail();
    }
    return KIO::ThumbnailResult::pass(image);
}

#include "quicklookcreator.moc"
