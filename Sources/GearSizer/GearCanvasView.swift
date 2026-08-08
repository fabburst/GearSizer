import SwiftUI
import GearEngine

/// Schéma 2D de la roue, dessiné avec Canvas.
/// Conventions couleurs du schéma : cyan = tête, vert = primitif,
/// gris = pied/limite matière, rouge = couche sélectionnée.
struct GearCanvasView: View {
    let results: GearResults
    let highlighted: PreviewLayer?

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let outerRadius = max(
                results.tipDiameter,
                results.materialLimitDiameter,
                results.bossDiameter,
                0.001
            ) / 2
            let scale = (min(size.width, size.height) / 2 - 24) / outerRadius

            func circle(_ diameter: Double) -> Path {
                let r = max(diameter, 0) / 2 * scale
                return Path(ellipseIn: CGRect(
                    x: center.x - r, y: center.y - r,
                    width: 2 * r, height: 2 * r
                ))
            }

            func stroke(_ path: Path, layer: PreviewLayer, color: Color,
                        dashed: Bool = false, width: CGFloat = 1) {
                let active = highlighted == layer
                context.stroke(
                    path,
                    with: .color(active ? .red : color),
                    style: StrokeStyle(
                        lineWidth: active ? 3 : width,
                        dash: dashed ? [4] : []
                    )
                )
            }

            func fill(_ path: Path, color: Color) {
                context.fill(path, with: .color(color))
            }

            let dark = Color(nsColor: .underPageBackgroundColor)
            let card = Color(nsColor: .controlBackgroundColor)

            if results.bossDiameter > 0, results.materialLimitDiameter > results.pitchDiameter {
                // Couronne interne : anneau matière + évidement jusqu'au pied de dent.
                fill(circle(results.materialLimitDiameter), color: card)
                stroke(circle(results.materialLimitDiameter), layer: .material, color: .gray)
                fill(circle(results.rootDiameter), color: dark)
                stroke(circle(results.rootDiameter), layer: .root, color: .gray, width: 2)
            } else {
                // Roue externe : corps jusqu'au pied, limite matière en pointillés,
                // moyeu, puis alésage.
                fill(circle(results.rootDiameter), color: card)
                stroke(circle(results.rootDiameter), layer: .root, color: .gray, width: 2)
                stroke(circle(results.materialLimitDiameter), layer: .material,
                       color: .gray.opacity(0.7), dashed: true)
                fill(circle(results.bossDiameter), color: .gray.opacity(0.35))
                stroke(circle(results.bossDiameter), layer: .boss, color: .cyan)
                fill(circle(results.boreDiameter), color: dark)
                stroke(circle(results.boreDiameter), layer: .bore, color: .gray.opacity(0.6))
            }

            stroke(circle(results.pitchDiameter), layer: .pitch,
                   color: .green.opacity(0.5), dashed: true)
            stroke(circle(results.tipDiameter), layer: .tip,
                   color: .cyan.opacity(0.7), dashed: true)
        }
        .overlay(alignment: .top) {
            Text("CLIQUEZ SUR UN DIAMÈTRE POUR LE METTRE EN ÉVIDENCE")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .padding(.top, 10)
        }
        .accessibilityLabel("Gear cross-section preview")
    }
}

#Preview {
    GearCanvasView(results: GearCalculator.evaluate(GearInputs()), highlighted: .tip)
        .frame(width: 380, height: 380)
}
