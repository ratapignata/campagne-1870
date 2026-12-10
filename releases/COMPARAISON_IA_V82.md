# V82 — Comparaison IA exécutée

Une paire de simulations de secteur est terminée : 26 unités aux caractéristiques originales, 16 500 Français / 24 600 Prussiens, carte réelle 30 × 20, positions synthétiques et toutes les arrivées au T1, 20 tours. Même graine 929344, style 1 et même adversaire prussien actif figé V75 Difficile.

Comparaison de l’ancienne politique française V81 avec la politique V82 livrée. Les deux emploient la même source V82 [5,0] et la même résistance Difficile 0,90 ; l’état initial a exactement la même empreinte. Le test isole les décisions, pas le bénéfice global du déplacement de source ni le changement du Normal. Ce n’est ni la partie humaine jointe, ni une bataille chronologique complète de 95 unités.

| Indicateur | Ancienne politique V81 | V82 livrée |
|---|---:|---:|
| Tirs actifs infanterie France | 205 | 223 |
| Pertes directes de ces tirs | 5120 | 5840 |
| Tirs actifs artillerie France | 26 | 27 |
| Pertes directes de ces canons | 1180 | 1246 |
| Assauts français | 0 | 0 |
| Batteries françaises survivantes | 2 | 2 |
| QG français survivants | 2 | 2 |
| Pertes françaises au combat | 7197 | 7173 |
| Pertes prussiennes au combat | 8445 | 9263 |
| Prisonniers français | 0 | 0 |
| Français restants | 9303 | 9327 |
| Score France | 21.2 | 31.2 |
| Score Prusse | 74.39 | 65.03 |

Gain observé : **18 salves d’infanterie (+8,8 %), un tir de canon (+3,85 %) et 818 pertes prussiennes supplémentaires (+9,7 %)**. Les dégâts directs des salves augmentent de 720 (+14,1 %), ceux des canons de 66 (+5,6 %). Le gain d’artillerie reste modeste dans ce secteur.

| Première prise prussienne | Ancienne politique | V82 livrée |
|---|---:|---:|
| Wœrth | T11 | T11 |
| Frœschwiller | T17 | T15 |
| Niederwald | T19 | Non pris avant la fin du T20 |

Niederwald reste français à la fin, mais Frœschwiller tombe deux tours plus tôt. Le score français progresse et la marge prussienne se réduit, sans progrès uniforme sur chaque objectif. La Prusse obtient une victoire mineure dans les deux essais. Les deux batteries survivent dans les deux cas : ce test ne démontre pas un gain supplémentaire de survie. La fermeture réelle d’une approche d’assaut par un écran est vérifiée séparément dans le test ciblé.

## Relecture indépendante des ordres

Les deux suites d’ordres ont été réexécutées par le moteur natif, sans rechoisir les actions. Les états finaux obtenus sont exactement ceux des simulations. **917 contrôles pour la référence et 916 pour la V82**, tous réussis. La source est libre à chacun des 40 relevés de fin de phase des deux essais ; cela ne garantit pas sa protection contre un joueur humain.

Aucun tireur d’infanterie ou canon disposant encore d’un tir légal n’est laissé à la fin des phases françaises, et aucune récupération avec un tir légal disponible n’est relevée dans ces deux séquences. Cette mesure ne compte pas les possibilités consommées auparavant par un déplacement, une formation ou un creusement légitime. Le gain vient surtout de l’emploi des PA et du maintien des missions, pas d’un simple oubli de bouton de fin de tour.

## Limites et mise au point

Une seule graine et un secteur synthétique. Les résultats ne garantissent pas davantage de tirs ni une difficulté supérieure dans toutes les parties. Aucune nouvelle bataille complète à 95 unités, aucun rejeu chronologique humain, aucun test Android physique. Les temps enregistrés sont indicatifs : les simulations partageaient le processeur avec des vérifications.

Plusieurs prototypes intermédiaires ont été écartés : priorité excessive à une deuxième salve au contact, mission de garnison abandonnée après un repérage, et colonnes restant en mauvaise formation parce que le tir passait toujours avant le changement payé. Ils ne constituent pas la version livrée et leurs résultats ne sont pas présentés comme validation finale. La version retenue conserve la protection au contact, la poursuite légale de l’occupation et le changement de formation lorsqu’un vrai tir reste payable.
