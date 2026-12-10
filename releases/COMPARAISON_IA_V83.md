# Comparaison V83 — essais réellement exécutés

## Protocole

Trois simulations terminées de 20 tours et 40 phases : Normal V82 conservé avec 5 % de protection, Difficile V82 avec 10 %, Difficile V83 avec 10 %. Même graine 929344 et style 1. Même adversaire prussien actif, politique V75 Difficile, et mêmes informations autorisées par le brouillard.

Il s'agit d'un **secteur synthétique de 26 unités** (16 500 Français et 24 600 Prussiens), sur la carte d'origine 30×20. Les positions et arrivées sont explicitement adaptées : toutes les unités du secteur arrivent au tour 1. Ce n'est ni une bataille chronologique complète à 95 unités ni une reproduction de la partie humaine V82. Les deux Difficile ont exactement le même état initial, la même source [5,0] et le même facteur de protection. Le Normal utilise sa vraie difficulté et son facteur 0,95.

## Résultats définitifs

| Indicateur | Normal conservé, 5 % | Difficile V82, 10 % | Difficile V83, 10 % |
|---|---:|---:|---:|
| Tirs actifs d’infanterie française | 194 | 223 | 174 |
| Tirs actifs d’artillerie française | 25 | 27 | 36 |
| Pertes directes infligées par les salves d’infanterie | 4459 | 5840 | 3909 |
| Pertes directes infligées par les canons | 760 | 1246 | 1217 |
| Assauts français | 1 | 0 | 0 |
| Batteries françaises survivantes / 2 | 1 | 2 | 2 |
| QG français survivants / 2 | 2 | 2 | 2 |
| Pertes françaises au combat | 10234 | 7173 | 4894 |
| Pertes prussiennes au combat | 8199 | 9263 | 5828 |
| Prisonniers français | 0 | 0 | 0 |
| Français restants | 6266 | 9327 | 11606 |
| Score France | 27.83 | 31.20 | 84.74 |
| Score Prusse | 71.24 | 65.03 | 5.93 |

| Objectif | Normal | Difficile V82 | Difficile V83 |
|---|---|---|---|
| Wœrth, 2 points | pris par la Prusse T6 | pris par la Prusse T11 | reste français jusqu’au T20 |
| Frœschwiller, 3 points | pris par la Prusse T14 | pris par la Prusse T15 | reste français jusqu’au T20 |
| Niederwald, 1 point | pris par la Prusse T17, repris par la France T19 | reste français jusqu’au T20 | reste français jusqu’au T20 |

## Lecture des résultats et limites

Dans ce secteur, V83 améliore nettement la tenue des objectifs et la conservation des forces françaises. Les canons tirent 36 fois contre 27 dans V82 Difficile et 25 en Normal : +33 % et +44 % respectivement. Pellé tire 19 fois et Raoult 17 ; aucune des deux ne connaît plus d’un tour consécutif sans tir. Elles terminent à 250 et 236 hommes, contre 244 et 20 dans V82 Difficile. Les gains portent donc ici à la fois sur la survie et la continuité du soutien.

Les tirs supplémentaires ne garantissent pas davantage de pertes à chaque action : les canons infligent directement 1 217 pertes, contre 1 246 dans V82 Difficile et 760 en Normal. Il serait faux de présenter cela comme une hausse systématique de leurs dégâts.

L’infanterie française tire moins : 174 salves, contre 223 dans V82 Difficile et 194 en Normal. Les pertes prussiennes globales sont également inférieures. La meilleure tenue du front ne s’accompagne donc pas ici d’une hausse des pertes infligées. Le nombre de tirs dépend de la progression et des cibles offertes ; cet essai ne permet pas de distinguer causalement toutes les occasions manquées des effets d’un front mieux tenu.

Aucun assaut français n’a été choisi par V83 dans ce secteur. La priorité de contre-attaque est cependant exercée et réellement résolue dans les tests dédiés : ennemi affaibli près de Wœrth, comparaison avec la décision V82, coût de trois PA, maintien des garnisons et refus d’un assaut défavorable. On ne doit pas prétendre avoir augmenté le nombre de contre-attaques dans cette simulation.

Tous les modes font zéro prisonnier français dans ce secteur. L’anticipation de l’encerclement est prouvée par le test ciblé de sortie d’une garnison de Niederwald encore commandée et ravitaillée, pas par une baisse statistique des redditions dans cet essai.

Une seule graine et un seul secteur ne valident pas une supériorité générale contre un joueur humain. Le rapport numérique conserve également les temps de calcul : ils ont été mesurés sur CPU partagé, ne représentent pas un smartphone et ne constituent pas un benchmark Android.

Un essai préliminaire V83 de 20 tours avait également gardé les trois objectifs. Il a été remplacé par la simulation définitive après affinement des destinations de batteries en plusieurs activations et du seuil de menace locale. Les chiffres ci-dessus proviennent uniquement du code définitif livré.

## Reproduction

Depuis un environnement équipé de Godot 4.5.1, en adaptant la commande du binaire :

```
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v83.gd -- normal sector26 user://sector_normal.json 20 929344 1
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v83.gd -- v82 sector26 user://sector_v82.json 20 929344 1
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v83.gd -- v83 sector26 user://sector_v83.json 20 929344 1
```

Les actions, pertes, captures et états finaux synthétiques figurent sous `tests/results/v83`. Aucun export personnel nouvellement fourni n’est inclus.
