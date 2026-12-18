# Tests V90 réellement exécutés

Godot 4.5.1 stable officiel. Branche v90-french-depth-and-retreat.

- Campagne finale :66 suites, 8804 assertions, zéro échec et zéro diagnostic d’erreur dans cette exécution.
- Nouveau test test_v90_defence :28/28. Tests V89 et cavalerie de lisière :33/33 chacun. Contrôles de relève, formations, tir, charge, Raoult, sauvegardes, brouillard, graphisme et interface inclus dans la campagne.
- Import d’une copie sans cache :5 suites/242 assertions propres, dont UI30/30 et Normal118/118. Aucun correctif général des anciennes libérations de ressources n’est revendiqué ; leur ancien avertissement ne s’est pas manifesté dans ces exécutions.
- Deux batailles originales complètes :V89 etV90,95 unités,20 tours/40 phases chacune, graine 769233 / style 1, véritables IA actives et règles natives. Zéro échec de validation. Contrôles de sauvegarde aux tours1/10/20, plus checkpoints par phase après reprise du Cloud. Voir rapports bruts pour le nombre de contrôles, qui inclut les vérifications de reconstruction après coupure.
- Réconciliation indépendante des événements avec les pertes, conservation des effectifs (y compris les renforts encore en attente s’il y en a), prisonniers et score60/20/20.
- Signature Android identique à V89, version0.8.90/code 38, package identique ; CRC, alignement, nouveaux modules et identité des81 scripts compilés avec le programme de bataille vérifiés.
- Syntaxe du pilote de bataille révisé vérifiée par Godot, code de sortie0. Une première invocation a échoué avant ce contrôle, faute de dossier utilisateur/cache accessible ; relance réussie avec des chemins XDG dans le workspace. Les simulations déjà lancées n’ont pas été interrompues et les sources de jeu n’ont pas changé.
- Pas d’essai sur appareil Android ou émulateur ; l’absence d’ADB ne constitue pas un test physique.

Les premières mises au point ont corrigé deux attentes de tests : le compteur d’isolement natif est remis à zéro dès qu’une liaison revient, contrairement à supply_interrupted ; l’objectif principal utilise aussi state.owner. Les budgets de changement de formation et le maintien de l’écran après un repli préventif ont ensuite été vérifiés avant gel du code. Les essais de mise au point ne sont pas comptés comme des validations finales.

## Reproduction

```sh
godot --headless --path prototype_1870 --script res://tests/v43/test_v90_defence.gd
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v90_full.gd -- V90 /tmp/bataille_v90.json 769233 hard 1
```

Le second script écrit un rapport et un checkpoint atomique après chaque phase. Une nouvelle invocation avec le même fichier reprend un point valide ou reconstruit les phases enregistrées. Il refuse un scénario, état initial ou code compilé incompatible. Le test complet est coûteux en CPU. Pour reproduire la référence exacte, utiliser les sources V89 et le protocole fourni ; le script sectoriel propose aussi une comparaison locale v89, distincte d’une bataille complète.
