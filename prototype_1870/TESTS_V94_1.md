# Tests exécutés — V94.1

Godot officiel 4.5.1, sous Linux. Aucun test physique Android et aucun émulateur Android.

## Résultats

| Exécution | Résultat |
| --- | --- |
| Nouveau test d’affichage, headless | 15/15 |
| Même test avec véritable rendu OpenGL Compatibility, Xvfb et llvmpipe | 27/27 |
| V94 prévision de portée attelée | 16/16 |
| V93 légalité des tirs / éclaircissement des cibles | 13/13 |
| Contrat Graphisme 12 / commandes | 2433/2433 |
| BD 2 : reprise directe d’une sauvegarde | 9/9 |

Le nouveau test vérifie les deux modes aux zooms 0,6, 1 et 1,8. Un sous-type du vrai rendu compte les appels de dessin : jaune présent attelé, aucun jaune en batterie. Il contrôle également les points blancs, la cible ennemie éclaircie, l’absence d’éclaircissement d’un ami ou d’un ennemi masqué par un bois, l’absence de mutation de l’état pendant le rendu, la mise en batterie à 1 PA, le tir au second toucher à 3 PA et le retour de la prévision après attelage.

**Contrôle négatif sur l’ancienne V94** : le même test OpenGL échoue volontairement sur les 6 assertions de suppression du jaune en batterie (21/27). Cela reproduit l’ancien affichage et démontre que le test détecte la différence. Il ne s’agit pas d’un échec de la V94.1.

Captures du véritable rendu, scénario synthétique plat à trois unités : `captures/v94_1/v941_deployed_1.0.png` et `v941_limbered_1.0.png`. La carte aplatie et la suppression du brouillard servent uniquement au test ; le scénario livré reste identique à V94. Captures examinées visuellement.

## APK

- Export Android release réussi, code 44, version 0.8.94.1, même identifiant et même certificat prototype que V94.
- Signature, alignement, CRC ZIP et absence du mode débogable vérifiés.
- 95 scripts compilés IA/moteur identiques au binaire V94 déjà testé.
- Parmi les fichiers des répertoires moteur, packs, introduction et ressources : seuls `presentation/map_view.gdc`, `presentation/main.gdc` et `packs/1870/fr.json` diffèrent ; 312 autres fichiers identiques.
- Les sources d’entrée du build sont figées dans `tests/results/v94_1/frozen_game_sources.json` et comparées à la copie de compilation.

## Limites

Aucune nouvelle bataille complète de 20 tours n’a été exécutée pour ce changement purement visuel. Le test complet antérieur de V94 n’est pas présenté comme un nouveau test V94.1. La parité du moteur compilé est vérifiée.

Le rendu a été testé sur ordinateur, pas sur téléphone. L’avertissement de V-Sync du pilote virtuel n’empêche pas les vérifications graphiques. Les coûts, performances de l’IA et règles ne sont pas modifiés.

Les journaux, les résultats des quatre suites complémentaires, les données de l’APK et les empreintes des sources de compilation sont inclus dans `tests/results/v94_1/`.
