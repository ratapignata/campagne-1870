# Comparaison de défense française V79

La politique française Normal reste celle de V75. Les mesures suivantes sont des tests de secteurs indépendants, avec adversaire prussien actif. Ce ne sont ni la partie personnelle du joueur ni des batailles complètes de 95 unités.

## Protocole

Sept simulations natives de secteurs de 21 unités sur vingt tours, dont deux premiers candidats V79 remplacés après mesure du feu. Deux graines, mêmes positions et état initial par comparaison, carte originale et arrivées synthétiques au T1. Adversaire prussien V75 Difficile actif et indépendant. Ces essais ne sont pas des batailles complètes à 95 unités ni des replays du joueur. Les temps relevés sur serveur partagé ne permettent pas une comparaison précise des performances Android.

Les 21 unités gardent leurs statistiques natives et la carte originale. Leurs positions sont changées explicitement par la fonction sector() du simulateur, et leurs arrivées sont avancées au T1 uniquement dans ce scénario de test. Chaque partie termine réellement ses quarante phases, sur vingt tours. Les deux camps utilisent l’observation filtrée par le brouillard ; chaque ordre est exécuté et validé par le moteur natif. Le contrôleur prussien actif est indépendant et fixe. Les réactions, pertes, munitions, déplacements et score restent natifs.

## Résultats finaux

### Graine 929344, style 1

| Indicateur | Normal V75 | V79 livrée |
|---|---:|---:|
| Tirs actifs d’infanterie FR | 157 | 136 |
| Pertes directes de ces tirs | 2 907 | 2 983 |
| Tirs actifs de canon FR | 13 | 28 |
| Pertes directes de ces tirs | 522 | 1 028 |
| Pertes prussiennes au combat | 4 774 | 5 692 |
| Prisonniers prussiens | 0 | 0 |
| Pertes françaises au combat | 5 892 | 7 000 |
| Prisonniers français | 0 | 0 |
| Effectif français restant | 5 908 | 4 800 |
| Batteries françaises survivantes | 0 | 2 |
| QG français survivants | 2 | 2 |
| Score France | 13.41 | 16.06 |
| Score Prusse | 81.65 | 81.86 |
| Marge française | -68.24 | -65.81 |

Premières captures prussiennes : Normal {"elsasshausen": 6, "froeschwiller": 11, "niederwald": 11} ; V79 {"elsasshausen": 6, "froeschwiller": 12, "niederwald": 16}. Une absence signifie « non capturé pendant ce test », pas une date hypothétique. L’identifiant historique elsasshausen correspond au véritable objectif Wœrth à deux étoiles.

Ordres français Normal : {"move": 102, "fire": 183, "assault": 0, "entrench": 16, "rally": 6, "rest": 11} ; V79 : {"move": 108, "fire": 166, "assault": 1, "entrench": 22, "rally": 3, "rest": 20}.

Comparaison V78 supplémentaire, même situation initiale : 161 salves, 24 tirs de canon, 5679 pertes prussiennes au combat, score France 15.71, 1 batterie(s) survivante(s).

Le premier candidat V79 de développement (4cc1e4d, conservé dans tests/reference_v79_initial) améliorait la protection des batteries, mais ne satisfaisait pas la demande de volume de feu d’infanterie : 127 salves. Il a été remplacé par le candidat livré, qui retire la préférence supplémentaire de récupération devant une occasion de tir encore productive. Les deux versions gardent intégralement la pénalité de munitions native.

### Graine 480148, style 1

| Indicateur | Normal V75 | V79 livrée |
|---|---:|---:|
| Tirs actifs d’infanterie FR | 150 | 137 |
| Pertes directes de ces tirs | 3 316 | 2 986 |
| Tirs actifs de canon FR | 14 | 28 |
| Pertes directes de ces tirs | 591 | 1 022 |
| Pertes prussiennes au combat | 5 572 | 5 663 |
| Prisonniers prussiens | 0 | 0 |
| Pertes françaises au combat | 6 895 | 7 019 |
| Prisonniers français | 0 | 0 |
| Effectif français restant | 4 905 | 4 781 |
| Batteries françaises survivantes | 1 | 2 |
| QG français survivants | 2 | 2 |
| Score France | 15.09 | 16.02 |
| Score Prusse | 82.52 | 81.90 |
| Marge française | -67.43 | -65.87 |

Premières captures prussiennes : Normal {"elsasshausen": 6, "froeschwiller": 10, "niederwald": 16} ; V79 {"elsasshausen": 6, "froeschwiller": 12, "niederwald": 16}. Une absence signifie « non capturé pendant ce test », pas une date hypothétique. L’identifiant historique elsasshausen correspond au véritable objectif Wœrth à deux étoiles.

Ordres français Normal : {"move": 109, "fire": 174, "assault": 0, "entrench": 30, "rally": 4, "rest": 15} ; V79 : {"move": 108, "fire": 167, "assault": 1, "entrench": 21, "rally": 3, "rest": 20}.

Le premier candidat V79 de développement (4cc1e4d, conservé dans tests/reference_v79_initial) améliorait la protection des batteries, mais ne satisfaisait pas la demande de volume de feu d’infanterie : 140 salves. Il a été remplacé par le candidat livré, qui retire la préférence supplémentaire de récupération devant une occasion de tir encore productive. Les deux versions gardent intégralement la pénalité de munitions native.

## Limites

Deux graines sur un seul secteur synthétique ne prouvent pas une difficulté supérieure face à tous les joueurs. Les captures, pertes et volumes dépendent aussi des décisions de l’adversaire actif, qui changent après les premières divergences. Plus de tirs ne garantit pas à lui seul un meilleur score ; chaque résultat est présenté ci-dessus. Les temps sont ceux d’un serveur partagé avec plusieurs travaux simultanés, pas des mesures de performance Android.

Le scénario complet a aussi exécuté une phase française au tour 8 depuis le checkpoint natif à 95 unités. Cette phase partielle ne constitue pas une nouvelle simulation chronologique complète de vingt tours. Aucun rejeu exact de la partie personnelle T20 n’est revendiqué. Aucun bonus militaire, PA, renseignement ou munition offert à l’IA.

## Conclusion mesurée

Les deux secteurs montrent un score français et des pertes prussiennes supérieurs au Normal, deux batteries et deux QG survivants dans chaque cas. L’artillerie tire 28 fois dans chacun des deux essais, contre 13 et 14 en Normal. Une contre-attaque française est exécutée dans chaque essai, contre aucune dans les références. Frœschwiller tombe un à deux tours plus tard ; Wœrth tombe au même tour.

**La demande d’augmenter le volume global des salves d’infanterie n’est pas validée : 136 et 137, contre 157 et 150 en Normal.** Les tirs d’infanterie infligent un peu plus de pertes dans le premier cas et moins dans le second. Le premier candidat n’est pas présenté comme un progrès systématique du feu, et le candidat livré reste une version d’essai. Aucun coefficient militaire n’a été augmenté pour forcer un résultat.
