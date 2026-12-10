# Tests V83 réellement exécutés

Godot 4.5.1 stable officiel. **56 suites, 8446 assertions finales réussies, aucune erreur finale.** La référence V82 a d’abord été vérifiée sur trois suites, soit 1 073 contrôles. Ces répétitions ne sont pas ajoutées au total final.

## Non-régression et cas ciblés

- 55 suites existantes : 8 414 assertions réussies. Règles, cavalerie, ripostes, variante B, PA, tirs, portée, QG Raoult, occupation et renforts, isolement, déroute et reddition, export et sauvegardes, brouillard, Normal V75 et politiques prussiennes, contrats du Graphisme 12 et navigation BD 2.
- Nouvelle suite V83 : 32 assertions réussies. Batterie sans cible à plus d’un mouvement payable d’une position utile ; retour par étapes, attelage et mise en batterie payés, tir effectif à trois PA ; conservation d’une position déjà productive ; aucune destination fondée sur un ennemi caché ; état, occupation et données restaurés après prévision.
- Niederwald : deux liaisons encore actives avant le rétrécissement d’un corridor menacé de flanc/arrière ; comparaison V82 creusement / V83 salve de couverture puis retrait réellement payé ; maintien du ravitaillement après déplacement. Un seul adversaire frontal ne déclenche pas ce retrait.
- Réserve : position couverte derrière Wœrth, déplacement payé conservant un budget de tir, maintien des trois garnisons et des lignes de tir.
- Contre-attaque : ennemi affaibli près d’un objectif ; choix V83 assaut contre V82 tir, résolution native et coût de trois PA ; refus si PA insuffisants ou défense fortifiée défavorable.
- Sauvegarde/rechargement exacts et même décision après reprise, sans nouveau champ obligatoire ni mission privée indispensable au rechargement.

Résultats détaillés : `tests/results/v83/regression.json` et `test_v83_defence.log`. Les assertions de simulations ne sont pas additionnées aux 8 446 contrôles de suites.

## Simulations

Trois essais définitifs de secteur, 26 unités, 20 tours et 40 phases chacun, adversaire prussien actif : Normal, V82 Difficile, V83 Difficile. Chaque ordre passe par les fonctions natives et la validation sémantique ; chaque observation est vérifiée inchangée. Tous terminés sans erreur ni dépassement de plafond d’actions. Voir COMPARAISON_IA_V83.md pour tous les chiffres et les compromis. Aucun nouveau déroulement complet chronologique à 95 unités ni reproduction exacte de la partie humaine.

Un essai V83 préliminaire terminé est conservé hors des résultats définitifs ; il n’est pas utilisé pour les chiffres de livraison. Un premier outil privé de diagnostic appelait la prévision d’assaut sans initialiser les réglages du contrôleur : l’outil a été corrigé ; les tests finaux utilisent un contrôleur correctement initialisé. Aucun de ces essais préliminaires n’est compté comme une suite finale réussie.

## Compatibilité et invariants

L’export personnel V82 final a réellement été chargé : **1 301 contrôles réussis**, enveloppe et état valides, effectifs/pertes/prisonniers réconciliés, sauvegarde dans un fichier distinct puis reprise avec état et score strictement identiques, original intact. Les fichiers personnels restent hors de l’archive.

Comparaison Git à la base V82 : 205 fichiers existants contrôlés identiques, comprenant moteur, scénario, modules Normal/prussiens et ressources graphiques/BD. Aucun changement de source, arme, effectif, renfort, terrain ou score. Les seules modifications existantes de fonctionnement sont le sélecteur français Difficile et les libellés de version/difficulté ; les quatre modules de décision V83 sont nouveaux.

## Compilation et archive

APK **0.8.83/code 30** compilé en release et signé ; certificat et paquet identiques à V82. Signature, structure ZIP, alignement, ressources, scénario exact, libellés et présence du contrôleur V83 dans le code compilé vérifiés. Les sources de fonctionnement sont figées et comparées à celles ayant servi à cette compilation.

Archive de sources extraite dans un dossier vierge et importée avec Godot 4.5.1. Tests V83, résistance V82 et tirs/source V82 exécutés depuis cette copie sans caches : **987/987 assertions réussies**. Répétitions non additionnées aux 8 446 contrôles finaux. Le ZIP final ajoute uniquement documents et résultats à ce jeu de sources testé.

Aucun essai physique sur téléphone, aucune installation sur émulateur, aucun test tactile matériel effectué ici. Les messages d’absence de connexion au démon ADB ne constituent pas un essai d’installation et n’empêchent pas la compilation/signature vérifiée.
