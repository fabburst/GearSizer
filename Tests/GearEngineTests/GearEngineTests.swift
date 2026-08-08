import XCTest
@testable import GearEngine

final class GearEngineTests: XCTestCase {

    private func makeInputs(_ configure: (inout GearInputs) -> Void = { _ in }) -> GearInputs {
        var i = GearInputs()
        configure(&i)
        return i
    }

    // MARK: Géométrie externe

    func testExternalDiameters() {
        let r = GearCalculator.evaluate(makeInputs {
            $0.module = 1.0
            $0.teeth = 20
            $0.profileShift = 0
        })
        XCTAssertEqual(r.pitchDiameter, 20.0, accuracy: 1e-9)
        // da = d + 2m(1+x) = 22
        XCTAssertEqual(r.tipDiameter, 22.0, accuracy: 1e-9)
        // df = d − 2m(1.25−x) = 17.5
        XCTAssertEqual(r.rootDiameter, 17.5, accuracy: 1e-9)
        // db = d·cos20°
        XCTAssertEqual(r.baseDiameter, 20 * cos(20 * .pi / 180), accuracy: 1e-9)
        XCTAssertEqual(r.toothHeight, 2.25, accuracy: 1e-9)
        XCTAssertEqual(r.linearPitch, .pi, accuracy: 1e-9)
    }

    // MARK: Signes du déport en denture interne

    func testInternalProfileShiftSignsAreInverted() {
        let r = GearCalculator.evaluate(makeInputs {
            $0.geometry = .internalRing
            $0.module = 1.0
            $0.teeth = 40
            $0.profileShift = 0.5
        })
        // Interne : da = d − 2m(1−x) = 40 − 2·0.5 = 39
        XCTAssertEqual(r.tipDiameter, 39.0, accuracy: 1e-9)
        // df = d + 2m(1.25+x) = 40 + 2·1.75 = 43.5
        XCTAssertEqual(r.rootDiameter, 43.5, accuracy: 1e-9)
    }

    // MARK: Lewis — régression sur le facteur π supprimé

    func testLewisBreakingForceHasNoPiFactor() {
        let r = GearCalculator.evaluate(makeInputs {
            $0.module = 1.0
            $0.teeth = 20
            $0.faceWidth = 1.0
            $0.material = .brassC385 // 80 MPa
            $0.safetyFactor = 2.0
        })
        let Y = 0.154 - 0.912 / 20 // 0.1084
        XCTAssertEqual(r.lewisFactor, Y, accuracy: 1e-9)
        // Wt = σ · b · m · Y — exactement, sans π.
        XCTAssertEqual(r.breakingForce, 80 * 1 * 1 * Y, accuracy: 1e-9)
        XCTAssertEqual(r.allowableForce, r.breakingForce / 2, accuracy: 1e-9)
        // T = Wt_adm · d/2
        XCTAssertEqual(r.allowableTorque, r.allowableForce * 10, accuracy: 1e-9)
    }

    // MARK: Rapport de conduite de la paire

    func testContactRatioExternalPair() {
        let r = GearCalculator.evaluate(makeInputs {
            $0.module = 1.0
            $0.teeth = 20
            $0.matingTeeth = 20
            $0.profileShift = 0
        })
        // εα = (2·√(ra²−rb²) − a·sinα) / (π·m·cosα), ra = 11, rb = 10·cos20°, a = 20
        // ≈ 1.557 (référence bibliographique pour 20/20 dents à 20°)
        let contact = try? XCTUnwrap(r.contactRatio)
        XCTAssertEqual(contact ?? 0, 1.557, accuracy: 1e-3)
    }

    func testContactRatioInternalPair() {
        let r = GearCalculator.evaluate(makeInputs {
            $0.geometry = .internalRing
            $0.module = 1.0
            $0.teeth = 60      // couronne
            $0.matingTeeth = 20 // pignon
        })
        let contact = try? XCTUnwrap(r.contactRatio)
        // Les engrènements internes ont des rapports de conduite élevés.
        XCTAssertGreaterThan(contact ?? 0, 1.5)
    }

    // MARK: Garde-fous

    func testUndercutWarning() {
        let low = GearCalculator.evaluate(makeInputs {
            $0.module = 1.0
            $0.teeth = 12 // < 17.1 dents mini à 20°, x = 0
        })
        XCTAssertTrue(low.warnings.contains(.undercutRisk))

        let ok = GearCalculator.evaluate(makeInputs { $0.teeth = 65 })
        XCTAssertFalse(ok.warnings.contains(.undercutRisk))
    }

    func testDegenerateGeometryWarning() {
        let r = GearCalculator.evaluate(makeInputs {
            $0.module = 2.0
            $0.teeth = 3
            $0.webMultiplier = 5.0 // limite matière négative garantie
        })
        XCTAssertTrue(r.warnings.contains(.degenerateGeometry))
    }

    func testNoWarningsOnDefaultConfiguration() {
        let r = GearCalculator.evaluate(GearInputs())
        XCTAssertTrue(r.warnings.isEmpty, "Unexpected warnings: \(r.warnings)")
    }
}
