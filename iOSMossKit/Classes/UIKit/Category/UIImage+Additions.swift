//
//  UIImage+Additions.swift
//  MOSS
//

import UIKit

public extension UIImage {
    var width: CGFloat { size.width }
    var height: CGFloat { size.height }

    /// Crop image with BezierPath
    func crop(_ path: UIBezierPath) -> UIImage? {
        let rect = CGRect(origin: CGPoint(), size: CGSize(width: size.width * scale, height: size.height * scale))
        UIGraphicsBeginImageContextWithOptions(rect.size, false, scale)

        UIColor.clear.setFill()
        UIRectFill(rect)
        path.addClip()
        draw(in: rect)

        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        let x = path.bounds.origin.x * scale
        let y = path.bounds.origin.y * scale
        let width = path.bounds.size.width * scale
        let height = path.bounds.size.height * scale
        guard let croppedImage = image?.cgImage?.cropping(to: CGRect(x: x, y: y, width: width, height: height)) else {
            return nil
        }
        return UIImage(cgImage: croppedImage, scale: scale, orientation: imageOrientation)
    }

    /// Scale the image to fill a specified size, maintaining aspect ratio.
    /// - Parameters:
    ///   - size: The target size to fill.
    ///   - scale: Optional scale factor (default is original image scale).
    /// - Returns: A new UIImage scaled to fill the specified size.
    ///
    /// ⚠️ Warning: Be cautious when using this with very large images, as memory usage can be significant and may cause OOM crashes.
    func scaleToFillSize(size: CGSize, scale: CGFloat = 0) -> UIImage? {
        if self.size == size {
            return self
        }
        let rect: CGRect
        let rendererSize: CGSize
        let isEqualRatio = size.width / size.height == width / height
        if isEqualRatio {
            rendererSize = size
            rect = CGRect(origin: .zero, size: size)
        } else {
            let scale = size.width / width
            var scaleHeight = scale * height
            var scaleWidth = size.width
            if scaleHeight < size.height {
                scaleWidth = size.height / scaleHeight * size.width
                scaleHeight = size.height
            }
            rendererSize = .init(width: scaleWidth, height: scaleHeight)
            rect = .init(origin: .zero, size: rendererSize)
        }

        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = scale == 0 ? self.scale : scale
        let renderer = UIGraphicsImageRenderer(size: rendererSize, format: format)
        let image = renderer.image { context in
            draw(in: rect)
        }
        return image
    }

    /// Scale the image by a specified factor.
    /// - Parameter toScale: The scaling factor to apply to the image dimensions.
    /// - Returns: A new UIImage scaled by the given factor.
    ///
    /// ⚠️ Warning: Be cautious when scaling high-resolution images, as memory usage can increase substantially and may lead to OOM crashes.
    func scaleImage(toScale: CGFloat) -> UIImage? {
        if toScale == 1 {
            return self
        }
        let format = UIGraphicsImageRendererFormat()
        format.opaque = false
        format.scale = scale
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: width * toScale, height: height * toScale), format: format)
        let image = renderer.image { context in
            draw(in: CGRect(x: 0, y: 0, width: width * toScale, height: height * toScale))
        }
        return image
    }

    /// Downscales the image to fit a target pixel size before encoding.
    /// - Parameter targetImageSize: The maximum pixel size. Nil or nonpositive dimensions leave the image unchanged.
    /// - Returns: The original image when it fits, or an aspect-fit image without upscaling.
    func resizedForTargetImageSize(_ targetImageSize: CGSize?) -> UIImage {
        guard let targetImageSize else { return self }
        guard targetImageSize.width > 0, targetImageSize.height > 0 else { return self }

        // Compare pixels so that @2x and @3x images are not measured as points.
        let sourcePixelSize = CGSize(width: size.width * scale, height: size.height * scale)
        guard sourcePixelSize.width > targetImageSize.width || sourcePixelSize.height > targetImageSize.height else {
            return self
        }

        // Keep both output pixel dimensions within the target size.
        let widthScale = targetImageSize.width / sourcePixelSize.width
        let heightScale = targetImageSize.height / sourcePixelSize.height
        let resizeScale = min(widthScale, heightScale)
        let outputSize = CGSize(
            width: max(1, floor(sourcePixelSize.width * resizeScale)),
            height: max(1, floor(sourcePixelSize.height * resizeScale))
        )

        // A scale of 1 makes the renderer size equal the output pixel size.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: outputSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: outputSize))
        }
    }

    // MARK: - Static Methods

    /// Create a circular image with the specified color and size.
    ///
    /// - Parameters:
    ///   - color: The color of the circle.
    ///   - size: The size of the resulting image.
    /// - Returns: A circular `UIImage` with the specified color and size.
    static func circularImage(with color: UIColor, size: CGSize) -> UIImage? {
        let rect = CGRect(origin: CGPoint.zero, size: size)

        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        guard let context = UIGraphicsGetCurrentContext() else { return nil }

        context.setFillColor(color.cgColor)
        context.fillEllipse(in: rect)

        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return image
    }

    /// Returns the image size from a local file URL without loading the image into memory.
    static func size(at url: URL) -> CGSize? {
        guard let imageSource = CGImageSourceCreateWithURL(url as CFURL, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? CGFloat,
              let height = properties[kCGImagePropertyPixelHeight] as? CGFloat else {
            return nil
        }
        return CGSize(width: width, height: height)
    }

    /// Efficient thumbnail loading: generate a resized image from a local URL to avoid high memory usage
    static func downsample(imageAt imageURL: URL, to pointSize: CGSize, scale: CGFloat) -> UIImage? {
        let imageSourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let imageSource = CGImageSourceCreateWithURL(imageURL as CFURL, imageSourceOptions) else {
            return nil
        }

        let maxDimensionInPixels = max(pointSize.width, pointSize.height) * scale
        let downsampleOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: Int(maxDimensionInPixels)
        ] as CFDictionary

        guard let downsampledImage = CGImageSourceCreateThumbnailAtIndex(imageSource, 0, downsampleOptions) else {
            return nil
        }

        return UIImage(cgImage: downsampledImage)
    }

    /// Convenience method: generate a thumbnail image from a URL
    static func thumbnail(from url: URL, maxPixel: CGFloat = 200) -> UIImage? {
        let size = CGSize(width: maxPixel, height: maxPixel)
        return downsample(imageAt: url, to: size, scale: UIScreen.main.scale)
    }

    static let queue = DispatchQueue(label: "com.moss.imageThumbnailQueue", qos: .userInitiated)
    /// Asynchronously generate a thumbnail image to avoid blocking the main thread
    static func thumbnailAsync(from url: URL, maxPixel: CGFloat = 200, completion: @escaping (UIImage?) -> Void) {
        queue.async {
            let size = CGSize(width: maxPixel, height: maxPixel)
            let image = downsample(imageAt: url, to: size, scale: UIScreen.main.scale)
            DispatchQueue.main.async {
                completion(image)
            }
        }
    }
}
