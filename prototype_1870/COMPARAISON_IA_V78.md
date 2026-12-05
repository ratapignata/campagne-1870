# V78 — comparaison avec le Normal V75

Les deux essais améliorent le bilan français au score 60/20/20 ; les pertes militaires prussiennes n’augmentent pas dans les deux cas.

Moyennes des deux paires : pertes militaires prussiennes +390, score français +1.082, écart de score français/prussien +2.682, prisonniers français -1,567.

Les Prussiens remportent encore les deux batailles. Le nouvel écart de score est plus favorable aux Français dans les deux cas.

Sur les deux essais réunis : 83 tirs actifs d’artillerie contre 72 (+15 %), 3 315 pertes directes infligées par les canons contre 2 573 (+29 %), 4 438 prisonniers français contre 7 572 (−41 %). Les tirs d’infanterie passent de 560 à 600, mais leurs pertes directes cumulées baissent légèrement (17 385 contre 17 567).

Limites observées : Niederwald tombe un tour plus tôt dans le premier essai et un tour plus tard dans le second. Trois batteries françaises survivent dans chaque essai, contre cinq et deux en V75 ; les trois sont déployées à la fin, contre une et zéro. Dans le second essai, les pertes militaires françaises augmentent de 1 391 hommes malgré la baisse des prisonniers.

## Protocole

Quatre batailles réellement terminées : deux par politique française, vingt tours, 95 unités déclarées du scénario original et renforts aux dates natives. Dans chaque paire, état initial, graine, style et moteur identiques. Les deux camps agissent. L’adversaire prussien est le contrôleur Difficile V75 indépendant, conservé dans les tests. Les décisions utilisent seulement l’observation autorisée, contrôlée immuable ; chaque ordre passe par le moteur natif et sa validation sémantique.

Le contrôleur français V75 Difficile de référence est celui gelé dans le Normal actuel. Le niveau natif est fixé à hard dans les essais pour comparer les politiques seules. Les coûts et combats sont identiques ; le calendrier des renforts est également identique dans ces paires où le joueur déclaré est prussien. La règle existante d’avance des renforts prussiens (Difficile ou joueur prussien) est conservée, sans modification. La parité du Normal distribué avec ce contrôleur est testée séparément.

Ces parties ne reproduisent pas les ordres de la partie humaine exportée. Certaines phases inchangées ont été reprises depuis des rapports de phases achevées de la V75 puis des candidats intermédiaires : chaque décision française du préfixe est recalculée et comparée à l’ordre enregistré. Au premier ordre différent, la phase entière est rejouée depuis son état initial exact, vérifié par sérialisation. Les phases inchangées seules sont réutilisées ; les ordres passent tous par le moteur natif. Les essais abandonnés ou incomplets ne sont pas comptés comme batailles terminées.

Le bilan au score 60/20/20 est apprécié avec l’écart français moins prussien ; le seul score français ne suffit pas si celui de la Prusse augmente davantage. Pertes, prisonniers, tirs et survie des formations sont détaillés pour montrer les éventuels compromis. Deux graines ne constituent pas une démonstration statistique contre tous les joueurs. Les temps de calcul proviennent d’un environnement cloud partagé, pas d’un téléphone.

## Graine 929344, style 1

| Indicateur | Normal V75 | Difficile V78 |
|---|---:|---:|
| Pertes au combat prussiennes | 17,473 | 14,401 |
| Prisonniers prussiens | 137 | 2,033 |
| Pertes militaires prussiennes, combat + prisonniers | 17,610 | 16,434 |
| Pertes au combat françaises | 27,367 | 25,301 |
| Prisonniers français | 3,994 | 1,935 |
| Pertes militaires françaises, combat + prisonniers | 31,361 | 27,236 |
| Effectif français restant | 14,189 | 18,314 |
| Batteries françaises survivantes | 5 | 3 |
| QG français survivants | 5 | 5 |
| Batteries françaises déployées à la fin | 1 | 3 |
| Unités françaises en déroute à la fin | 3 | 1 |
| Unités françaises en double coupure à la fin | 10 | 4 |
| Maximum de doubles coupures aux fins d’activation | 15 | 12 |
| Tirs français d’infanterie | 271 | 262 |
| Tirs français d’artillerie | 38 | 49 |
| Tirs d’artillerie française, tours 16 à 20 | 6 | 10 |
| Tirs d’infanterie française, tours 16 à 20 | 40 | 67 |
| Pertes directes infligées par l’infanterie | 8,511 | 7,170 |
| Pertes directes infligées par les canons | 1,603 | 1,856 |
| Score final français | 12.874 | 13.960 |
| Écart français moins prussien | -71.729 | -67.499 |
| Score final prussien | 84.603 | 81.459 |

Premières prises prussiennes, avec les éventuelles reprises conservées dans l’historique JSON :

| Objectif | Normal V75 | Difficile V78 |
|---|---:|---:|
| Wœrth, 2 | 6 | 9 |
| Frœschwiller, 3 | 13 | 14 |
| Niederwald, 1 | 10 | 9 |

État initial identique : `f55584565719acbd94096c5b82c0fd4e8215c87c7d60e8fdfbcf9681f390a49a`.

## Graine 971650, style 0

| Indicateur | Normal V75 | Difficile V78 |
|---|---:|---:|
| Pertes au combat prussiennes | 17,087 | 18,895 |
| Prisonniers prussiens | 0 | 148 |
| Pertes militaires prussiennes, combat + prisonniers | 17,087 | 19,043 |
| Pertes au combat françaises | 25,940 | 28,406 |
| Prisonniers français | 3,578 | 2,503 |
| Pertes militaires françaises, combat + prisonniers | 29,518 | 30,909 |
| Effectif français restant | 16,032 | 14,641 |
| Batteries françaises survivantes | 2 | 3 |
| QG français survivants | 4 | 5 |
| Batteries françaises déployées à la fin | 0 | 3 |
| Unités françaises en déroute à la fin | 1 | 1 |
| Unités françaises en double coupure à la fin | 9 | 5 |
| Maximum de doubles coupures aux fins d’activation | 12 | 7 |
| Tirs français d’infanterie | 289 | 338 |
| Tirs français d’artillerie | 34 | 34 |
| Tirs d’artillerie française, tours 16 à 20 | 4 | 8 |
| Tirs d’infanterie française, tours 16 à 20 | 61 | 92 |
| Pertes directes infligées par l’infanterie | 9,056 | 10,215 |
| Pertes directes infligées par les canons | 970 | 1,459 |
| Score final français | 11.931 | 13.009 |
| Écart français moins prussien | -72.697 | -71.562 |
| Score final prussien | 84.627 | 84.571 |

Premières prises prussiennes, avec les éventuelles reprises conservées dans l’historique JSON :

| Objectif | Normal V75 | Difficile V78 |
|---|---:|---:|
| Wœrth, 2 | 6 | 6 |
| Frœschwiller, 3 | 12 | 13 |
| Niederwald, 1 | 8 | 9 |

État initial identique : `b2edf179957575b3093c8c1bd1384721a397f4eb7dc55bc31a4bfb30fa52ad5a`.

Les tirs relevés sont les ordres de feu actifs. Les ripostes ne sont pas comptées comme de nouveaux ordres actifs ; leurs pertes restent incluses dans les pertes au combat totales. Les pertes directes des tirs excluent les ripostes et mêlées ; elles ne remplacent pas les pertes au combat totales. Les pertes militaires utilisées pour le score additionnent pertes au combat et prisonniers ; les deux composantes sont aussi détaillées séparément. Le score est calculé par le moteur inchangé : 60 % contrôle final, 20 % pertes, 20 % durée de contrôle.
