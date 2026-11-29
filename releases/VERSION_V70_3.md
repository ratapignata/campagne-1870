# V70.3 — le Normal français reprend la V70, avant V70.1

29 novembre 2026. Branche séparée `v70-3-normal-v70`, base V70.2 `c8e78e5`.

Le **Normal français reprend désormais l’ancienne IA française Difficile de V70**, référence publiée `bab7655`, avant V70.1. Quatre scripts de stratégie et leurs paramètres sont figés depuis cette version ; seuls les chemins de préchargement sont adaptés. Une modification future des paramètres du Difficile ne modifie pas cette référence Normal.

Le Difficile français reste celui de V70.2. Les deux IA prussiennes, le moteur, les armes, les coûts de PA, les portées, les ripostes, les liaisons, l’isolement, la reddition, les effectifs, les renforts, les vingt tours, les objectifs et le score 60/20/20 restent identiques. Graphisme 12 et BD 2 conservés. Aucun retour aux anciennes sources du moteur ou de l’interface.

Cette livraison fixe la référence demandée pour le Normal. Elle n’ajoute aucune amélioration au Difficile et ne démontre pas une supériorité statistique de ce dernier. Les limites d’évaluation de V70.2, notamment celles des tirs d’artillerie et de la défense générale, demeurent documentées dans le rapport V70.2.

## Installation et sauvegardes

APK `0.8.70.3`, code Android **18**, même paquet `org.woerth1870.prototype.graphics2dexp` et certificat que V70.2. Installer par-dessus **sans désinstaller**.

Pour jouer contre l’ancienne défense V70 : nouvelle partie **Prussiens / Normal**. Une sauvegarde conserve son mode : une partie Difficile chargée reste Difficile. En Normal, les prochaines décisions françaises utilisent la référence V70 ; positions, pertes et autres états enregistrés sont conservés. Aucun nouveau format ni migration.

APK compilé et signé avec Godot 4.5.1 ; aucun essai physique ou émulateur Android. Voir TESTS_V70_3.md et MODES_V70_3.md.
