# Tests V70.2 réellement exécutés

Godot officiel 4.5.1. **7752 assertions techniques réussies** : 6731 sur 37 suites, 5 sur le parcours menu/BD en mode headless et 1016 sur le chargement/rechargement de la sauvegarde V70.1 personnelle. Les 3344 vérifications des simulations sont séparées. 2744 assertions répétées après extraction/import à froid, non ajoutées au total.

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

## Nouveaux contrats

Même état critique avec un canon en munitions faibles : V70.1 récupère et termine son activation sans tir, V70.2 effectue un vrai tir payé trois PA, avec le facteur 0,65 inchangé. Aucune munition n’est restituée.

Garnison : occupation réelle de Wœrth, PA de terrain exacts, retranchement réel, autres objectifs préservés ; deux salves légales d’infanterie depuis le village et absence de troisième tir gratuit ; écran de batterie réellement déplacé avec PA de fusil conservés ; approche d’assaut par route reproduite dans le moteur, ancien tir risqué reproduit, nouvelle détection validée, attelage et dégagement réellement exécutés hors de la zone d’assaut ; double coupure native, déplacement légal, liaison réellement rétablie et compteur remis à zéro ; terrain interdit/objectif occupé respectés ; comparaisons de décisions/continuations des politiques Normal et prussiennes ; pas de lecture d’ennemis cachés ; aller-retour de sauvegarde exact.

Les premiers essais ont révélé une préférence de déplacement excessive vers un autre objectif et une priorité de tir qui concurrençait des contre-attaques déjà valides. Corrigées avant le modèle final ; les anciens tests de préparation en forêt, de reprise de Wœrth et d’interception d’un cavalier passent. Un test synthétique de compatibilité fournissait initialement une observation sans ennemis à un monde sans brouillard : sa fixture explicite désormais les unités connues. Aucun moteur ou test de règle n’a été affaibli pour le satisfaire.

## Sauvegardes et intégrité

Export personnel V70.1 T20 : chargement natif, checksum et validation, comptage des combats, conservation des hommes, pertes rapprochées, copie sauvegardée/rechargée avec état et score identiques ; original intact. Les preuves publiques ne contiennent pas l’export privé.

Moteur, plateforme, scénario et ressources/BD vérifiés identiques à V70.1 ; helpers Normal et prussiens figés inchangés. Empreinte du scénario : c1b927a7c29e8a63b403df53ea6ecd00c06a0794b7fcaa8c7bd8cd8191a3faa1. Même certificat et données d’application. Aucun nouveau champ obligatoire dans les sauvegardes.

## Limites techniques et tests non exécutés

Parcours menu/BD2/passage sans création de sauvegarde validé en headless : 5/5. La tentative de rendu avec capture n’a pas pu démarrer : serveur X11/Xvfb absent dans cet environnement. Aucun résultat de capture, de fluidité sur smartphone ou de test tactile physique revendiqué ; les ressources graphiques et la BD restent inchangées. Les anciens tests détaillés de rendu de V70/V70.1 sont des résultats historiques, pas des tests réexécutés ici.

APK 0.8.70.2/code 17 compilé, signature/CRC/alignement contrôlés, contenu de test et développement exclus. Aucune installation sur appareil ou émulateur. Aucun nouveau déroulement complet du scénario réel de 95 unités sur vingt tours ; protocoles et limites des comparaisons dans COMPARAISON_IA_V70_2.md. Les fenêtres tactiques ne justifient pas un score final de bataille.

Les tests techniques réussis ne valident pas à eux seuls une difficulté supérieure. Le volume total de tirs de canon reste inférieur ou égal au témoin dans les deux secteurs et Frœschwiller tombe plus tôt dans l’un d’eux. Voir le bilan comparatif avant de retenir cette version comme référence.
