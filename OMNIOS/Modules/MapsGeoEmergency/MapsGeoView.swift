import SwiftUI
import SwiftData
import CoreLocation

@MainActor
private final class OnDemandLocationHelper: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var coordinate: CLLocationCoordinate2D? = nil
    @Published var altitudeM: Double = 0
    @Published var headingDeg: Double? = nil
    @Published var statusNote: String = "Tap 'Read GPS Once' to request on-demand location."
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
    }

    func requestSingleFix() {
        statusNote = "Requesting permission / reading GPS..."
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
        if CLLocationManager.headingAvailable() {
            manager.startUpdatingHeading()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.last else { return }
        Task { @MainActor in
            self.coordinate = loc.coordinate
            self.altitudeM = loc.altitude
            self.statusNote = "Fix acquired (±\(Int(loc.horizontalAccuracy))m)."
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        let deg = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
        Task { @MainActor in self.headingDeg = deg }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.statusNote = "Location unavailable: \(error.localizedDescription)" }
    }
}

public struct MapsGeoView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LocationBookmarkRecord.createdAt, order: .reverse) private var bookmarks: [LocationBookmarkRecord]
    @StateObject private var locHelper = OnDemandLocationHelper()

    @State private var lat1 = "42.3314"
    @State private var lon1 = "-83.0458"
    @State private var lat2 = "41.8781"
    @State private var lon2 = "-87.6298"
    @State private var wpName = ""
    @State private var exportPreview = ""

    public init() {}

    public var body: some View {
        let aLat = Double(lat1) ?? 0, aLon = Double(lon1) ?? 0
        let bLat = Double(lat2) ?? 0, bLon = Double(lon2) ?? 0
        let distKM = GeodesicMath.haversineMeters(lat1: aLat, lon1: aLon, lat2: bLat, lon2: bLon) / 1000.0
        let bearing = GeodesicMath.initialBearingDeg(lat1: aLat, lon1: aLon, lat2: bLat, lon2: bLon)

        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Maps, Geo & Navigation",
                    subtitle: "Offline DD/DMS/UTM converter, geodesic distance/bearing, GPS/compass & GPX/KML/GeoJSON.",
                    icon: "location.north.circle.fill",
                    personality: DivisionSector.field.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 06 · 34"
                )
                DisclaimerBanner(text: "Offline coordinate utilities — OMNIOS does not fabricate routing, traffic, or map tiles.", accent: OMNIOSColors.amber)

                OMNIOSCard(accent: OMNIOSColors.amber) {
                    VStack(alignment: .leading, spacing: 8) {
                        OMNIOSSectionHeader("On-Demand GPS & Compass", eyebrow: "CoreLocation")
                        Text(locHelper.statusNote).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                        if let c = locHelper.coordinate {
                            Text(String(format: "%.6f, %.6f · Alt %.1fm", c.latitude, c.longitude, locHelper.altitudeM))
                                .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.accent)
                            Text("UTM: \(GeodesicMath.toUTM(lat: c.latitude, lon: c.longitude))")
                                .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.cyan)
                        }
                        if let h = locHelper.headingDeg {
                            Text(String(format: "Compass Heading: %.0f°", h)).font(OMNIOSTypography.metricSmall).foregroundStyle(OMNIOSColors.amber)
                        }
                        OMNIOSButton("Read GPS Once", icon: "location.fill", compact: true, accent: OMNIOSColors.amber) {
                            locHelper.requestSingleFix()
                        }
                    }
                }

                OMNIOSCard {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Geodesic Distance, Bearing & Formats")
                        HStack {
                            TextField("Lat 1", text: $lat1).keyboardType(.numbersAndPunctuation).textFieldStyle(.roundedBorder)
                            TextField("Lon 1", text: $lon1).keyboardType(.numbersAndPunctuation).textFieldStyle(.roundedBorder)
                        }
                        HStack {
                            TextField("Lat 2", text: $lat2).keyboardType(.numbersAndPunctuation).textFieldStyle(.roundedBorder)
                            TextField("Lon 2", text: $lon2).keyboardType(.numbersAndPunctuation).textFieldStyle(.roundedBorder)
                        }
                        HStack(spacing: 8) {
                            OMNIOSMetricTile(label: "Distance", value: String(format: "%.2f km", distKM), detail: String(format: "%.2f NM", distKM / 1.852), accent: OMNIOSColors.amber)
                            OMNIOSMetricTile(label: "Bearing", value: String(format: "%.1f°", bearing), detail: "Initial true", accent: OMNIOSColors.cyan)
                        }
                        Text("A DMS: \(GeodesicMath.toDMS(aLat, isLatitude: true)), \(GeodesicMath.toDMS(aLon, isLatitude: false))")
                            .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                        Text("A UTM: \(GeodesicMath.toUTM(lat: aLat, lon: aLon))")
                            .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                    }
                }

                OMNIOSCard {
                    VStack(spacing: 8) {
                        OMNIOSSectionHeader("Waypoints & GPX / KML / GeoJSON")
                        HStack {
                            TextField("Waypoint name", text: $wpName).textFieldStyle(.roundedBorder)
                            OMNIOSButton("Save A", compact: true) {
                                modelContext.insert(LocationBookmarkRecord(name: wpName.isEmpty ? "Waypoint" : wpName, latitude: aLat, longitude: aLon, elevationMeters: locHelper.altitudeM))
                                wpName = ""
                                try? modelContext.save()
                            }
                        }
                        ForEach(bookmarks) { b in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(b.name).font(OMNIOSTypography.subheadline.weight(.semibold))
                                    Text(String(format: "%.5f, %.5f", b.latitude, b.longitude)).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                                }
                                Spacer()
                                Button("Del", role: .destructive) { modelContext.delete(b); try? modelContext.save() }.font(.caption)
                            }
                        }
                        HStack(spacing: 8) {
                            let wps = bookmarks.map { GeoWaypoint(name: $0.name, latitude: $0.latitude, longitude: $0.longitude, elevation: $0.elevationMeters) }
                            OMNIOSButton("GPX", kind: .secondary, compact: true) { exportPreview = DataTransferService.exportGPX(name: "OMNIOS Waypoints", waypoints: wps) }
                            OMNIOSButton("KML", kind: .secondary, compact: true) { exportPreview = DataTransferService.exportKML(name: "OMNIOS Waypoints", waypoints: wps) }
                            OMNIOSButton("GeoJSON", kind: .secondary, compact: true) { exportPreview = DataTransferService.exportGeoJSON(waypoints: wps) }
                        }
                        if !exportPreview.isEmpty {
                            Text(exportPreview.prefix(600)).font(OMNIOSTypography.codeSmall).textSelection(.enabled)
                                .padding(8).frame(maxWidth: .infinity, alignment: .leading)
                                .background(OMNIOSColors.surfaceRecessed, in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }
}
