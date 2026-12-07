# Tests V81 à 10 % réellement exécutés

Godot 4.5.1 stable officiel. Résultats finaux : **54 suites, 8 383 assertions réussies**, sans suite en échec après relance du test UI décrite ci-dessous. Les répétitions ne sont pas additionnées. Résultats : `tests/results/v81_10pct/regression.json`.

## Résistance : 924 assertions

840 calculs indépendants reproductibles, 20 graines par cas : tirs Dreyse et Krupp contre infanterie, batterie, QG et cavalerie français, plaine/forêt/village, retranchement pour les types autorisés. Référence : même moteur avec facteur 1,00, mêmes unités et mêmes positions.

Cumul des pertes calculées : **44 355 sans réduction / 39 938 avec réduction**, facteur 0,900417, soit environ **9,96 % de moins** après arrondis. Ce sont des calculs indépendants, pas une bataille complète ou un effectif unique.

Le test vérifie les tirs et ripostes réels, coûts et budgets conservés, dégâts offensifs français inchangés, application seulement à l’IA française en Difficile contre le joueur prussien, Normal et joueur français inchangés, corps à corps sans salve défensive identique, salve défensive avec réduction et aléatoire consommé identique, absence d’invulnérabilité du dernier soldat, autres scénarios inchangés, prévisions cohérentes et protection contre l’activation accidentelle par le contrôleur Normal renommant sa copie en « hard ». Sauvegarde et export JSON relus exactement, original intact, facteur reconstruit après chargement, aucun nouveau champ persistant requis. La description de difficulté annonce 10 %.

## Autres régressions : 7 459 assertions

Les 53 autres suites couvrent QG Raoult, renforts adjacents, variante B, cavalerie, isolement/reddition, commandement/ravitaillement, export Android, armes/portées/coûts, Normal V75, batteries, garnisons/relèves, sauvegardes, brouillard, Graphisme 12 et chargement direct sans introduction. Tous les modules tactiques et profils sont inchangés.

## Compilation et contrôle de l’APK

APK release 0.8.81/code 28 compilé et signé. Même paquet et certificat que la V81 à 5 %. Signature, structure ZIP, alignement, ressources Graphisme 12/BD 2 et données du scénario contrôlés. Le texte français embarqué correspond exactement aux sources finales. Inspection du script moteur compilé : présence du calcul et du facteur 0,90, absence de l’ancien facteur 0,95.

Quatre fichiers de fonctionnement modifiés depuis V81 à 5 % : moteur, texte français, export Android et métadonnées de l’export JSON. Tous les modules d’IA et profils, scénario, unités, carte, coûts, renforts, score, illustrations et introduction sont identiques.

## Incident et contrôles non réalisés

Le premier passage du test `v43/test_ui` réussit ses 30 assertions mais Godot signale deux ressources encore utilisées à la fermeture. La relance isolée réussit 30/30 sans erreur ni avertissement, sans modifier ce test ou le code du jeu pour faire disparaître le signalement. Les deux traces sont conservées dans `attempts.json` ; cet avertissement de fermeture intermittent reste à surveiller.

Une tentative d’exécution directe du script GDC extrait de l’APK via le chargeur de l’éditeur n’a pas pu être effectuée : ce script compilé n’a pas été résolu. Elle n’est pas comptée comme test réussi ; la vérification du contenu compilé a été réalisée par inspection du bytecode et les tests fonctionnels utilisent les sources avec le même moteur Godot.

Non exécutés : nouvelle bataille complète de 95 unités et 20 tours, comparaison de difficulté globale à actions identiques, installation et test physique Android, émulateur, validation tactile sur smartphone. Aucun gain de score ou de durée de défense n’est garanti par ces tests. Aucune publication distante.
