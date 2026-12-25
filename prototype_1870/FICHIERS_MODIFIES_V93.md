# V93 — fichiers modifiés

Comparaison du code livré avec V92 ; les rapports, résultats de tests et captures V93 s’ajoutent à cette liste.

- prototype_1870/VERSION_V93.md
- prototype_1870/export_presets.cfg
- prototype_1870/packs/1870/fr.json
- prototype_1870/packs/1870/regimental_trial_v43.json
- prototype_1870/project.godot
- prototype_1870/tests/v43/fixtures/v93_woerth_t5.json
- prototype_1870/tests/v43/simulate_v93_full.gd
- prototype_1870/tests/v43/simulate_v93_sectors.gd
- prototype_1870/tests/v43/test_v4316.gd
- prototype_1870/tests/v43/test_v4317_rules.gd
- prototype_1870/tests/v43/test_v70.gd
- prototype_1870/tests/v43/test_v88_woerth_reserve.gd
- prototype_1870/tests/v43/test_v91_1_sorties.gd
- prototype_1870/tests/v43/test_v91_defence.gd
- prototype_1870/tests/v43/test_v92_defence.gd
- prototype_1870/tests/v43/test_v93_artillery_ui.gd
- prototype_1870/tests/v43/test_v93_defence.gd
- prototype_1870/tests/v43/test_v93_reactions.gd
- prototype_1870/tests/v43/test_v93_relief.gd
- prototype_1870/tests/v43/verify_v93_compiled.gd
- prototype_1870/war_engine/ai/french_defence_v93.gd
- prototype_1870/war_engine/ai/french_defence_v93.gd.uid
- prototype_1870/war_engine/ai/french_encirclement_v93.gd
- prototype_1870/war_engine/ai/french_encirclement_v93.gd.uid
- prototype_1870/war_engine/ai/french_hard_v93.gd
- prototype_1870/war_engine/ai/french_hard_v93.gd.uid
- prototype_1870/war_engine/ai/french_relief_v93.gd
- prototype_1870/war_engine/ai/french_relief_v93.gd.uid
- prototype_1870/war_engine/ai/tactical_ai.gd
- prototype_1870/war_engine/presentation/main.gd
- prototype_1870/war_engine/presentation/map_view.gd

Les quatre modules v93 ajoutent la prévention globale au contrôleur V85/V88 ; engine.gd et les autres règles restent inchangés. Le scénario ne change que la riposte du Chassepot et l’empreinte de compatibilité. Les tests historiques modifiés ont des attentes explicitement adaptées à ces changements, avec les vérifications de légalité et d’immutabilité conservées.
