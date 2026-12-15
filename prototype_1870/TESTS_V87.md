# Tests V87 réellement exécutés

Godot **4.5.1 stable officiel**. Avant modification : référence V86 **59 suites / 8 555 contrôles**, toutes classées réussies dans cette exécution de référence.

V87 : **60 suites / 8 581 contrôles fonctionnels réussis**, zéro échec d’assertion final. **59 suites passent aussi la classification stricte des sorties.** L’UI réussit ses 30 contrôles mais signale parfois deux ressources Ogg encore utilisées à la fermeture ; l’avertissement hérité est conservé dans les résultats, sans déclarer la production audio corrigée. Les répétitions ne gonflent pas le total principal.

## Nouveaux cas ciblés

26 contrôles V87 : préparation réelle d’un bois avant contact lointain, coût natif 2 PA et observation immuable ; conservation du poste sain et libération d’un régiment affaibli ; comparaison V86/V87 où une batterie productive à 150 servants se met en attelage en V86 et tire réellement en V87 ; conservation de sa position avec le seul PA restant et nouvelle salve à l’activation suivante ; maintien de l’évacuation d’une batterie à 100 servants ou menacée d’un vrai assaut de route ; absence de gel sous double coupure ; prévisions restaurant positions, PA et occupation ; sauvegarde/reprise exacte ; charge contre artillerie à 2 PA, approche payée et continuation ; cible cachée non inventée ; protections 15/25 % inchangées.

Les anciennes suites conservent leurs assertions de coûts, ripostes, variant B, formations, Raoult, renfort adjacent, isolement/reddition, brouillard, sauvegardes/export Android, Normal/Prusse, Graphisme 12, bandeaux et reprise directe sans intro. Aucune attente d’ancien test n’a été modifiée pour satisfaire V87.

## Incidents de mise au point

Les tests de relève V78/V84 ont détecté que la préparation nouvelle pouvait prendre la place d’une relève ou d’un soutien nécessaire. Les relèves et soutiens critiques ont retrouvé leur priorité ; une petite garnison éligible à relève n’est plus figée dans son retranchement. Les tests existants passent ensuite sans retrait d’assertion. Les premiers scénarios dépendants d’un trajet ont été arrêtés après le comportement inattendu ; ils ne sont pas comptés comme réussis.

Les premières simulations partielles ont aussi révélé des décisions trop lentes avec une boucle de recherche répétée. Cette boucle a été remplacée par un filtre des seuls candidats de déplacement facultatif, réutilisant l’analyse déjà nécessaire. Les deux essais partiels ont été arrêtés et ne sont pas déclarés comme des batailles complètes ; les essais finaux sont relancés sur le code corrigé.

Deux premières tentatives du nouveau test avaient une mauvaise référence de constante héritée ; les erreurs de chargement ont été corrigées. Une commande de contrôle initiale sans répertoire XDG accessible a également échoué avant le lancement ; sa reprise avec les répertoires de test autorisés passe. Ces essais de mise au point ne sont pas présentés comme une validation du jeu.

## Bataille et rejeu de référence

Deux nouvelles batailles V87 : chacune **95 unités originales, 20 tours, 40 phases**, 4 785 et 4 913 contrôles natifs, zéro échec. Une nouvelle bataille témoin V86 de 40 phases est également exécutée sur la deuxième graine. IA prussienne active, informations filtrées, état/légalité vérifiés après chaque ordre, sauvegarde/reprise complète aux tours 1/10/20. Première comparaison à la V86 complète archivée, deuxième comparaison à la V86 témoin nouvellement exécutée, même protection à 25 %. Une seule référence archivée est donc comptée.

Les ordres V86 enregistrés sont aussi rejoués pour mesurer ses positions retranchées ; état final et score identiques à la référence. Aucun nouvel ordre d’IA n’y est calculé. Les compteurs de contrôles de ce rejeu restent séparés du total principal. Son pilote reproductible est fourni dans `tests/v43/replay_v87_reference.gd`.

## Sources vierges et intégrité

Une archive intermédiaire de toutes les sources a été extraite sans caches puis importée : **10 suites / 1 346 contrôles fonctionnels réussis**, 10 suites strictes, UI 30/30 sans avertissement dans cette exécution ; l’avertissement audio reste connu dans la régression principale. Les 178 fichiers figés de fonctionnement/ressources sont identiques à cette copie froide. Les documents et preuves ajoutés ensuite ne changent pas le code testé.

**289 fichiers existants protégés identiques à V86**, dont le moteur complet, les coûts, profils, anciennes IA, scénario, carte, ressources, plateformes et scènes. Le Normal et les protections 15/25 % sont inchangés. Les nouveautés sont sélectionnées seulement pour la France Difficile.

## APK et limites

APK release **0.8.87 / code 34**, même paquet/certificat que V86. Signature, version, absence de drapeau debug, CRC et alignement vérifiés. **67 scripts compilés moteur/IA identiques au runtime de la bataille**, 63 scripts existants et 42 ressources importées identiques à l’APK V86 ; scénario JSON exact.

Scène principale Linux release lancée pendant 90 images, sortie 0, aucune erreur de script ; l’avertissement hérité de deux ressources Ogg est aussi apparu dans cette fermeture forcée. Il reste reproductible dans le test UI, même si l’exécution froide finale est propre. Aucun essai physique Android, émulateur, validation tactile matérielle ni benchmark smartphone réalisé. SDK/JDK et modèles d’export sont des outils externes au ZIP.
