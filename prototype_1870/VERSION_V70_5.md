# V70.5 — Normal français = dernière IA V70.4

1er décembre 2026. Branche distincte `v70-5-normal-v704`, base V70.4 `8b2d8a9`. Les anciennes versions restent préservées.

Le **Normal français reprend désormais exactement la stratégie française Difficile de V70.4**, avec les six scripts tactiques et leurs paramètres figés sur cette version. Les prochaines modifications du Difficile ne modifieront pas automatiquement cette référence Normal.

Les points demandés sont inclus :

- **Point 1** — Préserver les PA d’un tir utile face à un déplacement facultatif, en conservant les replis urgents, les retranchements et les contre-attaques favorables.
- **Point 3** — Choisir les positions et replis des batteries selon leurs lignes de tir réellement utilisables, les cibles, la sécurité, les liaisons et le coût complet de remise en batterie.

Le Normal inclut aussi le ciblage amélioré et les courts décalages d’infanterie de V70.4, la garnison de Wœrth, Graphisme 12 et BD 2. Le Difficile français reste V70.4 inchangé : **les deux modes français utilisent donc actuellement la même stratégie**. Cette livraison n’ajoute pas de nouveau niveau Difficile plus fort. Les deux IA prussiennes sont inchangées.

Aucun changement des règles, armes, PA, ripostes, effectifs, arrivées, commandement, ravitaillement, isolement, reddition, vingt tours, carte, objectifs ou score 60/20/20. Les ressources graphiques, commandes et illustrations restent identiques.

## Installation et sauvegardes

APK `0.8.70.5`, code Android **20**, même application `org.woerth1870.prototype.graphics2dexp` et même certificat que V70.4. Installer par-dessus sans désinstaller.

Pour utiliser cette référence : nouvelle partie **Prussiens / Normal**. Une sauvegarde conserve son mode ; aucune partie Difficile n’est convertie en Normal. Une ancienne partie Normal en cours utilise la nouvelle stratégie pour les prochaines décisions, sans réécrire ses positions, pertes, événements ou paramètres. Aucun nouveau format de sauvegarde.

L’identité du Normal avec V70.4 est vérifiée sous Godot 4.5.1. Aucune nouvelle simulation de bataille comparative ; les gains et limites de l’évaluation V70.4 restent ceux documentés dans COMPARAISON_IA_V70_4.md. Aucun essai physique ou émulateur Android.
