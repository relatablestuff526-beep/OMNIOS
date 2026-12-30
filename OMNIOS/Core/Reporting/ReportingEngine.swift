import Foundation

public enum ReportingEngine {
    // MARK: - CSV Export & Parsing

    public static func escapeCSVField(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return value
    }

    public static func makeCSV(headers: [String], rows: [[String]]) -> String {
        var lines: [String] = [headers.map(escapeCSVField).joined(separator: ",")]
        for row in rows {
            lines.append(row.map(escapeCSVField).joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }

    public static func parseCSV(_ input: String) -> [[String]] {
        var rows: [[String]] = []
        var row: [String] = []
        var field = ""
        var inQuotes = false
        let chars = Array(input)
        var i = 0

        while i < chars.count {
            let c = chars[i]
            if inQuotes {
                if c == "\"" {
                    if i + 1 < chars.count && chars[i + 1] == "\"" {
                        field.append("\"")
                        i += 1
                    } else {
                        inQuotes = false
                    }
                } else {
                    field.append(c)
                }
            } else {
                if c == "\"" {
                    inQuotes = true
                } else if c == "," {
                    row.append(field)
                    field = ""
                } else if c == "\n" || c == "\r" {
                    if c == "\r" && i + 1 < chars.count && chars[i + 1] == "\n" {
                        i += 1
                    }
                    row.append(field)
                    if row.contains(where: { !$0.isEmpty }) {
                        rows.append(row)
                    }
                    row = []
                    field = ""
                } else {
                    field.append(c)
                }
            }
            i += 1
        }
        if !field.isEmpty || !row.isEmpty {
            row.append(field)
            if row.contains(where: { !$0.isEmpty }) {
                rows.append(row)
            }
        }
        return rows
    }

    // MARK: - Genuine OpenXML .xlsx Export (zero external deps, packaged via ArchiveEngine)

    private static func xmlEscape(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }

    private static func excelColumn(_ index: Int) -> String {
        var n = index
        var out = ""
        repeat {
            out = String(UnicodeScalar(65 + (n % 26))!) + out
            n = n / 26 - 1
        } while n >= 0
        return out
    }

    public static func makeXLSX(sheetName: String = "OMNIOS Report", headers: [String], rows: [[String]]) -> Data {
        let allRows = [headers] + rows
        var sheetRows = ""
        for (rIdx, row) in allRows.enumerated() {
            let rNum = rIdx + 1
            var cells = ""
            for (cIdx, raw) in row.enumerated() {
                let ref = "\(excelColumn(cIdx))\(rNum)"
                if rIdx > 0, let num = Double(raw), raw.rangeOfCharacter(from: CharacterSet(charactersIn: "0123456789.-").inverted) == nil, !raw.isEmpty {
                    cells += "<c r=\"\(ref)\"><v>\(num)</v></c>"
                } else {
                    cells += "<c r=\"\(ref)\" t=\"inlineStr\"><is><t>\(xmlEscape(raw))</t></is></c>"
                }
            }
            sheetRows += "<row r=\"\(rNum)\">\(cells)</row>"
        }

        let safeSheetName = xmlEscape(String(sheetName.prefix(31)))
        let contentTypes = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
          <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
          <Default Extension="xml" ContentType="application/xml"/>
          <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
          <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
        </Types>
        """
        let rootRels = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
        </Relationships>
        """
        let workbook = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
          <sheets><sheet name="\(safeSheetName)" sheetId="1" r:id="rId1"/></sheets>
        </workbook>
        """
        let wbRels = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
          <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
        </Relationships>
        """
        let sheet = """
        <?xml version="1.0" encoding="UTF-8" standalone="yes"?>
        <worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
          <sheetData>\(sheetRows)</sheetData>
        </worksheet>
        """

        return ArchiveEngine.createZip(entries: [
            ArchiveEngine.ZipEntry(name: "[Content_Types].xml", data: Data(contentTypes.utf8)),
            ArchiveEngine.ZipEntry(name: "_rels/.rels", data: Data(rootRels.utf8)),
            ArchiveEngine.ZipEntry(name: "xl/workbook.xml", data: Data(workbook.utf8)),
            ArchiveEngine.ZipEntry(name: "xl/_rels/workbook.xml.rels", data: Data(wbRels.utf8)),
            ArchiveEngine.ZipEntry(name: "xl/worksheets/sheet1.xml", data: Data(sheet.utf8))
        ])
    }

    public static func makeJSON(headers: [String], rows: [[String]]) -> String {
        let dicts: [[String: String]] = rows.map { row in
            var d: [String: String] = [:]
            for (i, h) in headers.enumerated() {
                d[h] = i < row.count ? row[i] : ""
            }
            return d
        }
        guard let data = try? JSONSerialization.data(withJSONObject: dicts, options: [.prettyPrinted, .sortedKeys]),
              let str = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return str
    }

    public static func makePDF(title: String, subtitle: String, headers: [String], rows: [[String]]) -> Data {
        PDFEngine.createTablePDF(title: title, subtitle: subtitle, headers: headers, rows: rows)
    }
}
