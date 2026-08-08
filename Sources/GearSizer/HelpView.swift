import SwiftUI

/// Fenêtre d'aide bilingue (menu Aide → « Aide Gear Sizer »).
struct HelpView: View {
    @AppStorage("helpLanguage") private var language: HelpLanguage = .french

    var body: some View {
        VStack(spacing: 0) {
            Picker("Langue / Language", selection: $language) {
                ForEach(HelpLanguage.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(12)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch language {
                    case .french: FrenchHelpContent()
                    case .english: EnglishHelpContent()
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(minWidth: 560, minHeight: 480)
    }
}

enum HelpLanguage: String, CaseIterable, Identifiable {
    case french, english
    var id: String { rawValue }
    var title: String { self == .french ? "Français" : "English" }
}

// MARK: - Blocs communs

private struct HelpSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.title3.bold())
                .foregroundStyle(.cyan)
            content
                .font(.callout)
        }
    }
}

private func bullet(_ text: String) -> some View {
    HStack(alignment: .firstTextBaseline, spacing: 8) {
        Text("•").foregroundStyle(.secondary)
        Text(text)
    }
}

private func formula(_ text: String) -> some View {
    Text(text)
        .font(.system(.callout, design: .monospaced))
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.quaternary.opacity(0.4))
        .clipShape(RoundedRectangle(cornerRadius: 6))
}

// MARK: - Contenu français

private struct FrenchHelpContent: View {
    var body: some View {
        HelpSection(title: "À propos") {
            Text("Gear Sizer calcule les diamètres de tracé, la résistance en pied de dent (formule de Lewis) et le rapport de conduite pour des engrenages horlogers à denture droite involute, externes ou internes (couronnes).")
        }

        HelpSection(title: "Paramètres") {
            bullet("Module (m) — taille de la dent, en mm. En horlogerie, typiquement 0,08 à 0,40 mm.")
            bullet("Dents (N) — nombre de dents de la roue ou d'ailettes du pignon.")
            bullet("Largeur de denture — épaisseur axiale de la roue, en mm.")
            bullet("Angle de pression — 20° standard, 14,5° classique.")
            bullet("Déport de profil (x) — correction de denture, positive ou négative.")
            bullet("Rapport de voile — épaisseur de jante sous le pied de dent, en multiples du module.")
            bullet("Logique d'arbre — dimensionne l'alésage automatiquement (2 à 6× le module) ou en saisie manuelle.")
            bullet("Roue conjuguée — nombre de dents de l'engrenage en prise, utilisé pour le rapport de conduite.")
        }

        HelpSection(title: "Résultats") {
            bullet("Cliquez sur un diamètre dans la liste pour le mettre en évidence sur le schéma.")
            bullet("Force de rupture — charge tangentielle ultime en pied de dent selon Lewis.")
            bullet("Force admissible — force de rupture divisée par le coefficient de sécurité.")
            bullet("Couple admissible — couple correspondant sur l'arbre, en N·mm.")
            bullet("Rapport de conduite — nombre moyen de dents en prise simultanément ; il doit dépasser 1,2.")
        }

        HelpSection(title: "Formules utilisées") {
            formula("Wt = σ · b · m · Y        (Lewis)")
            formula("Y(20°) = 0,154 − 0,912/N")
            formula("Y(14,5°) = 0,124 − 0,684/N")
            formula("N min (contre-dépouille) = 2(1−x) / sin²α")
            Text("Le rapport de conduite est calculé pour la paire complète (cette roue + roue conjuguée), avec les formules distinctes pour engrènement externe et interne.")
        }

        HelpSection(title: "Cas d'usage en horlogerie") {
            bullet("Mobile de rouage standard (roue de centre, roue de moyenne) : module 0,10–0,30, logique d'arbre « Rouage standard (3× m) », voile 1,5×.")
            bullet("Pignon à 6–12 ailettes : l'avertissement de contre-dépouille est attendu — l'horlogerie recourt traditionnellement à des profils cycloïdaux ou des saillies modifiées ; interprétez la force Lewis avec prudence à ces échelles.")
            bullet("Couronne (denture interne) : choisissez « Interne (annulaire) », voile 4–5×, et lisez le « Ø ext. couronne » comme diamètre d'encadrement.")
            bullet("Barillet et arbre principal : logique « Arbre principal (6× m) », matériau acier trempé ; le couple admissible indique la capacité de transmission du mobile.")
            bullet("Choix de matériau : comparez laiton C385, acier trempé et Cu-Be à géométrie constante en lisant la force de rupture — l'acier multiplie par ~3 la capacité du laiton.")
        }

        HelpSection(title: "Limites") {
            bullet("Denture droite involute uniquement — pas de profil cycloïdal ni d'hélice.")
            bullet("La force de Lewis est une estimation statique en pied de dent : elle ne couvre ni l'usure, ni le grippage, ni la fatigue.")
            bullet("Les rapports de voile et de moyeu sont des règles empiriques d'atelier, à valider par l'expérience.")
        }
    }
}

// MARK: - English content

private struct EnglishHelpContent: View {
    var body: some View {
        HelpSection(title: "About") {
            Text("Gear Sizer computes drafting diameters, tooth root strength (Lewis equation) and transverse contact ratio for horological involute spur gears — external gears and internal (annular) rings.")
        }

        HelpSection(title: "Parameters") {
            bullet("Module (m) — tooth size, in mm. In watchmaking, typically 0.08 to 0.40 mm.")
            bullet("Teeth (N) — tooth count of the wheel, or leaf count of the pinion.")
            bullet("Face width — axial thickness of the wheel, in mm.")
            bullet("Pressure angle — 20° standard, 14.5° classic.")
            bullet("Profile shift (x) — addendum modification, positive or negative.")
            bullet("Web ratio — rim thickness below the tooth root, in multiples of the module.")
            bullet("Shaft logic — sizes the bore automatically (2 to 6× the module) or by manual entry.")
            bullet("Mating gear — tooth count of the meshing gear, used for the contact ratio.")
        }

        HelpSection(title: "Results") {
            bullet("Click any diameter in the list to highlight it on the drawing.")
            bullet("Breaking force — ultimate tangential load at the tooth root, per Lewis.")
            bullet("Allowable force — breaking force divided by the safety factor.")
            bullet("Allowable torque — resulting torque on the arbor, in N·mm.")
            bullet("Contact ratio — average number of teeth simultaneously in mesh; it should exceed 1.2.")
        }

        HelpSection(title: "Formulas") {
            formula("Wt = σ · b · m · Y        (Lewis)")
            formula("Y(20°) = 0.154 − 0.912/N")
            formula("Y(14.5°) = 0.124 − 0.684/N")
            formula("Min teeth (undercut) = 2(1−x) / sin²α")
            Text("The contact ratio is computed for the complete pair (this gear + mating gear), with distinct formulas for external and internal meshes.")
        }

        HelpSection(title: "Horological use cases") {
            bullet("Standard train wheel (center wheel, third wheel): module 0.10–0.30, 'Standard Train (3× m)' shaft logic, 1.5× web.")
            bullet("Pinion with 6–12 leaves: the undercut warning is expected — watchmaking traditionally uses cycloidal profiles or modified addenda; read the Lewis force with caution at these scales.")
            bullet("Annular ring (internal teeth): choose 'Internal (Annular)', 4–5× web, and read 'Outer Ring Dia' as the frame diameter.")
            bullet("Mainspring barrel and main arbor: 'Main Arbor (6× m)' logic, hardened steel; allowable torque indicates the wheel's transmission capacity.")
            bullet("Material choice: compare C385 brass, hardened steel and BeCu at constant geometry using the breaking force — steel roughly triples the capacity of brass.")
        }

        HelpSection(title: "Limitations") {
            bullet("Involute spur teeth only — no cycloidal profiles, no helical gears.")
            bullet("The Lewis force is a static tooth-root estimate: it covers neither wear, scoring, nor fatigue.")
            bullet("Web and hub ratios are workshop rules of thumb, to be validated by experience.")
        }
    }
}

#Preview {
    HelpView()
}
