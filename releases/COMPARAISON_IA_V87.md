# V87 / V86 — bataille complète et positions défensives

**Deux nouvelles batailles V87 complètes**, chacune avec 95 unités originales, 20 tours et 40 phases, ont été exécutées contre une IA prussienne active. Pour la graine 769233, la référence est la bataille V86 archivée lors de sa livraison précédente. Pour la graine 769234, une nouvelle bataille témoin V86 a également été exécutée. Total : trois nouvelles batailles d’IA, comparées avec une référence archivée ; quatre batailles comparées, pas quatre nouvellement exécutées.

Dans chaque paire, même état initial et scénario vérifiés par empreinte ; graines `769233` et `769234`, style `1`, renforts natifs, 45 550 Français QG compris et 95 000 Prussiens. Observations filtrées, légalité et état validés après chaque ordre, immutabilité des observations contrôlée et plafond de 600 ordres par phase. Sauvegardes/reprises exactes aux tours 1/10/20.

**Protection identique à 25 % dans les deux versions**, moteur et politiques prussiennes inchangés. Cette comparaison mesure donc les nouvelles priorités françaises dans ces conditions précises, avec les évolutions de la bataille qu’elles entraînent. Ce n’est pas une reproduction des commandes humaines de ta dernière partie, ni une nouvelle bataille complète en Normal. Deux graines et un seul style ne suffisent pas à garantir l’équilibrage général.

## Première graine : 769233

| Indicateur français sauf mention | V86 Difficile archivée | V87 Difficile |
|---|---:|---:|
| Protection française au tir (%) | 25 | 25 |
| Tirs actifs d’infanterie | 305 | 270 |
| Tirs d’infanterie à quatre hexagones | 110 | 54 |
| Pertes infligées par ces tirs | 8 978 | 10 184 |
| Canonnades actives | 50 | 51 |
| Pertes infligées par ces canonnades | 1 848 | 1 952 |
| Ordres de retranchement d’infanterie | 53 | 57 |
| Cumul des unités d’infanterie retranchées aux 20 fins de phase française | 119 | 172 |
| Assauts/charges français | 10 | 2 |
| Charges françaises contre des canons | 1 | 0 |
| Pertes militaires françaises | 22 354 | 19 044 |
| Prisonniers français | 2 290 | 2 297 |
| Pertes militaires prussiennes | 18 048 | 17 690 |
| Batteries françaises survivantes /6 | 5 | 5 |
| QG français survivants /5 | 5 | 5 |
| Score France | 12,13 | 16,31 |
| Score Prusse | 82,49 | 78,20 |

Les canonnades passent de 50 à 51. L’augmentation est mesurée dans cet essai. Les tirs d’infanterie passent de 305 à 270. Une augmentation globale n’est pas démontrée dans cet essai. Le score français progresse dans cette simulation ; cela ne garantit pas une supériorité sur toutes les parties.

Les réactions restent séparées des initiatives dans les preuves JSON. « Cumul des unités d’infanterie retranchées » additionne le nombre d’unités d’infanterie vivantes retranchées juste avant chaque fin de phase française. Il mesure la présence en position préparée : creuser puis déplacer une unité n’équivaut pas à tenir sa position. Ce n’est pas un nombre d’hommes ni un compteur de nouveaux retranchements.

## Deuxième graine : 769234

| Indicateur français sauf mention | V86 témoin nouvellement exécutée | V87 |
|---|---:|---:|
| Tirs actifs d’infanterie | 296 | 268 |
| Canonnades | 54 | 55 |
| Retranchements d’infanterie | 59 | 62 |
| Cumul des unités d’infanterie retranchées | 122 | 194 |
| Charges contre l’artillerie | 0 | 0 |
| Pertes militaires prussiennes | 17 478 | 17 723 |
| Pertes militaires françaises | 20 695 | 18 871 |
| Prisonniers français | 1 028 | 644 |
| Batteries françaises survivantes /6 | 4 | 5 |
| Score France | 12,01 | 19,34 |

Sur cette deuxième graine, première capture V86 → V87 : Wœrth 6 → 13, Frœschwiller 12 → 19, Niederwald 8 → 8.

Les hausses de canonnades se retrouvent dans les deux graines : **oui**. Les hausses d’ordres de retranchement dans les deux graines : **oui**. Ces valeurs sont des constats de comparaison, pas une garantie pour toutes les parties. Les positions réellement préparées, les pertes et les scores doivent être lus ensemble.

## Objectifs de la première graine : première capture prussienne

| Objectif | V86 | V87 |
|---|---:|---:|
| Wœrth | 6 | 10 |
| Frœschwiller | 12 | 15 |
| Niederwald | 8 | 8 |

Les reprises et contrôles finaux figurent dans `captures` et `final_objectives`. L’identifiant historique `elsasshausen` désigne Wœrth. Aucun changement de géographie.

## Batteries et période critique des tours 10 à 12

| Indicateur | V86 | V87 |
|---|---:|---:|
| gun_move_orders | 22 | 5 |
| gun_limber_orders | 8 | 3 |
| cannon | 2 | 10 |

| Batterie | Tirs V86 | Tirs V87 | Effectif final V86 | Effectif final V87 |
|---|---:|---:|---:|---:|
| `art_fr_Ducrot0` | 14 | 11 | 155 | 124 |
| `art_fr_Pellé0` | 13 | 15 | 233 | 172 |
| `art_fr_Raoult0` | 5 | 6 | 82 | 215 |
| `art_fr_Lartigue0` | 4 | 1 | 0 | 0 |
| `art_fr_Conseil-Dumesnil0` | 10 | 10 | 238 | 97 |
| `reserve_art_00` | 4 | 8 | 73 | 125 |

Positions, déploiement, PA, moral, munitions, liaisons et cibles légales des batteries sont enregistrés aux phases françaises. Les valeurs de munitions 0/1/2 sont des catégories, pas un stock de coups. Le nombre de déplacements ne dit pas, à lui seul, lesquels pouvaient être évités ; un vrai danger d’assaut reste prioritaire.

## Retranchements et charges

Les ordres V87 indiquent leur position et terrain avant exécution. Le détail des retranchements par terrain et l’occupation réelle des positions sont fournis dans `positions_comparison.json`. Pour obtenir les mêmes mesures manquantes de la référence V86, ses ordres enregistrés ont été appliqués dans le moteur inchangé, sans choisir de nouvelles actions d’IA. **L’état final et le score reproduits sont vérifiés identiques à l’archive V86.** Ce rejeu de commandes enregistrées n’est pas compté comme une nouvelle simulation de son IA.

| Terrain des ordres de retranchement d’infanterie | V86 graine 769233 | V87 graine 769233 | V86 graine 769234 | V87 graine 769234 |
|---|---:|---:|---:|---:|
| Bois | 24 | 17 | 25 | 18 |
| Village | 4 | 7 | 7 | 8 |
| Plaine | 19 | 28 | 18 | 26 |
| Cultures | 6 | 5 | 9 | 10 |

Les nouveaux ordres dans les bois diminuent dans les deux essais. Le maintien cumulé des positions retranchées, tous terrains confondus, augmente ; ce résultat ne permet pas d’affirmer que chaque terrain reçoit davantage de nouveaux retranchements. Niederwald tombe encore au tour 8 dans les deux graines.

0 charge(s) française(s) contre une batterie sont réellement enregistrées dans la nouvelle bataille. Les cibles, pertes et résultats des charges exécutées figurent dans `French_charge_events` ; ce relevé ne mesure pas toutes les occasions refusées. Aucune charge contre un canon n’a été choisie dans les deux batailles V87 complètes : une hausse de ces charges n’est donc pas démontrée. Les tests ciblés exécutent aussi une approche payée suivie d’une vraie charge à 2 PA et sa reprise après sauvegarde. Aucun ennemi caché n’est révélé au planificateur pour provoquer une charge.

## Validité et limites

Survivants + pertes + prisonniers sont réconciliés avec l’effectif initial de chaque unité, redditions avec prisonniers, et tous les tirs avec leurs portées. Les composantes du score 60/20/20 sont vérifiées indépendamment. V87 termine réellement au T20 avec 40 phases et zéro échec natif.

Godot 4.5.1 officiel, Linux release, 67 scripts compilés moteur/IA identiques à ceux de l’APK.

| Décisions françaises sur serveur partagé | V86 | V87 |
|---|---:|---:|
| Graine 769233 : médiane par décision (ms) | 1 031 | 1 109 |
| Graine 769233 : maximum par décision (ms) | 15 390 | 27 749 |
| Graine 769234 : médiane par décision (ms) | 1 263 | 1 568 |
| Graine 769234 : maximum par décision (ms) | 11 505 | 21 143 |

Des décisions isolées restent longues en bataille dense : aucune amélioration générale de vitesse n’est revendiquée. Les temps CPU du serveur partagé ne constituent pas un benchmark smartphone. Aucun essai physique sur téléphone ou émulateur. Avertissement Ogg de fermeture des tests UI toujours possible.

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v87_full.gd -- v87 /tmp/full_v87.json 769233 hard
```

Le calcul peut durer longtemps. Seuls `complete: true`, 40 phases et l’état final `.state.json` attestent une bataille complète. Les preuves publiées sont celles des scénarios exécutés par l’IA ; aucun nouvel export personnel du joueur n’est publié.
