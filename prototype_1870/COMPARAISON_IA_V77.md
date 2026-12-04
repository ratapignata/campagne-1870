# V77 — comparaison de l’artillerie et de la défense

Deux nouvelles batailles complètes de secteur de 20 tours : 21 unités, carte originale, positions/arrivées synthétiques déclarées dans `tests/v43/simulate_v77.gd`, graine 918536, styles 0 et 1. Défense française active contre Prusse active figée V75, inchangée depuis V76. Comparaison avec les simulations V76 réellement exécutées et archivées lors de sa livraison. Même empreinte d’état initial dans chaque paire. Ce n’est ni un rejeu humain, ni une nouvelle bataille chronologique complète des 95 unités.

| Indicateur | Style 0 V76 | Style 0 V77 | Style 1 V76 | Style 1 V77 |
| --- | ---: | ---: | ---: | ---: |
| Tirs actifs artillerie FR | 21 | 23 | 14 | 26 |
| Pertes directes par ces tirs | 636 | 841 | 553 | 736 |
| Attelages des batteries | 13 | 14 | 17 | 10 |
| Déplacements des batteries | 24 | 18 | 30 | 13 |
| Déploiements des batteries | 15 | 16 | 19 | 12 |
| Batteries FR survivantes / 2 | 2 | 2 | 2 | 2 |
| Tirs actifs infanterie FR | 147 | 137 | 147 | 157 |
| Pertes directes par ces tirs | 3250 | 3366 | 3353 | 3625 |
| Première capture de Wœrth | 6 | 6 | 6 | 6 |
| Première capture de Frœschwiller | 13 | 11 | 13 | 13 |
| Première capture de Niederwald | 17 | 18 | 20 | 17 |
| Pertes militaires PR | 5276 | 6164 | 5643 | 6146 |
| Pertes militaires FR | 6395 | 7827 | 7152 | 6273 |
| Prisonniers FR | 0 | 0 | 0 | 0 |
| Effectif FR restant | 5405 | 3973 | 4648 | 5527 |
| QG FR survivants / 2 | 2 | 2 | 2 | 2 |
| Score FR | 15.95 | 16.06 | 17.34 | 16.87 |
| Score PR | 80.51 | 83.77 | 80.79 | 80.3 |
| Calcul FR cumulé (s) | 256.4 | 225.6 | 248.5 | 208.1 |

Les tirs comptent les actions actives, hors ripostes ; les pertes militaires totales incluent tous les combats. Déplacements = ordres réellement exécutés, parfois interrompus par une découverte. Les temps proviennent d’un serveur exécutant plusieurs vérifications simultanément ; aucune performance Android n’est validée.

À titre de repère, les mêmes secteurs V75 donnaient 30 et 29 tirs de canon. Leur politique française est conservée pour Normal. Ce repère ne remplace pas la comparaison V76/V77 ci-dessus.

## Point de contrôle T8 — phase française seule

Même état de simulation chronologique antérieure, 95 unités déclarées, une seule phase française comparée. Aucune bataille complète des 95 unités revendiquée.

| Indicateur | V76 | V77 |
| --- | ---: | ---: |
| Tirs infanterie | 22 | 22 |
| Pertes directes infanterie | 1010 | 1010 |
| Tirs artillerie | 3 | 3 |
| Pertes directes artillerie | 201 | 201 |
| QG survivants | 5 | 5 |

## Ce qui est établi

Le test ciblé reproduit une fausse alerte de proximité V76 : une cavalerie bloquée, sans tir ni approche légale, fait atteler le canon ; V77 effectue un vrai tir à 3 PA. Un régiment blessé qui peut réellement payer l’approche routière et l’assaut provoque toujours une évacuation. Une cavalerie adjacente réellement trop faible pour dépasser la défense du canon n’impose plus un attelage automatique. Les prévisions de recul conservent les positions, PA, formations et occupations de la copie de planification.

La sélection des positions utilise un tampon de mouvement payé par l’adversaire avant de pouvoir assaillir. Ce tampon ne donne aucun PA supplémentaire à l’ennemi et ne remplace pas les contrôles d’assaut natifs. Le classement du premier emplacement de tir reste celui de V76.

Deux styles avec une seule graine ne constituent pas une validation universelle. Comparer les tirs avec la survie, les objectifs et les pertes ; une augmentation des tirs seule n’établit pas une difficulté supérieure.
