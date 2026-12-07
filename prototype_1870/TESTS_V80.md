# Tests V80 réellement exécutés

Godot 4.5.1 officiel. Branche v80-france-defense ; code de jeu 69c974e. Base V79 3ac6407.

## Réussis

- 53 suites de non-régression validées, 7459 contrôles, zéro échec final. La campagne couvre règles, formations, combats, sauvegardes, ripostes, renforts/QG, portée, interface, Graphisme 12 et BD 2. Les suites ciblées de décision ont été relancées après les ajustements de priorité ; la dernière assertion supplémentaire de restauration réelle du ravitaillement est incluse une seule fois dans ce total.
- V80 : 26 contrôles. Source réellement bloquée par un ennemi observé ; vrai assaut qui rouvre le réseau ; approche sur la route originale payant 0,5 PA puis assaut à 3 PA ; approche plus longue refusée quand elle ne tient pas dans le budget ; interdiction d’assaut en double coupure conservée. Les trois garnisons restent en place. La garde ne part pas vers une mission facultative éloignée. Frœschwiller reçoit un régiment et un retranchement payants. Le canon initial libère le village seulement après vérification d’une relève légale. Tir français à 3 PA, munitions réduites à facteur 0,65, observations inchangées, sauvegarde et reprise exactes, absence d’accès à un ennemi caché.
- Copie utilisée pour la construction, après import terminé : 4 suites et 2586 contrôles réussis (V80, parité Normal V75, contrat Graphisme 12, reprise directe sans BD).
- Sauvegarde personnelle V79 T20 : 1 188 contrôles réussis de checksum, scénario, sémantique, portées, effectifs, événements, prisonniers et score. Une copie est sauvegardée et rechargée avec état complet identique ; l’original reste intact. Les données personnelles demeurent hors du dépôt et de l’archive.
- Deux nouvelles simulations de secteur à 26 unités terminées sur vingt tours, adversaire prussien actif et indépendant, mêmes conditions initiales que les références. Tous les ordres sont natifs et les observations filtrées. Résultats complets et limites dans COMPARAISON_IA_V80.md.
- Quatre relectures natives complètes des ordres synthétiques des références et de la V80, avec état final exact et diagnostic des blocages de la source ; résultats contrastés conservés dans le rapport.
- Une activation française depuis le checkpoint chronologique T8 à 95 unités, comparée aux références V75 et V79 au même état initial. Ce n’est pas une nouvelle bataille complète.
- Intégrité : 262 fichiers de fonctionnement V79 restent identiques. Les quatre fichiers existants modifiés concernent les versions et le sélecteur France Difficile ; trois modules de décision sont ajoutés. Carte, source de ravitaillement, terrains, armes, coûts, effets de combat, effectifs/arrivées, règles de riposte/isolement, vingt tours, objectifs 3/2/1, score 60/20/20, Normal V75, politiques prussiennes, Graphisme 12 et BD 2 sont conservés.
- APK release compilé et signé, ZIP/alignement/certificat/version/paquet contrôlés. Présence des trois modules V80 compilés vérifiée. Version 0.8.80, code 26, même paquet et certificat que V79.

## Régressions détectées puis corrigées

- Une salve de couverture pouvait consommer les PA prévus pour l’interception logistique : la mission de dégagement conserve désormais son budget réservé.
- Le retranchement d’une garde pouvait empêcher une relève du centre ; les relèves et les échappées urgentes restent prioritaires.
- Une priorité logistique trop large faisait tirer sur une cible fortifiée de faible rendement ; elle est limitée aux menaces proches de la source.
- Le centre pouvait emprunter une unité à couvert déjà capable de tirer ; les réserves occupées par une telle position ou par la garde de source sont conservées.
- Une batterie en rupture de commandement pouvait tirer puis perdre son budget de reconnexion : le repli collectif légal est rétabli avant le tir facultatif.
- Le premier contrôle graphique sur la copie froide avait commencé pendant l’import et manquait une texture .ctex. Le contrôle a été relancé après la fin de l’import ; les quatre suites de la copie passent. Aucun asset graphique n’a été modifié pour ce problème.
- Des anciens tests supposaient trois seules missions ou un unique fantassin disponible alors que la V80 ajoute une garde de l’arrière et une garnison centrale. Les fixtures disposent désormais de ces postes ; les assertions de tirs, coûts, positions et maintien des trois objectifs sont conservées. Le test du point de décision exact V79 utilise explicitement son contrôleur gelé ; le repli couvert du contrôleur courant reste testé dans la suite V75.

## Limites et non exécuté

Aucun test sur téléphone physique ni émulateur Android. Aucune nouvelle bataille chronologique à 95 unités terminée sur vingt tours. Deux premières simulations avaient été interrompues après les premiers tours pour corriger les priorités ; elles ne valident pas le code livré. Les données T20 personnelles ne permettent pas de rejouer tous les mouvements humains intermédiaires. Les résultats de secteurs et de l’activation T8 ne garantissent pas une difficulté supérieure dans toute partie ni une hausse globale de tous les tirs.
