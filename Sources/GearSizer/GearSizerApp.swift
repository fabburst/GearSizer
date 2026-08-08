import SwiftUI

/// Apparence de l'interface, persistante via @AppStorage.
enum AppAppearance: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "Système"
        case .light: "Clair"
        case .dark: "Sombre"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

@main
struct GearSizerApp: App {
    @AppStorage("appearance") private var appearance: AppAppearance = .system
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(appearance.colorScheme)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 1040, height: 680)
        .commands {
            CommandGroup(replacing: .help) {
                Button("Aide Gear Sizer") { openWindow(id: "help") }
            }
        }

        Window("Aide Gear Sizer", id: "help") {
            HelpView()
                .preferredColorScheme(appearance.colorScheme)
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 660, height: 600)
    }
}
