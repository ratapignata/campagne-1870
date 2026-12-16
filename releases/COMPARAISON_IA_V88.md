# V88 / V87 — comparaisons réellement exécutées

Deux nouvelles batailles V88 complètes de 95 unités originales, 20 tours et 40 phases sont exécutées contre une IA prussienne active. La paire style 1 / graine 769233 utilise la V87 complète archivée lors de sa livraison. La paire style 0 / graine 769234 utilise une nouvelle bataille témoin V87 exécutée ici. **Trois nouvelles batailles d’IA et une référence archivée : quatre batailles comparées, pas quatre nouvelles.**

Dans chaque paire : même état initial vérifié par empreinte, même scénario, mêmes 45 550 Français QG compris / 95 000 Prussiens, renforts et moteur. Protection française identique à 25 %. Chaque ordre est vérifié dans le moteur natif ; les observations de l’IA sont filtrées et leur immutabilité contrôlée. Sauvegardes/reprises exactes aux tours 1/10/20. Plafond de 600 ordres par phase.

Ce ne sont pas les commandes historiques du joueur rejouées depuis le premier tour. Deux graines et deux styles de décision fournissent des cas reproductibles, sans garantir la résistance à toutes les manœuvres humaines.

## Bilan et limites de cette version d’essai

Wœrth est capturée plus tard dans les deux essais (tours 14/13 au lieu de 10/11), de même que Frœschwiller (18/17 au lieu de 15/16). Les canonnades augmentent de 51 à 59 et de 61 à 67 ; les batteries survivantes passent de 5 à 6 dans le premier cas et restent à 5 dans le second. Une charge contre une batterie prussienne est réellement exécutée dans le premier essai.

Les gains restent inégaux : Niederwald est capturée plus tôt dans les deux cas, puis reprise temporairement ; les tirs d’infanterie diminuent dans le premier essai (270 à 230) et augmentent légèrement dans le second (292 à 296). Les prisonniers français diminuent fortement dans le premier cas (2 297 à 335), mais augmentent dans le second (2 405 à 4 484). Le QG Lartigue est perdu dans le premier essai. Le score français progresse dans les deux comparaisons, sans démontrer une meilleure défense sur tous les indicateurs ni une résolution complète des encerclements.

**V88 est livrée en préversion sur une branche distincte. La V87 et le mode Normal conservé restent disponibles ; cette livraison n’est pas une validation d’une supériorité générale de l’IA.**

## Style 1 / graine 769233 — référence V87 archivée

| Indicateur français sauf mention | V87 | V88 |
|---|---:|---:|
| Tirs actifs d’infanterie | 270 | 230 |
| Tirs d’infanterie à quatre hexagones | 54 | 35 |
| Pertes directes infligées par ces tirs | 10 184 | 9 255 |
| Canonnades actives | 51 | 59 |
| Pertes directes infligées par les canonnades | 1 952 | 2 114 |
| Ordres de retranchement d’infanterie | 57 | 55 |
| Dont dans les bois | 17 | 19 |
| Dont dans les villages | 7 | 6 |
| Cumul des fantassins retranchés aux 20 fins de phase française | 172 | 158 |
| Pic d’unités d’infanterie en double coupure | non relevé | 4 |
| Pic d’unités d’infanterie marquées encerclées | non relevé | 1 |
| Infanteries en double coupure à la fin | 0 | 4 |
| Charges contre l’artillerie | 0 | 1 |
| Déplacements de batteries | 55 | 69 |
| Mises en attelage des batteries | 23 | 23 |
| Batteries françaises survivantes /6 | 5 | 6 |
| QG français survivants /5 | 5 | 4 |
| Pertes militaires françaises | 19 044 | 18 089 |
| Prisonniers français | 2 297 | 335 |
| Pertes militaires prussiennes | 17 690 | 15 892 |
| Prisonniers prussiens | 6 758 | 2 320 |
| Score France | 16,31 | 17,83 |
| Score Prusse | 78,20 | 74,09 |

Les tirs d’infanterie passent de 270 à 230 : hausse non démontrée dans ce cas. Les canonnades passent de 51 à 59 : hausse mesurée dans ce cas. Le score français progresse dans ce cas. Une perte supplémentaire de QG français est observée : sa protection reste un point faible, malgré les autres gains.

| Première capture prussienne | V87 | V88 |
|---|---:|---:|
| Wœrth | 10 | 14 |
| Frœschwiller | 15 | 18 |
| Niederwald | 8 | 7 |

Les reprises et contrôles finaux restent détaillés dans les JSON. L’identifiant historique `elsasshausen` désigne Wœrth.

| Temps de décision sur serveur partagé | V87 | V88 |
|---|---:|---:|
| Médiane par décision française (ms) | 1 109 | 1 141 |
| Maximum par décision française (ms) | 27 749 | 17 199 |

Ordres V88 enregistrés : {"v88_wood": 1, "v88_cavalry_stage": 6, "v88_regroup": 21, "v88_escape": 1}. Ces compteurs attestent les ordres réellement choisis, sans compter les destinations simplement envisagées.

## Style 0 / graine 769234 — témoin V87 nouvellement exécuté

| Indicateur français sauf mention | V87 | V88 |
|---|---:|---:|
| Tirs actifs d’infanterie | 292 | 296 |
| Tirs d’infanterie à quatre hexagones | 81 | 64 |
| Pertes directes infligées par ces tirs | 9 466 | 10 092 |
| Canonnades actives | 61 | 67 |
| Pertes directes infligées par les canonnades | 1 654 | 1 608 |
| Ordres de retranchement d’infanterie | 49 | 51 |
| Dont dans les bois | 18 | 20 |
| Dont dans les villages | 8 | 7 |
| Cumul des fantassins retranchés aux 20 fins de phase française | 148 | 149 |
| Pic d’unités d’infanterie en double coupure | 7 | 4 |
| Pic d’unités d’infanterie marquées encerclées | 3 | 2 |
| Infanteries en double coupure à la fin | 5 | 2 |
| Charges contre l’artillerie | 0 | 0 |
| Déplacements de batteries | 52 | 36 |
| Mises en attelage des batteries | 19 | 15 |
| Batteries françaises survivantes /6 | 5 | 5 |
| QG français survivants /5 | 5 | 5 |
| Pertes militaires françaises | 19 748 | 18 802 |
| Prisonniers français | 2 405 | 4 484 |
| Pertes militaires prussiennes | 15 615 | 16 773 |
| Prisonniers prussiens | 147 | 2 766 |
| Score France | 15,32 | 17,28 |
| Score Prusse | 77,73 | 77,06 |

Les tirs d’infanterie passent de 292 à 296 : hausse mesurée dans ce cas. Les canonnades passent de 61 à 67 : hausse mesurée dans ce cas. Le score français progresse dans ce cas. Le pic de double coupure diminue. Aucune charge contre un canon n’a été choisie dans cette bataille ; les tests ciblés prouvent la possibilité légale, pas sa fréquence en bataille complète.

| Première capture prussienne | V87 | V88 |
|---|---:|---:|
| Wœrth | 11 | 13 |
| Frœschwiller | 16 | 17 |
| Niederwald | 8 | 6 |

Les reprises et contrôles finaux restent détaillés dans les JSON. L’identifiant historique `elsasshausen` désigne Wœrth.

| Temps de décision sur serveur partagé | V87 | V88 |
|---|---:|---:|
| Médiane par décision française (ms) | 1622,00 | 1199,50 |
| Maximum par décision française (ms) | 18 401 | 15 536 |

Ordres V88 enregistrés : {"v88_cavalry_stage": 13, "v88_regroup": 8, "v88_escape": 5, "v88_group_hq": 1}. Ces compteurs attestent les ordres réellement choisis, sans compter les destinations simplement envisagées.

## Reprises et charge réellement observées

Dans le style 1, Niederwald est prise par la Prusse au tour 7, reprise par la France au tour 11, puis reperdue au tour 12. Dans le style 0, elle est prise au tour 6, reprise au tour 8, puis reperdue au tour 10. La table des premières captures ne représente donc pas toute la chronologie du contrôle.

Dans le style 1, la cavalerie `fr_34` charge la batterie `art_pr_Gersdorff0` au tour 10 ; le résultat natif est `taken`, avec 36 pertes directes à la cible et 95 pertes en retour. Ce régiment n’est pas limité par le petit groupe de prépositionnement : les charges opportunistes V86 restent examinées pour toutes les unités éligibles. Le test ciblé d’interception de Schachtmeyer est un autre cas, contrôlé séparément.

Le QG `qg_fr_Lartigue` termine détruit en [19,5] dans le premier essai (250 pertes, aucun prisonnier). Aucun ordre du nouveau suivi de groupe de QG n’a été choisi dans cette bataille ; attribuer cette perte à ce seul suivi serait une hypothèse non démontrée. Sa protection et les redditions tardives du second essai restent des points à améliorer.

## Secteur synthétique avec enveloppement préprogrammé

Test complémentaire de 21 unités, huit tours 6–13 /16 phases pour chaque politique, même état initial, règles natives et protection 25 %, itinéraires prussiens de débordement fixes et tirs/assauts légaux. Les deux camps voient les unités explicites du secteur ; les validations du brouillard restent séparées. 765 contrôles natifs, zéro échec. Ce secteur est construit à partir des mécanismes du jeu ; il ne reconstitue pas les ordres historiques du joueur et n’est pas compté comme une bataille complète de 95 unités.

| Indicateur | V87 | V88 |
|---|---:|---:|
| Pic d’infanteries en double coupure | 3 | 3 |
| Pic d’infanteries encerclées | 0 | 0 |
| Tirs français d’infanterie | 39 | 38 |
| Canonnades françaises | 4 | 4 |
| Pertes françaises | 1 353 | 1 362 |
| Prisonniers français | 0 | 0 |
| Pertes prussiennes | 2 146 | 2 046 |

Les résultats de ce secteur ne remplacent pas les comparaisons sur la carte complète. Un scénario où les deux versions évitent déjà une poche ne démontre pas, seul, un gain contre tous les débordements.

## Interprétation et limites

« Cumul des fantassins retranchés » additionne des **unités** vivantes retranchées juste avant chaque fin de phase française. Ce n’est ni un effectif humain, ni un nombre de nouveaux retranchements. Les ordres par terrain sont comptés au moment de l’exécution. Les réactions sont séparées des tirs actifs.

La double coupure et le drapeau natif d’encerclement sont des mesures distinctes. Les pics par phase n’avaient pas été relevés dans la V87 archivée du style 1 : ils sont indiqués non relevés pour cette référence, sans reconstruction arbitraire. Le témoin V87 du style 0 et les deux V88 disposent de ces relevés.

Le nombre de déplacements d’un canon ne distingue pas, seul, les sorties nécessaires des déplacements évitables. Les tirs ne peuvent pas tous augmenter en même temps que les dégagements urgents. Une hausse de retranchements n’assure pas que tous les postes restent tenables. Une absence de charge peut venir d’un axe inaccessible, d’un risque excessif, de l’absence de cible visible ou d’une double coupure ; les tests ciblés conservent ces refus natifs.

Les bilans vérifient pour chaque unité : survivants + pertes + prisonniers = effectif initial ; les pertes sont réconciliées avec les événements et les redditions, les portées et composantes du score 60/20/20 sont contrôlées indépendamment. Chaque V88 termine réellement au tour 20, 40 phases, zéro échec natif.

Les temps CPU dépendent du serveur partagé. Aucune amélioration générale de vitesse ni performance sur téléphone n’est revendiquée. Aucun essai physique Android ou émulateur. Les 72 scripts compilés moteur/IA sont identiques à ceux de l’APK livré.

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v88_full.gd -- v88 /tmp/full_v88.json 769234 hard 0
```

Une simulation peut durer longtemps. Seuls `complete: true`, 40 phases et le fichier final `.state.json` attestent sa fin. Aucun nouvel export personnel du joueur n’est publié.
