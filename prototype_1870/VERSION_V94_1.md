# V94.1 — affichage de la sélection d’artillerie

Base : V94 publiée, commit `11bec8320372c6ae3cb459585d4fb7503ed0180c`.
Branche indépendante : `v94-1-artillery-display`.
Godot 4.5.1 ; Android 0.8.94.1, code 44.

## Comportement demandé

- **En batterie** : suppression du jaune des hexagones de tir. Seuls les pions ennemis réellement visibles et légalement ciblables restent éclaircis. Le contour existant de portée maximale reste présent.
- **Attelé** : conservation du jaune de portée prévisionnelle après mise en batterie, simultanément aux points blancs de déplacement. Cette indication ne garantit pas de pouvoir déployer et tirer avec les PA restants.
- Sélection, confirmation au second toucher, terrain, ligne de vue, munitions, portées et coûts conservés.

Le calcul `fire_cells` reste intact : il sert à l’éclaircissement et à la légalité des tirs. Seul son dessin jaune est retiré. Le calcul et le dessin `potential_fire_cells` restent inchangés.

## Fichiers modifiés

- `war_engine/presentation/map_view.gd` : retrait du dessin jaune des tirs immédiats.
- `packs/1870/fr.json` : aide et indication adaptées au nouvel affichage.
- `war_engine/presentation/main.gd` : nom de version et préfixe du fichier JSON exporté uniquement.
- `project.godot`, `export_presets.cfg` : métadonnées et sortie Android V94.1.
- Nouveaux tests `tests/v43/test_v941_artillery_display.gd` et `artillery_display_spy.gd` ; résultats dans `tests/results/v94_1/` ; deux captures dans `captures/v94_1/` ; documentation V94.1.

## Préservation

Les 95 scripts compilés de l’IA et du moteur contenus dans l’APK sont identiques à ceux de V94. Les ressources Graphisme 12 et BD 2, le scénario, les profils d’IA, les sauvegardes et les protections Normal 15 % / Difficile 25 % restent inchangés. Le répertoire utilisateur et le certificat Android restent identiques pour permettre une mise à jour de la V94.

Ce correctif visuel hérite des qualités et des limites de l’IA V94 ; il ne constitue pas une amélioration de ses résultats de bataille. Voir `TESTS_V94_1.md` pour les contrôles réellement exécutés.
