# Tests V84 — résultats réellement exécutés

## Résultat final

Godot **4.5.1 stable officiel**. **57 suites, 8 491 assertions réussies, aucun échec final**. Les répétitions à froid, la compatibilité d’un export existant et les simulations ne sont pas additionnées à ce total.

Les suites couvrent notamment : combat et budgets de PA, charge à 2 PA, variante B, réactions conservées, portée Chassepot 4/Dreyse 2 et canons 6/8, déploiement QG Raoult et renfort adjacent, commandement/isolement/reddition, sauvegardes et export JSON, observations cachées, politiques Normal/prussiennes, Graphisme 12, disponibilité des actions, bandeaux et chargement direct sans revoir la BD. Liste et sorties de chaque suite dans `tests/results/v84/regression.json`.

## Nouveaux cas V84

`test_v84_defence.gd` : **44/44**. Relève réelle d’un défenseur usé par un régiment frais de 2 000 hommes ; coût séparé des deux mouvements ; refus de relève non payable ou retirant une autre garnison ; sauvegarde et reprise exactes entre les deux déplacements. Soutien avant effondrement sous pression observée, y compris lorsqu’un autre tir est déjà possible. Contre-attaque de protection avant évacuation d’un canon, assaut natif et coût de 3 PA. Refus d’une avance de batterie sans écran, y compris via l’ancien planificateur de secours ; observation et vrais PA inchangés. Repli court dans un bois et salve réellement exécutée à l’activation suivante. Approche puis reprise réelle de Wœrth par assaut favorable. Facteurs Normal 0,90 et Difficile 0,80.

`test_v82_rules.gd` : **924/924**, attentes adaptées aux facteurs explicitement demandés. Le bonus concerne uniquement la France IA dans le scénario existant quand le joueur est prussien. La France humaine et les Prussiens ne le reçoivent pas ; aucun coefficient de mêlée n’a changé.

## Batailles complètes terminées

Deux batailles originales de **95 unités / 20 tours / 40 phases** : V83 Difficile de référence et V84 Difficile, Prusse IA active. Toutes terminées, zéro échec : 4 556 contrôles natifs en V83 et 4 648 en V84. Le scénario et l’état initial sont identiques ; commandes, état sémantique, observations et sauvegardes/reprises aux tours 1/10/20 contrôlés. Conservation des effectifs, pertes et prisonniers et recalcul du score vérifiés dans le bilan final. Voir COMPARAISON_IA_V84.md pour les chiffres et les limites, notamment le changement demandé de protection 10 → 20 % et l’absence de simulation complète supplémentaire en Normal.

## Sources propres et compatibilité

Archive intermédiaire extraite dans un dossier vierge puis importée sans cache avec Godot 4.5.1 : **1 074/1 074** assertions (règles V82, feu V82, défense V83/V84 et budget canon V70.1). Le ZIP final reprend exactement ces sources de fonctionnement et ajoute documents/résultats. Ces répétitions ne sont pas additionnées aux 8 491.

L’export personnel V83 terminé fourni par le joueur a réellement été chargé puis sauvegardé dans un fichier distinct et relu : **1 284 contrôles réussis**. État, positions, anciens événements/pertes et score préservés exactement, fichier original intact. Les actions futures utilisent les nouveaux facteurs ; les pertes passées ne sont pas recalculées. Aucun export personnel ni journal de cette analyse n’est publié.

Comparaison à la base V83 : **261 fichiers existants** inchangés, comprenant scénario, politiques Normal/prussiennes, ressources Graphisme 12/BD 2 et composants conservés. Le moteur natif diffère uniquement par les facteurs de protection demandés. Les 170 fichiers de fonctionnement figés avant la simulation sont vérifiés par SHA256 ; le preset privé Linux est la seule différence de configuration d’export de l’exécutable de test.

## Incidents détectés et résolus avant les résultats finaux

Le premier test de relève utilisait un mauvais identifiant de régiment pour l’effectif annoncé ; le cas utilise maintenant le vrai régiment de 2 000 hommes, sans changer les troupes. Un chargement de dépendance manquant dans le test a été ajouté. Le planificateur de secours hérité pouvait contourner la protection des canons ; son ordre final est maintenant contrôlé.

Une première version de la protection empêchait trop de mouvements de mise en place : le contrôle d’écran a été limité aux approches dans la portée propre du canon, en conservant les déplacements lointains par étapes. Le test de budget canon sous commandement limité a reçu une escorte située en avant de la destination, sans retirer aucune assertion de coûts, déploiement ou impossibilité de tir gratuit. Le cas négatif sans écran est testé séparément. Après ces corrections, toutes les suites finales réussissent.

Deux simulations partielles antérieures ont été arrêtées à la suite de ces constats ; elles ne sont ni des batailles complètes ni des résultats de livraison. Le préfixe d’équivalence éditeur/release est également exclu du nombre de batailles complètes.

## APK

APK Android **0.8.84 / code 31**, release compilée et signée, même paquet et certificat que V83. Signature, version, absence de drapeau debug, CRC, alignement ZIP, présence du Graphisme 12/BD 2 et modules V84 contrôlés. **59 scripts compilés moteur/IA sont identiques** entre l’APK livré et l’exécutable release ayant terminé la bataille V84. Le JSON du scénario dans l’APK est strictement identique au scénario simulé ; 42 ressources importées compilées sont identiques entre les APK V83 et V84, dont les ressources graphiques conservées.

La scène principale compilée release a également été lancée pendant 90 images sous Linux headless : sortie 0, aucune erreur de script. La fermeture forcée signale toutefois ObjectDB et deux ressources de musique encore utilisées (`AudioStreamOggVorbis` / `OggPacketSequence` de `slow_world.ogg`). Un contrôle verbose identique sur la V83 release reproduit les mêmes ressources et messages. Cette limite héritée reste non corrigée ; le lancement réussi ne vaut pas validation de la libération audio à la fermeture. Voir `startup.json` et `forced_exit_comparison.json`.

Les tests de logique et UI sont exécutés sous Linux headless. **Aucun essai physique Android, installation sur émulateur, test tactile matériel ou benchmark smartphone réalisé.** Les règles tactiles et ressources existantes sont conservées ; leur comportement sur le téléphone du joueur reste à vérifier par installation.
