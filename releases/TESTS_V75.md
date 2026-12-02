# Tests réellement exécutés — V75

Godot officiel 4.5.1 : **8205 contrôles techniques réussis**, dont 7130 sur 42 suites, cinq sur le menu/BD 2 et 1070 sur l’export personnel. Extraction/import à froid : **2844 contrôles répétés**, non ajoutés à ce total.

| Suite | Résultat final |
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
| v43/test_v75 | 96/96 |
| v43/test_v70 | 26/26 |
| intro_bd/test_resume_direct | 9/9 |
| v43/test_v701 | 42/42 |
| v43/test_v702 | 80/80 |
| v43/test_v703 | 100/100 |
| v43/test_v704 | 79/79 |
| v43/test_v705 | 118/118 |
| v43/test_v75_hq | 6/6 |

## V75 et préservation

102 contrôles spécifiques sur deux suites : approche routière et assaut d’infanterie exécutables par le moteur ; mise à l’abri du QG par un déplacement payé ; proximité de l’infanterie ; alerte de corridor avant double coupure ; repli légal conservant la salve ; garnison de Niederwald conservée face à une menace frontale ; retranchement avant contact ; deux tirs réels d’infanterie depuis une position préparée ; tir réel d’artillerie à munitions dégradées ; sauvegarde/reprise ; informations cachées ; parité exacte avec V70.4 du Normal français et des deux IA prussiennes sur deux styles et des séquences d’ordres.

La suite V70.5 ne compare plus le Difficile français à V70.4 : son changement est volontaire. Les contrôles de parité Normal et Prusse sont conservés et renforcés par la nouvelle suite. Aucun contrôle de légalité, PA ou règle de combat n’est supprimé.

Les premiers essais ont révélé deux conflits : les tirs des écrans pouvaient empêcher l’ouverture d’une ligne de canon ; l’anticipation de l’encerclement faisait abandonner des positions encore reliées. Ces essais ont été rejetés. Priorité de dégagement du canon rétablie ; anticipation resserrée à une première liaison perdue sous menace arrière visible ; distance des QG renforcée. Les replis de QG vers l’avant ont été reproduits sur un état synthétique chronologique T2 ; préférence arrière ajoutée, contrôle de l’exposition du trajet et correction du cache de transit ami. La nouvelle suite QG vérifie ce cas sans modifier les déplacements natifs. Les suites V70.1 et V43.16 repassent intégralement. Leurs échecs initiaux ne sont pas présentés comme des succès.

Le test de sauvegarde synthétique a nécessité de canoniser ses métadonnées numériques d’arrivée au format natif JSON avant de comparer l’état complet ; aucun changement du sérialiseur du jeu. L’export réel V70.3 T20 se charge et se réenregistre à l’identique dans une copie, score compris ; l’original reste intact. Aucun export personnel brut inclus dans les livrables.

## Simulations

Quatre simulations de secteur achevées : 21 unités, 20 tours, deux styles, référence V70.4 et V75 avec adversaire prussien actif identique. États initiaux identiques par paire, observations inchangées et ordres natifs validés. Comparaison complémentaire d’une phase française T8 avec 95 unités déclarées. Résultats, protocole et limites dans COMPARAISON_IA_V75.md. Les essais partiels abandonnés ne sont pas comptés comme des batailles terminées.

## Livraison et limites

APK 0.8.75/code 21 réellement compilé et signé : même paquet et certificat que V70.5, CRC et alignement valides, module V75 et copies Normal inclus, tests/développement exclus du paquet. Source ZIP sans caches ni APK ; import et sept suites répétés après extraction neuve. Intégrité vérifiée du moteur, du scénario, des profils, de Graphisme 12 et BD 2.

Aucun essai physique Android, émulateur, mesure tactile ou nouvelle capture Android. Pas de simulation complète nouvelle des 95 unités sur 20 tours ; pas de rejeu exact de la partie humaine ; pas de supériorité générale statistiquement démontrée. Aucune publication distante ou fusion de branche.
