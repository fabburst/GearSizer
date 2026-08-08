import AppKit
import GearEngine

/// Génère la fiche de dimensionnement PDF (A4 portrait) d'une configuration.
public enum PDFReport {

    public enum ReportError: Error {
        case contextUnavailable
    }

    public static func render(inputs: GearInputs, results: GearResults, to url: URL) throws {
        var page = CGRect(x: 0, y: 0, width: 595.28, height: 841.89) // A4 en points
        guard let ctx = CGContext(url as CFURL, mediaBox: &page, nil) else {
            throw ReportError.contextUnavailable
        }
        ctx.beginPDFPage(nil)

        // AppKit exige un NSGraphicsContext courant pour dessiner du texte
        // dans un contexte Core Graphics (PDF).
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)

        let H = page.height
        let margin: CGFloat = 50

        // --- Utilitaires de dessin ---
        // CG a son origine en bas à gauche : on raisonne depuis le haut (yTop).
        func drawText(_ string: String, x: CGFloat, yTop: CGFloat,
                      font: NSFont, color: NSColor) {
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font, .foregroundColor: color
            ]
            NSAttributedString(string: string, attributes: attrs)
                .draw(at: CGPoint(x: x, y: H - yTop - font.ascender))
        }

        func circle(diameter: Double, cx: CGFloat, cyTop: CGFloat, scale: CGFloat,
                    color: NSColor, dashed: Bool = false, width: CGFloat = 1) {
            let r = CGFloat(max(diameter, 0) / 2) * scale
            let rect = CGRect(x: cx - r, y: H - cyTop - r, width: 2 * r, height: 2 * r)
            ctx.saveGState()
            ctx.setStrokeColor(color.cgColor)
            ctx.setLineWidth(width)
            if dashed { ctx.setLineDash(phase: 0, lengths: [4, 3]) }
            ctx.strokeEllipse(in: rect)
            ctx.restoreGState()
        }

        func rows(_ pairs: [(String, String)], x: CGFloat, yStart: CGFloat,
                  valueX: CGFloat, lineHeight: CGFloat = 17) -> CGFloat {
            var y = yStart
            for (label, value) in pairs {
                drawText(label, x: x, yTop: y,
                         font: .systemFont(ofSize: 9), color: .secondaryLabelColor)
                drawText(value, x: valueX, yTop: y,
                         font: .monospacedSystemFont(ofSize: 10, weight: .bold),
                         color: .labelColor)
                y += lineHeight
            }
            return y
        }

        let isAnnular = inputs.geometry == .internalRing
        let mm = { String(format: "%.4f mm", $0) }

        // --- En-tête ---
        drawText("Fiche de dimensionnement", x: margin, yTop: 48,
                 font: .systemFont(ofSize: 22, weight: .bold), color: .labelColor)
        let date = Date().formatted(date: .long, time: .shortened)
        drawText("Gear Sizer v4.2 — \(date)", x: margin, yTop: 76,
                 font: .systemFont(ofSize: 10), color: .secondaryLabelColor)

        // --- Paramètres ---
        var y: CGFloat = 108
        drawText("PARAMÈTRES", x: margin, yTop: y,
                 font: .systemFont(ofSize: 10, weight: .bold), color: .secondaryLabelColor)
        y += 18
        let left: [(String, String)] = [
            ("Géométrie", isAnnular ? "Interne (annulaire)" : "Externe (droite)"),
            ("Module", String(format: "%.3f mm", inputs.module)),
            ("Dents (N)", "\(inputs.teeth)"),
            ("Largeur de denture", String(format: "%.2f mm", inputs.faceWidth)),
            ("Angle de pression", String(format: "%.1f°", inputs.pressureAngle.rawValue)),
            ("Déport de profil (x)", String(format: "%.2f", inputs.profileShift))
        ]
        let right: [(String, String)] = [
            ("Matériau", "\(inputs.material.name) (\(Int(inputs.material.allowableStress)) MPa)"),
            ("Rapport de voile", String(format: "%.1f×", inputs.webMultiplier)),
            ("Ø Alésage", String(format: "%.3f mm", inputs.boreDiameter)),
            ("Rapport de moyeu", String(format: "%.1f×", inputs.wallMultiplier)),
            ("Roue conjuguée", "\(inputs.matingTeeth) dents"),
            ("Coef. de sécurité", String(format: "%.1f", inputs.safetyFactor))
        ]
        _ = rows(left, x: margin, yStart: y, valueX: margin + 120)
        _ = rows(right, x: 310, yStart: y, valueX: 430)
        y += 6 * 17 + 16

        // --- Schéma ---
        let diagramCX = margin + 120
        let diagramCYTop = y + 115
        let outerRadius = max(results.tipDiameter, results.materialLimitDiameter,
                              results.bossDiameter, 0.001) / 2
        let scale = 105 / CGFloat(outerRadius)

        if !isAnnular {
            circle(diameter: results.materialLimitDiameter, cx: diagramCX, cyTop: diagramCYTop,
                   scale: scale, color: .systemGray, dashed: true)
            circle(diameter: results.bossDiameter, cx: diagramCX, cyTop: diagramCYTop,
                   scale: scale, color: .systemCyan)
            circle(diameter: results.boreDiameter, cx: diagramCX, cyTop: diagramCYTop,
                   scale: scale, color: .systemGray, width: 1.5)
        } else {
            circle(diameter: results.materialLimitDiameter, cx: diagramCX, cyTop: diagramCYTop,
                   scale: scale, color: .systemGray, width: 1.5)
        }
        circle(diameter: results.rootDiameter, cx: diagramCX, cyTop: diagramCYTop,
               scale: scale, color: .systemGray, width: 2)
        circle(diameter: results.pitchDiameter, cx: diagramCX, cyTop: diagramCYTop,
               scale: scale, color: .systemGreen, dashed: true)
        circle(diameter: results.tipDiameter, cx: diagramCX, cyTop: diagramCYTop,
               scale: scale, color: .systemCyan, dashed: true)

        // Légende
        let legend: [(String, NSColor)] = [
            ("Tête", .systemCyan),
            ("Primitif", .systemGreen),
            ("Pied", .systemGray),
            (isAnnular ? "Ø ext. couronne" : "Limite matière", .systemGray)
        ]
        var legendY = y + 30
        for (label, color) in legend {
            ctx.saveGState()
            ctx.setStrokeColor(color.cgColor)
            ctx.setLineWidth(2)
            ctx.move(to: CGPoint(x: 340, y: H - legendY - 4))
            ctx.addLine(to: CGPoint(x: 364, y: H - legendY - 4))
            ctx.strokePath()
            ctx.restoreGState()
            drawText(label, x: 372, yTop: legendY,
                     font: .systemFont(ofSize: 9), color: .secondaryLabelColor)
            legendY += 16
        }
        y = diagramCYTop + 125

        // --- Résultats ---
        drawText("DIAMÈTRES DE TRACÉ", x: margin, yTop: y,
                 font: .systemFont(ofSize: 10, weight: .bold), color: .secondaryLabelColor)
        drawText("DONNÉES D'INGÉNIERIE", x: 310, yTop: y,
                 font: .systemFont(ofSize: 10, weight: .bold), color: .secondaryLabelColor)
        y += 18

        let drafting: [(String, String)] = [
            ("Cercle de tête", mm(results.tipDiameter)),
            ("Cercle primitif", mm(results.pitchDiameter)),
            ("Cercle de pied", mm(results.rootDiameter)),
            (isAnnular ? "Ø ext. couronne" : "Limite matière", mm(results.materialLimitDiameter)),
            ("Moyeu / épaulement", isAnnular ? "N/A" : mm(results.bossDiameter)),
            ("Alésage arbre", mm(results.boreDiameter))
        ]
        let engineering: [(String, String)] = [
            ("Force de rupture", String(format: "%.2f N", results.breakingForce)),
            ("Force admissible", String(format: "%.2f N", results.allowableForce)),
            ("Couple admissible", String(format: "%.3f N·mm", results.allowableTorque)),
            ("Cercle de base", mm(results.baseDiameter)),
            ("Rapport de conduite", results.contactRatio.map { String(format: "%.3f", $0) } ?? "—"),
            ("Facteur de Lewis (Y)", String(format: "%.4f", results.lewisFactor)),
            ("Pas linéaire", mm(results.linearPitch)),
            ("Pas angulaire", String(format: "%.4f°", results.angularPitch)),
            ("Hauteur de dent", mm(results.toothHeight)),
            ("Épaisseur de voile", mm(results.webThickness))
        ]
        _ = rows(drafting, x: margin, yStart: y, valueX: margin + 120)
        let endY = rows(engineering, x: 310, yStart: y, valueX: 430)

        // --- Avertissements ---
        var yWarn = max(endY, y + 6 * 17) + 20
        if !results.warnings.isEmpty {
            drawText("AVERTISSEMENTS", x: margin, yTop: yWarn,
                     font: .systemFont(ofSize: 10, weight: .bold), color: .systemOrange)
            yWarn += 18
            for warning in results.warnings {
                drawText("⚠ " + warningText(warning), x: margin, yTop: yWarn,
                         font: .systemFont(ofSize: 9), color: .systemOrange)
                yWarn += 15
            }
        }

        // --- Pied de page ---
        drawText("Wt = σ · b · m · Y (Lewis) — estimation statique en pied de dent, hors usure et fatigue.",
                 x: margin, yTop: 810, font: .systemFont(ofSize: 8), color: .tertiaryLabelColor)
        drawText("Généré par Gear Sizer v4.2", x: margin, yTop: 822,
                 font: .systemFont(ofSize: 8), color: .tertiaryLabelColor)

        NSGraphicsContext.restoreGraphicsState()
        ctx.endPDFPage()
        ctx.closePDF()
    }

    private static func warningText(_ warning: GearWarning) -> String {
        switch warning {
        case .undercutRisk:
            "Risque de contre-dépouille — nombre de dents sous la limite pour cet angle / déport."
        case .lowContactRatio:
            "Rapport de conduite inférieur à 1,2 — continuité de l'engrènement non garantie."
        case .rimHubConflict:
            "La limite matière atteint le moyeu."
        case .degenerateGeometry:
            "Géométrie dégénérée — un diamètre calculé est nul ou négatif."
        }
    }
}
