import SwiftUI
import SwiftData

public enum WeatherSection: String, CaseIterable, Identifiable {
    case atmosphere = "Atmosphere"
    case logs = "Obs & Storm"
    case clouds = "Clouds/SKYWARN"
    case aviation = "Aviation"
    case space = "Space/Orbits"
    public var id: String { rawValue }
}

public struct WeatherCommandView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \WeatherObservationRecord.observedAt, order: .reverse) private var obs: [WeatherObservationRecord]
    @Query(sort: \DomainLogRecord.timestamp, order: .reverse) private var domainLogs: [DomainLogRecord]

    @State private var section: WeatherSection
    @State private var tempF: Double = 78
    @State private var rh: Double = 62
    @State private var windMPH: Double = 14
    @State private var elevationFT: Double = 640
    @State private var altimeterInHg: Double = 29.88
    @State private var runwayDeg: Double = 270
    @State private var windDirDeg: Double = 310

    // Obs log input
    @State private var stationName = ""
    @State private var cloudCover = "Cumulonimbus"
    @State private var isStorm = false
    @State private var obsNotes = ""
    @State private var metarInput = "KDTW 301253Z 31014G22KT 10SM FEW045 SCT110 02/M06 A2992"

    // Space
    @State private var orbitAltKM: Double = 408
    @State private var targetAltKM: Double = 35786

    public init(initialSection: WeatherSection = .atmosphere) {
        self._section = State(initialValue: initialSection)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: OMNIOSSpacing.lg) {
                OMNIOSModuleHeader(
                    title: "Weather, Aviation & Space",
                    subtitle: "Atmospheric physics, manual observation logs, SKYWARN prep, METAR decoder & orbital mechanics.",
                    icon: "cloud.bolt.rain.fill",
                    personality: DivisionSector.atmospheric.personality,
                    provenance: .calculated,
                    divisionLabel: "DIV 02 · 22 · 33"
                )
                DisclaimerBanner(
                    icon: "wifi.slash",
                    text: "Strict offline mode: OMNIOS does NOT fabricate live weather, radar, or satellite feeds. All calculations use your inputs and meteorological equations; logs are user-entered. Not certified aviation navigation.",
                    accent: OMNIOSColors.cyan
                )

                OMNIOSSegmentedControl(items: WeatherSection.allCases, selection: $section, accent: OMNIOSColors.cyan) { $0.rawValue }

                switch section {
                case .atmosphere: atmosphereCalc
                case .logs: obsLogsSection
                case .clouds: cloudsAndSkywarn
                case .aviation: aviationSection
                case .space: spaceSection
                }
                Spacer(minLength: 36)
            }
            .padding(OMNIOSSpacing.screenHorizontal)
        }
    }

    private var atmosphereCalc: some View {
        let tempC = (tempF - 32) * 5.0 / 9.0
        let dpC = AtmosphericMath.dewPointC(tempC: tempC, relativeHumidity: rh)
        let dpF = dpC * 9.0 / 5.0 + 32
        let wbC = AtmosphericMath.wetBulbC(tempC: tempC, rh: rh)
        let hiF = AtmosphericMath.heatIndexF(tempF: tempF, rh: rh)
        let wcF = AtmosphericMath.windChillF(tempF: tempF, windMPH: windMPH)
        let paFT = AtmosphericMath.pressureAltitudeFT(elevationFT: elevationFT, altimeterInHg: altimeterInHg)
        let daFT = AtmosphericMath.densityAltitudeFT(pressureAltitudeFT: paFT, oatC: tempC)
        let hPa = altimeterInHg * 33.86389

        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(spacing: OMNIOSSpacing.md) {
                    OMNIOSSliderRow("Air Temperature", value: $tempF, in: -20...120, format: "%.0f", unit: "°F", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Relative Humidity", value: $rh, in: 5...100, format: "%.0f", unit: "%", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Wind Speed", value: $windMPH, in: 0...120, format: "%.0f", unit: " mph", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Altimeter / Pressure", value: $altimeterInHg, in: 28.0...31.0, step: 0.01, format: "%.2f", unit: " inHg", accent: OMNIOSColors.cyan)
                    OMNIOSSliderRow("Field Elevation", value: $elevationFT, in: -200...14000, format: "%.0f", unit: " ft", accent: OMNIOSColors.cyan)
                }
            }
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                OMNIOSMetricTile(label: "Dew Point", value: String(format: "%.1f°F", dpF), detail: String(format: "%.1f°C (Magnus)", dpC), accent: OMNIOSColors.cyan)
                OMNIOSMetricTile(label: "Wet-Bulb", value: String(format: "%.1f°C", wbC), detail: "Stull empirical", accent: OMNIOSColors.teal)
                OMNIOSMetricTile(label: "Heat Index", value: String(format: "%.1f°F", hiF), detail: "NOAA Rothfusz", accent: OMNIOSColors.amber)
                OMNIOSMetricTile(label: "Wind Chill", value: String(format: "%.1f°F", wcF), detail: "NWS (≤50°F)", accent: OMNIOSColors.indigo)
                OMNIOSMetricTile(label: "Density Alt", value: String(format: "%.0f ft", daFT), detail: String(format: "PA %.0f ft", paFT), accent: OMNIOSColors.violet)
                OMNIOSMetricTile(label: "Pressure", value: String(format: "%.1f hPa", hPa), detail: String(format: "%.2f inHg", altimeterInHg), accent: OMNIOSColors.accent)
            }
        }
    }

    private var obsLogsSection: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard {
                VStack(spacing: 8) {
                    TextField("Station / Location name", text: $stationName).textFieldStyle(.roundedBorder)
                    TextField("Notes (hail, gust, cloud base...)", text: $obsNotes).textFieldStyle(.roundedBorder)
                    Toggle("Flag as Severe / Storm Log", isOn: $isStorm).tint(OMNIOSColors.coral)
                    OMNIOSButton("Log Observation", icon: "plus.circle.fill", accent: OMNIOSColors.cyan) {
                        let tempC = (tempF - 32) * 5.0 / 9.0
                        modelContext.insert(WeatherObservationRecord(
                            stationName: stationName.isEmpty ? "Local Station" : stationName,
                            temperatureC: tempC,
                            humidityPercent: rh,
                            pressureHPa: altimeterInHg * 33.86389,
                            windSpeedMS: windMPH * 0.44704,
                            windDirDeg: windDirDeg,
                            cloudCover: cloudCover,
                            isStormLog: isStorm,
                            notes: obsNotes
                        ))
                        stationName = ""; obsNotes = ""
                        try? modelContext.save()
                    }
                }
            }
            if !obs.isEmpty {
                OMNIOSCard {
                    OMNIOSSectionHeader("Recorded Temperature Trend", eyebrow: "Local Logs")
                    OMNIOSAreaChart(points: obs.prefix(12).reversed().map { OMNIOSChartPoint(label: $0.observedAt.formatted(date: .omitted, time: .shortened), value: $0.temperatureC * 9 / 5 + 32) }, accent: OMNIOSColors.cyan)
                }
            }
            ForEach(obs) { o in
                OMNIOSCard(accent: o.isStormLog ? OMNIOSColors.coral : OMNIOSColors.cyan, padding: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(o.stationName).font(OMNIOSTypography.headline)
                            Spacer()
                            OMNIOSStatusPill(o.isStormLog ? "STORM" : "OBS", color: o.isStormLog ? OMNIOSColors.coral : OMNIOSColors.cyan)
                        }
                        Text(String(format: "%.1f°F · %.0f%% RH · %.1f hPa · %.1f mph", o.temperatureC * 9 / 5 + 32, o.humidityPercent, o.pressureHPa, o.windSpeedMS / 0.44704))
                            .font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                        if !o.notes.isEmpty { Text(o.notes).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary) }
                    }
                }
            }
        }
    }

    private var cloudsAndSkywarn: some View {
        VStack(alignment: .leading, spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.cyan) {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Cloud Classification Guide", eyebrow: "Reference")
                    ForEach(ReferenceLibrary.cloudTypes, id: \.name) { c in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(c.name).font(OMNIOSTypography.subheadline.weight(.semibold))
                                Spacer()
                                Text(c.level).font(OMNIOSTypography.caption2).foregroundStyle(OMNIOSColors.cyan)
                            }
                            Text(c.note).font(OMNIOSTypography.caption).foregroundStyle(OMNIOSColors.textSecondary)
                        }
                        OMNIOSDivider()
                    }
                }
            }
            if let ef = ReferenceLibrary.articles.first(where: { $0.id == "kb.efscale" }) {
                OMNIOSCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(ef.title).font(OMNIOSTypography.headline)
                        Text(ef.content).font(OMNIOSTypography.codeSmall).foregroundStyle(OMNIOSColors.textSecondary)
                    }
                }
            }
        }
    }

    private var aviationSection: some View {
        let comp = AtmosphericMath.windComponents(windSpeed: windMPH, windDirDeg: windDirDeg, runwayHeadingDeg: runwayDeg)
        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.indigo) {
                VStack(spacing: OMNIOSSpacing.sm) {
                    OMNIOSSectionHeader("Runway Crosswind Calculator", eyebrow: "Div 22")
                    OMNIOSSliderRow("Runway Heading", value: $runwayDeg, in: 10...360, step: 10, format: "%.0f", unit: "°", accent: OMNIOSColors.indigo)
                    OMNIOSSliderRow("Wind Direction", value: $windDirDeg, in: 0...360, step: 5, format: "%.0f", unit: "°", accent: OMNIOSColors.indigo)
                    OMNIOSSliderRow("Wind Speed", value: $windMPH, in: 0...80, format: "%.0f", unit: " kt", accent: OMNIOSColors.indigo)
                    HStack(spacing: 10) {
                        OMNIOSMetricTile(label: "Crosswind", value: String(format: "%.1f kt", abs(comp.crosswind)), detail: comp.crosswind >= 0 ? "From Right" : "From Left", accent: OMNIOSColors.amber)
                        OMNIOSMetricTile(label: comp.headwind >= 0 ? "Headwind" : "Tailwind", value: String(format: "%.1f kt", abs(comp.headwind)), accent: comp.headwind >= 0 ? OMNIOSColors.accent : OMNIOSColors.coral)
                    }
                }
            }
            OMNIOSCard {
                VStack(alignment: .leading, spacing: 8) {
                    OMNIOSSectionHeader("Offline METAR Token Decoder", eyebrow: "Educational")
                    TextField("Paste METAR string...", text: $metarInput)
                        .font(OMNIOSTypography.codeSmall).textFieldStyle(.roundedBorder)
                    let decoded = decodeMETAR(metarInput)
                    OMNIOSDataTable(headers: ["Token", "Meaning"], rows: decoded, accent: OMNIOSColors.cyan)
                }
            }
            OMNIOSCard {
                HStack {
                    Text("Flight Logs: \(domainLogs.filter { $0.domain == "Flight" }.count)").font(OMNIOSTypography.subheadline)
                    Spacer()
                    OMNIOSButton("Log Quick Flight", compact: true) {
                        modelContext.insert(DomainLogRecord(domain: "Flight", title: "Flight Entry (\(Int(runwayDeg))°)", subtitle: "Wind \(Int(windDirDeg))°/\(Int(windMPH))kt", numericValue: elevationFT, unit: "ft"))
                        try? modelContext.save()
                    }
                }
            }
        }
    }

    private func decodeMETAR(_ raw: String) -> [[String]] {
        let tokens = raw.uppercased().split(separator: " ").map(String.init)
        return tokens.map { tok in
            if tok.count == 4 && tok.allSatisfy(\.isLetter) && tok != "AUTO" && tok != "RMK" {
                return [tok, "ICAO Station / Modifier"]
            }
            if tok.hasSuffix("Z") && tok.count == 7 { return [tok, "Day \(tok.prefix(2)), \(tok.dropFirst(2).prefix(2)):\(tok.dropFirst(4).prefix(2)) UTC"] }
            if tok.hasSuffix("KT") { return [tok, "Wind: dir/speed/gust in knots"] }
            if tok.hasSuffix("SM") { return [tok, "Visibility: \(tok.dropLast(2)) statute miles"] }
            if tok.hasPrefix("A") && tok.count == 5 { return [tok, "Altimeter: \(tok.dropFirst().prefix(2)).\(tok.dropFirst(3)) inHg"] }
            if tok.hasPrefix("Q") && tok.count == 5 { return [tok, "QNH Pressure: \(tok.dropFirst()) hPa"] }
            if tok.hasPrefix("FEW") || tok.hasPrefix("SCT") || tok.hasPrefix("BKN") || tok.hasPrefix("OVC") {
                return [tok, "Cloud layer \(tok.prefix(3)) base ~\(Int(tok.dropFirst(3)) ?? 0)00 ft AGL"]
            }
            if tok.contains("/") { return [tok, "Temperature / Dew Point (°C, M=minus)"] }
            return [tok, "METAR group"]
        }
    }

    private var spaceSection: some View {
        let vCirc = SpaceMath.circularOrbitVelocityMS(altitudeKM: orbitAltKM) / 1000.0
        let vEsc = SpaceMath.escapeVelocityMS(altitudeKM: orbitAltKM) / 1000.0
        let period = SpaceMath.orbitalPeriodMinutes(altitudeKM: orbitAltKM)
        let hohmann = SpaceMath.hohmannDeltaVMS(alt1KM: orbitAltKM, alt2KM: targetAltKM)
        let jd = SpaceMath.julianDate(date: Date())

        return VStack(spacing: OMNIOSSpacing.md) {
            OMNIOSCard(accent: OMNIOSColors.violet) {
                VStack(spacing: OMNIOSSpacing.sm) {
                    OMNIOSSectionHeader("Earth Orbital Mechanics", eyebrow: "Div 33 · Calculated")
                    OMNIOSSliderRow("Orbit Altitude", value: $orbitAltKM, in: 160...40000, format: "%.0f", unit: " km", accent: OMNIOSColors.violet)
                    OMNIOSSliderRow("Hohmann Target", value: $targetAltKM, in: 200...42000, format: "%.0f", unit: " km", accent: OMNIOSColors.cyan)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        OMNIOSMetricTile(label: "Orbital Vel", value: String(format: "%.2f km/s", vCirc), accent: OMNIOSColors.violet)
                        OMNIOSMetricTile(label: "Escape Vel", value: String(format: "%.2f km/s", vEsc), accent: OMNIOSColors.cyan)
                        OMNIOSMetricTile(label: "Period", value: String(format: "%.1f min", period), detail: "Julian \(String(format: "%.2f", jd))", accent: OMNIOSColors.accent)
                        OMNIOSMetricTile(label: "Hohmann Δv", value: String(format: "%.0f m/s", hohmann.total), detail: "Δv1 \(Int(hohmann.dv1)) · Δv2 \(Int(hohmann.dv2))", accent: OMNIOSColors.amber)
                    }
                }
            }
            OMNIOSCard {
                OMNIOSSectionHeader("Solar System Reference", eyebrow: "Offline Table")
                OMNIOSDataTable(
                    headers: ["Body", "Dist", "Radius", "Day", "Moons"],
                    rows: ReferenceLibrary.solarSystemPlanets.map { [$0.name, $0.distAU, $0.radiusKM, $0.day, $0.moons] },
                    accent: OMNIOSColors.violet
                )
            }
        }
    }
}
