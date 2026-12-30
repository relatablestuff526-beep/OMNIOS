import Foundation
import CoreText
import PDFKit
import UIKit

public enum PDFEngine {
    /// Generates a cleanly styled multi-page PDF document from title, subtitle, and text body.
    public static func createTextPDF(title: String, subtitle: String = "", body: String, footer: String = "Generated offline by OMNIOS") -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter 72 dpi
        let margin: CGFloat = 48
        let contentWidth = pageRect.width - margin * 2
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { ctx in
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 22, weight: .bold),
                .foregroundColor: UIColor(red: 0.04, green: 0.14, blue: 0.12, alpha: 1.0)
            ]
            let subAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11, weight: .medium),
                .foregroundColor: UIColor.darkGray
            ]
            let bodyAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11, weight: .regular),
                .foregroundColor: UIColor.black
            ]
            let footerAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9, weight: .regular),
                .foregroundColor: UIColor.gray
            ]

            let fullBody = NSAttributedString(string: body, attributes: bodyAttrs)
            let framesetter = CTFramesetterCreateWithAttributedString(fullBody)
            var currentIndex = 0
            var pageNum = 1

            repeat {
                ctx.beginPage()
                var y: CGFloat = margin

                // Accent bar
                UIColor(red: 0.02, green: 0.59, blue: 0.41, alpha: 1.0).setFill()
                UIRectFill(CGRect(x: margin, y: y, width: 42, height: 4))
                y += 12

                if pageNum == 1 {
                    let tRect = CGRect(x: margin, y: y, width: contentWidth, height: 34)
                    (title as NSString).draw(in: tRect, withAttributes: titleAttrs)
                    y += 32
                    if !subtitle.isEmpty {
                        (subtitle as NSString).draw(in: CGRect(x: margin, y: y, width: contentWidth, height: 20), withAttributes: subAttrs)
                        y += 22
                    }
                    UIColor.lightGray.withAlphaComponent(0.5).setFill()
                    UIRectFill(CGRect(x: margin, y: y, width: contentWidth, height: 0.75))
                    y += 14
                }

                let textHeight = pageRect.height - y - margin - 24
                let flip = ctx.cgContext
                flip.saveGState()
                flip.textMatrix = .identity
                flip.translateBy(x: 0, y: pageRect.height)
                flip.scaleBy(x: 1.0, y: -1.0)
                let flippedRect = CGRect(x: margin, y: margin + 24, width: contentWidth, height: textHeight)
                let path = CGPath(rect: flippedRect, transform: nil)
                let frame = CTFramesetterCreateFrame(framesetter, CFRangeMake(currentIndex, 0), path, nil)
                CTFrameDraw(frame, flip)
                let visibleRange = CTFrameGetVisibleStringRange(frame)
                flip.restoreGState()

                let footLine = "\(footer)  ·  Page \(pageNum)"
                (footLine as NSString).draw(in: CGRect(x: margin, y: pageRect.height - margin + 6, width: contentWidth, height: 16), withAttributes: footerAttrs)

                let advance = max(visibleRange.length, 0)
                if advance == 0 { break }
                currentIndex += advance
                pageNum += 1
            } while currentIndex < fullBody.length
        }
    }

    /// Generates a formatted tabular PDF report.
    public static func createTablePDF(title: String, subtitle: String, headers: [String], rows: [[String]]) -> Data {
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792)
        let margin: CGFloat = 36
        let contentWidth = pageRect.width - margin * 2
        let colCount = max(1, headers.count)
        let colWidth = contentWidth / CGFloat(colCount)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

        return renderer.pdfData { ctx in
            var page = 1
            var y: CGFloat = margin

            func startPage() {
                ctx.beginPage()
                y = margin
                UIColor(red: 0.02, green: 0.59, blue: 0.41, alpha: 1.0).setFill()
                UIRectFill(CGRect(x: margin, y: y, width: 38, height: 4))
                y += 10
                let titleAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 18), .foregroundColor: UIColor.black]
                (title as NSString).draw(in: CGRect(x: margin, y: y, width: contentWidth, height: 24), withAttributes: titleAttrs)
                y += 24
                let subAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 10), .foregroundColor: UIColor.darkGray]
                ("\(subtitle)  ·  Page \(page)" as NSString).draw(in: CGRect(x: margin, y: y, width: contentWidth, height: 16), withAttributes: subAttrs)
                y += 20

                UIColor(red: 0.90, green: 0.95, blue: 0.93, alpha: 1.0).setFill()
                UIRectFill(CGRect(x: margin, y: y, width: contentWidth, height: 22))
                let hdrAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 8.5), .foregroundColor: UIColor(red: 0.02, green: 0.42, blue: 0.30, alpha: 1.0)]
                for (i, h) in headers.enumerated() {
                    (h.uppercased() as NSString).draw(in: CGRect(x: margin + CGFloat(i) * colWidth + 4, y: y + 5, width: colWidth - 8, height: 14), withAttributes: hdrAttrs)
                }
                y += 24
            }

            startPage()
            let cellAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 8.5), .foregroundColor: UIColor.black]
            for (rowIdx, row) in rows.enumerated() {
                if y > pageRect.height - margin - 26 {
                    page += 1
                    startPage()
                }
                if rowIdx % 2 == 1 {
                    UIColor(white: 0.96, alpha: 1.0).setFill()
                    UIRectFill(CGRect(x: margin, y: y, width: contentWidth, height: 18))
                }
                for (i, cell) in row.prefix(colCount).enumerated() {
                    (cell as NSString).draw(in: CGRect(x: margin + CGFloat(i) * colWidth + 4, y: y + 3, width: colWidth - 8, height: 14), withAttributes: cellAttrs)
                }
                y += 18
            }
        }
    }

    public static func merge(documents: [PDFDocument]) -> Data? {
        let output = PDFDocument()
        var index = 0
        for doc in documents {
            for p in 0..<doc.pageCount {
                if let page = doc.page(at: p) {
                    output.insert(page, at: index)
                    index += 1
                }
            }
        }
        return output.dataRepresentation()
    }

    public static func split(document: PDFDocument, range: ClosedRange<Int>) -> Data? {
        let output = PDFDocument()
        let lo = max(0, range.lowerBound - 1)
        let hi = min(document.pageCount - 1, range.upperBound - 1)
        guard lo <= hi else { return nil }
        var idx = 0
        for p in lo...hi {
            if let page = document.page(at: p) {
                output.insert(page, at: idx)
                idx += 1
            }
        }
        return output.dataRepresentation()
    }

    public static func extractText(from document: PDFDocument) -> String {
        (0..<document.pageCount).compactMap { document.page(at: $0)?.string }.joined(separator: "\n\n")
    }
}
