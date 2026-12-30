import XCTest
import SwiftData
import CryptoKit
@testable import OMNIOS

final class OMNIOSCoreTests: XCTestCase {

    // MARK: - Division Registry Integrity

    func testDivisionCatalogCoversAll60PlusExpansions() {
        XCTAssertGreaterThanOrEqual(DivisionCatalog.totalDivisions, 68)
        let ids = Set(DivisionCatalog.all.map(\.id))
        XCTAssertEqual(ids.count, DivisionCatalog.all.count, "All module IDs must be unique")
        let numbers = Set(DivisionCatalog.all.map(\.divisionNumber))
        for n in 1...68 {
            XCTAssertTrue(numbers.contains(n), "Missing Division \(n)")
        }
    }

    // MARK: - Security & Cryptography Tests

    func testAESGCMRoundTripAndTamperDetection() throws {
        let key = CryptoEngine.generateSymmetricKey()
        let plaintext = Data("OMNIOS-Top-Secret-Payload".utf8)
        let aad = Data("header-v1".utf8)
        let sealed = try CryptoEngine.encryptAESGCM(plaintext, key: key, authenticating: aad)
        XCTAssertNotEqual(sealed, plaintext)
        let opened = try CryptoEngine.decryptAESGCM(sealed, key: key, authenticating: aad)
        XCTAssertEqual(opened, plaintext)

        // Wrong AAD must fail
        XCTAssertThrowsError(try CryptoEngine.decryptAESGCM(sealed, key: key, authenticating: Data("tampered".utf8)))

        // Flipped bit in ciphertext must fail
        var corrupted = sealed
        corrupted[corrupted.count - 1] ^= 0xFF
        XCTAssertThrowsError(try CryptoEngine.decryptAESGCM(corrupted, key: key, authenticating: aad))
    }

    func testSHA256KnownVector() {
        let hash = CryptoEngine.hashHex(Data("abc".utf8), algorithm: .sha256)
        XCTAssertEqual(hash, "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
    }

    func testPBKDF2AndEncryptedBackupRoundTrip() throws {
        let payload = Data("{\"tasks\":[]}".utf8)
        let sealed = try EncryptedBackupEngine.seal(payload: payload, passphrase: "CorrectHorseBatteryStaple!", iterations: 5_000)
        let opened = try EncryptedBackupEngine.open(envelopeData: sealed, passphrase: "CorrectHorseBatteryStaple!")
        XCTAssertEqual(opened, payload)
        XCTAssertThrowsError(try EncryptedBackupEngine.open(envelopeData: sealed, passphrase: "WrongPassword123!"))
    }

    func testEd25519SignAndVerify() throws {
        let kp = CryptoEngine.generateEd25519KeyPair()
        let priv = try XCTUnwrap(Data(hexString: kp.privateKeyHex))
        let pub = try XCTUnwrap(Data(hexString: kp.publicKeyHex))
        let msg = Data("Integrity check".utf8)
        let sig = try CryptoEngine.signEd25519(message: msg, privateKeyRaw: priv)
        XCTAssertTrue(CryptoEngine.verifyEd25519(signature: sig, message: msg, publicKeyRaw: pub))
        XCTAssertFalse(CryptoEngine.verifyEd25519(signature: sig, message: Data("Altered".utf8), publicKeyRaw: pub))
    }

    func testHOTPRFC4226Vector() {
        // RFC 4226 secret "12345678901234567890" in Base32 = GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ
        let secret = "GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ"
        XCTAssertEqual(OTPEngine.generateHOTP(secretBase32: secret, counter: 0, digits: 6, algorithm: "SHA1"), "755224")
        XCTAssertEqual(OTPEngine.generateHOTP(secretBase32: secret, counter: 1, digits: 6, algorithm: "SHA1"), "287082")
        XCTAssertEqual(OTPEngine.generateHOTP(secretBase32: secret, counter: 9, digits: 6, algorithm: "SHA1"), "520489")
    }

    func testOTPURIParser() {
        let parsed = OTPEngine.parseURI("otpauth://totp/OMNIOS:alice@example.com?secret=JBSWY3DPEHPK3PXP&issuer=OMNIOS&digits=6&period=30")
        XCTAssertNotNil(parsed)
        XCTAssertEqual(parsed?.issuer, "OMNIOS")
        XCTAssertEqual(parsed?.mode, "TOTP")
    }

    func testPasswordGeneratorAndAudit() throws {
        let pw = try PasswordEngine.generatePassword(length: 24)
        XCTAssertEqual(pw.count, 24)
        let strong = PasswordEngine.audit(pw)
        XCTAssertGreaterThanOrEqual(strong.score, 80)

        let weak = PasswordEngine.audit("password")
        XCTAssertLessThan(weak.score, 40)

        let phrase = try PasswordEngine.generatePassphrase(wordCount: 5)
        XCTAssertEqual(phrase.split(separator: "-").count, 5)

        let pin = try PasswordEngine.generatePIN(digits: 6)
        XCTAssertEqual(pin.count, 6)
    }

    // MARK: - Calculation Reference Tests

    func testExpressionEvaluator() throws {
        XCTAssertEqual(try ExpressionEvaluator.evaluate("2 + 3 * 4"), 14, accuracy: 1e-9)
        XCTAssertEqual(try ExpressionEvaluator.evaluate("sqrt(144) + sin(30) * 10", degrees: true), 17, accuracy: 1e-6)
        XCTAssertEqual(try ExpressionEvaluator.evaluate("2^3^2"), 512, accuracy: 1e-9) // right-associative
        XCTAssertEqual(try ExpressionEvaluator.evaluate("x^2 + 1", x: 5), 26, accuracy: 1e-9)
        XCTAssertThrowsError(try ExpressionEvaluator.evaluate("(1 + 2"))
    }

    func testAtmosphericMathReferenceValues() {
        let dpAt100RH = AtmosphericMath.dewPointC(tempC: 20.0, relativeHumidity: 100.0)
        XCTAssertEqual(dpAt100RH, 20.0, accuracy: 0.05)

        let wc = AtmosphericMath.windChillF(tempF: 0.0, windMPH: 15.0)
        XCTAssertEqual(wc, -19.4, accuracy: 0.6)

        let pa = AtmosphericMath.pressureAltitudeFT(elevationFT: 1000, altimeterInHg: 29.92126)
        XCTAssertEqual(pa, 1000, accuracy: 1.0)

        let comp = AtmosphericMath.windComponents(windSpeed: 20, windDirDeg: 360, runwayHeadingDeg: 270)
        XCTAssertEqual(comp.crosswind, 20.0, accuracy: 0.01)
        XCTAssertEqual(comp.headwind, 0.0, accuracy: 0.01)
    }

    func testGeodesicMathDetroitToChicago() {
        let distKM = GeodesicMath.haversineMeters(lat1: 42.3314, lon1: -83.0458, lat2: 41.8781, lon2: -87.6298) / 1000.0
        XCTAssertEqual(distKM, 383.0, accuracy: 5.0)
        XCTAssertTrue(GeodesicMath.toDMS(42.5, isLatitude: true).contains("42° 30'"))
    }

    func testFinanceMath() {
        let pmt = FinanceMath.monthlyLoanPayment(principal: 100_000, annualRatePercent: 6.0, months: 360)
        XCTAssertEqual(pmt, 599.55, accuracy: 0.05)
        let mm = FinanceMath.marginAndMarkup(cost: 50, price: 100)
        XCTAssertEqual(mm.marginPercent, 50.0, accuracy: 0.01)
        XCTAssertEqual(mm.markupPercent, 100.0, accuracy: 0.01)
    }

    func testRFAndSpaceMath() {
        XCTAssertEqual(RFMath.halfWaveDipoleFeet(freqMHz: 14.0), 33.43, accuracy: 0.05)
        let vISS = SpaceMath.circularOrbitVelocityMS(altitudeKM: 408) / 1000.0
        XCTAssertEqual(vISS, 7.66, accuracy: 0.05)
        let esc = SpaceMath.escapeVelocityMS(altitudeKM: 408) / 1000.0
        XCTAssertEqual(esc / vISS, sqrt(2.0), accuracy: 0.001)
    }

    func testChemistry118ElementsAndMolarMass() {
        XCTAssertEqual(ReferenceLibrary.elements.count, 118)
        XCTAssertEqual(ChemistryMath.molarMass(formula: "H2O").mass, 18.015, accuracy: 0.02)
        XCTAssertEqual(ChemistryMath.molarMass(formula: "Ca(OH)2").mass, 74.092, accuracy: 0.05)
        XCTAssertEqual(ChemistryMath.molarMass(formula: "C6H12O6").mass, 180.156, accuracy: 0.05)
        XCTAssertNotNil(ChemistryMath.molarMass(formula: "Zz2").error)
    }

    func testStatisticsAndRegression() {
        let reg = StatisticsMath.linearRegression(xs: [1, 2, 3, 4], ys: [3, 5, 7, 9])
        XCTAssertNotNil(reg)
        XCTAssertEqual(reg!.slope, 2.0, accuracy: 1e-6)
        XCTAssertEqual(reg!.intercept, 1.0, accuracy: 1e-6)
        XCTAssertEqual(reg!.rSquared, 1.0, accuracy: 1e-6)
    }

    func testUnitConversionsAndCIDRAndContrast() {
        let temp = UnitCategory.temperature
        let c = temp.units.first(where: { $0.symbol == "°C" })!
        let f = temp.units.first(where: { $0.symbol == "°F" })!
        XCTAssertEqual(temp.convert(100, from: c, to: f), 212, accuracy: 0.001)

        let cidr = NetworkAdminMath.calculateCIDR("192.168.1.42/24")
        XCTAssertEqual(cidr?.networkAddress, "192.168.1.0")
        XCTAssertEqual(cidr?.broadcastAddress, "192.168.1.255")
        XCTAssertEqual(cidr?.usableHosts, 254)

        let bw = ColorContrastMath.contrastRatio(hexA: "#000000", hexB: "#FFFFFF") ?? 0
        XCTAssertEqual(bw, 21.0, accuracy: 0.01)
    }

    // MARK: - Files, Archives, Reports, Code Tools & STL

    func testCodeToolsJSONXMLRegexJWTAndDiff() {
        XCTAssertNil(CodeToolsEngine.formatJSON("{\"a\":1}").error)
        XCTAssertNotNil(CodeToolsEngine.formatJSON("{bad}").error)
        XCTAssertTrue(CodeToolsEngine.validateXML("<root><ok/></root>").valid)
        XCTAssertFalse(CodeToolsEngine.validateXML("<root><broken></root>").valid)

        let rx = CodeToolsEngine.regexMatches(pattern: "\\d+", in: "Div 68 and 118 elements")
        XCTAssertEqual(rx.matches, ["68", "118"])

        // Unverified JWT must explicitly report signatureVerified == false
        let sampleJWT = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NSJ9.fakeSig"
        let info = CodeToolsEngine.inspectJWT(sampleJWT)
        XCTAssertNotNil(info)
        XCTAssertFalse(info!.signatureVerified)

        let diff = CodeToolsEngine.diffLines(old: "a\nb", new: "a\nc")
        XCTAssertTrue(diff.contains(where: { $0.kind == "-" && $0.text == "b" }))
        XCTAssertTrue(diff.contains(where: { $0.kind == "+" && $0.text == "c" }))
    }

    func testArchiveAndXLSXExport() {
        let zip = ArchiveEngine.createZip(entries: [
            .init(name: "a.txt", data: Data("alpha".utf8)),
            .init(name: "b.txt", data: Data("beta".utf8))
        ])
        let entries = ArchiveEngine.listEntries(in: zip)
        XCTAssertEqual(entries.count, 2)
        XCTAssertEqual(entries[0].name, "a.txt")

        let xlsx = ReportingEngine.makeXLSX(sheetName: "Test", headers: ["Name", "Qty"], rows: [["Water", "12"]])
        let xEntries = ArchiveEngine.listEntries(in: xlsx).map(\.name)
        XCTAssertTrue(xEntries.contains("[Content_Types].xml"))
        XCTAssertTrue(xEntries.contains("xl/worksheets/sheet1.xml"))
    }

    func testSTLParserCalibrationCubeVolume() {
        let stl = STLParser.sampleCubeASCII(edgeMM: 20.0)
        let parsed = STLParser.parse(Data(stl.utf8))
        XCTAssertNotNil(parsed)
        XCTAssertEqual(parsed!.stats.triangleCount, 12)
        XCTAssertEqual(parsed!.stats.volumeCM3, 8.0, accuracy: 0.01) // 2cm^3 = 8 cm³
        XCTAssertEqual(parsed!.stats.surfaceAreaMM2, 2400.0, accuracy: 0.1) // 6 * 400 mm²
    }

    func testSM2FlashcardScheduling() {
        let card = FlashcardRecord(deckName: "Math", front: "2+2", back: "4")
        card.review(quality: 5)
        XCTAssertEqual(card.repetitions, 1)
        XCTAssertEqual(card.intervalDays, 1)
        card.review(quality: 4)
        XCTAssertEqual(card.repetitions, 2)
        XCTAssertEqual(card.intervalDays, 6)
        card.review(quality: 1) // lapse resets
        XCTAssertEqual(card.repetitions, 0)
        XCTAssertEqual(card.intervalDays, 1)
    }

    // MARK: - SwiftData Persistence, Search & Automation

    @MainActor
    func testPersistenceSearchAndAutomationWorkflow() throws {
        let container = OMNIOSPersistence.makeContainer(inMemory: true)
        let ctx = container.mainContext

        ctx.insert(TaskRecord(title: "Inspect radar calibration log", status: "Backlog", priority: 3))
        ctx.insert(NoteRecord(title: "Solar Array Notes", bodyText: "48V LiFePO4 battery sizing"))
        try ctx.save()

        let hits = UniversalSearchEngine.search(query: "radar", in: ctx)
        XCTAssertFalse(hits.isEmpty)
        XCTAssertTrue(hits.contains(where: { $0.category == .task }))

        let wf = AutomationWorkflowRecord(
            name: "Unit Test Flow",
            summary: "Verifies task & activity creation",
            stepsJSON: AutomationEngine.encodeSteps([
                WorkflowStep(action: .createTask, title: "Auto Created Task", payload: "from test"),
                WorkflowStep(action: .auditStats, title: "Audit")
            ])
        )
        ctx.insert(wf)
        let run = AutomationEngine.execute(workflow: wf, in: ctx)
        XCTAssertTrue(run.succeeded)
        XCTAssertEqual(wf.runCount, 1)
        let allTasks = try ctx.fetch(FetchDescriptor<TaskRecord>())
        XCTAssertTrue(allTasks.contains(where: { $0.title == "Auto Created Task" }))
    }
}
