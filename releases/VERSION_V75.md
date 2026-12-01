# V75 — défense française Difficile, Graphisme 12 et BD 2

1er décembre 2026. Base V70.5 `a626ecb`, branche indépendante `v75-french-defence`. Code du jeu : `e250a79`. Les anciennes versions sont conservées. Version Android `0.8.75`, code 21.

## Changements

- **QG** : recherche prioritaire d'un déplacement réellement accessible hors des zones d'approche/assaut ennemies observées, à au moins trois hexagones des ennemis connus et près d'infanterie amie. Préférence pour un repli vers l’arrière, couvert, conservant le ravitaillement et la proximité du groupe. L’exposition initiale du trajet est minimisée et une route ne revient pas dans une zone d’assaut après avoir atteint un abri ; les prévisions respectent les cases de transit amies et la libération de l’ancienne case du QG. Chaque découverte provoque une nouvelle décision native. Aucun déplacement ni tir gratuit. Si aucune telle sortie n'existe, le contrôleur ordinaire reste chargé des actions légales restantes.
- **Encerclement** : dès la perte d'une liaison, une menace visible sur les arrières et plusieurs ennemis proches déclenchent une évaluation du corridor après une courte avance ennemie possible. Une unité peut rejoindre une formation reliée avant la double coupure, en privilégiant un déplacement court conservant les PA d'un tir. Le réseau est réévalué après chaque mouvement ; il ne change pas les vraies ZOC ou liaisons. Les positions encore commandées et ravitaillées gardent leur logique de tenue existante.
- **Retranchements** : préparation prioritaire des positions couvertes utiles, à proximité de la mission et de l'approche ennemie. Une garnison nouvellement installée peut privilégier sa protection. Les autres unités gardent assez de PA pour tirer lorsqu'une cible est déjà disponible ; les écrans n'abandonnent pas leur mission pour creuser ailleurs.
- **Infanterie** : priorité aux salves utiles depuis les positions préparées, couvertes, les garnisons et les écrans, avant un repositionnement facultatif. Les formations exposées loin de leur mission restent libres de rejoindre un meilleur emplacement. Les replis urgents, formations nécessaires et contre-attaques de dégagement gardent leur rôle.
- **Artillerie** : un écran libère une ligne de canon avant de consommer ses propres PA. Une batterie à munitions dégradées privilégie plus souvent son tir légal pour défendre les abords d'un objectif ou soutenir une ligne proche, au lieu d'effectuer systématiquement une récupération terminant son activation. La pénalité de munitions reste réellement appliquée. Le repositionnement des batteries sans cible et les replis urgents existants sont conservés.

Ce sont des priorités de décision, sans quota de tirs garanti. Une batterie menacée, masquée ou sans cible ne reçoit pas de droit de tir supplémentaire.

## Modes et règles préservés

Le **Normal français reste la référence V70.4 figée**, telle que livrée dans V70.5. Les deux IA prussiennes sont inchangées. Graphisme 12 et les six vignettes de BD 2 sont conservés.

Moteur, scénario, caractéristiques, effectifs, renforts, carte, objectifs, sauvegardes et animations de combat sont inchangés. Chassepot : quatre hexagones en tir actif, trois en riposte ; Dreyse : deux. Canon français : portée 6/trois PA ; Krupp : portée 8/deux PA. Charge : deux PA ; variante B 0,90 ; ripostes, commandement, ravitaillement, isolement et reddition conservés. Vingt tours ; objectifs Frœschwiller 3, Wœrth 2, Niederwald 1 ; score 60/20/20. Aucun bouton TIRER ou bonus de dégâts/PA/renseignements ajouté.

## Installation

Même paquet `org.woerth1870.prototype.graphics2dexp`, même certificat de développement et même dossier de données que V70.5. Installer l'APK **par-dessus, sans désinstaller**. Pour essayer les changements : joueur **Prussiens**, adversaire **Difficile**.

Une sauvegarde conserve sa difficulté et toutes ses données. Une partie en cours en Difficile bénéficie des décisions futures V75 sans réécriture de ses événements passés. Une partie déjà terminée reste terminée. Aucun nouveau format ni migration.

Les simulations de secteur donnent plus de tirs, mais des pertes prussiennes totales légèrement moindres et plusieurs captures plus précoces. **V75 reste une version d’essai : la supériorité globale sur le Normal n’est pas validée.**

Les résultats et limites réellement mesurés figurent dans TESTS_V75.md et COMPARAISON_IA_V75.md. La supériorité générale contre un joueur n'est pas démontrée par les seuls tests techniques. Aucun essai physique ou émulateur Android. Aucune publication distante effectuée.
