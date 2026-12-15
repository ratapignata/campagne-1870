# V86 / V85 — bataille complète de 95 unités

Une **nouvelle bataille V86 complète**, scénario original de T1 à T20, **40 phases**, a réellement été exécutée. Elle est comparée à la **bataille V85 archivée lors de sa livraison précédente**. La référence V85 n’a pas été rejouée pour cette livraison.

Mêmes état initial, scénario et positions vérifiés par empreinte, graine `769233`, style `1`, renforts natifs, 45 550 Français QG compris et 95 000 Prussiens. Les deux camps emploient leurs vrais contrôleurs tactiques ; la Prusse attaque activement. Observations filtrées, légalité et état validés après chaque décision, immutabilité des observations contrôlée et plafond de 600 ordres par phase. Sauvegardes/reprises exactes aux tours 1/10/20.

**La protection change aussi : 20 % en V85, 25 % en V86.** Ce bilan mesure donc les décisions nouvelles et le réglage de résistance réunis, sans isoler l’effet du seul code d’IA. Godot 4.5.1 officiel, runtime Linux release ; ses 64 scripts compilés moteur/IA sont identiques à ceux de l’APK V86. Les temps CPU sont ceux d’un serveur partagé, pas un benchmark smartphone.

Ce n’est ni une reproduction de tes ordres humains du 15 décembre, ni une nouvelle partie complète du Normal à 15 %. Le Normal est vérifié par ses contrôles dédiés et ses politiques conservées.

## Bilan mesuré

| Indicateur français sauf mention | V85 Difficile archivée | V86 Difficile |
|---|---:|---:|
| Protection française au tir (%) | 20 | 25 |
| Tirs actifs d’infanterie | 247 | 305 |
| Pertes infligées par ces tirs | 7 096 | 8 978 |
| Tirs d’infanterie à quatre hexagones | 14 | 110 |
| Tirs actifs de canon | 57 | 50 |
| Pertes infligées par ces canonnades | 1 868 | 1 848 |
| Ordres de retranchement de l’infanterie | 70 | 53 |
| Assauts/charges français | 4 | 10 |
| Charges françaises contre des canons | 0 | 1 |
| Pertes militaires françaises | 17 887 | 22 354 |
| Prisonniers français | 11 | 2 290 |
| Pertes militaires prussiennes | 13 424 | 18 048 |
| Prisonniers prussiens | 0 | 0 |
| Batteries françaises survivantes / 6 | 5 | 5 |
| QG français survivants / 5 | 5 | 5 |
| Score France | 18,66 | 12,13 |
| Score Prusse | 72,03 | 82,49 |
| Unités avec tir natif encore légal en fin de phase française, cumul | 0 | 0 |

La France termine à 12,13 contre 18,66 en V85. Résultat pour la Prusse : `major_win` ; vainqueur calculé : Prusse. Les tirs actifs d’infanterie passent de 247 à 305. Les tirs actifs d’artillerie passent de 57 à 50. Une augmentation globale des tirs d’artillerie n’est pas démontrée dans cet essai. Le score français est inférieur dans ce test : une défense globalement plus difficile n’est pas validée. La conservation des batteries ou une hausse des tirs ne compense pas automatiquement la perte des objectifs. Le nombre total de retranchements d’infanterie baisse également ; l’augmentation globale demandée n’est donc pas démontrée, malgré les nouvelles possibilités de préparation testées en bois et village.

Les tirs actifs n’incluent pas les réactions comme initiatives supplémentaires ; les réactions et distances figurent séparément dans `comparison_full.json`. Les coûts et dégâts sortants restent natifs. Se retrancher avec 4 PA ne permet pas de payer également deux tirs dans la même activation : les choix de protection, de repli, d’assaut et de tir impliquent de vrais budgets.

## Première capture prussienne

| Objectif | V85 | V86 |
|---|---:|---:|
| Wœrth | 16 | 6 |
| Frœschwiller | 20 | 12 |
| Niederwald | 8 | 8 |

Historique complet des captures/reprises dans `captures`, contrôle final dans `final_objectives`. L’identifiant historique `elsasshausen` désigne Wœrth ; aucune géographie n’a changé. Les occupants de Wœrth et Frœschwiller au début et à la fin des phases françaises sont enregistrés pour V86. Les listes de candidats mobiles vers une ville vide indiquent une légalité, pas automatiquement l’opportunité de retirer une autre protection.

## Batteries

| Batterie | Tirs V85 | Tirs V86 | Effectif final V85 | Effectif final V86 |
|---|---:|---:|---:|---:|
| `art_fr_Ducrot0` | 13 | 14 | 130 | 155 |
| `art_fr_Pellé0` | 1 | 13 | 98 | 233 |
| `art_fr_Raoult0` | 13 | 5 | 182 | 82 |
| `art_fr_Lartigue0` | 2 | 4 | 0 | 0 |
| `art_fr_Conseil-Dumesnil0` | 13 | 10 | 230 | 238 |
| `reserve_art_00` | 15 | 4 | 250 | 73 |

Positions, PA, déploiement, munitions, liaisons et cibles légales des canons sont relevés à chaque phase française. Munitions 0/1/2 = abondantes/correctes/faibles, pas un stock de coups. Les séries sans tir, destructions et redditions sont détaillées dans les fichiers de preuve.

## Charges et retranchements

1 charge(s) française(s) contre une batterie sont réellement enregistrées dans la bataille complète, contre 0 en V85. Les autres charges sont séparées dans `French_charge_events` ; leurs cibles, pertes et résultats sont listés. Un scénario ciblé exécute aussi une approche payée, une charge native à 2 PA et sa reprise après sauvegarde. Il ne garantit pas une occasion favorable à chaque tour.

53 ordres de retranchement d’infanterie sont réellement exécutés, contre 70 en V85. Le compteur général de toutes les armes reste disponible séparément. La préparation en forêt, la conservation de la dernière salve et les deux tirs depuis un retranchement acquis sont aussi exécutés dans les cas ciblés.

## Points encore à améliorer

Une hausse du nombre de tirs d’infanterie ne suffit pas à valider la tenue des objectifs. Les premières captures et le score final doivent rester les critères principaux de défense, avec l’attrition prussienne et les prisonniers français. Le retour des batteries vers le feu doit aussi être évalué avec leurs tours silencieux, pas seulement leur survie. Si ces critères régressent, cette livraison reste un essai et ne remplace pas une référence validée d’équilibrage.

La suite à privilégier serait de reproduire les abandons/replis de Wœrth et Frœschwiller et les périodes sans canonnade, puis de comparer des décisions limitées de maintien ou de repositionnement sur plusieurs graines, avec la même protection. Cela permettrait de distinguer le rôle des priorités tactiques du réglage 20 → 25 %. Aucun de ces correctifs futurs n’est déclaré réalisé ici.

## Vérifications et limites

Les deux bilans se réconcilient avec tous les événements : survivants + pertes + prisonniers = effectif initial de chaque unité ; prisonniers = redditions ; toutes les portées et les composantes 60/20/20 sont contrôlées indépendamment. La V86 termine réellement 40 phases au T20 avec zéro échec. La comparaison porte sur une graine/style ; elle ne garantit pas une supériorité générale contre tous les joueurs.

Le bonus demandé de 25 % intervient dans cette comparaison. Aucun avantage de PA, renseignement, munition ni dégâts sortants n’est ajouté. Aucun essai physique Android ou émulateur effectué. Les deux ressources Ogg parfois signalées lors d’une fermeture forcée restent une limite héritée de l’interface.

Pour reproduire depuis les sources avec Godot 4.5.1 :

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v86_full.gd -- v86 /tmp/full_v86.json 769233 hard
```

Le calcul peut durer longtemps. Seuls `complete: true`, 40 phases et l’état final `.state.json` attestent une bataille complète. Les preuves publiques sont générées par l’IA ; aucun export personnel fourni par le joueur n’est ajouté à cette livraison.
