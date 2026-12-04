# Tests réellement exécutés — V70.4

Godot officiel 4.5.1. 7995 assertions techniques réussies : 6942 sur 39 suites headless, cinq sur le parcours menu/BD2, et 1048 sur l'export personnel V70.3. 2859 assertions répétées après extraction/import à froid, non ajoutées au total. 6856 contrôles de simulations séparés.

| Suite | Résultat |
| --- | --- |
| v43/test_v4315 | 28/28 |
| v43/test_v4314 | 25/25 |
| v43/test_v4314_ui | 14/14 |
| v43/test_v4313 | 30/30 |
| v43/test_assault_commitment | 11/11 |
| v43/test_v4312 | 247/247 |
| v43/test_bridge_barrage | 17/17 |
| v43/test_assault_before_rest | 8/8 |
| test_ai_compat0833 | 18/18 |
| v36/test_hidden_worlds | 18/18 |
| v36/test_isolation | 45/45 |
| v43/test_enclosed_links | 25/25 |
| v43/test_adjacent_reinforcements | 32/32 |
| v43/test_ui | 30/30 |
| v43_export/test_export | 28/28 |
| v43_export/test_android_eof | 9/9 |
| v43/test_cavalry_village125 | 20/20 |
| v43/test_rifle_label | 18/18 |
| v43/test_v439_presentation | 102/102 |
| v43/test_surrender_journal | 11/11 |
| v43/test_variant_b | 1701/1701 |
| v43/test_raoult | 42/42 |
| v43/test_v4315_ui | 8/8 |
| v43/test_v4316 | 56/56 |
| graphics/test_availability10 | 353/353 |
| graphics/test_previous_save | 63/63 |
| graphics/test_contract | 2433/2433 |
| graphics/test_header09 | 795/795 |
| graphics/test_hud06 | 84/84 |
| graphics/test_guidance07 | 137/137 |
| graphics/test_feedback12 | 20/20 |
| v43/test_v4317_rules | 126/126 |
| v43/test_v4317_ai | 20/20 |
| v43/test_v70 | 26/26 |
| intro_bd/test_resume_direct | 9/9 |
| v43/test_v701 | 42/42 |
| v43/test_v702 | 80/80 |
| v43/test_v703 | 108/108 |
| v43/test_v704 | 103/103 |

## Ce qui a été vérifié

Nouveaux cas de choix de cibles canon et fusil, et de conservation du retranchement au contact : dégâts réels, coûts natifs, absence de recharge gratuite et observation intacte. Wœrth occupé/retranché, reprise d'objectif par assaut favorable, préparation en forêt, dégagement d'une batterie menacée, renforts adjacents et QG Raoult, variante B, cavalerie, ripostes, brouillard et conservation des informations autorisées. Parité exacte des décisions du Normal et des deux politiques prussiennes avec V70.3 sur des séquences d'ordres.

Export personnel V70.3 T20 chargé, validé, sauvegardé en copie et rechargé : état complet et score identiques, original intact. Aucun export personnel brut ajouté aux sources ou aux livrables.

Six panneaux BD2, ouverture depuis le menu, passage et reprise directe d'une sauvegarde contrôlés en headless. Graphisme 12 et ressources BD inchangés. Aucun nouveau rendu ou capture d'écran revendiqué.

APK Android 0.8.70.4/code19 compilé et signé : certificat identique à V70.3, CRC/alignement valides, contrôleurs et nouvelles fonctions présents dans le paquet ; tests et développement exclus. Archive extraite et importée à froid, six suites de règles/IA/graphismes/parcours réexécutées.

## Intégrité

324 fichiers de moteur, plateforme, scénario, ressources, BD et développement contrôlés par empreinte. Seuls quatre helpers/contrôleur IA et le script principal de présentation (version et préfixe d'export) changent dans ce périmètre. Moteur natif, paramètres militaires, Normal figé, IA prussienne, graphismes et BD conservés. Version et code Android également actualisés. Aucune opération Git distante.

## Échecs initiaux corrigés

La première priorité de fusil empêchait le retranchement d'un renfort en forêt et des contre-attaques favorables. Protection explicite de la préparation des couverts et des contre-attaques ; toutes les suites IA affectées ont été réexécutées sur le code final et passent. Le test historique V70.3 conserve la parité des politiques inchangées ; la nouvelle suite compare aussi le Normal directement au témoin V70.3 figé. La vérification finale du replay synthétique a initialement comparé trop strictement des Variants numériques int/float ; la comparaison JSON canonique a été réexécutée avec tous les ordres natifs : 710/710, état final identique, checkpoint de reprise T9 inclus. Le moteur de sauvegarde n’a pas été modifié.

## Limites / non exécuté

Les simulations comparatives sont deux fenêtres T2/T8 du scénario original et deux secteurs synthétiques de 20 tours ; le bilan tactique est détaillé dans COMPARAISON_IA_V70_4.md. Aucune nouvelle bataille complète de 95 unités sur vingt tours. Aucun essai physique, émulateur ou mesure tactile Android. Aucun taux de victoire statistique démontré. Les scores des fenêtres non terminées ne sont pas présentés comme des scores finaux.
