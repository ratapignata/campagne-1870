# V93 — rapport de livraison et comparaison

## Sources et changement

Version 0.8.93 / code 42, Godot 4.5.1 stable officiel. Branche v93-global-defence. La V93 étend directement V91 → V85 avec les acquis V88 sélectionnés, puis ajoute un contrôle global de l’encerclement. La V92 reste conservée ; la branche principale n’est pas remplacée. Voir VERSION_V93.md pour les quatre changements et FICHIERS_MODIFIES_V93.md pour les fichiers.

La riposte du Chassepot passe de 3 à 4 hexagones, dans les deux difficultés. Les autres portées, coûts, effets et nombre de ripostes sont conservés. Normal conserve sa politique V75 et 15 % de protection française contre les tirs ; Difficile conserve 25 %. Graphisme 12, BD 2, carte, objectifs, effectifs, renforts, QG Raoult, combat, charges à 2 PA, 20 tours, score 60/20/20 et format de sauvegarde sont conservés. Le vérificateur de l’APK compare les données au scénario V92 : seules la portée de riposte et la nouvelle empreinte de migration diffèrent.

## Deux nouvelles batailles complètes comparables

Les deux calculs vont réellement du tour1 à la fin du tour20 :95unités,45550Français et95000Prussiens,40phases par bataille. Graine769233, style1, Prusse Difficile active, observations filtrées par le brouillard, ordres natifs payés et états validés. Le témoin utilise le contrôleur V91, c’est-à-dire la base V85 avec les acquis V88 retenus, sous les mêmes règles V93 (notamment riposte4 et protection25%). Ce n’est pas une ancienne statistique V85 à20% de protection, ni une reprise des ordres humains.

4922 contrôles sans échec pour le témoin et 5166 pour la V93. Les sauvegardes sont relues aux tours1/10/20. Les 92 scripts compilés de moteur/IA de la V93 correspondent à l’APK. Les sources de jeu ont été figées avant ces exécutions. Le témoin utilise V91 et ne fait jamais appel aux modules V93. Il embarque une ancienne copie inactive du contrôleur V93 ; les scripts actifs V85/V88 et le moteur sont comparés séparément. Son préréglage d’export Linux privé ne change pas les règles. Les éventuelles reprises validées sont enregistrées dans full_comparison.json.

| Mesure | Témoin V85 + acquis V88 | V93 |
|---|---:|---:|
| Pertes de combat françaises | 20475 | 17523 |
| Pertes de combat prussiennes | 18960 | 16038 |
| Français capturés | 133 | 0 |
| Prussiens capturés | 1053 | 0 |
| Salves françaises d’infanterie | 297 | 258 |
| Canonnades françaises | 44 | 52 |
| Batteries françaises survivantes | 4 | 6 |
| Ordres de retranchement français | 100 | 91 |
| Pic d’infanteries françaises en double coupure | 4 | 3 |
| Pic d’infanteries françaises encerclées | 1 | 3 |
| Score français | 19.547 | 18.21 |


**La V93 ne dépasse pas le témoin simultanément sur le score français et les pertes de combat prussiennes. Les résultats restent contrastés ; la version est livrée comme essai, sans certifier une défense globalement supérieure.**

L’identifiant technique `elsasshausen` correspond à Wœrth, où se trouve l’objectif à deux étoiles. Niederwald conserve une étoile et Frœschwiller trois.

Captures et contrôles pondérés :

```json
{
  "control": {
    "captures": [
      {
        "kind": "capture",
        "objective": "niederwald",
        "side": 1,
        "turn": 7
      },
      {
        "kind": "capture",
        "objective": "niederwald",
        "side": 0,
        "turn": 8
      },
      {
        "kind": "capture",
        "objective": "niederwald",
        "side": 1,
        "turn": 11
      },
      {
        "kind": "capture",
        "objective": "niederwald",
        "side": 0,
        "turn": 15
      },
      {
        "kind": "capture",
        "objective": "elsasshausen",
        "side": 1,
        "turn": 15
      },
      {
        "kind": "capture",
        "objective": "niederwald",
        "side": 1,
        "turn": 16
      },
      {
        "kind": "capture",
        "objective": "froeschwiller",
        "side": 1,
        "turn": 19
      }
    ],
    "control": {
      "froeschwiller": {
        "points": 3,
        "held_turns_FR_PR": [
          18,
          2
        ]
      },
      "elsasshausen": {
        "points": 2,
        "held_turns_FR_PR": [
          14,
          6
        ]
      },
      "niederwald": {
        "points": 1,
        "held_turns_FR_PR": [
          10,
          10
        ]
      }
    }
  },
  "v93": {
    "captures": [
      {
        "kind": "capture",
        "objective": "niederwald",
        "side": 1,
        "turn": 8
      },
      {
        "kind": "capture",
        "objective": "elsasshausen",
        "side": 1,
        "turn": 15
      },
      {
        "kind": "capture",
        "objective": "froeschwiller",
        "side": 1,
        "turn": 19
      }
    ],
    "control": {
      "froeschwiller": {
        "points": 3,
        "held_turns_FR_PR": [
          18,
          2
        ]
      },
      "elsasshausen": {
        "points": 2,
        "held_turns_FR_PR": [
          14,
          6
        ]
      },
      "niederwald": {
        "points": 1,
        "held_turns_FR_PR": [
          7,
          13
        ]
      }
    }
  }
}
```

Les pertes incluent les effets natifs des ripostes et des combats ; les captifs sont distingués. Le score60/20/20 est recomputé et rapproché de l’état final. Une hausse du nombre de tirs ne prouve pas seule leur efficacité. Les décisions françaises prennent en moyenne 4.26s en V93 contre 3.13s pour le témoin ; maxima 41.25s contre 16.50s. Les données détaillées figurent dans `French_choose_timing_ms`. Ces durées sont mesurées sur le cloud, pas sur Android, et les fronts divergent après les premières décisions. La hausse du temps de réflexion est une limite de cette version ; une optimisation ultérieure devra préserver les décisions et les règles. Les ordres de repli global effectivement déclenchés et les autres rôles figurent dans full_comparison.json. Aucun bonus supplémentaire n’a été ajouté.

## Secteur d’encerclement reproductible

Le second protocole est un secteur synthétique de21unités, joué chronologiquement du tour6 au tour13 contre une pince prussienne explicite et active. Il compare V85, V88, combinaison V85/V88 et V93 avec le même état initial, les mêmes règles V93 et la même protection. C’est une comparaison de planification, pas une bataille complète ni une reconstitution de la capture du joueur.

```json
{
  "v85": {
    "complete": true,
    "phases": 16,
    "French_combat_losses": 1331,
    "French_prisoners": 0,
    "Prussian_combat_losses": 2804,
    "French_active_fire": 69,
    "French_cannon_fire": 6,
    "peak_double_cut_infantry": 3,
    "peak_enclosed_infantry": 0,
    "peak_dug_infantry": 3
  },
  "v88": {
    "complete": true,
    "phases": 16,
    "French_combat_losses": 1362,
    "French_prisoners": 0,
    "Prussian_combat_losses": 2046,
    "French_active_fire": 43,
    "French_cannon_fire": 4,
    "peak_double_cut_infantry": 3,
    "peak_enclosed_infantry": 0,
    "peak_dug_infantry": 5
  },
  "v85_v88": {
    "complete": true,
    "phases": 16,
    "French_combat_losses": 1379,
    "French_prisoners": 0,
    "Prussian_combat_losses": 2151,
    "French_active_fire": 44,
    "French_cannon_fire": 4,
    "peak_double_cut_infantry": 3,
    "peak_enclosed_infantry": 0,
    "peak_dug_infantry": 5
  },
  "v93": {
    "complete": true,
    "phases": 16,
    "French_combat_losses": 1358,
    "French_prisoners": 0,
    "Prussian_combat_losses": 2825,
    "French_active_fire": 79,
    "French_cannon_fire": 6,
    "peak_double_cut_infantry": 1,
    "peak_enclosed_infantry": 0,
    "peak_dug_infantry": 6
  }
}
```

Les trois contrôleurs de référence n’ont pas changé depuis leur exécution ; seule la V93 finale est retenue dans ce tableau. Les résultats des candidats intermédiaires sont exclus. Le cas ciblé de Morsbronn est une disposition représentative : il prouve un décrochage légal avant l’encerclement, sans prétendre reproduire la partie exacte. Des postes équivalents à l’ouest et au sud sont également testés.

## Limites tactiques confirmées en bataille complète

La supériorité demandée sur la base V85/V88 n’est pas validée par cette graine. Les deux parties se terminent par une victoire majeure prussienne. La V93 conserve davantage de Français et toutes ses batteries, mais perd les trois objectifs finaux. Elle ne reprend pas Niederwald après sa perte au tour 8, alors que le témoin le reprend aux tours 8 et 15. Les salves actives d’infanterie diminuent de 297 à 258 ; les canonnades augmentent de 44 à 52. Le nombre d’ordres de retranchement baisse de 100 à 91. Ces ordres comptés ne correspondent pas au nombre de régiments différents retranchés.

La double coupure de commandement/ravitaillement et l’encerclement sont deux indicateurs distincts du moteur. Le pic de doubles coupures d’infanterie passe de 4 à 3, mais celui des unités encerclées passe de 1 à 3. Les encerclements observés ne sont donc pas masqués par l’absence de prisonniers français. Le nouveau contrôle déclenche 55 ordres de repli anticipé dans cette bataille ; cela ne prouve pas que chaque repli était optimal. La baisse des sorties et des tirs et la perte des contre-attaques sur Niederwald demandent encore une étude causale, sans attribuer automatiquement chaque différence à un seul module.

Cas résiduels d’encerclement, relevés dans les états natifs :

```json
[
  {
    "id": "fr_17",
    "nom": "56e RI",
    "phases_encerclees": [
      {
        "tour": 17,
        "camp_terminant": 1
      }
    ],
    "effectif_final": 865,
    "prisonniers": 0,
    "moral_final": "shaken"
  },
  {
    "id": "fr_18",
    "nom": "3e zouaves",
    "phases_encerclees": [
      {
        "tour": 17,
        "camp_terminant": 1
      },
      {
        "tour": 18,
        "camp_terminant": 0
      }
    ],
    "effectif_final": 658,
    "prisonniers": 0,
    "moral_final": "shaken"
  },
  {
    "id": "fr_3",
    "nom": "96e RI",
    "phases_encerclees": [
      {
        "tour": 18,
        "camp_terminant": 1
      }
    ],
    "effectif_final": 1536,
    "prisonniers": 0,
    "moral_final": "stable"
  },
  {
    "id": "fr_8",
    "nom": "74e RI",
    "phases_encerclees": [
      {
        "tour": 17,
        "camp_terminant": 1
      }
    ],
    "effectif_final": 864,
    "prisonniers": 0,
    "moral_final": "stable"
  }
]
```

Ces cas confirment qu’il reste un travail sur les décrochages des lignes soutenues et la conservation d’une capacité de contre-attaque. Les causes précises de chaque poche ne sont pas déclarées résolues. Aucun nouveau coefficient d’agressivité n’a été modifié après ces résultats, et aucun calcul de bataille partiel n’est utilisé pour présenter la version finale comme supérieure.

Recommandation : conserver la version stable et essayer cette V93 séparément. La riposte à quatre hexagones, la visibilité des zones de tir, la relève payée de Wœrth et les cas ciblés de repli sont validés ; la supériorité globale de la défense reste à établir sur plusieurs graines et contre un joueur humain.

## Lisibilité des canons

Les zones de tir utilisent exactement les destinations légales existantes. Un contour doré avec halo sombre et un réticule remplace le simple éclaircissement. Deux situations contrôlées (plaine et bois/village), chacune capturée aux zooms0,6/1/1,8, sont fournies dans captures/v93_artillery. Le rendu a été exécuté sous Godot avec OpenGL logiciel. Ces captures sont des cas de test et ne représentent pas une modification de la carte historique. Les pions et le terrain restent visibles ; le second toucher confirme toujours le tir. Les cases bloquées par les bois disparaissent de la zone. Une batterie attelée conserve le déplacement et n’affiche pas une promesse de tir.

## Tests et limites

75 suites et 9005 assertions fonctionnelles réussies ; zéro assertion échouée. Nouveaux contrôles : prévention globale30/30, ripostes34/34, interface13/13 et relève coordonnée20/20 ; programme natif compilé43/43. Les 75 suites passent également le classement strict dans cette exécution. Un avertissement intermittent ObjectDB/ressources à la fermeture UI a été observé dans les essais intermédiaires ; aucun correctif de fuite n’est revendiqué.

Une extraction propre des sources suivie d’un import sans caches passe également6 suites / 2 539 contrôles ; les 148 entrées de jeu correspondent toujours à la version compilée. Ce total distinct n’est pas ajouté artificiellement aux assertions de non-régression.

Une candidate supplémentaire a perdu Wœrth au tour5 : le contrôle global refusait le trajet d’une réserve qui bloquait la case de repli du défenseur. Un rejeu natif338/338 a confirmé la cause. La correction prépare un pas borné de la réserve, puis vérifie et paie le repli et l’occupation ; chaque décision est recalculée après une sauvegarde. La nouvelle suite20/20 couvre ces trois déplacements et leur budget réel. Sur ce même état enregistré, les deux phases du tour5 sont ensuite réellement exécutées :124contrôles sans échec, nouvelle garnison fr_4 encore présente àWœrth après l’attaque prussienne,1724hommes. Ce rejeu causal de deux phases ne compte pas comme bataille complète. La candidate arrêtée ne compte pas non plus comme bataille complète validée.

Une première paire d’essais de bataille complète a été interrompue avant terme pour corriger le choix d’une seconde ligne couverte. Ces calculs partiels ne sont pas comptés comme batailles complètes. Les essais ciblés intermédiaires ayant échoué ne sont pas présentés comme une validation ; leurs problèmes ont conduit aux corrections de sélection des replis. Le contrat historique d’une garnison face à sept adversaires avec une seule issue a été adapté à la demande : elle peut désormais décrocher ; son arrêt natif sur découverte est vérifié sur le préfixe réellement payé, pas sur le trajet entier annoncé.

Une IA limitée au brouillard ne peut pas garantir l’absence de tout encerclement. Une découverte peut interrompre un mouvement ; la décision est alors recalculée avec les informations nouvelles. Les retraites restent soumises au terrain, aux occupants et aux PA. Une partie déjà encerclée n’est pas réparée rétroactivement par le chargement. Les sauvegardes V92 chargent sans réécriture de l’original, et la décision peut être reconstruite après relecture.

**Non effectués :** essai physique Android, émulateur, séries statistiques multigraines, nouvelle bataille complète en Normal et reproduction exacte de la partie humaine photographiée. APK compilé/signé et contrôlé (version, certificat, CRC, alignement, entrées et scripts) ; installation réelle restant à tester sur téléphone.
