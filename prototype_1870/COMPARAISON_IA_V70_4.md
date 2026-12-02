# V70.4 — évaluation du feu français

**Statut : version d’essai. Le meilleur ciblage est validé sur les cas ponctuels ; la hausse générale des pertes prussiennes et de la difficulté n’est pas validée. V70.3 reste la référence stable, préservée sur sa branche. Les deux secteurs chronologiques doivent être lus ensemble, avec leurs pertes françaises et leurs objectifs, et non uniquement les résultats favorables.**

Comparaison à V70.3 Difficile sur les mêmes états, avec adversaire prussien V70.3 Difficile actif, mêmes graines et styles, mêmes règles et observations autorisées. Le témoin et toute sa chaîne de dépendances IA sont figés depuis le commit publié 848b3de. Aucun bonus militaire, PA, munition ou renseignement supplémentaire.

Le scénario complet déclare 95 unités et 95 000 Allemands ; les fenêtres T2 et T8 ne constituent pas une bataille complète. Elles partent de checkpoints publiés d’une simulation chronologique V70 T1–T8, avec la même empreinte de scénario. T8 conserve 44 unités françaises vivantes ; il ne s’agit pas de la partie personnelle du joueur. Les secteurs utilisent 21 unités originales avec positions et arrivées synthétiques déclarées dans le script ; ils ne rejouent pas la partie humaine. Le style 1 est poursuivi depuis une sauvegarde native au début du T9 dans les deux politiques ; les trajectoires T1-T20 commencent au même état T1, mais les états T9 diffèrent naturellement après leurs décisions respectives. Les résultats d'un secteur ne sont pas un score de la bataille réelle.

| Essai | Version | Tirs fusil | Tirs canon | Pertes directes fusils | Pertes directes canons | Pertes militaires PR cumulées | Pertes militaires FR cumulées |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Scénario complet : tour 2 seulement | v703 | 2 | 1 | 108 | 90 | 265 | 709 |
| Scénario complet : tour 2 seulement | v704 | 2 | 1 | 108 | 72 | 247 | 711 |
| Scénario complet : tour 8 seulement | v703 | 15 | 4 | 740 | 114 | 6977 | 8490 |
| Scénario complet : tour 8 seulement | v704 | 15 | 4 | 838 | 245 | 7206 | 8479 |
| Secteur synthétique : 20 tours, style 1 | v703 | 162 | 19 | 3206 | 623 | 5027 | 6064 |
| Secteur synthétique : 20 tours, style 1 | v704 | 136 | 24 | 3035 | 747 | 5185 | 7173 |
| Secteur synthétique : 20 tours, style 0 | v703 | 137 | 19 | 3647 | 658 | 6237 | 6622 |
| Secteur synthétique : 20 tours, style 0 | v704 | 137 | 24 | 3051 | 736 | 5292 | 6589 |

Les tirs sont les actions actives, hors ripostes ; leurs pertes directes excluent les prisonniers. Les pertes militaires cumulées incluent tous les combats et ripostes des deux phases, ainsi que l'historique déjà présent au début du checkpoint. Elles ne s'additionnent pas aux pertes directes de la même ligne.

## Objectifs et préservation de l’armée

### Scénario complet : tour 2 seulement

- v703 : 36241 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 0, 'froeschwiller': 0, 'niederwald': 0} (0 France, 1 Prusse).
- v704 : 36239 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 0, 'froeschwiller': 0, 'niederwald': 0} (0 France, 1 Prusse).

### Scénario complet : tour 8 seulement

- v703 : 37060 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 1, 'froeschwiller': 0, 'niederwald': 0} (0 France, 1 Prusse).
- v704 : 37071 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 1, 'froeschwiller': 0, 'niederwald': 0} (0 France, 1 Prusse).

### Secteur synthétique : 20 tours, style 1

- v703 : 5736 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 1, 'froeschwiller': 1, 'niederwald': 1} (0 France, 1 Prusse).
  Capture elsasshausen par le camp 1 au T6.
  Capture froeschwiller par le camp 1 au T11.
  Capture niederwald par le camp 1 au T15.
  Score de ce secteur terminé : France 14.35, Prusse 81.28 ; major_win.
- v704 : 4627 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 1, 'froeschwiller': 1, 'niederwald': 1} (0 France, 1 Prusse).
  Capture elsasshausen par le camp 1 au T6.
  Capture froeschwiller par le camp 1 au T11.
  Capture niederwald par le camp 1 au T17.
  Score de ce secteur terminé : France 14.85, Prusse 82.82 ; major_win.

### Secteur synthétique : 20 tours, style 0

- v703 : 5178 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 1, 'froeschwiller': 1, 'niederwald': 1} (0 France, 1 Prusse).
  Capture elsasshausen par le camp 1 au T6.
  Capture froeschwiller par le camp 1 au T12.
  Capture niederwald par le camp 1 au T15.
  Score de ce secteur terminé : France 16.14, Prusse 81.72 ; major_win.
- v704 : 5211 Français restants, prisonniers FR/PR [0, 0], propriétaires finaux {'elsasshausen': 1, 'froeschwiller': 1, 'niederwald': 1} (0 France, 1 Prusse).
  Capture elsasshausen par le camp 1 au T6.
  Capture froeschwiller par le camp 1 au T12.
  Capture niederwald par le camp 1 au T14.
  Score de ce secteur terminé : France 14.96, Prusse 81.83 ; major_win.

## Rendement au tour 8 du scénario complet

Dans la phase française du checkpoint T8, à positions initiales identiques et avec 44 Français vivants : les quinze salves de fusil infligent 740 pertes avec V70.3 et 838 avec V70.4 ; les quatre tirs de canon infligent 114 et 245 pertes. Même volume de feu, rendement supérieur (+13,2 % et +114,9 %). Les pertes françaises cumulées à la fin de cette phase passent de 6 478 à 6 494, soit seize pertes supplémentaires. Après la réponse prussienne, les pertes nouvelles pendant le tour 8 complet sont de 1 695 à 1 924 pour la Prusse (+13,5 %) et de 2 164 à 2 153 pour la France. Ces valeurs retranchent l’historique commun avant T8 ; elles ne sont pas un bilan de bataille complète. Les résultats après la réponse prussienne sont conservés dans le tableau et les rapports JSON, sans les confondre avec ce bilan de la phase française. Les captures antérieures au checkpoint appartiennent à la simulation historique V70 et ne sont pas attribuées à ces nouvelles décisions.

## Résultats ciblés et limites

Même situation de canon, même état initial et même graine de combat : le témoin choisit une formation retranchée sur objectif ; la candidate choisit une cible exposée infligeant davantage de pertes réelles. Coût identique de trois PA et mêmes munitions. Une infanterie de soutien initialement masquée par un allié réalise un déplacement latéral payé, puis une salve réelle avec les PA réservés ; les trois garnisons restent en place. Même situation d'infanterie : une colonne exposée est préférée à un objectif retranché, avec davantage de pertes réelles et un meilleur bilan net après riposte. Le contact en forêt conserve le retranchement puis une salve payée, plutôt que forcer une deuxième salve au détriment de la protection.

Le premier modèle, qui valorisait les pertes infligées sans ajouter le coût de la riposte à cette nouvelle priorité, a été écarté après un secteur de vingt tours : 5 720 pertes prussiennes contre 6 237 et 7 254 pertes françaises contre 6 622. Le modèle final conserve les priorités de préparation et de repli, puis améliore la cible du tir déjà retenu selon le gain net attendu ; toutes les comparaisons candidates ont été relancées. Les tirs supplémentaires peuvent augmenter les pertes reçues en riposte. Dans chacun des deux secteurs de vingt tours, les tirs de canon passent de 19 à 24 et leurs pertes directes augmentent. Le bilan d’infanterie et les pertes totales prussiennes restent contrastés ; ces gains des canons ne démontrent pas une défense globalement supérieure ni une supériorité statistique dans toutes les parties. Ne pas sélectionner uniquement les fenêtres favorables : tous les résultats appariés achevés sont présentés. La garnison de Wœrth, le Normal figé et les deux politiques prussiennes sont préservés.

Le Normal et les deux IA prussiennes sont comparés à V70.3 sur plusieurs séquences réellement exécutées. Les contrôles d'identité du Difficile français avec V70.2 sont retirés de la suite historique V70.3 puisque ce comportement change volontairement ; les contrôles de règles ne sont pas affaiblis.

Limites : pas de nouvelle bataille complète du scénario réel de 95 unités sur vingt tours, pas de relecture exacte des décisions humaines de la partie fournie, pas de test sur appareil ou émulateur Android. Les temps de calcul présents dans les JSON ont été mesurés sur serveur partagé avec plusieurs travaux simultanés : ils ne permettent pas une comparaison propre des performances ni une affirmation de fluidité Android.

Les premiers essais de priorité du fusil ont concurrencé un retranchement en forêt et deux contre-attaques utiles. Corrigé avant la version finale ; les suites concernées ont été réexécutées et réussissent. Les simulations candidates de ces modèles abandonnés sont exclues des comparaisons finales et conservées uniquement dans l'espace de travail local.
