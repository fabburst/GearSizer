# Feuille de route — Gear Sizer

Évolutions prévues, classées par priorité d'usage en horlogerie.

## v4.3 — Outillage d'atelier (prioritaire)

- [ ] **Mesure sur piges** — contrôle sur billes/rouleaux (M) pour vérifier l'épaisseur de dent et la qualité du taillage ; N pair/impair, denture interne et externe, choix du Ø de pige
- [ ] **Calcul inverse (restauration)** — déduire le module d'une roue existante à partir du Ø de tête mesuré et du nombre de dents, avec tolérance ; idem pour les pignons
- [ ] **Dimensionnement de la paire complète** — entraxe réel, jeu d'engrènement (backlash) et tolérances, correction de saillie du pignon pour 6–12 ailettes, vérification d'interférence
- [ ] **Export DXF / SVG** — tracé vectoriel pour découpe laser, électroérosion ou fraisage CNC
- [ ] **Presets / documents** — sauvegarde de configurations nommées (`.gearsizer`), réouverture et comparaison

## v4.4 — Métier horloger

- [ ] **Calcul de rouage complet** — chaîne barillet → échappement : rapports de transmission, tours/jour, cohérence (roue des 4e à 1 tour/min)
- [ ] **Profil cycloïdal horloger** — mode de calcul avec rapports de saillie usuels, en alternative à l'involute
- [ ] **Ajustements et frettage** — serrage roue/arbre, interférence et force d'emmanchement
- [ ] **Résistance de l'arbre et des pivots** — flexion de l'arbre, pression au pivot, frottement dans les paliers
- [ ] **Bibliothèque de matériaux étendue** — maillechort, or 18 ct, aluminium, ARCAP, nickel-phosphore ; matériau personnalisé en saisie libre
- [ ] **Références normatives NIHS** — modules préférentiels normalisés dans le sélecteur

## v4.5 — Confort

- [ ] Impression du schéma à l'échelle 1:1 (superposition sur la pièce)
- [ ] Glissement spécifique et rendement d'engrènement de la paire
- [ ] Comparaison côte à côte de deux configurations
- [ ] Copie des valeurs dans le presse-papiers en un clic
- [ ] Unités historiques (lignes, douzièmes) pour la restauration de pièces anciennes

## Réalisé

### v4.2

- [x] Géométrie externe / interne (couronne) avec déport de profil
- [x] Résistance de Lewis : rupture, admissible (coef. de sécurité), couple sur l'arbre
- [x] Rapport de conduite de la paire (externe et interne)
- [x] Garde-fous : contre-dépouille, conduite < 1,2, conflit jante/moyeu, géométrie dégénérée
- [x] Règles d'arbre automatiques (2× à 6× m), moyeu paramétrable
- [x] Schéma interactif avec mise en évidence des couches
- [x] Export PDF de la fiche de dimensionnement
- [x] Interface française, mode sombre/clair/système, aide bilingue FR/EN
