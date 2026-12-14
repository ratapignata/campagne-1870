# V85 — Défense française et continuité du feu

Base complète V84 : `12510d0cd8d42fde2b39981b51af0f0d7021d631`. Branche indépendante `v85-france-defence`. Godot 4.5.1 officiel, version 0.8.85, code Android 32. Graphisme 12 et introduction BD 2 conservés.

## Wœrth : occupation et relève achevée

Une unité d’infanterie disponible à proximité (jusqu’à quatre hexagones) peut occuper la ville encore française lorsqu’un trajet légal et des liaisons viables existent, même si son effectif est inférieur à l’ancien seuil de 1 000 hommes. Les autres objectifs occupés, gardes du ravitaillement, postes de protection et escortes indispensables ne sont pas retirés pour cela.

L’ordre final de mouvement quittant Wœrth est contrôlé, y compris lorsqu’il vient du planificateur de secours. Une garnison encore viable ne part pas sans remplaçant réellement capable d’entrer. La prévision de remplacement utilise les mêmes critères que l’occupation effective. La case vacante est traitée avant les tirs et déplacements facultatifs, pour conserver le budget du remplaçant. L’occupation est recalculée après chaque action et après chargement, sans nouveau champ obligatoire de sauvegarde.

Une déroute, un encerclement signalé, une double coupure, une fermeture critique du corridor ou un feu prévu létal peuvent encore imposer un retrait. Aucun déplacement gratuit, échange automatique d’unités ni invulnérabilité. Une retraite provoquée par le moteur reste prioritaire sur la préférence d’occupation.

## Batteries et occasions de tir

Une position de canon encore viable tire avant les déplacements facultatifs de réserve ou de mise en place. Les possibilités d’assaut réellement payables restent une cause de départ ; les prévisions ne supposent aucun PA ennemi caché. Face au seul feu observé, le planificateur utilise le seuil de pertes importantes déjà défini par le jeu (40 % de l’effectif courant), plutôt que son ancien seuil prudent de 25 %. Cela change une décision de repli de l’IA, sans modifier les dégâts réels.

Les canons coupés conservent leur priorité de reconnexion et les batteries endommagées leur recherche d’abri. Une étape de repli en terrain découvert reste possible pour atteindre un couvert lointain, si le trajet est réellement sûr. Les nouvelles positions avancées conservent le contrôle d’écran d’infanterie V84.

Les tirs légaux d’infanterie sont utilisés avant les déplacements facultatifs de canons silencieux et de réserves. Une courte ouverture de ligne de tir conserve son budget de salve et la continuation existante. Les protections de batterie, occupations nécessaires, retraites urgentes et contre-attaques favorables gardent leur place. Le Chassepot peut toujours engager à quatre hexagones selon sa puissance existante.

Déployer puis tirer reste payable : un canon français intact peut dépenser 1 PA de déploiement et 3 PA de tir. Après déplacement ou perte de commandement, le tir peut devoir attendre une autre activation. Aucun PA, munition, portée ni second tir gratuit.

## Corridors et défense en profondeur

Une pince observée peut déclencher une alerte alors que deux sorties projetées restent disponibles, avant la perte effective des liaisons. La menace exige plusieurs adversaires, une pénétration de flanc/arrière et une pression comparée à la puissance des défenseurs locaux. Un adversaire frontal ou quelques faibles cavaliers ne provoquent pas systématiquement le départ.

La préférence existante de tenue d’une garnison majeure saine, retranchée et réellement reliée est conservée : une projection pessimiste, notamment à cause de sorties occupées par des amis, ne suffit pas à la faire fuir. Des pertes importantes, une rupture réelle des liaisons ou une menace critique peuvent la libérer. Les replis et les contre-attaques utilisent uniquement les mécanismes natifs.

## Éléments inchangés

Normal intégralement conservé avec sa politique V75 et **10 %** de réduction des pertes de tir reçues par la France IA. Difficile conserve **20 %**. Ces protections s’appliquent dans le scénario existant lorsque le joueur est prussien ; elles n’ajoutent pas de protection à la France humaine ni à la Prusse.

Moteur natif entièrement identique à V84 : combat, variante B, ripostes, charge 2 PA, commandement/ravitaillement, isolement/reddition, munitions, coûts, formations, déplacements et brouillard. Carte 30 × 20, 20 tours, score 60/20/20 et objectifs Frœschwiller 3 / Wœrth 2 / Niederwald 1. Source française [5,0] vers Reichshoffen, effectifs et renforts conservés ; 95 unités déclarées et 95 000 Prussiens. Chassepot 4, Dreyse 2, canons français/Krupp 6/8 et coût 3/2 PA. Politiques prussiennes, Graphisme 12, BD 2, illustrations et commandes conservés. Aucun bouton TIRER ajouté.

Même paquet et certificat Android que V84, code 31 → 32 : installer comme mise à jour. Format et empreinte de sauvegarde inchangés ; les anciennes pertes ne sont pas recalculées. Les décisions nouvelles s’appliquent aux activations futures. Une nouvelle partie est préférable pour évaluer l’ensemble de V85.

Les tests et leurs limites figurent dans TESTS_V85.md et COMPARAISON_IA_V85.md. Aucun essai physique sur téléphone ou émulateur revendiqué. L’avertissement audio hérité lors d’une fermeture forcée reste documenté.
