import Foundation

// MARK: - Paramètres d'entrée

/// Type de denture.
public enum GeometryType: String, CaseIterable, Identifiable, Sendable {
    case external = "External (Spur)"
    case internalRing = "Internal (Annular)"

    public var id: String { rawValue }
}

/// Angle de pression normalisé.
public enum PressureAngle: Double, CaseIterable, Identifiable, Sendable {
    case standard = 20.0
    case classic = 14.5

    public var id: Double { rawValue }
    public var title: String { rawValue == 20 ? "20° (Std)" : "14.5° (Classic)" }

    var radians: Double { rawValue * .pi / 180 }

    /// Facteur de forme de Lewis Y (forme « module ») pour denture involute pleine.
    /// ⚠️ Cette constante s'emploie dans Wt = σ · b · m · Y — sans facteur π.
    public func lewisFactor(teeth: Double) -> Double {
        rawValue == 20
            ? 0.154 - 0.912 / teeth
            : 0.124 - 0.684 / teeth
    }
}

/// Matériau avec sa contrainte admissible de flexion en pied de dent.
public struct GearMaterial: Hashable, Identifiable, Sendable {
    public let name: String
    /// Contrainte admissible en MPa (N/mm²).
    public let allowableStress: Double

    public var id: String { name }

    public static let brassC385 = GearMaterial(name: "C385 Brass", allowableStress: 80)
    public static let hardenedSteel = GearMaterial(name: "Hardened Steel", allowableStress: 250)
    public static let berylliumCopper = GearMaterial(name: "Beryllium Copper", allowableStress: 175)

    public static let all: [GearMaterial] = [.brassC385, .hardenedSteel, .berylliumCopper]
}

/// Ensemble des paramètres saisis par l'utilisateur.
public struct GearInputs: Sendable {
    public var geometry: GeometryType = .external
    /// Module en mm.
    public var module: Double = 0.15
    public var teeth: Int = 65
    /// Largeur de denture (épaisseur de la roue) en mm.
    public var faceWidth: Double = 0.50
    public var pressureAngle: PressureAngle = .standard
    /// Déport de profil x (coefficient, sans unité).
    public var profileShift: Double = 0.0
    public var material: GearMaterial = .brassC385
    /// Épaisseur de voile/jante, en multiples du module.
    public var webMultiplier: Double = 1.5
    /// Diamètre d'alésage (arbre) en mm.
    public var boreDiameter: Double = 0.45
    /// Épaisseur de moyeu, en multiples du module.
    public var wallMultiplier: Double = 2.5
    /// Nombre de dents de la roue conjuguée (pour le rapport de conduite).
    public var matingTeeth: Int = 15
    /// Coefficient de sécurité appliqué à la force de rupture.
    public var safetyFactor: Double = 2.0

    public init() {}
}

// MARK: - Avertissements

public enum GearWarning: String, Identifiable, Sendable {
    case undercutRisk
    case lowContactRatio
    case rimHubConflict
    case degenerateGeometry

    public var id: String { rawValue }

    public var message: String {
        switch self {
        case .undercutRisk:
            "Undercut risk — tooth count below the limit for this pressure angle / profile shift."
        case .lowContactRatio:
            "Contact ratio below 1.2 — continuity of mesh is not guaranteed."
        case .rimHubConflict:
            "Material limit reaches the boss — increase teeth or reduce the web ratio."
        case .degenerateGeometry:
            "Degenerate geometry — a computed diameter is zero or negative."
        }
    }
}

// MARK: - Résultats

public struct GearResults: Sendable {
    public var tipDiameter: Double = 0
    public var pitchDiameter: Double = 0
    public var rootDiameter: Double = 0
    public var materialLimitDiameter: Double = 0
    public var bossDiameter: Double = 0
    public var boreDiameter: Double = 0
    public var baseDiameter: Double = 0
    public var webThickness: Double = 0
    public var toothHeight: Double = 0
    public var linearPitch: Double = 0
    /// Pas angulaire en degrés.
    public var angularPitch: Double = 0
    public var lewisFactor: Double = 0
    /// Force de rupture en pied de dent (Lewis) en N.
    public var breakingForce: Double = 0
    /// Force admissible (rupture / coefficient de sécurité) en N.
    public var allowableForce: Double = 0
    /// Couple transmissible correspondant sur l'arbre, en N·mm.
    public var allowableTorque: Double = 0
    /// Rapport de conduite de la paire (nil si géométrie invalide).
    public var contactRatio: Double? = nil
    public var warnings: [GearWarning] = []

    public init() {}
}

// MARK: - Moteur de calcul

public enum GearCalculator {

    public static func evaluate(_ inputs: GearInputs) -> GearResults {
        var r = GearResults()
        var warnings: [GearWarning] = []

        let N = Double(max(inputs.teeth, 1))
        let m = max(inputs.module, 0.001)
        let x = inputs.profileShift
        let alpha = inputs.pressureAngle.radians

        // --- Diamètres de tracé ---
        // Externe : da = d + 2m(1+x),  df = d − 2m(1.25−x)
        // Interne : la correction se mesure vers l'intérieur, les signes de x s'inversent :
        //           da = d − 2m(1−x),  df = d + 2m(1.25+x)
        let pitch = N * m
        let tip: Double
        let root: Double
        switch inputs.geometry {
        case .external:
            tip = pitch + 2 * (1 + x) * m
            root = pitch - 2 * (1.25 - x) * m
        case .internalRing:
            tip = pitch - 2 * (1 - x) * m
            root = pitch + 2 * (1.25 + x) * m
        }

        let web = m * inputs.webMultiplier
        let materialLimit = inputs.geometry == .external
            ? root - 2 * web
            : root + 2 * web
        let boss = inputs.boreDiameter + 2 * m * inputs.wallMultiplier
        let base = pitch * cos(alpha)

        // --- Résistance (Lewis) ---
        // Wt = σ · b · m · Y — pas de facteur π : Y est la forme « module » du facteur de Lewis.
        let Y = inputs.pressureAngle.lewisFactor(teeth: N)
        let breaking = inputs.material.allowableStress * inputs.faceWidth * m * max(Y, 0)
        let allowable = breaking / max(inputs.safetyFactor, 0.1)
        let torque = allowable * pitch / 2 // N·mm

        // --- Rapport de conduite (paire complète) ---
        let contact = contactRatio(inputs: inputs, module: m, alpha: alpha)

        // --- Garde-fous ---
        if min(tip, root, materialLimit) <= 0 {
            warnings.append(.degenerateGeometry)
        }
        if inputs.geometry == .external {
            // Nombre de dents minimal avant contre-dépouille : N_min = 2(1−x) / sin²α.
            let minTeeth = 2 * (1 - x) / pow(sin(alpha), 2)
            if N < minTeeth - 1e-9 {
                warnings.append(.undercutRisk)
            }
            if materialLimit > 0 && materialLimit <= boss {
                warnings.append(.rimHubConflict)
            }
        }
        if let contact, contact < 1.2 {
            warnings.append(.lowContactRatio)
        }

        r.tipDiameter = tip
        r.pitchDiameter = pitch
        r.rootDiameter = root
        r.materialLimitDiameter = materialLimit
        r.bossDiameter = boss
        r.boreDiameter = inputs.boreDiameter
        r.baseDiameter = base
        r.webThickness = web
        r.toothHeight = 2.25 * m
        r.linearPitch = .pi * m
        r.angularPitch = 360 / N
        r.lewisFactor = Y
        r.breakingForce = breaking
        r.allowableForce = allowable
        r.allowableTorque = torque
        r.contactRatio = contact
        r.warnings = warnings
        return r
    }

    /// Rapport de conduite εα de la paire, calculé avec les deux engrenages.
    /// L'engrenage conjugué partage module et angle de pression, avec déport nul.
    static func contactRatio(inputs: GearInputs, module m: Double, alpha: Double) -> Double? {
        let basePitch = .pi * m * cos(alpha)
        guard basePitch > 0 else { return nil }

        // Racine carrée protégée (ra < rb possible avec fort déport négatif).
        func approachLength(ra: Double, rb: Double) -> Double? {
            let v = ra * ra - rb * rb
            guard v >= 0 else { return nil }
            return v.squareRoot()
        }

        switch inputs.geometry {
        case .external:
            // Cet engrenage = roue 1 (avec son déport), conjugué = roue 2 externe (x₂ = 0).
            let d1 = Double(max(inputs.teeth, 1)) * m
            let d2 = Double(max(inputs.matingTeeth, 1)) * m
            let ra1 = (d1 + 2 * (1 + inputs.profileShift) * m) / 2
            let rb1 = d1 * cos(alpha) / 2
            let ra2 = (d2 + 2 * m) / 2
            let rb2 = d2 * cos(alpha) / 2
            guard let l1 = approachLength(ra: ra1, rb: rb1),
                  let l2 = approachLength(ra: ra2, rb: rb2) else { return nil }
            let centreDistance = (d1 + d2) / 2
            return (l1 + l2 - centreDistance * sin(alpha)) / basePitch

        case .internalRing:
            // Cet engrenage = couronne 2 (interne), conjugué = pignon 1 externe (x₁ = 0).
            let ringTeeth = Double(max(inputs.teeth, 1))
            let pinionTeeth = Double(max(inputs.matingTeeth, 1))
            guard ringTeeth > pinionTeeth else { return nil }
            let d1 = pinionTeeth * m
            let d2 = ringTeeth * m
            let ra1 = (d1 + 2 * m) / 2
            let rb1 = d1 * cos(alpha) / 2
            let ra2 = (d2 - 2 * (1 - inputs.profileShift) * m) / 2
            let rb2 = d2 * cos(alpha) / 2
            guard let l1 = approachLength(ra: ra1, rb: rb1),
                  let l2 = approachLength(ra: ra2, rb: rb2) else { return nil }
            let centreDistance = (d2 - d1) / 2
            return (l1 - l2 + centreDistance * sin(alpha)) / basePitch
        }
    }
}
