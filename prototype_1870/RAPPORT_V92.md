# V92 — bilan et limites

## Corrections françaises en Difficile

La chaîne du contrôleur Difficile est V92 → V91.1 → V91 → V85. La base V85 conserve les modules V88 retenus en V91 : retranchements et postes boisés (french_posts_v88.gd), soutien des QG (french_corridors_v88.gd), cavalerie de lisière (french_cavalry_eastern_edge.gd) et correction des abris de batteries D87 portée par V88. Les quatre corrections V92 se superposent à cette ossature ; le Normal garde son contrôleur V75. Les quatre corrections sont détaillées dans VERSION_V92.md. Elles étendent la prudence au-delà de Niederwald, conservent une extraction payée après une charge exposée, privilégient des replis regroupés sous écran, renforcent la protection des batteries et préparent les relèves/seconde lignes. Seules les décisions françaises Difficile changent ; les règles et le Normal ne changent pas.

## Nouvelle bataille complète réellement exécutée

Scénario original : 95 unités, 45 550 Français et 95 000 Prussiens, 20 tours/40 phases, deux véritables IA Difficile avec brouillard et observations filtrées. Graine 769233, style 1. Réduction de tir reçue française 25 %. Aucun état synthétique au tour 12 ni ordre humain inventé. Le pilote paie chaque ordre natif et vérifie validité et immutabilité. Les sources sont figées avant compilation ; les 88 scripts compilés de moteur/IA sont identiques dans la simulation et dans l’APK.

Comparaison avec la bataille automatique V91 exécutée et publiée précédemment, à état initial, scénario, moteur, graine et style identiques. La référence n’a pas été rejouée ici. V91.1 n’avait pas eu de nouvelle bataille complète ; les résultats V91 ne lui sont pas attribués. La partie humaine reprise de V91 sous V91.1 n’est pas assimilée à ce protocole.

Le calcul a été repris après une interruption du cloud depuis son point de contrôle natif à la fin du tour 15. Le pilote a vérifié le même état initial, le même scénario, les empreintes des scripts compilés, le checksum du point de contrôle et l’état/score restaurés. La phase interrompue non validée n’est pas ajoutée deux fois ; il s’agit de la même bataille chronologique, pas d’un départ synthétique au tour 16.

| Indicateur | Référence V91 | Nouvelle V92 |
|---|---:|---:|
| Pertes de combat prussiennes | 19181 | 16343 |
| Prussiens capturés | 1053 | 0 |
| Français encore présents | 24663 | 23278 |
| Français capturés | 133 | 1516 |
| Salves actives d’infanterie FR | 296 | 274 |
| Canonnades actives FR | 44 | 49 |
| Batteries FR survivantes | 4 | 6 |
| QG FR survivants | 5 | 5 |
| Ordres de retranchement FR | 100 | 86 |
| Pic d’infanteries FR en double coupure | 6 | 6 |
| Score final FR | 19.59 | 10.94 |
| Score final PR | 73.84 | 82.28 |

## Conclusion de cette simulation

Le mélange V85/V88 et les quatre ajouts sont présents, les règles sont conservées et les contrôles fonctionnels passent. **La défense globale n’est cependant pas améliorée sur ce scénario automatique. La V92 reste une version d’essai, pas un Difficile validé supérieur à V91.**

Les batteries survivent mieux (6 contre 4) et tirent davantage (49 contre 44), mais leurs pertes directement infligées diminuent (1968 contre 2223). Les salves d’infanterie diminuent également (274 contre 296). Les pertes de combat prussiennes sont de 16343 contre 19181. Le score français est de 10.94 contre 19.59, et les Français capturés sont plus nombreux (1516 contre 133). Ces contre-résultats ne sont pas masqués par le nombre de tests réussis.

Wœrth tombe au tour 5 et Frœschwiller au tour 11 dans cet essai, contre 15 et 19 dans la référence. La place de Wœrth était occupée et retranchée : son défenseur était déjà affaibli. Un diagnostic réalisé sur l’essai intermédiaire abandonné a rejoué ses ordres natifs jusqu’au début du tour 5 avec 667 contrôles réussis ; il n’y trouvait pas de remplaçant conforme aux critères de commandement, d’occupation et de protection des batteries. Ce rejeu ne constitue pas un test supplémentaire du code final. Dans la bataille finale, le défenseur présent commence son tour 5 avec 1 218 hommes et aucun ordre de relève anticipée n’est enregistré. Cette limite reste visible, sans revendiquer une relève opérationnelle dans tous les cas.

Les nouveaux tests synthétiques prouvent une charge avec extraction réellement payée, une relève lorsque son remplaçant est effectivement disponible, une escorte accessible et la conservation d’une ligne soutenue. Ils ne prouvent pas que ces possibilités apparaissent ou soient exploitées dans chaque bataille. Les comptes d’utilisation ci-dessous montrent les mécanismes réellement activés dans cette simulation.

Pistes à évaluer ensuite, sans les intégrer discrètement à cette livraison : distinguer le redéploiement défensif de cavalerie d’une sortie offensive ; préparer les relèves plus tôt ; coordonner une rotation d’escorte sans découvrir les canons ; évaluer la qualité des cibles plutôt que le seul nombre de coups. Le Normal reste inchangé et la branche principale n’est pas remplacée.

### Captures et usage des nouvelles décisions

```json
{
  "captures": [
    {
      "kind": "capture",
      "objective": "elsasshausen",
      "side": 1,
      "turn": 5
    },
    {
      "kind": "capture",
      "objective": "niederwald",
      "side": 1,
      "turn": 8
    },
    {
      "kind": "capture",
      "objective": "froeschwiller",
      "side": 1,
      "turn": 11
    }
  ],
  "nouveaux_ordres": {
    "v91_fortify": 13,
    "v91_woods": 1,
    "v91_hq_support": 3,
    "eastern_cavalry_post": 8,
    "eastern_cavalry_interception": 0,
    "v92_cavalry_extract": 0,
    "v92_group_withdrawal": 12,
    "v92_source_watch": 0,
    "v92_gun_escort": 0,
    "v92_early_relief": 0,
    "v90_battery_return": 0
  },
  "canons": [
    {
      "id": "art_fr_Ducrot0",
      "name": "Art. Ducrot 1",
      "active_shots": 9,
      "direct_losses": 567,
      "shot_turns": [
        4,
        6,
        7,
        8,
        10,
        12,
        15,
        18,
        19
      ],
      "remaining": 166,
      "cell": [
        4,
        6
      ]
    },
    {
      "id": "art_fr_Pellé0",
      "name": "Art. Pellé 1",
      "active_shots": 10,
      "direct_losses": 323,
      "shot_turns": [
        4,
        5,
        7,
        9,
        13,
        14,
        17,
        18,
        19,
        20
      ],
      "remaining": 140,
      "cell": [
        4,
        5
      ]
    },
    {
      "id": "art_fr_Raoult0",
      "name": "Art. Raoult 1",
      "active_shots": 4,
      "direct_losses": 186,
      "shot_turns": [
        5,
        6,
        7,
        13
      ],
      "remaining": 108,
      "cell": [
        2,
        4
      ]
    },
    {
      "id": "art_fr_Lartigue0",
      "name": "Art. Lartigue 1",
      "active_shots": 2,
      "direct_losses": 23,
      "shot_turns": [
        8,
        18
      ],
      "remaining": 96,
      "cell": [
        17,
        1
      ]
    },
    {
      "id": "art_fr_Conseil-Dumesnil0",
      "name": "Art. Conseil-Dumesnil 1",
      "active_shots": 15,
      "direct_losses": 476,
      "shot_turns": [
        5,
        7,
        8,
        9,
        10,
        11,
        12,
        13,
        14,
        15,
        16,
        17,
        18,
        19,
        20
      ],
      "remaining": 210,
      "cell": [
        7,
        10
      ]
    },
    {
      "id": "reserve_art_00",
      "name": "Art. réserve 1",
      "active_shots": 9,
      "direct_losses": 393,
      "shot_turns": [
        5,
        8,
        10,
        12,
        15,
        16,
        17,
        19,
        20
      ],
      "remaining": 185,
      "cell": [
        6,
        11
      ]
    }
  ],
  "temps_decision_FR_ms": {
    "mean": 2687.4533333333334,
    "max": 36349,
    "samples": 1050
  }
}
```

## Interprétation et risques

Les résultats ci-dessus doivent aussi être jugés sur la tenue des objectifs. Une validation fonctionnelle des quatre ajouts ne prouve pas une difficulté globale supérieure. Toute capture plus précoce ou baisse d’efficacité reste visible dans la comparaison : cette V92 est livrée comme version d’essai, sans remplacer la branche principale ni certifier une défense supérieure à la référence.

Une seule graine avec deux IA ne prouve pas une difficulté supérieure pour tous les joueurs. Les pertes, captures et positions doivent être interprétées ensemble ; davantage de tirs ne garantit pas une meilleure défense. Les taux de protection restent identiques à la référence Difficile. Les attaques, réactions et retraites conservent leurs résultats natifs. L’IA ne voit pas les ennemis cachés et ne peut pas garantir l’absence de tout encerclement. Une unité déjà sans trajet légal ou sans PA ne reçoit pas de mouvement gratuit. Une sortie déjà refusée est mise en attente dans une copie de planification pour éviter de répéter les recherches coûteuses. Elle est réexaminée si les menaces observées, les liaisons, les issues, les PA, une possibilité de tir ou une relève payable de Wœrth changent ; cette mémoire privée se reconstruit après chargement et ne modifie aucun champ sauvegardé. Le retrait anticipé et les écrans peuvent également limiter des occasions offensives ; cela demande des parties supplémentaires.

Le nouveau test synthétique de cavalerie reprend les coordonnées du secteur de la partie humaine : (24,8), batterie (25,7), seconde batterie (23,6), QG (19,3). Il vérifie une charge à 2 PA, une batterie qui survit stable à sa retraite et l’extraction réellement payée. Ce cas ne reconstitue pas les ordres complets de la partie du joueur. Aucun fichier privé du joueur n’est inclus.

## Sources et systèmes conservés

Les fichiers du moteur, des données, du Normal, des graphismes et de la BD vérifiés contre V91.1 sont listés dans tests/results/v92/preserved_files.json. L’APK conserve 288 fichiers existants de ressources/moteur/IA/BD inchangés ; trois fichiers compilés existants changent (routeur, petit point d’extension de sécurité V91.1, étiquette/export V92 du menu). Quatre modules français V92 sont ajoutés.

Même package, certificat de prototype et répertoire utilisateur. Sauvegardes compatibles, format conservé : les décisions V92 agissent aux prochaines activations sans annuler les actions déjà jouées. Pour évaluer une nouvelle défense, commencer une nouvelle partie est plus représentatif qu’une reprise après une sortie ou un encerclement.

APK signé et vérifié structurellement ; aucun essai physique Android ni émulateur. Les performances mesurées sont celles du programme Linux de simulation, pas du smartphone. Certains choix peuvent rester coûteux ; les temps réels sont fournis, sans prétendre avoir testé la fluidité sur téléphone.
