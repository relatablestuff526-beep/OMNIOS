import Foundation
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import ImageIO

public struct ImageHistogram {
    public let red: [Int]
    public let green: [Int]
    public let blue: [Int]
    public let luminance: [Int]
}

public enum ImageEngine {
    private static let ciContext = CIContext(options: nil)

    public static func resize(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let longest = max(size.width, size.height)
        guard longest > maxDimension, longest > 0 else { return image }
        let scale = maxDimension / longest
        let target = CGSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
        let renderer = UIGraphicsImageRenderer(size: target)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    public static func adjustColor(_ image: UIImage, brightness: Double = 0, contrast: Double = 1, saturation: Double = 1) -> UIImage {
        guard let ciImage = CIImage(image: image) else { return image }
        let filter = CIFilter.colorControls()
        filter.inputImage = ciImage
        filter.brightness = Float(brightness)
        filter.contrast = Float(contrast)
        filter.saturation = Float(saturation)
        guard let out = filter.outputImage,
              let cg = ciContext.createCGImage(out, from: out.extent) else { return image }
        return UIImage(cgImage: cg)
    }

    public static func computeHistogram(for image: UIImage, bins: Int = 32) -> ImageHistogram {
        let b = max(4, min(256, bins))
        var r = [Int](repeating: 0, count: b)
        var g = [Int](repeating: 0, count: b)
        var bl = [Int](repeating: 0, count: b)
        var l = [Int](repeating: 0, count: b)

        let thumb = resize(image, maxDimension: 160)
        guard let cg = thumb.cgImage else { return ImageHistogram(red: r, green: g, blue: bl, luminance: l) }
        let w = cg.width, h = cg.height
        var pixels = [UInt8](repeating: 0, count: w * h * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(data: &pixels, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return ImageHistogram(red: r, green: g, blue: bl, luminance: l)
        }
        ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))

        let scale = Double(b) / 256.0
        for i in stride(from: 0, to: pixels.count, by: 4) {
            let rv = Int(Double(pixels[i]) * scale)
            let gv = Int(Double(pixels[i + 1]) * scale)
            let bv = Int(Double(pixels[i + 2]) * scale)
            let lum = 0.2126 * Double(pixels[i]) + 0.7152 * Double(pixels[i + 1]) + 0.0722 * Double(pixels[i + 2])
            let lv = Int(lum * scale)
            r[min(b - 1, rv)] += 1
            g[min(b - 1, gv)] += 1
            bl[min(b - 1, bv)] += 1
            l[min(b - 1, lv)] += 1
        }
        return ImageHistogram(red: r, green: g, blue: bl, luminance: l)
    }

    public static func inspectMetadata(_ data: Data) -> [(key: String, value: String)] {
        guard let src = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [String: Any] else {
            return []
        }
        var rows: [(String, String)] = []
        for (k, v) in props.sorted(by: { $0.key < $1.key }) {
            if let dict = v as? [String: Any] {
                for (sk, sv) in dict.sorted(by: { $0.key < $1.key }).prefix(16) {
                    rows.append(("\(k).\(sk)", "\(sv)"))
                }
            } else {
                rows.append((k, "\(v)"))
            }
        }
        return rows
    }

    /// Strips EXIF/GPS/TIFF metadata by re-encoding clean pixel data via JPEG or PNG.
    public static func stripMetadata(from image: UIImage, asPNG: Bool = false, jpegQuality: Double = 0.90) -> Data? {
        asPNG ? image.pngData() : image.jpegData(compressionQuality: jpegQuality)
    }
}
