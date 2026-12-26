# V94 — fichiers modifiés

## Production

- `war_engine/ai/french_hard_v94.gd` : ordre des priorités, feu et vérification finale des déplacements.
- `french_woodland_v94.gd` : composante forestière Niederwald, exposition native aux canons observés, positions masquées et retranchements payés.
- `french_corridor_v94.gd` : QG de groupe, source bloquée, gardes locaux et réseaux post-déplacement.
- `tactical_ai.gd` : route le Difficile français vers V94 ; Normal et Prusse conservés.
- `french_hard_v93.gd` : point d’extension du repli, désactivé par défaut, avec l’ancien appel conservé ; V94 seul évite la recherche inutile sur un poste sûr.
- `war_engine/presentation/artillery_preview.gd` : copie de prévision, visibilité figée et budget natif conditionnel.
- `main.gd`, `map_view.gd`, `packs/1870/fr.json` : superposition des points blancs et du jaune conditionnel, aide.
- `project.godot`, `export_presets.cfg` : métadonnées0.8.94/code43 et nom d’export.

## Tests et livraison

Nouvelles suites V94, simulateurs complet/secteur, smoke du code compilé ; les tests V91/V92 actualisent seulement le routeur ou les métadonnées courantes, sans affaiblir leurs assertions de comportement. Résultats, captures et rapports V94 ajoutés. Les fichiers `.uid` sont les métadonnées Godot correspondantes.

Moteur, scénario JSON, contrôleurs V85/V88, Normal, Prusse, ressources Graphisme 12/BD 2, règles et sauvegardes : aucun changement de contenu. V93 expose un point d’extension de maintien désactivé par défaut ; seul V94 conserve le poste de cavalerie déjà sûr. Les archives de livraison et manifestes sont dans `releases/` du dépôt.

## Liste des fichiers contre V93 (rapports et résultats ajoutés inclus)

```
A	prototype_1870/VERSION_V94.md
M	prototype_1870/export_presets.cfg
M	prototype_1870/packs/1870/fr.json
M	prototype_1870/project.godot
A	prototype_1870/tests/v43/fixtures/v94_retreat_t4.json
A	prototype_1870/tests/v43/simulate_v94_full.gd
A	prototype_1870/tests/v43/simulate_v94_full.gd.uid
A	prototype_1870/tests/v43/simulate_v94_sectors.gd
A	prototype_1870/tests/v43/simulate_v94_sectors.gd.uid
M	prototype_1870/tests/v43/test_v91_defence.gd
M	prototype_1870/tests/v43/test_v92_defence.gd
A	prototype_1870/tests/v43/test_v94_artillery_preview.gd
A	prototype_1870/tests/v43/test_v94_artillery_preview.gd.uid
A	prototype_1870/tests/v43/test_v94_defence.gd
A	prototype_1870/tests/v43/test_v94_defence.gd.uid
A	prototype_1870/tests/v43/verify_v94_compiled.gd
A	prototype_1870/tests/v43/verify_v94_compiled.gd.uid
A	prototype_1870/tests/v43/verify_v94_retreat_phase.gd
A	prototype_1870/war_engine/ai/french_corridor_v94.gd
A	prototype_1870/war_engine/ai/french_corridor_v94.gd.uid
M	prototype_1870/war_engine/ai/french_hard_v93.gd
A	prototype_1870/war_engine/ai/french_hard_v94.gd
A	prototype_1870/war_engine/ai/french_hard_v94.gd.uid
A	prototype_1870/war_engine/ai/french_woodland_v94.gd
A	prototype_1870/war_engine/ai/french_woodland_v94.gd.uid
M	prototype_1870/war_engine/ai/tactical_ai.gd
A	prototype_1870/war_engine/presentation/artillery_preview.gd
A	prototype_1870/war_engine/presentation/artillery_preview.gd.uid
M	prototype_1870/war_engine/presentation/main.gd
M	prototype_1870/war_engine/presentation/map_view.gd
A	prototype_1870/FICHIERS_MODIFIES_V94.md
A	prototype_1870/RAPPORT_V94.md
A	prototype_1870/TESTS_V94.md
A	prototype_1870/captures/v94_artillery/artillery_v93_mixed_limbered.png
A	prototype_1870/captures/v94_artillery/artillery_v94_limbered_0.6.png
A	prototype_1870/captures/v94_artillery/artillery_v94_limbered_1.0.png
A	prototype_1870/captures/v94_artillery/artillery_v94_limbered_1.8.png
A	prototype_1870/captures/v94_artillery/artillery_v94_mixed_limbered.png
A	prototype_1870/tests/results/v94/apk_info.json
A	prototype_1870/tests/results/v94/badging.txt
A	prototype_1870/tests/results/v94/checks_summary.json
A	prototype_1870/tests/results/v94/cold_source_results.json
A	prototype_1870/tests/results/v94/compiled_smoke.json
A	prototype_1870/tests/results/v94/frozen_game_sources.json
A	prototype_1870/tests/results/v94/full_comparison.json
A	prototype_1870/tests/results/v94/full_v94.json
A	prototype_1870/tests/results/v94/full_v94.json.state.json
A	prototype_1870/tests/results/v94/full_v94.log
A	prototype_1870/tests/results/v94/legacy_sector_equivalence.json
A	prototype_1870/tests/results/v94/preserved_files.json
A	prototype_1870/tests/results/v94/regression_results.json
A	prototype_1870/tests/results/v94/render.log
A	prototype_1870/tests/results/v94/render_compiled_v93.log
A	prototype_1870/tests/results/v94/render_compiled_v94.log
A	prototype_1870/tests/results/v94/retreat_phase.json
A	prototype_1870/tests/results/v94/retreat_phase.log
A	prototype_1870/tests/results/v94/sector_comparison.json
A	prototype_1870/tests/results/v94/sector_v94.json
A	prototype_1870/tests/results/v94/signature.txt
A	prototype_1870/tests/results/v94/v93_hook_equivalence.json
```
