# Tests réellement exécutés — V70.5

Godot officiel 4.5.1 : **8093 contrôles techniques réussis** — 7040 sur 40 suites headless, cinq sur le menu/BD2, et 1048 sur une ancienne sauvegarde personnelle. 2877 contrôles répétés après extraction et import à froid, non ajoutés au total.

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
| v43/test_v703 | 100/100 |
| v43/test_v704 | 79/79 |
| v43/test_v705 | 130/130 |

## Normal français vérifié

Nouvelle suite V70.5 : 130/130. Comparaisons à un témoin indépendant provenant de V70.4 sur six situations, deux styles et des séquences d’ordres natifs : cible de canon exposée, écran masquant une batterie, munitions faibles sous menace d’objectif, décalage d’infanterie suivi d’un tir, occupation de Wœrth, état T8 avec les 95 unités déclarées. Ordres et continuations identiques, observations intactes, PA réellement payés, états valides. Une modification simulée des paramètres du Difficile ne change pas la référence Normal.

Le Normal et toutes les données d’une partie sont sauvegardés/rechargés à l’identique ; la décision après reprise est identique. Le Difficile français et les deux IA prussiennes restent identiques à V70.4 sur des séquences réellement exécutées. Les suites historiques qui attendaient l’ancien Normal sont mises à jour vers V70.4 ; les assertions de règles sont conservées. La vérification de parité du Normal V70.3 dans la suite V70.4 est remplacée par la nouvelle parité explicitement demandée.

## Préservation et APK

Six contrôleurs figés et leurs six témoins correspondent au commit V70.4, avec seuls les préchargements adaptés. Profil figé identique au JSON de V70.4. Corps tactique courant du Difficile/des deux IA prussiennes identique après le routage. Moteur, scénario, armes, graphismes, BD2 et plateforme inchangés. Seules les descriptions des modes et les métadonnées de version sont actualisées dans l’interface.

Ancien export personnel V70.3 T20 : chargement natif, checksum, validation, pertes rapprochées, copie sauvegardée/rechargée avec état et score identiques. Original intact ; aucun export personnel brut ajouté aux livrables. Parcours menu/BD2/passage et reprise directe vérifiés en headless.

APK compilé et signé : code20, certificat et données d’application conservés, CRC et alignement valides. Six contrôleurs figés et leur profil vérifiés dans le paquet ; textes des modes identiques aux sources ; tests et développement exclus. Archive extraite/importée à froid, puis six suites exécutées à nouveau.

## Non exécuté / limites

Aucune nouvelle bataille simulée : cette livraison affecte une stratégie existante au Normal, sans nouvelle modification tactique du Difficile. Les résultats V70.4, y compris leurs limites sur les secteurs synthétiques de vingt tours, restent historiques. Aucun nouveau taux de victoire ou gain de difficulté démontré. Aucun essai physique, émulateur, mesure tactile ou nouvelle capture Android.
