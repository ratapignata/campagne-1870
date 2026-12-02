# Comparaison tactique V75 / référence du Normal

**Bilan : le feu augmente, mais une défense globalement plus difficile n’est pas démontrée.** Les deux secteurs donnent155 et161 tirs d’infanterie contre139 et160, et30 et29 tirs de canon contre28 et25. Les dégâts directs des canons progressent nettement. Toutefois les pertes militaires prussiennes totales baissent légèrement dans les deux cas, et plusieurs objectifs tombent plus tôt. En style1, davantage de Français survivent, mais Niederwald tombe au T10 contre T19. En style0, la référence reprend Niederwald au T20, contrairement à V75. Le Normal conservé reste donc une référence indispensable ; **V75 est une version d’essai, pas une difficulté supérieure validée**.

## Protocole

Deux paires de simulations de secteur de **vingt tours complets**, avec les styles 0 et 1, graine 918536. Même état initial par paire, mêmes statistiques et règles, même adversaire prussien actif V70.4 Difficile. Les ordres sont recalculés depuis les observations autorisées, exécutés et validés par le moteur natif.

Le secteur est **synthétique : 21 unités sélectionnées**, sur la carte originale, avec positions et arrivées déclarées dans `tests/v43/simulate_v75.gd`. Ce n’est pas une bataille chronologique complète des 95 unités, ni un rejeu de la partie humaine. La référence V70.4 Hard reproduit la stratégie figée du Normal actuel ; les deux simulations conservent le même cadre natif Difficile. Les tests de parité du Normal sont séparés.

| Indicateur | Style0 Normal réf. | Style0 V75 | Style1 Normal réf. | Style1 V75 |
| --- | ---: | ---: | ---: | ---: |
| Première capture prussienne de Wœrth | 6 | 6 | 6 | 6 |
| Première capture prussienne de Frœschwiller | 12 | 9 | 11 | 12 |
| Première capture prussienne de Niederwald | 14 | 13 | 19 | 10 |
| Objectifs français en fin de bataille | 1 | 0 | 0 | 0 |
| Tirs actifs d’infanterie française | 139 | 155 | 160 | 161 |
| Pertes directes infligées par ces tirs | 3019 | 3007 | 3657 | 3158 |
| Tirs actifs de canon français | 28 | 30 | 25 | 29 |
| Pertes directes infligées par ces tirs | 726 | 1059 | 608 | 1168 |
| Pertes militaires prussiennes | 5306 | 5274 | 5902 | 5801 |
| Pertes militaires françaises | 6116 | 6422 | 7651 | 5419 |
| Prisonniers français | 0 | 0 | 0 | 0 |
| Effectifs français restants | 5684 | 5378 | 4149 | 6381 |
| QG français survivants | 2 | 2 | 2 | 2 |
| Maximum d’infanteries françaises retranchées, fin de phase française | 4 | 3 | 3 | 3 |
| Actions françaises de retranchement, toutes armes autorisées | 29 | 25 | 36 | 21 |
| Score final France | 25.14 | 13.28 | 15.95 | 14.84 |
| Score final Prusse | 70.87 | 83.22 | 83.3 | 80.52 |
| Temps de calcul français cumulé, secondes | 263.4 | 143.5 | 245.7 | 165.4 |

Le temps est mesuré sur cet environnement avec plusieurs vérifications concurrentes ; il ne démontre pas une performance Android. Les tirs sont des actions actives, hors ripostes ; les pertes militaires totales comprennent tous les combats. Deux styles avec une seule graine par style ne constituent pas un taux de victoire validé.

## État de contrôle T8 — 95 unités déclarées

Même point de départ T8 d’une simulation chronologique antérieure, avec les 95 unités déclarées. **Seule la phase française est comparée ici** ; ce n’est pas une nouvelle bataille complète.

| Indicateur | V70.4 | V75 |
| --- | ---: | ---: |
| Tirs d’infanterie | 15 | 22 |
| Pertes directes des tirs d’infanterie | 838 | 1020 |
| Tirs de canon | 4 | 4 |
| Pertes directes des tirs de canon | 245 | 249 |
| QG survivants à cette phase | 5 | 5 |

## Interprétation et limites

Lire ensemble le feu, les captures, les pertes et les effectifs conservés : une hausse des tirs seule ne valide pas une meilleure défense. Les résultats ci-dessus permettent d’évaluer ces situations, sans promettre une difficulté supérieure dans toutes les parties. Le secteur ne reproduit pas la poche historique de la sauvegarde T20. Pour vérifier les décisions précises à Niederwald et les QG du joueur, il faut un état intermédiaire avant leur perte.

Les cas ciblés valident un repli protégé hors d’une approche d’assaut légale contre Raoult, un dégagement après une première liaison coupée avec un budget de tir conservé, une garnison non abandonnée face à une menace frontale et un tir de canon réel à la place d’une récupération automatique. Les conditions de combat, de retraite et de reddition restent celles du moteur.
