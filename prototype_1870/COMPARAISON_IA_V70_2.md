# Comparaison V70.1 / V70.2 — France Difficile

## Bilan de cette version d’essai

Wœrth tombe au T6 au lieu du T3 dans les deux secteurs testés. L’infanterie tire davantage : 91 contre 82, puis 56 contre 46. Le cas ciblé de crise montre un vrai tir de canon supplémentaire à la place d’une récupération, avec le facteur de munitions 0,65 conservé.

**L’objectif d’une hausse globale des tirs d’artillerie n’est pas atteint dans ces comparaisons** : 13 contre 17 tirs sur douze tours, 12 contre 12 sur huit tours. Les pertes prussiennes diminuent aussi dans ces secteurs. Dans le premier, Frœschwiller tombe au T11 avec la candidate, alors qu’il reste français au T12 du témoin. Cette version ne doit donc pas être présentée comme une défense globalement plus forte déjà validée. C’est un essai séparé ; V70.1 et main restent préservés. Une nouvelle bataille complète du scénario réel et des essais humains restent nécessaires pour juger l’équilibre général.

Deux contrôleurs français Difficile, mêmes états initiaux par paire, mêmes règles, adversaire prussien V43.17 Difficile actif et figé, observations autorisées seulement. Les décisions adverses peuvent diverger après celles de la France. Aucune reproduction exacte de la partie humaine finale.

Deux scénarios de secteur de **21 unités** : carte d’origine, unités et caractéristiques d’origine, positions et arrivées adaptées explicitement par le générateur. Comparaisons sur 12 tours (graine 215238/style 1) et 8 tours (669381/style 0). Également une fenêtre chronologique **T2 (les deux phases) du vrai scénario de 95 unités**, depuis l’état IA vérifié fourni avec V70.1, sans changement des positions, caractéristiques ou arrivées déclarées. Ni les secteurs ni la fenêtre T2 (les deux phases) ne sont une nouvelle bataille complète de 95 unités sur vingt tours.

| Essai | Version | Tirs de fusil français | Tirs de canon français | Pertes directes des canons | Première prise de Wœrth par la Prusse | Batteries françaises vivantes à la fin |
| --- | --- | ---: | ---: | ---: | --- | ---: |
| sector_215238 | V70.1 | 82 | 17 | 716 | T3 | 2 |
| sector_215238 | V70.2 | 91 | 13 | 450 | T6 | 2 |
| sector_669381 | V70.1 | 46 | 12 | 495 | T3 | 2 |
| sector_669381 | V70.2 | 56 | 12 | 365 | T6 | 2 |
| actual95_T2 | V70.1 | 2 | 1 | 90 | Non observée | 5 |
| actual95_T2 | V70.2 | 2 | 1 | 90 | Non observée | 5 |

| Essai | Version | Pertes militaires françaises | Prisonniers français | Pertes militaires prussiennes | Prisonniers prussiens | Assauts français |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| sector_215238 | v701 | 4124 | 0 | 4261 | 0 | 0 |
| sector_215238 | v702 | 3819 | 0 | 3550 | 0 | 0 |
| sector_669381 | v701 | 3098 | 0 | 3057 | 0 | 0 |
| sector_669381 | v702 | 2701 | 0 | 2516 | 0 | 0 |
| actual95_T2 | v701 | 519 | 0 | 171 | 0 | 0 |
| actual95_T2 | v702 | 709 | 0 | 265 | 0 | 0 |

Les tirs sont des salves/actions actives, hors ripostes. Les pertes directes excluent prisonniers, ripostes et mêlées. Une première prise ne décrit pas toutes les reprises : les historiques complets sont fournis. En fin de tour prussien, les renforts français du tour suivant peuvent déjà être présents dans le bilan : dans la fenêtre réelle T2, deux batteries sont disponibles pendant la phase française et cinq figurent dans l’état final après l’arrivée normale de T3. Aucun renfort gratuit ou tir de ces nouveaux arrivants n’est compté. Les objectifs restants, les pertes et les ordres sont disponibles dans tests/results/v70_2/comparison.json et les six traces de simulation.

## Lecture et limites

L’évaluation porte sur les tirs, la conservation des forces et la tenue des objectifs. Les résultats ci-dessus, y compris les éventuelles baisses de tirs, doivent être lus avec la survie des batteries et la tenue des objectifs. Le témoin V70.1 a également reproduit exactement les positions, effectifs, pertes, munitions, états et score des 95 unités de son ancienne fenêtre publiée T2–T4 ; ce contrôle de référence ne constitue pas une fenêtre T2–T4 de la candidate finale. Aucun gain universel en pourcentage, aucune date de capture garantie, aucun taux de victoire général n’est validé.

Le premier prototype sans priorité de mise en place de l’écran protégeait Wœrth plus longtemps dans le secteur 215238 (première prise T7 contre T3), mais produisait 14 tirs de canon contre 17. La priorité d’écran seule ne corrigeait pas suffisamment le risque. La trace a révélé un vrai mouvement prussien de deux pas sur route suivi d’un assaut légal sur Raoult au T6 : une infanterie proche ne bloquait pas cet itinéraire. Le modèle final ajoute cette prévision native de menace et un vrai ordre prioritaire de dégagement si une destination légale et soutenue existe, sans changer les règles de combat. Une simple détection du danger ne suffisait pas : l’arbitrage général pouvait encore choisir un tir consommant le budget d’évacuation. La variante avec dégagement réel retenait encore trop souvent une position avancée de hauteur 1 pour Raoult, au lieu d’un emplacement arrière de hauteur 2 ayant lui aussi trois cibles légales. L’essai favorisant les hauteurs dès le premier placement a augmenté les tirs de canon dans le secteur 669381 (13 contre 12), mais Frœschwiller est tombé au T10 dans le secteur 215238 alors qu’il restait français au T12 du témoin. Il n’a pas été retenu comme déploiement initial. La préférence de hauteur finale est limitée aux positions de repli de canons déjà menacés, avec la même vérification native des lignes de tir, des liaisons et des coûts. Les prototypes et exécutions candidates interrompues après ces modifications ne sont pas mélangés aux résultats finaux ni comptés comme simulations réussies. Les témoins V70.1 ont été poursuivis et terminés séparément.

## Reproduction

Godot 4.5.1 ; isoler les répertoires utilisateur XDG. Exécuter `tests/v43/simulate_v702.gd` avec les arguments : politique (`v701` ou `v702`), scénario (`sector` ou `full_t2`), chemin JSON de sortie, dernier tour, graine, style. Exemple : `v702 sector /tmp/v702_sector.json 12 215238 1`. Pour `full_t2`, le départ et sa graine/style proviennent de la fixture publique ; utiliser le dernier tour 2. Les états de test sont générés par IA, aucun export personnel brut n’est publié.
