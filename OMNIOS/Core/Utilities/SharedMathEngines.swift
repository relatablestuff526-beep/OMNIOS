import Foundation

// MARK: - Atmospheric & Aviation Math (Div 2, 22)

public enum AtmosphericMath {
    /// Magnus-Tetens approximation for dew point (°C) given temperature (°C) and RH (1...100).
    public static func dewPointC(tempC: Double, relativeHumidity: Double) -> Double {
        let rh = max(0.1, min(100.0, relativeHumidity))
        let a = 17.625, b = 243.04
        let gamma = log(rh / 100.0) + (a * tempC) / (b + tempC)
        return (b * gamma) / (a - gamma)
    }

    public static func relativeHumidity(tempC: Double, dewPointC: Double) -> Double {
        let a = 17.625, b = 243.04
        let es = exp((a * tempC) / (b + tempC))
        let e = exp((a * dewPointC) / (b + dewPointC))
        return max(0, min(100, 100.0 * (e / es)))
    }

    /// NOAA Steadman/Rothfusz Heat Index (°F). Valid primarily for T >= 80°F and RH >= 40%.
    public static func heatIndexF(tempF: Double, rh: Double) -> Double {
        let r = max(0, min(100, rh))
        if tempF < 80 {
            return 0.5 * (tempF + 61.0 + ((tempF - 68.0) * 1.2) + (r * 0.094))
        }
        var hi = -42.379 + 2.04901523 * tempF + 10.14333127 * r
            - 0.22475541 * tempF * r - 0.00683783 * tempF * tempF
            - 0.05481717 * r * r + 0.00122874 * tempF * tempF * r
            + 0.00085282 * tempF * r * r - 0.00000199 * tempF * tempF * r * r
        if r < 13 && tempF >= 80 && tempF <= 112 {
            hi -= ((13.0 - r) / 4.0) * sqrt((17.0 - abs(tempF - 95.0)) / 17.0)
        } else if r > 85 && tempF >= 80 && tempF <= 87 {
            hi += ((r - 85.0) / 10.0) * ((87.0 - tempF) / 5.0)
        }
        return hi
    }

    /// NWS Wind Chill (°F). Applies for T <= 50°F and wind >= 3 mph.
    public static func windChillF(tempF: Double, windMPH: Double) -> Double {
        guard tempF <= 50 && windMPH >= 3 else { return tempF }
        let v = pow(windMPH, 0.16)
        return 35.74 + 0.6215 * tempF - 35.75 * v + 0.4275 * tempF * v
    }

    /// Stull (2011) empirical wet-bulb temperature (°C).
    public static func wetBulbC(tempC: Double, rh: Double) -> Double {
        let r = max(5, min(99, rh))
        return tempC * atan(0.151977 * pow(r + 8.313659, 0.5))
            + atan(tempC + r) - atan(r - 1.676331)
            + 0.00391838 * pow(r, 1.5) * atan(0.023101 * r) - 4.686035
    }

    /// Pressure Altitude (ft) given field elevation (ft) and altimeter setting (inHg).
    public static func pressureAltitudeFT(elevationFT: Double, altimeterInHg: Double) -> Double {
        elevationFT + (29.92126 - altimeterInHg) * 1000.0
    }

    /// Density Altitude (ft) using ISA standard lapse approximation.
    public static func densityAltitudeFT(pressureAltitudeFT: Double, oatC: Double) -> Double {
        let isaTempC = 15.0 - 0.0019812 * pressureAltitudeFT
        return pressureAltitudeFT + 120.0 * (oatC - isaTempC)
    }

    /// Runway crosswind and headwind components (same speed unit as windSpeed).
    public static func windComponents(windSpeed: Double, windDirDeg: Double, runwayHeadingDeg: Double) -> (crosswind: Double, headwind: Double) {
        let delta = (windDirDeg - runwayHeadingDeg) * Double.pi / 180.0
        return (windSpeed * sin(delta), windSpeed * cos(delta))
    }

    /// Dry adiabatic / user lapse rate temp at new altitude.
    public static func tempAtAltitude(baseTempC: Double, baseAltM: Double, targetAltM: Double, lapseCPerKM: Double = 6.5) -> Double {
        baseTempC - lapseCPerKM * ((targetAltM - baseAltM) / 1000.0)
    }
}

// MARK: - Geodesic & Navigation Math (Div 6, 34, 61, 62)

public enum GeodesicMath {
    private static let earthRadiusM = 6_371_008.8

    public static func haversineMeters(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let p1 = lat1 * .pi / 180, p2 = lat2 * .pi / 180
        let dp = (lat2 - lat1) * .pi / 180
        let dl = (lon2 - lon1) * .pi / 180
        let a = sin(dp / 2) * sin(dp / 2) + cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2)
        return earthRadiusM * 2 * atan2(sqrt(a), sqrt(max(0, 1 - a)))
    }

    public static func initialBearingDeg(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let p1 = lat1 * .pi / 180, p2 = lat2 * .pi / 180
        let dl = (lon2 - lon1) * .pi / 180
        let y = sin(dl) * cos(p2)
        let x = cos(p1) * sin(p2) - sin(p1) * cos(p2) * cos(dl)
        return (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
    }

    public static func destinationPoint(lat: Double, lon: Double, bearingDeg: Double, distanceMeters: Double) -> (lat: Double, lon: Double) {
        let dr = distanceMeters / earthRadiusM
        let b = bearingDeg * .pi / 180
        let p1 = lat * .pi / 180
        let l1 = lon * .pi / 180
        let p2 = asin(sin(p1) * cos(dr) + cos(p1) * sin(dr) * cos(b))
        let l2 = l1 + atan2(sin(b) * sin(dr) * cos(p1), cos(dr) - sin(p1) * sin(p2))
        return (p2 * 180 / .pi, l2 * 180 / .pi)
    }

    public static func toDMS(_ decimalDegrees: Double, isLatitude: Bool) -> String {
        let hemi = isLatitude ? (decimalDegrees >= 0 ? "N" : "S") : (decimalDegrees >= 0 ? "E" : "W")
        let absVal = abs(decimalDegrees)
        let d = Int(absVal)
        let mFloat = (absVal - Double(d)) * 60
        let m = Int(mFloat)
        let s = (mFloat - Double(m)) * 60
        return String(format: "%d° %02d' %05.2f\" %@", d, m, s, hemi)
    }

    /// Rough UTM zone & northing/easting (WGS84 transverse Mercator series).
    public static func toUTM(lat: Double, lon: Double) -> String {
        let zone = Int(floor((lon + 180.0) / 6.0)) + 1
        let letters = Array("CDEFGHJKLMNPQRSTUVWX")
        let bandIdx = max(0, min(letters.count - 1, Int((lat + 80.0) / 8.0)))
        let a = 6_378_137.0, e2 = 0.00669437999014, k0 = 0.9996
        let latRad = lat * .pi / 180
        let lonOrigin = Double((zone - 1) * 6 - 180 + 3) * .pi / 180
        let lonRad = lon * .pi / 180
        let n = a / sqrt(1 - e2 * sin(latRad) * sin(latRad))
        let t = tan(latRad) * tan(latRad)
        let c = (e2 / (1 - e2)) * cos(latRad) * cos(latRad)
        let aa = cos(latRad) * (lonRad - lonOrigin)
        let m = a * ((1 - e2/4 - 3*e2*e2/64) * latRad - (3*e2/8 + 3*e2*e2/32) * sin(2*latRad) + (15*e2*e2/256) * sin(4*latRad))
        let easting = k0 * n * (aa + (1 - t + c) * pow(aa, 3) / 6) + 500_000.0
        var northing = k0 * (m + n * tan(latRad) * (aa*aa/2 + (5 - t + 9*c + 4*c*c) * pow(aa, 4) / 24))
        if lat < 0 { northing += 10_000_000.0 }
        return String(format: "%d%@ %.0fE %.0fN", zone, String(letters[bandIdx]), easting, northing)
    }

    /// NOAA approximate local sunrise/sunset hour (UTC hours) for day-of-year and latitude/longitude.
    public static func approxSunriseSunsetUTC(dayOfYear: Int, lat: Double, lon: Double) -> (sunriseHourUTC: Double, sunsetHourUTC: Double)? {
        let gamma = 2.0 * .pi / 365.0 * Double(dayOfYear - 1)
        let eqtime = 229.18 * (0.000075 + 0.001868 * cos(gamma) - 0.032077 * sin(gamma) - 0.014615 * cos(2*gamma) - 0.040849 * sin(2*gamma))
        let decl = 0.006918 - 0.399912 * cos(gamma) + 0.070257 * sin(gamma) - 0.006758 * cos(2*gamma) + 0.000907 * sin(2*gamma)
        let latRad = lat * .pi / 180
        let cosHA = (cos(90.833 * .pi / 180) / (cos(latRad) * cos(decl))) - tan(latRad) * tan(decl)
        guard cosHA >= -1 && cosHA <= 1 else { return nil }
        let haDeg = acos(cosHA) * 180 / .pi
        let sunriseMin = 720.0 - 4.0 * (lon + haDeg) - eqtime
        let sunsetMin = 720.0 - 4.0 * (lon - haDeg) - eqtime
        return (sunriseMin / 60.0, sunsetMin / 60.0)
    }
}

// MARK: - Finance Math (Div 4, 24, 30)

public enum FinanceMath {
    public static func monthlyLoanPayment(principal: Double, annualRatePercent: Double, months: Int) -> Double {
        guard months > 0 else { return 0 }
        let r = (annualRatePercent / 100.0) / 12.0
        if r == 0 { return principal / Double(months) }
        return principal * (r * pow(1 + r, Double(months))) / (pow(1 + r, Double(months)) - 1)
    }

    public static func compoundFutureValue(principal: Double, monthlyContribution: Double, annualRatePercent: Double, years: Double, compoundsPerYear: Double = 12) -> Double {
        let r = annualRatePercent / 100.0
        let n = max(1, compoundsPerYear)
        let growth = pow(1 + r / n, n * years)
        if r == 0 {
            return principal + monthlyContribution * 12.0 * years
        }
        let monthlyRate = r / 12.0
        let months = years * 12.0
        let fvContrib = monthlyContribution * ((pow(1 + monthlyRate, months) - 1) / monthlyRate)
        return principal * growth + fvContrib
    }

    public static func marginAndMarkup(cost: Double, price: Double) -> (profit: Double, marginPercent: Double, markupPercent: Double) {
        let profit = price - cost
        let margin = price != 0 ? (profit / price) * 100 : 0
        let markup = cost != 0 ? (profit / cost) * 100 : 0
        return (profit, margin, markup)
    }

    public static func straightLineDepreciation(cost: Double, salvage: Double, lifeYears: Int) -> [(year: Int, expense: Double, bookValue: Double)] {
        guard lifeYears > 0 else { return [] }
        let annual = max(0, (cost - salvage) / Double(lifeYears))
        var book = cost
        return (1...lifeYears).map { yr in
            book = max(salvage, book - annual)
            return (yr, annual, book)
        }
    }
}

// MARK: - Radio / RF & Electronics Math (Div 16, 32)

public enum RFMath {
    public static let c = 299_792_458.0

    public static func wavelengthMeters(freqMHz: Double) -> Double {
        guard freqMHz > 0 else { return 0 }
        return c / (freqMHz * 1_000_000.0)
    }

    public static func halfWaveDipoleFeet(freqMHz: Double) -> Double {
        guard freqMHz > 0 else { return 0 }
        return 468.0 / freqMHz
    }

    public static func quarterWaveVerticalFeet(freqMHz: Double) -> Double {
        guard freqMHz > 0 else { return 0 }
        return 234.0 / freqMHz
    }

    public static func freeSpacePathLossDB(distanceKM: Double, freqMHz: Double) -> Double {
        guard distanceKM > 0, freqMHz > 0 else { return 0 }
        return 32.44 + 20.0 * log10(distanceKM) + 20.0 * log10(freqMHz)
    }

    public static func fresnelRadiusMeters(distanceKM: Double, freqGHz: Double) -> Double {
        guard distanceKM > 0, freqGHz > 0 else { return 0 }
        return 8.656 * sqrt(distanceKM / freqGHz)
    }

    public static func vswrToReturnLossDB(_ vswr: Double) -> Double {
        guard vswr > 1.0 else { return .infinity }
        let gamma = (vswr - 1.0) / (vswr + 1.0)
        return -20.0 * log10(gamma)
    }
}

// MARK: - Astronomy & Orbital Math (Div 18, 33)

public enum SpaceMath {
    private static let muEarth = 3.986004418e14 // m³/s²
    private static let rEarthM = 6_371_000.0

    public static func circularOrbitVelocityMS(altitudeKM: Double) -> Double {
        let r = rEarthM + max(0, altitudeKM) * 1000.0
        return sqrt(muEarth / r)
    }

    public static func escapeVelocityMS(altitudeKM: Double) -> Double {
        circularOrbitVelocityMS(altitudeKM: altitudeKM) * sqrt(2.0)
    }

    public static func orbitalPeriodMinutes(altitudeKM: Double) -> Double {
        let r = rEarthM + max(0, altitudeKM) * 1000.0
        let tSec = 2.0 * .pi * sqrt(pow(r, 3) / muEarth)
        return tSec / 60.0
    }

    public static func julianDate(date: Date) -> Double {
        date.timeIntervalSince1970 / 86400.0 + 2_440_587.5
    }

    public static func hohmannDeltaVMS(alt1KM: Double, alt2KM: Double) -> (dv1: Double, dv2: Double, total: Double) {
        let r1 = rEarthM + alt1KM * 1000.0
        let r2 = rEarthM + alt2KM * 1000.0
        let dv1 = sqrt(muEarth / r1) * (sqrt(2 * r2 / (r1 + r2)) - 1)
        let dv2 = sqrt(muEarth / r2) * (1 - sqrt(2 * r1 / (r1 + r2)))
        return (abs(dv1), abs(dv2), abs(dv1) + abs(dv2))
    }
}

// MARK: - Chemistry Molar Mass Parser (Div 46)

public enum ChemistryMath {
    public static func molarMass(formula: String) -> (mass: Double, breakdown: [(String, Int, Double)], error: String?) {
        let atomicWeights = Dictionary(uniqueKeysWithValues: ReferenceLibrary.elements.map { ($0.symbol, $0.atomicMass) })
        let chars = Array(formula.trimmingCharacters(in: .whitespaces))
        guard !chars.isEmpty else { return (0, [], "Enter a chemical formula such as H2O or Ca(OH)2.") }

        var idx = 0
        func parseGroup() throws -> [String: Int] {
            var counts: [String: Int] = [:]
            while idx < chars.count {
                let c = chars[idx]
                if c == ")" {
                    idx += 1
                    break
                } else if c == "(" {
                    idx += 1
                    let inner = try parseGroup()
                    let mult = parseNumber()
                    for (k, v) in inner { counts[k, default: 0] += v * mult }
                } else if c.isUppercase {
                    var sym = String(c)
                    idx += 1
                    if idx < chars.count && chars[idx].isLowercase {
                        sym.append(chars[idx]); idx += 1
                    }
                    guard atomicWeights[sym] != nil else {
                        throw NSError(domain: "Chem", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unknown element '\(sym)'."])
                    }
                    let mult = parseNumber()
                    counts[sym, default: 0] += mult
                } else if c.isWhitespace {
                    idx += 1
                } else {
                    throw NSError(domain: "Chem", code: 2, userInfo: [NSLocalizedDescriptionKey: "Unexpected character '\(c)'."])
                }
            }
            return counts
        }

        func parseNumber() -> Int {
            var s = ""
            while idx < chars.count && chars[idx].isNumber {
                s.append(chars[idx]); idx += 1
            }
            return Int(s) ?? 1
        }

        do {
            let counts = try parseGroup()
            var total = 0.0
            var rows: [(String, Int, Double)] = []
            for (sym, count) in counts.sorted(by: { $0.key < $1.key }) {
                let part = (atomicWeights[sym] ?? 0) * Double(count)
                total += part
                rows.append((sym, count, part))
            }
            return (total, rows, nil)
        } catch {
            return (0, [], error.localizedDescription)
        }
    }
}

// MARK: - Statistics & Regression (Div 8, 29, 58)

public struct DescriptiveStats {
    public let count: Int
    public let sum: Double
    public let mean: Double
    public let median: Double
    public let minVal: Double
    public let maxVal: Double
    public let variance: Double
    public let stdDev: Double
    public let q1: Double
    public let q3: Double
}

public struct LinearRegressionResult {
    public let slope: Double
    public let intercept: Double
    public let rSquared: Double
    public func predict(_ x: Double) -> Double { slope * x + intercept }
}

public enum StatisticsMath {
    public static func describe(_ values: [Double]) -> DescriptiveStats? {
        guard !values.isEmpty else { return nil }
        let sorted = values.sorted()
        let n = sorted.count
        let sum = sorted.reduce(0, +)
        let mean = sum / Double(n)
        let variance = n > 1 ? sorted.reduce(0) { $0 + pow($1 - mean, 2) } / Double(n - 1) : 0
        func percentile(_ p: Double) -> Double {
            if n == 1 { return sorted[0] }
            let pos = p * Double(n - 1)
            let lo = Int(floor(pos)), hi = Int(ceil(pos))
            return sorted[lo] + (sorted[hi] - sorted[lo]) * (pos - Double(lo))
        }
        return DescriptiveStats(
            count: n, sum: sum, mean: mean, median: percentile(0.5),
            minVal: sorted[0], maxVal: sorted[n - 1],
            variance: variance, stdDev: sqrt(variance),
            q1: percentile(0.25), q3: percentile(0.75)
        )
    }

    public static func linearRegression(xs: [Double], ys: [Double]) -> LinearRegressionResult? {
        let n = min(xs.count, ys.count)
        guard n >= 2 else { return nil }
        let xMean = xs.prefix(n).reduce(0, +) / Double(n)
        let yMean = ys.prefix(n).reduce(0, +) / Double(n)
        var num = 0.0, den = 0.0
        for i in 0..<n {
            num += (xs[i] - xMean) * (ys[i] - yMean)
            den += (xs[i] - xMean) * (xs[i] - xMean)
        }
        guard den != 0 else { return nil }
        let slope = num / den
        let intercept = yMean - slope * xMean
        let ssTot = ys.prefix(n).reduce(0) { $0 + pow($1 - yMean, 2) }
        let ssRes = (0..<n).reduce(0.0) { $0 + pow(ys[$1] - (slope * xs[$1] + intercept), 2) }
        let r2 = ssTot == 0 ? 1.0 : max(0, 1.0 - ssRes / ssTot)
        return LinearRegressionResult(slope: slope, intercept: intercept, rSquared: r2)
    }
}

// MARK: - Unit Converter (18 Categories, Div 8)

public struct UnitDef: Identifiable, Hashable {
    public let id: String
    public let name: String
    public let symbol: String
    public let factorToBase: Double
    public init(_ name: String, _ symbol: String, _ factorToBase: Double) {
        self.id = "\(name)-\(symbol)"
        self.name = name; self.symbol = symbol; self.factorToBase = factorToBase
    }
}

public enum UnitCategory: String, CaseIterable, Identifiable {
    case length = "Length", mass = "Mass", volume = "Volume", area = "Area", speed = "Speed"
    case pressure = "Pressure", energy = "Energy", power = "Power", data = "Digital Data", time = "Time"
    case temperature = "Temperature", angle = "Angle", force = "Force", torque = "Torque"
    case frequency = "Frequency", fuel = "Fuel Economy", flow = "Flow Rate", radiation = "Illuminance"
    public var id: String { rawValue }

    public var units: [UnitDef] {
        switch self {
        case .length: [UnitDef("Meter", "m", 1), UnitDef("Kilometer", "km", 1000), UnitDef("Centimeter", "cm", 0.01), UnitDef("Millimeter", "mm", 0.001), UnitDef("Mile", "mi", 1609.344), UnitDef("Nautical Mile", "nm", 1852), UnitDef("Yard", "yd", 0.9144), UnitDef("Foot", "ft", 0.3048), UnitDef("Inch", "in", 0.0254)]
        case .mass: [UnitDef("Kilogram", "kg", 1), UnitDef("Gram", "g", 0.001), UnitDef("Milligram", "mg", 1e-6), UnitDef("Metric Ton", "t", 1000), UnitDef("Pound", "lb", 0.45359237), UnitDef("Ounce", "oz", 0.028349523), UnitDef("Stone", "st", 6.35029318)]
        case .volume: [UnitDef("Liter", "L", 1), UnitDef("Milliliter", "mL", 0.001), UnitDef("Cubic Meter", "m³", 1000), UnitDef("US Gallon", "gal", 3.785411784), UnitDef("US Quart", "qt", 0.946352946), UnitDef("US Pint", "pt", 0.473176473), UnitDef("US Cup", "cup", 0.2365882365), UnitDef("Fluid Ounce", "fl oz", 0.0295735296)]
        case .area: [UnitDef("Sq Meter", "m²", 1), UnitDef("Sq Kilometer", "km²", 1e6), UnitDef("Hectare", "ha", 10000), UnitDef("Acre", "ac", 4046.8564224), UnitDef("Sq Foot", "ft²", 0.09290304), UnitDef("Sq Yard", "yd²", 0.83612736), UnitDef("Sq Inch", "in²", 0.00064516)]
        case .speed: [UnitDef("m/s", "m/s", 1), UnitDef("km/h", "km/h", 0.277777778), UnitDef("mph", "mph", 0.44704), UnitDef("Knot", "kt", 0.514444444), UnitDef("ft/s", "ft/s", 0.3048)]
        case .pressure: [UnitDef("Pascal", "Pa", 1), UnitDef("Hectopascal / mb", "hPa", 100), UnitDef("Kilopascal", "kPa", 1000), UnitDef("Bar", "bar", 100000), UnitDef("Atmosphere", "atm", 101325), UnitDef("PSI", "psi", 6894.75729), UnitDef("inHg", "inHg", 3386.389), UnitDef("mmHg / Torr", "mmHg", 133.322387)]
        case .energy: [UnitDef("Joule", "J", 1), UnitDef("Kilojoule", "kJ", 1000), UnitDef("Calorie (kcal)", "kcal", 4184), UnitDef("Watt-hour", "Wh", 3600), UnitDef("Kilowatt-hour", "kWh", 3_600_000), UnitDef("BTU", "BTU", 1055.05585), UnitDef("Foot-pound", "ft·lbf", 1.355818)]
        case .power: [UnitDef("Watt", "W", 1), UnitDef("Kilowatt", "kW", 1000), UnitDef("Megawatt", "MW", 1e6), UnitDef("Horsepower", "hp", 745.699872), UnitDef("BTU/hr", "BTU/h", 0.29307107)]
        case .data: [UnitDef("Byte", "B", 1), UnitDef("Kilobyte (1000)", "KB", 1e3), UnitDef("Megabyte (1000)", "MB", 1e6), UnitDef("Gigabyte (1000)", "GB", 1e9), UnitDef("Terabyte (1000)", "TB", 1e12), UnitDef("Kibibyte (1024)", "KiB", 1024), UnitDef("Mebibyte (1024)", "MiB", 1048576), UnitDef("Gibibyte (1024)", "GiB", 1073741824)]
        case .time: [UnitDef("Second", "s", 1), UnitDef("Millisecond", "ms", 0.001), UnitDef("Minute", "min", 60), UnitDef("Hour", "hr", 3600), UnitDef("Day", "d", 86400), UnitDef("Week", "wk", 604800), UnitDef("Year (365d)", "yr", 31_536_000)]
        case .temperature: [UnitDef("Celsius", "°C", 1), UnitDef("Fahrenheit", "°F", 1), UnitDef("Kelvin", "K", 1), UnitDef("Rankine", "°R", 1)]
        case .angle: [UnitDef("Degree", "°", 1), UnitDef("Radian", "rad", 180.0 / .pi), UnitDef("Gradian", "gon", 0.9), UnitDef("Arcminute", "′", 1.0 / 60.0), UnitDef("Turn", "turn", 360)]
        case .force: [UnitDef("Newton", "N", 1), UnitDef("Kilonewton", "kN", 1000), UnitDef("Pound-force", "lbf", 4.4482216), UnitDef("Kilogram-force", "kgf", 9.80665)]
        case .torque: [UnitDef("Newton-meter", "N·m", 1), UnitDef("Foot-pound", "ft·lb", 1.3558179), UnitDef("Inch-pound", "in·lb", 0.1129848)]
        case .frequency: [UnitDef("Hertz", "Hz", 1), UnitDef("Kilohertz", "kHz", 1e3), UnitDef("Megahertz", "MHz", 1e6), UnitDef("Gigahertz", "GHz", 1e9), UnitDef("RPM", "rpm", 1.0 / 60.0)]
        case .fuel: [UnitDef("km/L", "km/L", 1), UnitDef("US MPG", "mpg", 0.425143707), UnitDef("UK MPG", "mpg UK", 0.35400619)]
        case .flow: [UnitDef("L/min", "L/min", 1), UnitDef("L/sec", "L/s", 60), UnitDef("US GPM", "gpm", 3.785411784), UnitDef("m³/hr", "m³/h", 16.6666667)]
        case .radiation: [UnitDef("Lux", "lx", 1), UnitDef("Foot-candle", "fc", 10.7639104), UnitDef("Phot", "ph", 10000)]
        }
    }

    public func convert(_ value: Double, from: UnitDef, to: UnitDef) -> Double {
        if self == .temperature {
            let c: Double
            switch from.symbol {
            case "°F": c = (value - 32) * 5.0 / 9.0
            case "K": c = value - 273.15
            case "°R": c = (value - 491.67) * 5.0 / 9.0
            default: c = value
            }
            switch to.symbol {
            case "°F": return c * 9.0 / 5.0 + 32
            case "K": return c + 273.15
            case "°R": return (c + 273.15) * 9.0 / 5.0
            default: return c
            }
        }
        return (value * from.factorToBase) / to.factorToBase
    }
}

// MARK: - IPv4 CIDR & Subnet Calculator (Div 67)

public struct CIDRInfo {
    public let cidr: String
    public let networkAddress: String
    public let broadcastAddress: String
    public let netmask: String
    public let wildcard: String
    public let firstHost: String
    public let lastHost: String
    public let totalAddresses: UInt64
    public let usableHosts: UInt64
}

public enum NetworkAdminMath {
    public static func calculateCIDR(_ input: String) -> CIDRInfo? {
        let parts = input.trimmingCharacters(in: .whitespaces).split(separator: "/")
        guard parts.count == 2, let prefix = Int(parts[1]), (0...32).contains(prefix) else { return nil }
        let octets = parts[0].split(separator: ".").compactMap { UInt32($0) }
        guard octets.count == 4, octets.allSatisfy({ $0 <= 255 }) else { return nil }
        let ip = (octets[0] << 24) | (octets[1] << 16) | (octets[2] << 8) | octets[3]
        let mask: UInt32 = prefix == 0 ? 0 : (UInt32.max << (32 - prefix))
        let wildcard = ~mask
        let net = ip & mask
        let bcast = net | wildcard
        let total: UInt64 = UInt64(1) << UInt64(32 - prefix)
        let usable: UInt64 = prefix >= 31 ? total : max(0, total - 2)
        let first = prefix >= 31 ? net : net + 1
        let last = prefix >= 31 ? bcast : bcast - 1
        func fmt(_ v: UInt32) -> String {
            "\((v >> 24) & 0xFF).\((v >> 16) & 0xFF).\((v >> 8) & 0xFF).\(v & 0xFF)"
        }
        return CIDRInfo(
            cidr: "\(fmt(net))/\(prefix)",
            networkAddress: fmt(net),
            broadcastAddress: fmt(bcast),
            netmask: fmt(mask),
            wildcard: fmt(wildcard),
            firstHost: fmt(first),
            lastHost: fmt(last),
            totalAddresses: total,
            usableHosts: usable
        )
    }
}

// MARK: - Color & WCAG Contrast Math (Div 44, 68)

public enum ColorContrastMath {
    public static func parseHex(_ raw: String) -> (r: Double, g: Double, b: Double)? {
        var clean = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.hasPrefix("#") { clean.removeFirst() }
        guard clean.count == 6, let val = UInt32(clean, radix: 16) else { return nil }
        return (
            Double((val >> 16) & 0xFF) / 255.0,
            Double((val >> 8) & 0xFF) / 255.0,
            Double(val & 0xFF) / 255.0
        )
    }

    public static func relativeLuminance(r: Double, g: Double, b: Double) -> Double {
        func linear(_ c: Double) -> Double { c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear(r) + 0.7152 * linear(g) + 0.0722 * linear(b)
    }

    public static func contrastRatio(hexA: String, hexB: String) -> Double? {
        guard let a = parseHex(hexA), let b = parseHex(hexB) else { return nil }
        let l1 = relativeLuminance(r: a.r, g: a.g, b: a.b)
        let l2 = relativeLuminance(r: b.r, g: b.g, b: b.b)
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }
}
