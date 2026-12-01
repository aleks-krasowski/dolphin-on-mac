// SPDX-FileCopyrightText: 2026 Sebastian Lapuschkin
// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <QImage>
#include <QSize>
#include <QString>

// Returns a Quick Look thumbnail of the file at `path` that fits into `size`
// (in pixels), or a null image if macOS cannot render a real thumbnail.
// Only "thumbnail" representations are accepted, never generic file icons,
// so Dolphin keeps its own icon when Quick Look has nothing better.
QImage quickLookThumbnail(const QString &path, const QSize &size, int timeoutSeconds = 20);
