# V85 / V84 — bataille complète, France Difficile

## Protocole

Une **nouvelle bataille complète V85** a réellement été exécutée : scénario original de **95 unités, 20 tours et 40 phases**, de T1 jusqu’à la clôture de T20. Elle est comparée à la **bataille V84 complète archivée lors de la livraison précédente**, et non à un nouveau déroulement V84 effectué pour cette livraison.

Mêmes positions et état initiaux vérifiés par empreinte, même scénario, arrivées, graine `769233` et style `1`, 45 550 Français QG compris et 95 000 Prussiens. Les deux camps utilisent leurs vrais contrôleurs tactiques ; la Prusse est active en Difficile. Observations filtrées, légalité et état vérifiés après chaque décision, contrôle de l’immutabilité des observations et plafond de 600 ordres par phase. Sauvegarde/reprise complète aux tours 1/10/20, état et score inclus.

Les deux essais utilisent Godot 4.5.1 officiel en runtime Linux release. **Protection française 20 % dans les deux versions** ; les règles et la carte sont identiques. Les 62 scripts compilés moteur/IA de V85 sont identiques à ceux de l’APK. Les temps de calcul restent des mesures de serveur partagé, pas un benchmark smartphone.

Il ne s’agit pas d’une reproduction de la partie humaine du 13 décembre, dont les décisions et tous les déplacements ne sont pas enregistrés. Il ne s’agit pas non plus d’une nouvelle bataille complète en Normal. Le maintien du Normal est vérifié par conservation du code/règles et par ses tests dédiés.

## Résultats définitifs

| Indicateur | V84 Difficile archivée | V85 Difficile |
|---|---:|---:|
| Tirs actifs d’infanterie française | 252 | 247 |
| Pertes infligées par ces tirs | 9 390 | 7 096 |
| Tirs actifs de canon français | 43 | 57 |
| Pertes infligées par ces canonnades | 2 288 | 1 868 |
| Assauts français | 1 | 4 |
| Déplacements français | 499 | 479 |
| Ordres de retranchement français | 80 | 116 |
| Pertes militaires françaises | 21 873 | 17 887 |
| Prisonniers français | 1 384 | 11 |
| Pertes militaires prussiennes | 16 534 | 13 424 |
| Prisonniers prussiens | 1 036 | 0 |
| Batteries françaises survivantes / 6 | 5 | 5 |
| QG français survivants / 5 | 5 | 5 |
| Score France | 14,87 | 18,66 |
| Score Prusse | 79,04 | 72,03 |
| Unités avec tir natif encore légal en fin de phase française, cumul | 0 | 0 |

La France termine avec 18,66 points contre 14,87 en V84. Le résultat natif du point de vue prussien est `major_win` (V84 : `major_win`). Vainqueur V85 calculé : Prusse.  L’augmentation de tous les types de tirs n’est pas démontrée dans cet essai ; les compteurs doivent être distingués de l’efficacité et de la survie. La Prusse perd moins d’hommes, prisonniers compris ; une hausse de son attrition n’est pas démontrée dans cet essai.

Les tirs actifs d’infanterie passent de 252 à 247 (-2.0 %). Les tirs actifs d’artillerie passent de 43 à 57 (+32.6 %). Les tirs actifs n’incluent pas les ripostes comme actions supplémentaires ; les réactions sont détaillées séparément dans `comparison_full.json`. Les dégâts et coûts restent natifs.

**Lecture du compromis :** les canons tirent davantage mais infligent moins de pertes directes. Ils effectuent 19 tirs à six hexagones contre 3 en V84 ; ces tirs utilisent la baisse d’efficacité à distance existante. Cela ne permet pas d’attribuer toute la différence à la portée, car cibles, couverts et positions ont aussi changé. Le feu d’infanterie n’augmente pas globalement dans cet essai et inflige également moins de pertes. Le gain mesuré porte surtout sur la durée de tenue des objectifs et la préservation des Français, pas sur l’attrition prussienne. Aucun tir natif légal ne reste disponible en fin de phase française dans les deux déroulements.


### Première capture prussienne

| Objectif | Tour V84 | Tour V85 |
|---|---:|---:|
| Wœrth | 10 | 16 |
| Frœschwiller | 15 | 20 |
| Niederwald | 8 | 8 |

**Contrôle final V85 :** Wœrth : Prusse ; Frœschwiller : Prusse ; Niederwald : Prusse. **Reprises françaises V85 :** Niederwald au tour 14.

L’historique complet permet de vérifier les reprises éventuelles. L’identifiant historique `elsasshausen` désigne l’objectif Wœrth ; aucune géographie n’a changé.

### Occupation de Wœrth

La V85 enregistre les occupants au début et à la fin de chaque phase française. **0 fin(s) de phase avec Wœrth encore français et vide** sont observées. Les enregistrements figurent dans `French_owned_W_end_phase_records`, ainsi que les éventuels candidats d’infanterie légalement mobiles vers une case vide avec leurs PA restants.

Ces candidats indiquent la légalité du trajet et du budget, pas automatiquement l’opportunité tactique : une unité peut devoir protéger un autre secteur ou une liaison. Une retraite forcée ou la fermeture d’un corridor peut imposer une vacance. La préférence d’occupation n’empêche pas le moteur de mettre en déroute une garnison ou l’adversaire de conquérir la ville.

### Batteries

| Batterie | Tirs V84 | Tirs V85 | Survivants V84 | Survivants V85 | Tour d’élimination/reddition V84 / V85 |
|---|---:|---:|---:|---:|---|
| `art_fr_Ducrot0` | 13 | 13 | 250 | 130 | — / — |
| `art_fr_Pellé0` | 2 | 1 | 115 | 98 | — / — |
| `art_fr_Raoult0` | 10 | 13 | 192 | 182 | — / — |
| `art_fr_Lartigue0` | 2 | 2 | 0 | 0 | 5 / 5 |
| `art_fr_Conseil-Dumesnil0` | 10 | 13 | 93 | 230 | — / — |
| `reserve_art_00` | 6 | 15 | 148 | 250 | — / — |

Les snapshots français donnent position, PA, déploiement, munitions, liaisons, cibles légales et possibilités de tir après déploiement. Munitions : 0 = abondantes, 1 = correctes, 2 = faibles ; ce n’est pas un stock de coups. Les séries de tours sans tir pendant la présence du canon sont aussi calculées. Les cibles possibles n’expliquent pas à elles seules chaque décision refusée.

### Vérifications du bilan

Les 40 phases de chaque fichier sont chronologiques et terminées. Tous les effectifs se réconcilient avec survivants, pertes et prisonniers ; les pertes militaires se réconcilient avec les événements de combat, les prisonniers avec les redditions. Les portées de tous les tirs et le score natif 60/20/20 sont contrôlés indépendamment. Les composantes du score figurent dans `score_parts_objectives_duration_losses`.

## Limites

Une graine et un style sur un scénario complet pour chaque version : ces résultats ne garantissent pas les mêmes résultats face à tous les joueurs. La relève, le tir après déploiement, les deux salves de Chassepot à quatre hexagones et la retraite anticipée sont aussi exécutés dans des cas ciblés. Leur possibilité prouvée n’implique pas qu’ils se déclenchent à chaque tour ni qu’une supériorité générale soit acquise.

Aucun avantage de PA, de renseignements ou de munition, aucun changement des dégâts réels. Le bonus français au tir reste exactement celui de V84 : Normal 10 %, Difficile 20 %. Aucun essai physique Android ou émulateur.

## Reproduction depuis les sources

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v85_full.gd -- v85 /tmp/full_v85.json 769233 hard
```

Le calcul peut durer longtemps. Le JSON est mis à jour à chaque phase ; seuls `complete: true`, 40 phases et l’état final `.state.json` constituent une bataille complète. Les fichiers de preuve publics sont générés par l’IA et ne contiennent aucune sauvegarde personnelle nouvellement fournie.
