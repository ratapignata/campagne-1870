# V94 — tests réellement exécutés

Godot 4.5.1 stable officiel. Sources de jeu figées152 entrées ; APK0.8.94/code43.

| Exécution | Résultat |
|---|---|
| Non-régression,77 suites |9054/9054 fonctionnels ; strict77/77, voir l’avertissement historique de fermeture UI |
| Bois, feu, réseaux post-déplacement |36/36, compris dans les 9054 |
| Aperçu canons attelés, PA et brouillard |16/16, compris dans les 9054 |
| Programme natif compilé |50/50 ;95 scripts moteur/IA et 3présentation identiques à l’APK |
| Import de l’archive sans caches +6 suites |2548/2548 |
| Nouvelle bataille V94,95 unités,20 tours |40 phases,4764 contrôles sans échec, terminée |
| Référence complète V93 |40 phases déjà exécutées,5166 contrôles ; pas relancée |
| Nouveau secteur synthétique21 unités, tours 6–13 |16 phases,348/348 |
| Rejeu causal de notre propre T4, repli cavalerie |73/73, phase achevée,0 inversion de fr_26 |
| Rendu OpenGL, zooms0,6/1/1,8 |16/16 d’interface ; captures |
| Rendu des programmes compilés V93/V94 |Même fixture, état réel préservé |
| APK : signature, version, certificat, CRC, alignement |Réussis ; scénario/moteur, Graphisme 12 et BD 2 comparés à V93 |
| Android physique / émulateur |Non effectués |
| Nouvelle bataille complète Normal / multigraines |Non effectuées |

Les commandes reproductibles sont dans `tests/v43/simulate_v94_full.gd`, `simulate_v94_sectors.gd`, `verify_v94_compiled.gd`, `test_v94_defence.gd` et `test_v94_artillery_preview.gd`. Le rejeu causal `verify_v94_retreat_phase.gd` reçoit `-- chemin_fixture_v94_retreat_t4.json sortie_rejeu.json`. Le programme natif exporté reçoit le script externe avec `--script`, puis `-- V94 chemin_sortie.json 769233 hard 1`. Le smoke compilé reçoit `-- sortie_smoke.json chemin_absolu_fixture_v93_woerth_t5.json`. La fixture T5 est celle déjà enregistrée par notre simulation automatique V93, pas la sauvegarde personnelle du joueur. Les préréglages Android publics restent présents ; SDK et modèles Godot doivent être installés localement.

Détails et limites : [rapport](RAPPORT_V94.md), résultats bruts dans `tests/results/v94`. Les régressions de priorité et erreurs de fixture des candidats intermédiaires ont été corrigées avant gel et revalidation. Le classement strict final est indiqué ci-dessus. L’avertissement historique de fermeture UI a été observé dans des exécutions précédentes ; aucun correctif de fuite revendiqué. Les résultats d’efficacité, y compris les baisses de tirs éventuelles, sont rapportés sans assimiler contrôles techniques et supériorité tactique.
