import Foundation
import GearEngine

/// Couches du schéma pouvant être mises en surbrillance depuis la liste de résultats.
enum PreviewLayer: String, CaseIterable, Identifiable {
    case tip, pitch, root, material, boss, bore
    var id: String { rawValue }
}

/// Règle de dimensionnement de l'arbre, en multiples du module.
enum ShaftRule: Hashable {
    case manual
    case multiple(Double)

    var multiplier: Double? {
        switch self {
        case .manual: nil
        case .multiple(let k): k
        }
    }

    static let presets: [ShaftRule] = [
        .manual,
        .multiple(2.0),  // High Speed
        .multiple(3.0),  // Standard Train
        .multiple(4.5),  // High Torque
        .multiple(6.0)   // Main Arbor
    ]

    var title: String {
        switch self {
        case .manual: "Saisie manuelle"
        case .multiple(2.0): "Haute vitesse (2.0× m)"
        case .multiple(3.0): "Rouage standard (3.0× m)"
        case .multiple(4.5): "Couple élevé (4.5× m)"
        case .multiple(6.0): "Arbre principal (6.0× m)"
        case .multiple(let k): String(format: "%.1f× m", k)
        }
    }
}

@Observable
final class GearViewModel {
    var inputs = GearInputs()
    var shaftRule: ShaftRule = .multiple(3.0) {
        didSet { applyShaftRule() }
    }
    var highlighted: PreviewLayer?

    /// Résultats recalculés à chaque accès — GearInputs reste la seule source de vérité.
    var results: GearResults {
        GearCalculator.evaluate(inputs)
    }

    var isManualShaft: Bool { shaftRule == .manual }

    init() {
        applyShaftRule()
    }

    /// Recalcule l'alésage depuis le module quand une règle automatique est active.
    func applyShaftRule() {
        guard let k = shaftRule.multiplier else { return }
        inputs.boreDiameter = ((inputs.module * k) * 1000).rounded() / 1000
    }

    func toggleHighlight(_ layer: PreviewLayer) {
        highlighted = (highlighted == layer) ? nil : layer
    }
}
