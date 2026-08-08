import SwiftUI
import GearEngine
import GearReport
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var model = GearViewModel()
    @AppStorage("appearance") private var appearance: AppAppearance = .system

    var body: some View {
        HStack(spacing: 0) {
            inputForm
                .frame(width: 340)
            Divider()
            detailPane
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 940, minHeight: 620)
        .navigationTitle("Gear Sizer v4.2")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: exportPDF) {
                    Label("Exporter en PDF", systemImage: "doc.richtext")
                }
                .help("Exporter la fiche de dimensionnement en PDF")
            }
        }
    }

    // MARK: - Export PDF

    private func exportPDF() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.pdf]
        panel.canCreateDirectories = true
        panel.nameFieldStringValue = String(
            format: "GearSizer_N%d_m%.2f.pdf", model.inputs.teeth, model.inputs.module
        )
        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try PDFReport.render(inputs: model.inputs, results: model.results, to: url)
                NSWorkspace.shared.activateFileViewerSelecting([url])
            } catch {
                let alert = NSAlert()
                alert.messageText = "Échec de l'export PDF"
                alert.informativeText = error.localizedDescription
                alert.alertStyle = .warning
                alert.runModal()
            }
        }
    }

    // MARK: - Panneau de saisie

    private var inputForm: some View {
        Form {
            Section("Géométrie") {
                Picker("Type de géométrie", selection: $model.inputs.geometry) {
                    ForEach(GeometryType.allCases) { Text($0.localizedTitle).tag($0) }
                }
                LabeledContent("Module (mm)") {
                    NumericField(value: $model.inputs.module)
                        .onChange(of: model.inputs.module) { model.applyShaftRule() }
                }
                Stepper(value: $model.inputs.teeth, in: 3...400) {
                    LabeledContent("Dents (N)", value: "\(model.inputs.teeth)")
                }
                LabeledContent("Largeur de denture (mm)") {
                    NumericField(value: $model.inputs.faceWidth)
                }
                Picker("Angle de pression", selection: $model.inputs.pressureAngle) {
                    ForEach(PressureAngle.allCases) { Text($0.title).tag($0) }
                }
                LabeledContent("Déport de profil (x)") {
                    NumericField(value: $model.inputs.profileShift)
                }
            }

            Section("Matériau & Charge") {
                Picker("Matériau", selection: $model.inputs.material) {
                    ForEach(GearMaterial.all) {
                        Text("\($0.name) (\(Int($0.allowableStress)) MPa)").tag($0)
                    }
                }
                Picker("Rapport de voile", selection: $model.inputs.webMultiplier) {
                    Text("1.0× (Délicat)").tag(1.0)
                    Text("1.5× (Défaut)").tag(1.5)
                    Text("2.0× (Durable)").tag(2.0)
                    Text("2.5× (Exigeant)").tag(2.5)
                    Text("4.0× (Annulaire)").tag(4.0)
                    Text("5.0× (Annulaire HD)").tag(5.0)
                }
                LabeledContent("Coefficient de sécurité") {
                    NumericField(value: $model.inputs.safetyFactor)
                }
            }

            if model.inputs.geometry == .external {
                Section("Gestion de l'arbre") {
                    Picker("Logique d'arbre", selection: $model.shaftRule) {
                        ForEach(ShaftRule.presets, id: \.self) { Text($0.title).tag($0) }
                    }
                    LabeledContent("Ø Alésage (mm)") {
                        NumericField(value: $model.inputs.boreDiameter)
                            .disabled(!model.isManualShaft)
                    }
                    Picker("Rapport de moyeu", selection: $model.inputs.wallMultiplier) {
                        Text("1.5× (Fin)").tag(1.5)
                        Text("2.5× (Défaut)").tag(2.5)
                        Text("3.5× (Lourd)").tag(3.5)
                    }
                }
            }

            Section("Roue conjuguée") {
                Stepper(value: $model.inputs.matingTeeth, in: 3...400) {
                    LabeledContent(
                        model.inputs.geometry == .external ? "Dents conjuguées (N₂)" : "Dents du pignon (N₁)",
                        value: "\(model.inputs.matingTeeth)"
                    )
                }
            }

            Section("Apparence") {
                Picker("Thème", selection: $appearance) {
                    ForEach(AppAppearance.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
            }
        }
        .formStyle(.grouped)
    }

    // MARK: - Panneau de résultats

    private var detailPane: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                GearCanvasView(results: model.results, highlighted: model.highlighted)
                    .frame(height: 380)
                    .background(Color(nsColor: .underPageBackgroundColor))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(.quaternary)
                    }

                if !model.results.warnings.isEmpty {
                    warningsBanner
                }

                HStack(alignment: .top, spacing: 16) {
                    draftingBlock
                    engineeringBlock
                }
            }
            .padding(20)
        }
    }

    private var warningsBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(model.results.warnings) { warning in
                Label(warning.localizedMessage, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout)
                    .foregroundStyle(.yellow)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.yellow.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Color.yellow.opacity(0.4))
        }
    }

    private var draftingBlock: some View {
        ResultBlock(title: "Diamètres de tracé") {
            ResultRow(label: "Cercle de tête", value: mm(model.results.tipDiameter),
                      layer: .tip, highlighted: model.highlighted) { model.toggleHighlight(.tip) }
            ResultRow(label: "Cercle primitif", value: mm(model.results.pitchDiameter),
                      layer: .pitch, highlighted: model.highlighted) { model.toggleHighlight(.pitch) }
            ResultRow(label: "Cercle de pied", value: mm(model.results.rootDiameter),
                      layer: .root, highlighted: model.highlighted) { model.toggleHighlight(.root) }
            ResultRow(label: model.inputs.geometry == .external ? "Limite matière" : "Ø ext. couronne",
                      value: mm(model.results.materialLimitDiameter),
                      layer: .material, highlighted: model.highlighted) { model.toggleHighlight(.material) }
            ResultRow(label: "Moyeu / épaulement",
                      value: model.inputs.geometry == .external ? mm(model.results.bossDiameter) : "N/A",
                      layer: .boss, highlighted: model.highlighted) { model.toggleHighlight(.boss) }
            ResultRow(label: model.inputs.geometry == .external ? "Alésage arbre" : "Jeu intérieur",
                      value: model.inputs.geometry == .external
                        ? mm(model.results.boreDiameter)
                        : String(format: "%.2f mm", model.results.tipDiameter),
                      layer: .bore, highlighted: model.highlighted) { model.toggleHighlight(.bore) }
        }
    }

    private var engineeringBlock: some View {
        ResultBlock(title: "Données cinématiques & ingénierie") {
            ResultRow(label: "Force de rupture (Wt)",
                      value: String(format: "%.2f N", model.results.breakingForce), tint: .red)
            ResultRow(label: "Force admissible (Wt/S)",
                      value: String(format: "%.2f N", model.results.allowableForce))
            ResultRow(label: "Couple admissible",
                      value: String(format: "%.3f N·mm", model.results.allowableTorque))
            ResultRow(label: "Type de matériau", value: model.inputs.material.name)
            ResultRow(label: "Cercle de base", value: mm(model.results.baseDiameter))
            ResultRow(label: "Rapport de conduite",
                      value: model.results.contactRatio.map { String(format: "%.3f", $0) } ?? "—")
            ResultRow(label: "Facteur de Lewis (Y)",
                      value: String(format: "%.4f", model.results.lewisFactor))
            ResultRow(label: "Pas linéaire (p)", value: mm(model.results.linearPitch))
            ResultRow(label: "Pas angulaire",
                      value: String(format: "%.4f°", model.results.angularPitch))
            ResultRow(label: "Hauteur de dent (h)", value: mm(model.results.toothHeight))
            ResultRow(label: "Épaisseur de voile", value: mm(model.results.webThickness))
        }
    }

    private func mm(_ value: Double) -> String {
        String(format: "%.4f mm", value)
    }
}

// MARK: - Composants

/// Champ numérique compact aligné à droite, dans le style des Form macOS.
private struct NumericField: View {
    @Binding var value: Double

    var body: some View {
        TextField("", value: $value, formatter: formatter)
            .textFieldStyle(.roundedBorder)
            .multilineTextAlignment(.trailing)
            .frame(width: 90)
    }

    private var formatter: NumberFormatter {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = 4
        return f
    }
}

/// Carte de résultats avec en-tête, style « inspector » macOS.
private struct ResultBlock<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title.uppercased())
                .font(.caption.bold())
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.quaternary.opacity(0.5))
            VStack(spacing: 2) { content }
                .padding(8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(nsColor: .controlBackgroundColor))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(.quaternary)
        }
    }
}

/// Ligne de résultat ; quand `layer` est fourni, un clic met la couche
/// correspondante du schéma en surbrillance (clic répété = désélection).
private struct ResultRow: View {
    let label: String
    let value: String
    var layer: PreviewLayer? = nil
    var highlighted: PreviewLayer? = nil
    var tint: Color = .cyan
    var action: () -> Void = {}

    private var isActive: Bool { layer != nil && layer == highlighted }

    var body: some View {
        Button(action: action) {
            HStack {
                Text(label.uppercased())
                    .font(.caption2)
                    .foregroundStyle(isActive ? .red : .secondary)
                Spacer()
                Text(value)
                    .font(.system(.body, design: .monospaced).bold())
                    .foregroundStyle(isActive ? .red : tint)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 5)
            .background(isActive ? Color.red.opacity(0.12) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(layer == nil)
    }
}

#Preview {
    ContentView()
}
