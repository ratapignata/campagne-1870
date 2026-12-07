# Tests V81 réellement exécutés

Godot 4.5.1 stable officiel. Campagne finale : **54 suites, 8,383 assertions réussies**, aucune suite échouée, aucune erreur de script dans les journaux finaux. Résultats détaillés : `tests/results/v81/regression.json`.

## Test de résistance : 924 assertions

`tests/v43/test_v81_resistance.gd` compare le moteur V81 au même calcul avec facteur 1,00, à positions, effectifs, terrain et graine identiques.

- 840 calculs reproductibles de tirs ennemis : infanterie et Krupp contre infanterie, canon, QG et cavalerie français ; plaine, forêt, village ; retranchement pour les types autorisés ; 20 graines par cas.
- Cumul sur ces cas : **44 355 pertes calculées avant / 42 129 après**, soit un facteur 0,949814, environ **5,02 % de moins** après arrondis. Ce cumul représente des calculs indépendants, pas une bataille ou des pertes réellement cumulées d’une unité.
- Dégâts offensifs français sans augmentation ; tirs réels et ripostes avec coûts, budgets et simultanéité conservés.
- Échanges complets inchangés en Normal et lorsque le joueur est français ; activation uniquement en Difficile contre l’IA française du scénario V43.
- Corps à corps sans salve défensive : état, charge/assaut, coûts, pertes, retraite et résultat identiques. Salve défensive : réduction sans consommation aléatoire supplémentaire, règles et budgets inchangés.
- Dernier soldat non invulnérable ; autres scénarios inchangés.
- Prévisions sur unités exactement connues identiques au calcul natif ; le renommage interne du contrôleur Normal ne déclenche pas la réduction.
- Observation sans mutation du scénario ni de l’état ; sauvegarde, export JSON et relecture avec état exact ; original intact ; protection reconstruite après chargement sans nouveau champ persistant.
- Réglage annoncé dans la description de difficulté.

## Autres régressions : 7 459 assertions

Les 53 suites de la V80 passent : QG Raoult et renforts adjacents, variante B, cavalerie, isolement/reddition, liens, export Android, portée et coûts des armes, comportement Normal V75, artillerie, garnisons et relèves, sauvegardes, brouillard, interfaces Graphisme 12 et chargement direct sans introduction.

## Compilation et intégrité

APK release Godot 4.5.1, version 0.8.81/code 27, compilé et signé. Signature vérifiée et identique aux versions précédentes Graphisme 12 ; paquet Android inchangé. ZIP APK et alignement vérifiés. Présence du nouveau calcul dans le script compilé, de la description actualisée, des données exactes du scénario, de Graphisme 12 et BD 2 contrôlée.

264 fichiers de fonctionnement de la V80 sont identiques. Seuls cinq fichiers existants changent : moteur de tir, texte français, version du projet, export Android et libellés de version. Tous les modules d’IA et profils, ressources graphiques, introduction et scénario sont identiques.

## Essais préliminaires et limites

Un premier lancement de test contenait une erreur de portée de variable, corrigée. Un essai suivant appelait directement un calcul de tir pour une cavalerie incapable de tirer : le test a été corrigé pour respecter cette règle et ne plus retrancher la cavalerie ; aucun changement du moteur n’a été fait pour contourner ces erreurs. Seuls les résultats finaux sans erreurs sont comptés ci-dessus. Le premier export cherchait les modèles Android dans un répertoire de données vide ; la compilation finale utilise les modèles installés dans le répertoire correct.

Non exécutés : nouvelle bataille chronologique complète de 95 unités et 20 tours, comparaison complète V80/V81 à actions identiques, test tactile sur téléphone, installation physique et émulateur. L’absence d’appareil ADB après export ne constitue pas un test Android. Aucune publication distante effectuée.
