// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GearSizer",
    platforms: [.macOS(.v14)],
    targets: [
        // Moteur de calcul pur (aucune dépendance UI) : testable, réutilisable.
        .target(name: "GearEngine"),
        // Génération de la fiche PDF (AppKit/CoreGraphics).
        .target(
            name: "GearReport",
            dependencies: ["GearEngine"]
        ),
        // Application SwiftUI.
        .executableTarget(
            name: "GearSizer",
            dependencies: ["GearEngine", "GearReport"]
        ),
        .testTarget(
            name: "GearEngineTests",
            dependencies: ["GearEngine", "GearReport"]
        )
    ]
)
