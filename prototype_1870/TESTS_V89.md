# Tests V89 réellement exécutés

Godot 4.5.1 stable officiel. Branche v89-french-prepared-lines.

- 63 suites historiques : 8 709/8 709 assertions fonctionnelles.
- Nouvelle suite test_v89_positions : 33/33. Cavalerie de lisière V88.1 : 33/33. Total distinct : 8 775 assertions, 65 suites.
- Résultat strict : 64/65 suites sans diagnostic d’erreur. test_ui réussit 30/30 mais conserve ObjectDB et 2 ressources utilisées à la fermeture. Le lancement bref reproduit ce diagnostic déjà connu.
- Première tentative : une préparation trop précoce retardait le soutien urgent de Wœrth et faisait échouer test_v84_defence. Priorité corrigée ; suite dédiée 43/43 puis campagne historique complète réexécutée. Les tests échoués initiaux ne sont pas présentés comme des validations.
- Positions ciblées : vrai paiement des PA, préparation puis tir à quatre hexagones, maintien des deux salves d’une unité déjà retranchée, dernier tir protégé, batterie productive prioritaire, repli avant coupure, rétablissement après sauvegarde, refus des menaces cachées et des fausses pinces frontales, protections 15/25 conservées.
- Sauvegarde utilisateur : chargement natif intégral et validation ; original intact ; activation française T13 terminée avec les deux politiques. Aucun ordre humain supplémentaire inventé. Ordres et survivants finaux identiques.
- Secteur actif synthétique : deux exécutions complètes de 8 tours/16 phases, plus une reproduction exacte de la référence au moyen du script livré. État initial identique. Ce secteur n’est pas une bataille complète.
- Scénario original : ouverture française T1 exécutée jusqu’à sa fin pour les deux politiques, mêmes 24 ordres. Aucun tour prussien fictif présenté comme un ordre du joueur.
- Import du projet et compilation Android release réussis. APK 0.8.89, code 37, signature prototype identique à V88.1, alignement, CRC et présence des nouveaux modules vérifiés. 266 fichiers d’exécution comparés sont identiques à V88.1 ; trois anciens scripts changent (contrôleur Hard, routage AI, numéro du menu) et les trois nouveaux modules AI sont présents. Les scripts moteur, politiques Normal, carte et règles sont identiques.
- Aucun essai Android sur appareil ou émulateur ; démon ADB absent. Aucune nouvelle bataille complète de 20 tours.

## Reproduction
Depuis la racine du dépôt, avec Godot 4.5.1 :

```sh
godot --headless --path prototype_1870 --script res://tests/v43/test_v89_positions.gd
godot --headless --path prototype_1870 --script res://tests/v43/test_cavalry_eastern_edge.gd
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v89_sector.gd -- /tmp/secteur_v89.json
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v89_sector.gd -- /tmp/secteur_v88_1.json v88_1
```

probe_v89_save.gd accepte en arguments le chemin d’un export personnel et celui du rapport de sortie. Il ne modifie pas l’export. simulate_v89_opening.gd accepte un rapport de sortie et, facultativement, v88_1 pour l’ouverture de référence. Les scripts de vérification ne sont pas inclus dans l’APK.
