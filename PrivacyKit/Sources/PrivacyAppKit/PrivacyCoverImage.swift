#if canImport(CoreGraphics) && canImport(ImageIO)
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Creates an orientation-correct, opaque cover without carrying source metadata into ActivityKit.
enum PrivacyCoverImage {
    private static let maxBytes = 1200

    static func makeThumbnail(_ data: Data) async -> Data? {
        await Task.detached(priority: .userInitiated) { thumbnail(data) }.value
    }

    static func thumbnail(_ data: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary),
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, [
                  kCGImageSourceCreateThumbnailFromImageAlways: true,
                  kCGImageSourceThumbnailMaxPixelSize: 128,
                  kCGImageSourceCreateThumbnailWithTransform: true
              ] as CFDictionary)
        else { return nil }

        let side = min(image.width, image.height)
        guard side > 0,
              let cropped = image.cropping(to: CGRect(
                  x: CGFloat(image.width - side) / 2,
                  y: CGFloat(image.height - side) / 2,
                  width: CGFloat(side),
                  height: CGFloat(side)
              ))
        else { return nil }

        for size in [48, 40, 32, 24, 16, 12, 8] {
            guard let context = CGContext(
                data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ) else { return nil }
            context.setFillColor(gray: 0, alpha: 1)
            context.fill(CGRect(x: 0, y: 0, width: CGFloat(size), height: CGFloat(size)))
            context.interpolationQuality = .high
            context.draw(cropped, in: CGRect(x: 0, y: 0, width: CGFloat(size), height: CGFloat(size)))
            guard let normalized = context.makeImage() else { return nil }

            if let png = encode(normalized, type: UTType.png.identifier), png.count <= maxBytes { return png }
            if let jpeg = bestJPEG(normalized) { return jpeg }
        }
        return nil
    }

    private static func bestJPEG(_ image: CGImage) -> Data? {
        if let high = encode(image, type: UTType.jpeg.identifier, quality: 0.85), high.count <= maxBytes {
            return high
        }
        guard var best = encode(image, type: UTType.jpeg.identifier, quality: 0.05), best.count <= maxBytes else {
            return nil
        }
        var low = 0.05
        var high = 0.85
        for _ in 0 ..< 5 {
            let mid = (low + high) * 0.5
            if let candidate = encode(image, type: UTType.jpeg.identifier, quality: mid), candidate.count <= maxBytes {
                best = candidate
                low = mid
            } else {
                high = mid
            }
        }
        return best
    }

    private static func encode(_ image: CGImage, type: String, quality: Double? = nil) -> Data? {
        let result = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(result, type as CFString, 1, nil) else { return nil }
        var properties: [CFString: Any] = [kCGImageDestinationEmbedThumbnail: false]
        if let quality { properties[kCGImageDestinationLossyCompressionQuality] = quality }
        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        return CGImageDestinationFinalize(destination) ? result as Data : nil
    }
}
#endif
