# Gear Sizer

Application macOS native de dimensionnement d'engrenages horlogers — roues et pignons à denture droite involute, externes ou internes (couronnes).

Pensée pour l'atelier : calcul instantané des diamètres de tracé, résistance en pied de dent, rapport de conduite de la paire, et fiche de dimensionnement PDF archivable.

## Fonctionnalités

- **Géométrie complète** — cercles de tête, primitif, pied, base ; module, nombre de dents, angle de pression 20° / 14,5°, déport de profil, largeur de denture
- **Denture externe et interne** — conventions de déport correctes pour les couronnes annulaires
- **Résistance (Lewis)** — force de rupture, force admissible avec coefficient de sécurité réglable, couple transmissible sur l'arbre
- **Rapport de conduite de la paire** — calculé avec la roue conjuguée, formules distinctes pour engrènement externe et interne
- **Gestion de l'arbre** — règles automatiques de l'atelier (2× à 6× le module) ou saisie manuelle, dimensionnement du moyeu
- **Garde-fous** — risque de contre-dépouille, conduite insuffisante, conflit jante/moyeu, géométrie dégénérée
- **Schéma interactif** — cliquer sur un diamètre dans la liste le met en évidence sur le dessin
- **Export PDF** — fiche de dimensionnement A4 : paramètres, schéma coté, résultats, avertissements
- **Interface française**, mode sombre / clair / système, aide intégrée bilingue (français / anglais) avec cas d'usage horlogers

## Prérequis

- macOS 14 ou ultérieur
- Swift 6 (Xcode 16+ ou toolchain installée)

## Compilation et lancement

```bash
# Lancer directement
swift run

# Lancer les tests
swift test

# Produire GearSizer.app (release + bundle + icône + signature ad-hoc)
./Scripts/build_app.sh
```

Le projet est un Swift Package standard : il s'ouvre aussi directement dans Xcode (`Package.swift`).

## Architecture

```
Sources/
├── GearEngine/    Moteur de calcul pur — géométrie, Lewis, conduite, garde-fous
├── GearReport/    Génération de la fiche PDF (CoreGraphics / AppKit)
└── GearSizer/     Application SwiftUI (@Observable, Canvas, Form)
Tests/
└── GearEngineTests/   Tests unitaires des formules et du rendu PDF
Scripts/
├── build_app.sh       Build release + bundle .app signé
└── generate_icon.py   Génération de l'icône .icns
```

## Formules de référence

- Diamètres : `d = N·m`, `da = d ± 2m(1∓x)`, `df = d ∓ 2m(1.25∓x)` (signes inversés en interne)
- Lewis : `Wt = σ · b · m · Y`, avec `Y(20°) = 0.154 − 0.912/N`, `Y(14.5°) = 0.124 − 0.684/N`
- Contre-dépouille : `N min = 2(1−x) / sin²α`
- Conduite : formule complète de la paire sur la longueur d'approche/ressaut

## Feuille de route

Voir [ROADMAP.md](ROADMAP.md) — mesure sur piges, calcul inverse pour la restauration, dimensionnement de la paire complète, export DXF, et plus.

## Licence

MIT — voir [LICENSE](LICENSE).
