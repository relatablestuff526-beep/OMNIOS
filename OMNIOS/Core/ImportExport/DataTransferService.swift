import Foundation

public struct GeoWaypoint: Identifiable {
    public let id = UUID()
    public let name: String
    public let latitude: Double
    public let longitude: Double
    public let elevation: Double
}

public enum DataTransferService {
    public static func exportGPX(name: String, waypoints: [GeoWaypoint]) -> String {
        let pts = waypoints.map { wp in
            """
              <wpt lat="\(String(format: "%.6f", wp.latitude))" lon="\(String(format: "%.6f", wp.longitude))">
                <ele>\(String(format: "%.1f", wp.elevation))</ele>
                <name>\(xmlEscape(wp.name))</name>
              </wpt>
            """
        }.joined(separator: "\n")
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <gpx version="1.1" creator="OMNIOS" xmlns="http://www.topografix.com/GPX/1/1">
          <metadata><name>\(xmlEscape(name))</name></metadata>
        \(pts)
        </gpx>
        """
    }

    public static func exportKML(name: String, waypoints: [GeoWaypoint]) -> String {
        let marks = waypoints.map { wp in
            """
                <Placemark>
                  <name>\(xmlEscape(wp.name))</name>
                  <Point><coordinates>\(String(format: "%.6f,%.6f,%.1f", wp.longitude, wp.latitude, wp.elevation))</coordinates></Point>
                </Placemark>
            """
        }.joined(separator: "\n")
        return """
        <?xml version="1.0" encoding="UTF-8"?>
        <kml xmlns="http://www.opengis.net/kml/2.2">
          <Document>
            <name>\(xmlEscape(name))</name>
        \(marks)
          </Document>
        </kml>
        """
    }

    public static func exportGeoJSON(waypoints: [GeoWaypoint]) -> String {
        let features: [[String: Any]] = waypoints.map { wp in
            [
                "type": "Feature",
                "properties": ["name": wp.name, "elevation_m": wp.elevation],
                "geometry": ["type": "Point", "coordinates": [wp.longitude, wp.latitude, wp.elevation]]
            ]
        }
        let collection: [String: Any] = ["type": "FeatureCollection", "features": features]
        guard let data = try? JSONSerialization.data(withJSONObject: collection, options: [.prettyPrinted, .sortedKeys]),
              let str = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return str
    }

    private static func xmlEscape(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
    }
}
