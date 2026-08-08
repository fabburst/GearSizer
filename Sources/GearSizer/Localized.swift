import GearEngine

// MARK: - Chaînes françaises de l'interface

extension GeometryType {
    var localizedTitle: String {
        switch self {
        case .external: "Externe (droite)"
        case .internalRing: "Interne (annulaire)"
        }
    }
}

extension GearWarning {
    var localizedMessage: String {
        switch self {
        case .undercutRisk:
            "Risque de contre-dépouille — nombre de dents sous la limite pour cet angle de pression / déport."
        case .lowContactRatio:
            "Rapport de conduite inférieur à 1,2 — continuité de l'engrènement non garantie."
        case .rimHubConflict:
            "La limite matière atteint le moyeu — augmentez le nombre de dents ou réduisez le rapport de voile."
        case .degenerateGeometry:
            "Géométrie dégénérée — un diamètre calculé est nul ou négatif."
        }
    }
}
