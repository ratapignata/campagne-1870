# V80 — comparaison du Difficile français au Normal V75

La politique Normal française reste la V75 gelée. La V80 ajoute une garde de l’entrée de ravitaillement, des interceptions légales, une garnison et des relèves pour Frœschwiller, et des priorités de feu et de positionnement des batteries. Les mesures ci-dessous distinguent la présence de ces fonctions de leur efficacité globale.

## Portée des essais

Two fresh V80 native26-unit20-turn sector games, plus reused two Normal V75 and two V79 reference games. Fixed independent active V75 PrussianHard, identical initial native state within pairs, unchanged individual unit statistics and map, explicit synthetic positions and arrivalsT1. Native forces16500France/24600Prussia. Three one-phase comparisons from identical chronological95-unitT8 checkpoint, two references reused. No new completed95-unit20-turn game and no human replay. All native legal orders and sanitized observations checked.

Deux nouvelles parties de secteur à 26 unités ont terminé leurs vingt tours avec la V80 livrée. Les quatre parties de référence V75/V79 avaient déjà été exécutées sous les mêmes règles. Leurs états initiaux sont identiques au sein de chaque graine ; les règles, la carte, les caractéristiques individuelles et l’adversaire prussien sont inchangés. Le placement et les arrivées T1 sont synthétiques, explicitement définis dans simulate_v80.gd. Ces jeux de secteur ne sont pas des batailles historiques complètes à 95 unités.

Deux simulations chronologiques à 95 unités avaient commencé sur un premier candidat V80, puis ont été interrompues après découverte de conflits de priorité. Leurs trois premiers tours ne sont pas utilisés comme validation du candidat livré, ni présentés comme des batailles terminées. Les trois activations comparées au T8 utilisent un checkpoint de simulation préexistant, pas la sauvegarde personnelle du joueur.

Les tirs indiquent les ordres actifs, hors ripostes. Les pertes directes de ces tirs excluent les retours de combat. Les pertes au combat totales incluent tous les combats et sont séparées des prisonniers. Les temps proviennent d’un serveur partagé et ne constituent pas un benchmark Android. Aucun résultat positif n’est sélectionné en écartant les autres graines.

## Secteur à 26 unités, graine 929344

| Indicateur | Normal V75 | V79 | V80 |
|---|---:|---:|---:|
| Salves françaises | 205 | 177 | 206 |
| Pertes directes de ces salves | 4 427 | 3 612 | 4 616 |
| Tirs de canon français | 23 | 18 | 27 |
| Pertes directes de ces canons | 719 | 422 | 919 |
| Pertes prussiennes au combat | 8 444 | 6 180 | 8 109 |
| Prisonniers prussiens | 0 | 0 | 0 |
| Pertes françaises au combat | 10 073 | 8 189 | 9 089 |
| Prisonniers français | 0 | 0 | 0 |
| Français restants | 6 427 | 8 311 | 7 411 |
| Batteries survivantes | 2 | 2 | 2 |
| QG survivants | 2 | 2 | 2 |
| Score France | 15.53 | 13.52 | 19.26 |
| Score Prusse | 83.54 | 81.43 | 78.35 |
| Marge française | -68.01 | -67.90 | -59.09 |

| Première prise prussienne | Normal V75 | V79 | V80 |
|---|---:|---:|---:|
| Frœschwiller, 3 étoiles | T11 | T10 | T15 |
| Wœrth, 2 étoiles | T6 | T7 | T10 |
| Niederwald, 1 étoile | T13 | T13 | T17 |

Ordres français : {"v75": {"move": 130, "fire": 234, "assault": 1, "entrench": 33, "rally": 6, "rest": 21}, "v79": {"move": 143, "fire": 196, "assault": 0, "entrench": 21, "rally": 6, "rest": 21}, "v80": {"move": 100, "fire": 239, "assault": 3, "entrench": 33, "rally": 6, "rest": 15}}.

## Secteur à 26 unités, graine 480148

| Indicateur | Normal V75 | V79 | V80 |
|---|---:|---:|---:|
| Salves françaises | 191 | 171 | 191 |
| Pertes directes de ces salves | 4 025 | 3 649 | 4 331 |
| Tirs de canon français | 29 | 17 | 29 |
| Pertes directes de ces canons | 909 | 436 | 1 004 |
| Pertes prussiennes au combat | 7 639 | 6 291 | 7 412 |
| Prisonniers prussiens | 0 | 0 | 0 |
| Pertes françaises au combat | 10 073 | 8 527 | 8 424 |
| Prisonniers français | 0 | 0 | 0 |
| Français restants | 6 427 | 7 973 | 8 076 |
| Batteries survivantes | 2 | 2 | 2 |
| QG survivants | 2 | 2 | 2 |
| Score France | 15.71 | 13.61 | 19.53 |
| Score Prusse | 82.71 | 81.84 | 76.71 |
| Marge française | -67.00 | -68.22 | -57.18 |

| Première prise prussienne | Normal V75 | V79 | V80 |
|---|---:|---:|---:|
| Frœschwiller, 3 étoiles | T12 | T10 | T16 |
| Wœrth, 2 étoiles | T6 | T7 | T10 |
| Niederwald, 1 étoile | T15 | T13 | T19 |

Ordres français : {"v75": {"move": 124, "fire": 231, "assault": 1, "entrench": 25, "rally": 3, "rest": 21}, "v79": {"move": 143, "fire": 188, "assault": 0, "entrench": 24, "rally": 5, "rest": 18}, "v80": {"move": 99, "fire": 222, "assault": 3, "entrench": 34, "rally": 8, "rest": 14}}.

## Activation française T8 du scénario à 95 unités

| Indicateur | Normal V75 | V79 | V80 |
|---|---:|---:|---:|
| Salves | 22 | 22 | 18 |
| Pertes directes des salves | 1 020 | 1 078 | 881 |
| Tirs de canon | 4 | 2 | 3 |
| Pertes directes des canons | 249 | 112 | 183 |

Même état initial vérifié par empreinte. Il s’agit d’une seule activation, pas de vingt tours. La V80 n’augmente pas le volume de feu dans ce checkpoint. Les nouvelles missions défensives et leurs coûts peuvent réduire la contribution immédiate ; ce résultat est conservé dans le bilan.

## Interprétation

La garde de la source et l’interception sont vérifiées par des cas natifs ciblés, notamment une coupure réellement levée après combat. Cela ne garantit pas que la source restera ouverte dans toute partie humaine. Le nouveau classement des cibles ne donne de priorité logistique supplémentaire qu’aux ennemis proches de l’entrée, pour ne pas remplacer une cible exposée par un objectif fortifié peu rentable.

Dans les deux graines, chacun des trois objectifs est capturé quatre tours plus tard en V80 qu’en Normal. Par rapport à V79, les salves augmentent de 29 et 20, et les tirs de canon de 9 et 12. Face au Normal, les salves augmentent de 1 dans le premier essai et sont identiques dans le second ; les canons tirent 4 fois de plus dans le premier et autant dans le second. La V80 retrouve ainsi le volume du Normal et dépasse celui de V79 dans ces secteurs.

Les pertes prussiennes restent cependant inférieures au Normal : 8 109 contre 8 444, puis 7 412 contre 7 639. Le progrès mesuré porte surtout sur la tenue des objectifs et la réduction de la marge prussienne, pas sur une hausse de ses pertes dans ces deux comparaisons. Les résultats doivent être lus simultanément sur les pertes, la durée de contrôle, le feu et les survivants. Aucune hausse universelle ni garantie contre un joueur humain n’est annoncée.

## Reproduire

Utiliser Godot 4.5.1. Exemple :

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v80.gd -- v80_release sector26 /tmp/v80.json 20 929344 1
```

Recommencer avec la graine 480148. v75 sélectionne la référence indépendante du Normal ; v79_cover sélectionne la V79 conservée ; v80_release sélectionne le contrôleur courant V80. Pour full_t8, seule la phase française du checkpoint est exécutée. Les rapports et états finaux synthétiques sont inclus dans tests/results/v80 ; aucune sauvegarde personnelle ne l’est.

## Garde de la source : diagnostic des coupures

Les ordres enregistrés des deux références Normal et des deux V80 ont été relus intégralement par le moteur natif. Chaque état final reproduit exactement celui de la simulation enregistrée. Ce diagnostic ajoute 3564 vérifications ; il ne constitue pas quatre nouvelles simulations de décisions IA.

| Graine | Premier blocage source Normal | Premier blocage source V80 | Fins de demi-tour bloquées Normal / V80 |
|---|---:|---:|---:|
| 929344 | T14 | T2 | 9 / 8 |
| 480148 | T17 | T2 | 4 / 6 |

Le comptage porte sur les 40 fins de demi-tour, avec les positions et zones natives ; il ne mesure pas chaque instant de la bataille. La V80 ne prévient donc pas toute première pénétration : dans ces secteurs, des blocages apparaissent même plus tôt. Les épisodes sont ensuite intermittents. La garde et la capacité de dégagement sont implémentées et vérifiées, mais une protection logistique globalement meilleure dans toute situation n’est pas démontrée. Une réouverture peut aussi résulter du déplacement adverse ; elle n’est pas automatiquement attribuée à une contre-attaque française.
