# Tests V91.1 réellement exécutés

Godot 4.5.1 stable officiel. Code de production figé avant la campagne finale, empreintes de 140 fichiers vérifiées après compilation.

- 68 suites, **8 858 assertions fonctionnelles réussies** ; zéro assertion échouée. 68 suites sans diagnostic. Les sorties brutes sont conservées.
- Nouveau test `tests/v43/test_v91_1_sorties.gd` : **26/26**, via le véritable contrôleur Difficile : refus des sorties exposées, retour payé à la lisière, cible résistante avec une ou deux menaces mobiles, salve depuis le bois, charge sûre à 2 PA, sauvegarde/relecture complète, repli après double coupure, brouillard et Normal inchangé.
- Le test de repli historique `test_v4317_ai` passe 20/20. Les contrôles actifs de V91, V85, stabilité des batteries, réserve Wœrth et cavalerie de lisière sont inclus dans la campagne.
- Programme natif compilé : **7/7** contrôles, dont retour payé, observation intacte et version / code 40. Ses **84 scripts compilés de moteur/IA sont identiques à ceux de l’APK**.
- APK signé avec le certificat V91 ; identifiant d’application, version 0.8.91.1 / code 40, CRC et alignement vérifiés. Les scripts compilés existants du moteur, les données, ressources graphiques et BD restent inchangés.
- Diagnostic connu : aucun dans la campagne finale. L’avertissement historique de fermeture UI a été observé pendant la mise au point ; aucun correctif de fuite n’est revendiqué.
- Aucun nouveau match complet de 20 tours, aucune reproduction exacte de la sauvegarde du joueur, aucun essai sur appareil Android ou émulateur. Les tests de la V91 antérieure ne sont pas comptés comme de nouveaux essais V91.1.

Reproduction ciblée :

```sh
godot --headless --path prototype_1870 --script res://tests/v43/test_v91_1_sorties.gd
godot --headless --path prototype_1870 --script res://tests/v43/verify_v91_1_compiled.gd -- /tmp/v91_1_verification.json
```

Le second pilote est celui exécuté dans le programme compilé de validation. Lancé depuis les sources, il effectue les mêmes sept contrôles fonctionnels ; son inventaire des fichiers .gdc est alors vide. L’inventaire des 84 scripts n’est disponible que dans un export compilé. Les cas synthétiques et leurs coordonnées figurent dans RAPPORT_V91_1.md. Les règles du jeu ne sont pas modifiées pour satisfaire les tests.
