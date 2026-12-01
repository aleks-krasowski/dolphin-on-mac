// SPDX-FileCopyrightText: 2026 Sebastian Lapuschkin
// SPDX-License-Identifier: GPL-3.0-or-later

#include "quicklook.h"

#include <memory>
#include <mutex>

#import <CoreGraphics/CoreGraphics.h>
#import <Foundation/Foundation.h>
#import <QuickLookThumbnailing/QuickLookThumbnailing.h>

namespace
{
// Shared between the caller and the completion handler, so a late callback
// after a timeout never writes into a destroyed stack frame.
struct PendingResult {
    std::mutex mutex;
    CGImageRef image = nullptr;
    ~PendingResult()
    {
        if (image) {
            CGImageRelease(image);
        }
    }
};

QImage toQImage(CGImageRef cgImage)
{
    const size_t width = CGImageGetWidth(cgImage);
    const size_t height = CGImageGetHeight(cgImage);
    if (width == 0 || height == 0) {
        return {};
    }

    QImage image(int(width), int(height), QImage::Format_ARGB32_Premultiplied);
    image.fill(Qt::transparent);

    CGColorSpaceRef colorSpace = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
    CGContextRef context = CGBitmapContextCreate(image.bits(), width, height, 8, size_t(image.bytesPerLine()), colorSpace,
                                                 kCGImageAlphaPremultipliedFirst | kCGBitmapByteOrder32Host);
    CGColorSpaceRelease(colorSpace);
    if (!context) {
        return {};
    }
    CGContextDrawImage(context, CGRectMake(0, 0, width, height), cgImage);
    CGContextRelease(context);
    return image;
}
}

QImage quickLookThumbnail(const QString &path, const QSize &size, int timeoutSeconds)
{
    if (path.isEmpty() || size.isEmpty()) {
        return {};
    }

    auto result = std::make_shared<PendingResult>();
    dispatch_semaphore_t done = dispatch_semaphore_create(0);

    @autoreleasepool {
        NSURL *fileUrl = [NSURL fileURLWithPath:path.toNSString()];
        QLThumbnailGenerationRequest *request =
            [[QLThumbnailGenerationRequest alloc] initWithFileAtURL:fileUrl
                                                               size:CGSizeMake(size.width(), size.height())
                                                              scale:1.0
                                                representationTypes:QLThumbnailGenerationRequestRepresentationTypeThumbnail];

        [[QLThumbnailGenerator sharedGenerator] generateBestRepresentationForRequest:request
                                                                   completionHandler:^(QLThumbnailRepresentation *representation, NSError *error) {
                                                                       if (representation && !error && representation.CGImage) {
                                                                           std::lock_guard<std::mutex> lock(result->mutex);
                                                                           result->image = CGImageRetain(representation.CGImage);
                                                                       }
                                                                       dispatch_semaphore_signal(done);
                                                                   }];
    }

    if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, int64_t(timeoutSeconds) * NSEC_PER_SEC)) != 0) {
        return {};
    }

    std::lock_guard<std::mutex> lock(result->mutex);
    return result->image ? toQImage(result->image) : QImage();
}
