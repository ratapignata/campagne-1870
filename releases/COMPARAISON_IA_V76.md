# Comparaison V76 / V75

Deux batailles de secteur complètes de 20 tours par version : 21 unités, carte originale, positions et arrivées synthétiques déclarées dans `tests/v43/simulate_v76.gd`, graine 918536, styles 0 et 1. Défense française active et adversaire prussien actif figé V75. Les empreintes des états initiaux sont identiques dans chaque paire. Les références V75 ont réellement été exécutées lors de sa livraison et sont réutilisées ici ; les simulations V76 sont nouvelles. Ce ne sont ni quatre batailles des 95 unités ni un rejeu de la partie humaine.

| Indicateur | Style 0 V75 | Style 0 V76 | Style 1 V75 | Style 1 V76 |
| --- | ---: | ---: | ---: | ---: |
| Première capture de Wœrth | 6 | 6 | 6 | 6 |
| Première capture de Frœschwiller | 9 | 13 | 12 | 13 |
| Première capture de Niederwald | 13 | 17 | 10 | 20 |
| Tirs actifs infanterie FR | 155 | 147 | 161 | 147 |
| Pertes directes par ces tirs | 3007 | 3250 | 3158 | 3353 |
| Tirs actifs artillerie FR | 30 | 21 | 29 | 14 |
| Pertes directes par ces tirs | 1059 | 636 | 1168 | 553 |
| Assauts FR | 0 | 0 | 0 | 0 |
| Pertes militaires PR | 5274 | 5276 | 5801 | 5643 |
| Pertes militaires FR | 6422 | 6395 | 5419 | 7152 |
| Prisonniers FR | 0 | 0 | 0 | 0 |
| Effectif FR restant | 5378 | 5405 | 6381 | 4648 |
| Batteries FR survivantes / 2 | 2 | 2 | 2 | 2 |
| QG FR survivants / 2 | 2 | 2 | 2 | 2 |
| Score FR | 13.28 | 15.95 | 14.84 | 17.34 |
| Score PR | 83.22 | 80.51 | 80.52 | 80.79 |
| Calcul FR cumulé (s) | 143.5 | 256.4 | 165.4 | 248.5 |

Les tirs sont les actions actives, hors ripostes. Les pertes militaires comprennent tous les combats. Les temps sont ceux du serveur avec des tests concurrents ; ils ne mesurent pas Android. Deux styles et une graine ne valident pas un taux de victoire ni une difficulté supérieure dans toutes les parties.

## Contrôle T8 — 95 unités déclarées

Même état issu d’une simulation chronologique antérieure, **phase française seule**, sans rejeu de la sauvegarde humaine T20.

| Indicateur | V75 | V76 |
| --- | ---: | ---: |
| Tirs infanterie | 22 | 22 |
| Pertes directes infanterie | 1020 | 1010 |
| Tirs artillerie | 4 | 3 |
| Pertes directes artillerie | 249 | 201 |
| QG survivants | 5 | 5 |

## Lecture des résultats

Comparer la tenue des objectifs et les pertes avec le volume de feu. Des batteries plus prudentes peuvent tirer moins sans être moins bien protégées ; aucune hausse systématique des tirs n’est validée. Les contre-attaques sont conditionnelles : leur légalité et leur intérêt local sont reproduits dans test_v76_counters.gd ; le total des assauts des secteurs ci-dessus indique celles réellement déclenchées. Les deux secteurs ne suffisent pas à conclure sur toutes les configurations de Niederwald.

Style 0 : Niederwald capturé T13 en V75 contre T17 en V76 ; infanterie 155 → 147 tirs ; artillerie 30 → 21 tirs. Pertes militaires FR 6422 → 6395, PR 5274 → 5276. Lire ces résultats comme un compromis observé, pas une validation générale d'une IA supérieure.

Style 1 : Niederwald capturé T10 en V75 contre T20 en V76 ; infanterie 161 → 147 tirs ; artillerie 29 → 14 tirs. Pertes militaires FR 5419 → 7152, PR 5801 → 5643. Lire ces résultats comme un compromis observé, pas une validation générale d'une IA supérieure.
