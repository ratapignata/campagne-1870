# V94.2 — infanterie retranchée dans Niederwald

Base : V94.1 publiée, commit `ef96c6b8df4a6ca71861e7b97a09dbaf7da397ff`.
Branche : `v94-2-niederwald-entrenchment`. Godot 4.5.1 officiel.
Android : 0.8.94.2 / code 45, même identifiant et même certificat prototype.

## Modification du Difficile français

L’infanterie disponible située entre le massif de Niederwald et Albrechtshäuser recherche désormais une position dans le massif, même si sa distance au centre de l’objectif dépasse l’ancienne limite de trois hexagones. Le secteur de recrutement reste local : au plus deux hexagones du bois et trois d’Albrechtshäuser, à l’est de l’objectif. Il est déduit du terrain et des localités existants ; aucune donnée géographique ou position de départ n’est déplacée.

Cela concerne notamment les positions d’arrivée du 1er BCP (`fr_16`), du 56e RI (`fr_17`), des 3e zouaves (`fr_18`) et des 3e tirailleurs (`fr_19`). Le contrôleur ne repose pas sur une liste d’identifiants : il vérifie la situation réelle de chaque unité.

Chaque mouvement reste payé. La destination doit être libre, réellement accessible, avec commandement et ravitaillement valides après déplacement, sans encerclement prévu et avec au moins deux issues actuelles et deux issues projetées. Elle ne doit pas augmenter la pression ennemie ou l’exposition aux canons observés, ni fermer une ligne de tir utile d’une batterie française. Les positions masquées des canons et celles laissant des PA pour se retrancher sont privilégiées.

Les garnisons d’objectifs, les gardes de ravitaillement, les écrans de batterie indispensables et les positions déjà retranchées ne sont pas recrutés par cette nouvelle approche. Une unité en déroute, coupée ou déjà en danger conserve les mécanismes de repli existants. Une fois dans le bois, la politique V94 assure le maintien, la mise en ligne, le retranchement payé et les tirs légaux. Un changement de formation ou un mouvement peut reporter le retranchement à l’activation suivante.

Les cavaliers et les batteries ne sont pas envoyés dans le bois par cette logique. Leurs mécanismes existants de charge, protection, tir et repositionnement sont conservés.

## Résultat ciblé mesuré

Essai contrôlé avec les quatre positions d’arrivée réelles et la carte native, trois activations françaises T3 à T5, adversaires distants immobiles et autres unités françaises maintenues sur place. Ce n’est ni la reproduction exacte de la capture ni une bataille complète.

| Fin de phase française | V94.1 : dans le bois / retranchés dans le bois | V94.2 : dans le bois / retranchés dans le bois |
| --- | --- | --- |
| Tour 3 | 2 / 0 | 4 / 0 |
| Tour 4 | 3 / 2 | 4 / 4 |
| Tour 5 | 3 / 3 | 4 / 4 |

Aucune des quatre unités n’est encerclée et les deux liaisons restent valides dans cet essai. Ces résultats ne garantissent pas une arrivée au même tour face à une autre position prussienne.

La comparaison sous une pince prussienne active, secteur synthétique de 21 unités joué sur huit tours, conserve les mêmes résultats que V94.1. Elle vérifie la non-régression de cette situation ; elle ne démontre pas une amélioration globale de l’IA sur une bataille complète.

## Éléments préservés

Normal V75 et protection 15 %, Difficile protection 25 %, Graphisme 12, BD 2, scénario, effectifs, arrivées, commandement, ravitaillement, isolement, reddition, combats, coûts, charge à 2 PA, portées et ripostes, 20 tours, score 60/20/20.

L’affichage V94.1 est conservé : en batterie, seules les cibles sont éclaircies, sans hexagones jaunes ; attelé, portée jaune prévisionnelle et points blancs de déplacement restent visibles. Aucun bouton TIRER.

Les sauvegardes n’ont pas de nouveau champ obligatoire et le scénario conserve le même hash. Une partie reprise bénéficie des nouveaux choix lors des prochaines décisions françaises, sans déplacement rétroactif ni retranchement gratuit. Une unité déjà retranchée hors du bois n’est pas automatiquement arrachée à sa position pour reproduire le test de départ.

## Fichiers

- Nouveaux `war_engine/ai/french_hard_v942.gd` et `french_woodland_v942.gd` : politique locale du Difficile.
- `french_hard_v94.gd` : point d’extension de déplacement boisé, comportement V94 conservé par défaut ; `tactical_ai.gd` : sélection de V94.2 pour la France Difficile uniquement.
- `main.gd`, `project.godot`, `export_presets.cfg` : métadonnées et noms de livraison V94.2.
- Tests V91 et V92 : actualisation des seules assertions de version et de contrôleur actif.
- Quatre programmes de vérification/comparaison V94.2, documentation et résultats.

Voir `TESTS_V94_2.md` pour les exécutions, les limites et le contenu du build vérifié.
