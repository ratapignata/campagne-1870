# Tests exécutés — V70.3

Godot officiel 4.5.1. **7884 assertions techniques réussies** : 6863 sur 38 suites headless, cinq sur le parcours menu/BD et 1016 sur une sauvegarde personnelle ancienne en chargement/copie/rechargement natifs. 2834 assertions répétées après extraction et import à froid, non ajoutées au total.

| Suite | Résultat |
| --- | --- |
| `v43/test_v4315` | 28/28 |
| `v43/test_v4314` | 25/25 |
| `v43/test_v4314_ui` | 14/14 |
| `v43/test_v4313` | 30/30 |
| `v43/test_assault_commitment` | 11/11 |
| `v43/test_v4312` | 247/247 |
| `v43/test_bridge_barrage` | 17/17 |
| `v43/test_assault_before_rest` | 8/8 |
| `test_ai_compat0833` | 18/18 |
| `v36/test_hidden_worlds` | 18/18 |
| `v36/test_isolation` | 45/45 |
| `v43/test_enclosed_links` | 25/25 |
| `v43/test_adjacent_reinforcements` | 32/32 |
| `v43/test_ui` | 30/30 |
| `v43_export/test_export` | 28/28 |
| `v43_export/test_android_eof` | 9/9 |
| `v43/test_cavalry_village125` | 20/20 |
| `v43/test_rifle_label` | 18/18 |
| `v43/test_v439_presentation` | 102/102 |
| `v43/test_surrender_journal` | 11/11 |
| `v43/test_variant_b` | 1701/1701 |
| `v43/test_raoult` | 42/42 |
| `v43/test_v4315_ui` | 8/8 |
| `v43/test_v4316` | 56/56 |
| `graphics/test_availability10` | 353/353 |
| `graphics/test_previous_save` | 63/63 |
| `graphics/test_contract` | 2433/2433 |
| `graphics/test_header09` | 795/795 |
| `graphics/test_hud06` | 84/84 |
| `graphics/test_guidance07` | 137/137 |
| `graphics/test_feedback12` | 20/20 |
| `v43/test_v4317_rules` | 126/126 |
| `v43/test_v4317_ai` | 20/20 |
| `v43/test_v70` | 26/26 |
| `intro_bd/test_resume_direct` | 9/9 |
| `v43/test_v701` | 42/42 |
| `v43/test_v702` | 80/80 |
| `v43/test_v703` | 132/132 |

## Référence Normal vérifiée

Nouvelle suite V70.3 : 132/132. Normal français comparé à V70 Difficile sur quatre situations, deux styles et des séquences d’ordres réellement exécutés : ordre exact, plan de déplacement, observation inchangée, coûts natifs et état valide. Sauvegarde et reprise du mode Normal identiques. Paramètres de V70 figés et vérifiés ; une modification simulée du profil Difficile courant ne change pas le retranchement choisi par le Normal.

Le Normal garde notamment la récupération de munitions historique de V70 dans le cas ciblé où le Difficile actuel choisit un tir critique. Le Difficile français et les deux modes prussiens reproduisent leurs décisions V70.2 sur des séquences d’ordres. Les anciennes attentes Normal dans quatre suites de compatibilité sont mises à jour vers le témoin publié V70 Hard conformément à la demande ; leurs assertions de règles et celles des autres modes sont conservées.

## Intégrité et livraison

Quatre scripts figés identiques à V70, excepté leurs chemins de préchargement. ai_profiles_v70.json identique au fichier publié, empreinte 40d5aa998ae9f6408718d0392bc193f951b4ed462a4dc00231ae5baa55eb1f67. Le reste du corps tactique reste identique à V70.2 après la sélection Normal ; les helpers Difficile et prussiens sont inchangés. 172 fichiers contrôlés de moteur/plateforme/ressources/BD/scénario restent identiques. Empreinte du scénario c1b927a7c29e8a63b403df53ea6ecd00c06a0794b7fcaa8c7bd8cd8191a3faa1.

Ancienne sauvegarde V70.1 T20 Difficile chargée, sauvegardée dans une copie et rechargée : tous les états et le score sont conservés, export original intact. Aucun export personnel brut publié. Parcours menu, six scènes de BD2 et passage de l’introduction contrôlés en headless ; aucun rendu ou nouvelle capture revendiqué.

APK compilé, signé, CRC et alignement vérifiés ; même certificat et données, code 18. Présence des quatre contrôleurs figés et du JSON de paramètres vérifiée dans le paquet. Archive de code extraite/importée et testée à froid. Tests et développement exclus de l’APK.

## Non exécuté

Aucune nouvelle simulation de bataille comparative, aucune nouvelle bataille complète de 95 unités sur vingt tours, aucun essai physique ou émulateur Android. La vérification porte sur l’identité de la stratégie demandée et les règles, pas sur un nouveau taux de victoire. Les comparaisons de V70/V70.2 restent des résultats historiques, sans nouvelle validation globale du Difficile.
