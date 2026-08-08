import XCTest
import GearEngine
@testable import GearReport

final class GearReportTests: XCTestCase {

    func testPDFIsGenerated() throws {
        // GEARSIZER_SAMPLE_PDF permet de générer un exemplaire visible hors test.
        let url = ProcessInfo.processInfo.environment["GEARSIZER_SAMPLE_PDF"]
            .map { URL(fileURLWithPath: $0) }
            ?? FileManager.default.temporaryDirectory
                .appendingPathComponent("gearsizer_test_\(UUID().uuidString).pdf")
        defer {
            if ProcessInfo.processInfo.environment["GEARSIZER_SAMPLE_PDF"] == nil {
                try? FileManager.default.removeItem(at: url)
            }
        }

        let inputs = GearInputs()
        try PDFReport.render(inputs: inputs, results: GearCalculator.evaluate(inputs), to: url)

        let data = try Data(contentsOf: url)
        XCTAssertGreaterThan(data.count, 1000, "Le PDF est anormalement petit")
        XCTAssertTrue(data.starts(with: Data("%PDF".utf8)), "En-tête PDF invalide")
    }

    func testPDFWithWarningsIsGenerated() throws {
        var inputs = GearInputs()
        inputs.teeth = 8 // déclenche l'avertissement de contre-dépouille
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("gearsizer_test_warn_\(UUID().uuidString).pdf")
        defer { try? FileManager.default.removeItem(at: url) }

        try PDFReport.render(inputs: inputs, results: GearCalculator.evaluate(inputs), to: url)
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
    }
}
