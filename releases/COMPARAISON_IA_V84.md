# Comparaison complète V83 / V84 — France Difficile

## Protocole réellement exécuté

Deux batailles chronologiques complètes : **95 unités déclarées, 20 tours, 40 phases par bataille**, depuis les positions originales du tour 1 jusqu’à la clôture du tour 20. Chaque partie utilise le scénario complet : 45 550 Français, QG compris, et 95 000 Prussiens, avec leurs arrivées réelles. Aucun secteur réduit, aucune reconstruction au tour 12 ni déplacement de départ artificiel.

Graine `769233`, style `1`, mêmes états initiaux et même JSON de scénario, vérifiés par empreinte. France IA Difficile contre Prusse IA Difficile active. Les deux contrôleurs reçoivent uniquement leurs observations autorisées. Les ordres passent par le moteur natif ; légalité, validation d’état et observation inchangée sont contrôlées après chaque décision. Sauvegardes/reprises complètes aux tours 1, 10 et 20, score inclus. Aucune erreur, aucun plafond de 600 actions par phase atteint.

V83 officielle : Godot 4.5.1 headless éditeur. V84 : Godot 4.5.1 officiel en exécutable Linux release, **59 scripts compilés moteur/IA identiques à ceux de l’APK**. Un préfixe V83 de 120 ordres et 4 phases a été comparé entre éditeur et release : mêmes décisions et résultats natifs. Ce préfixe est une vérification de runtime, pas une troisième bataille complète.

V83 applique sa protection Difficile de 10 % ; V84 applique les 20 % demandés. Cette comparaison mesure la mise à jour complète, décisions et protection réunies. Elle n’isole donc pas le bénéfice des seuls changements d’IA. Ce n’est pas une reproduction des ordres du joueur humain ni une nouvelle bataille complète en Normal.

## Résultats

| Indicateur | V83 Difficile | V84 Difficile |
|---|---:|---:|
| Tours terminés (40 phases chacun) | 20 | 20 |
| Tirs actifs français d’infanterie | 313 | 252 |
| Pertes infligées par ces tirs | 9 851 | 9 390 |
| Tirs actifs des canons français | 45 | 43 |
| Pertes infligées par ces canons | 1 535 | 2 288 |
| Assauts français, cavalerie comprise | 4 | 1 |
| Déplacements français | 447 | 499 |
| Ordres de retranchement français | 69 | 80 |
| Pertes militaires françaises | 25 524 | 21 873 |
| Prisonniers français | 5 612 | 1 384 |
| Pertes militaires prussiennes | 18 988 | 16 534 |
| Prisonniers prussiens | 156 | 1 036 |
| Batteries françaises survivantes / 6 | 4 | 5 |
| QG français survivants / 5 | 5 | 5 |
| Score français sur 100 | 12.03 | 14.87 |
| Score prussien sur 100 | 85.67 | 79.04 |
| Unités françaises avec un tir légal inutilisé en fin de phase, cumul | 0 | 0 |

La Prusse obtient encore une victoire majeure dans les deux essais, selon les règles natives conservées. La France termine avec un score de 14.87, contre 12.03 en V83, et conserve 5 batteries contre 4. Le nombre de tirs actifs d’infanterie passe de 313 à 252 (-19.5 %). Le nombre de tirs actifs d’artillerie passe de 45 à 43 (-4.4 %). Le volume de tirs actifs d’infanterie n’augmente pas dans cette bataille ; la meilleure tenue ne doit pas être présentée comme une hausse de tous les feux. Le total des tirs actifs d’artillerie n’augmente pas non plus ; une progression locale d’une batterie ne doit pas masquer le bilan des autres batteries. La Prusse perd au total 17 570 hommes, prisonniers compris, contre 19 144 : accroître son attrition n’est donc pas atteint dans cet essai, malgré la défense plus durable. Les ordres et la protection sont modifiés ensemble ; aucune causalité unique n’est démontrée.

Les tirs comptés ici sont les actions de feu actives ; les salves défensives sont détaillées séparément dans `comparison_full.json` et ne sont pas additionnées à ces tirs.

### Première capture prussienne des objectifs

| Objectif | Tour V83 | Tour V84 |
|---|---:|---:|
| Wœrth (identifiant historique elsasshausen) | 5 | 10 |
| Frœschwiller | 12 | 15 |
| Niederwald | 8 | 8 |

Une première capture ne décrit pas les reprises éventuelles : l’historique complet des captures figure dans les JSON. L’identifiant de sauvegarde `elsasshausen` désigne toujours l’objectif déplacé à Wœrth ; aucune position d’objectif n’a changé en V84.

### Batteries françaises

| Batterie | Tirs V83 | Tirs V84 | Survivants V83 | Survivants V84 | Tour d’élimination ou reddition V83 / V84 |
|---|---:|---:|---:|---:|---|
| `art_fr_Ducrot0` | 6 | 13 | 92 | 250 | — / — |
| `art_fr_Pellé0` | 4 | 2 | 106 | 115 | — / — |
| `art_fr_Raoult0` | 6 | 10 | 0 | 192 | 14 / — |
| `art_fr_Lartigue0` | 2 | 2 | 0 | 0 | 8 / 5 |
| `art_fr_Conseil-Dumesnil0` | 15 | 10 | 179 | 93 | — / — |
| `reserve_art_00` | 12 | 6 | 208 | 148 | — / — |

Ducrot passe de 6 à 13 tirs et Raoult de 6 à 10, avec survie de Raoult en V84. La réserve recule de 12 à 6 tirs et termine sept tours consécutifs sans tirer ; Pellé passe de 4 à 2 tirs et termine treize tours sans tirer. Lartigue est perdu plus tôt (tour 5 contre 8). La contribution de toutes les batteries n’est donc pas améliorée dans cet essai, malgré la meilleure survie globale. Ces écarts doivent être étudiés avec les positions et cibles observées avant de leur attribuer une cause unique.

Les snapshots de chaque phase française donnent la position, les PA, le déploiement, les munitions, les liaisons et les cibles légales observées de chaque batterie. Le niveau de munitions est un code : 0 = abondantes, 1 = correctes, 2 = faibles ; ce n’est pas un stock de coups. Une absence de cible légale explique une impossibilité immédiate de tirer ; elle n’établit pas à elle seule la raison de chaque choix du planificateur. Les plus longues séries de tours sans tir pendant la présence d’une batterie sont également calculées dans le JSON de comparaison. La protection ne garantit ni survie ni tir à chaque tour.

### Score 60/20/20

Le résultat natif a été recalculé indépendamment : 60 points pour les objectifs finaux pondérés 3/2/1, 20 pour la durée de contrôle et 20 pour les pertes militaires et prisonniers adverses rapportés à leur effectif initial. Les composantes de chaque camp figurent dans `score_parts_objectives_duration_losses`. Les effectifs initiaux sont réconciliés exactement avec survivants, pertes et prisonniers ; toutes les pertes militaires sont réconciliées avec les événements de combat. Les portées de chaque tir de la bataille sont contrôlées.

## Interprétation et limites

La relève, le soutien avant effondrement, les replis couverts et les contre-attaques favorables sont validés séparément par des scénarios ciblés avec mouvements et combats réellement exécutés. Le test complet mesure leur combinaison dans une bataille, sans garantir que chaque branche se déclenche à chaque partie. Il n’observe pas davantage d’assauts français : un contre quatre. Les cas ciblés prouvent la possibilité de la contre-attaque favorable, pas une hausse générale des assauts.

Il s’agit d’une seule graine et d’un seul style sur le scénario complet pour chaque version. Une supériorité générale contre un joueur humain ou sur toutes les graines n’est pas démontrée. La politique Normal V75 reste identique ; son nouveau facteur de feu de 0,90 est testé séparément. Aucun bonus de PA, de renseignement, de dégâts infligés ou de munition n’a été ajouté.

Les temps de calcul conservés sont des mesures de serveur partagé, avec deux simulations concurrentes pendant une partie de l’exécution. Ils ne constituent ni un benchmark Android ni une comparaison de performance équitable éditeur/release. Aucun essai physique sur smartphone ou émulateur effectué.

## Reproduction

Depuis une copie des sources V84 importée avec Godot 4.5.1 :

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v84_full.gd -- v84 /tmp/full_v84.json 769233 hard
```

Cette commande exécute la vraie bataille de 20 tours et peut durer longtemps. Le fichier de résultat est mis à jour à chaque phase ; `complete: true` et 40 phases sont nécessaires pour la considérer terminée. Le fichier `.state.json` final contient l’état généré par l’IA, sans donnée de partie personnelle. Pour la référence, utiliser les sources officielles V83 et le même pilote, sans importer les modules V84 dans V83.

Preuves : `tests/results/v84/full_v83.json`, `full_v84.json`, leurs états finaux, `comparison_full.json`, `runtime_equivalence.json` et `apk_runtime_equivalence.json`.
