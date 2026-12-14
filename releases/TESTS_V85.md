# Tests V85 réellement exécutés

Godot **4.5.1 stable officiel**. Référence V84 : 57 suites / 8 491 contrôles réussis sur une copie froide vérifiée identique. Résultat final V85 : **58 suites / 8 525 contrôles réussis, zéro échec final**. Les répétitions et les simulations ne sont pas additionnées à ce total.

## Cas ciblés et non-régression

Le nouveau test V85 exécute 35 contrôles : occupation de Wœrth par une unité de 700 hommes, paiement et conservation des autres objectifs ; refus d’un départ sans remplaçant, immutabilité des prévisions et absence de cycle de relève ; deux mouvements de relève réels avec sauvegarde/rechargement entre eux ; canon derrière une rivière tirant sous une pression observée limitée alors qu’un assaut natif n’est pas payable ; déploiement 1 PA puis tir 3 PA ; deux salves réellement payées de Chassepot à quatre hexagones avant un déplacement facultatif ; retrait réel avant coupure et maintien d’une liaison ; priorité de tenue ne bloquant pas une menace d’encerclement signalée ; facteurs de protection inchangés.

La phase de maintien de la garnison isole les départs volontaires : la réaction adverse y est déjà dépensée. Elle ne prétend pas interdire une retraite forcée par les règles de combat. La fixture de 700 hommes utilise son vrai groupe de commandement. Les cas sont synthétiques ; aucune reconstitution exacte du tour 4 de la partie humaine n’est affirmée.

Les 57 suites existantes passent sans suppression de leurs assertions : coûts, réactions, charge 2 PA, variante B, formations, QG Raoult, renfort adjacent, isolement/reddition, brouillard, sauvegardes/export Android, Normal et Prusse, Graphisme 12, bandeaux et reprise directe sans intro. Le test V84 exécute 43 contrôles ici contre 44 dans la référence car une salve de couverture conditionnelle n’est pas prise ; aucune assertion n’a été supprimée. Sorties complètes dans `tests/results/v85/regression.json`.

## Échecs intermédiaires résolus

Les tests ont identifié puis fait corriger la perte de priorité d’une batterie coupée devant se reconnecter, la relève d’un objectif majeur, la continuation d’un mouvement ouvrant une ligne de tir et le blocage d’un trajet par étapes vers un abri distant. Un dernier cas a détecté le départ prématuré d’une garnison majeure saine et retranchée, dont les vraies liaisons fonctionnaient encore : sa préférence de tenue est restaurée. Toutes ces suites passent dans le jeu de sources final.

Le premier déroulement V85 a été arrêté après ce dernier constat ; il reste préliminaire et n’est pas compté comme une bataille terminée. Le déroulement définitif repart du tour 1 avec le code corrigé et figé. Les erreurs de fixtures et de prévisions n’ont pas été masquées par des modifications des règles natives.

## Bataille complète

V85 : **95 unités originales, 20 tours, 40 phases terminées**, 4 744 contrôles natifs, zéro échec. Prusse active et observations filtrées. Sauvegarde/reprise et score exacts aux tours 1/10/20. Le bilan est comparé à la V84 complète archivée, 4 648 contrôles natifs et zéro échec lors de son exécution précédente. Ce ne sont pas deux nouveaux déroulements exécutés pour V85. Voir COMPARAISON_IA_V85.md pour les résultats, compromis et limites.

## Sources vierges et sauvegardes

Archive intermédiaire extraite dans un dossier vierge puis importée sans caches ; huit suites ciblées passent : **1 234 contrôles réussis**, sans addition au total des suites finales. Le ZIP final reprend exactement ces 173 fichiers de fonctionnement figés et ajoute documents/résultats.

L’export V84 terminé fourni par le joueur a été chargé, sauvegardé dans une copie distincte et relu : **1 358 contrôles réussis**, état et score exacts, original intact. Aucun export personnel ni journal privé n’est publié. Format et empreinte de scénario conservés ; les pertes passées ne sont pas recalculées.

## Conservation et compilation

256 fichiers existants de moteur, plateforme, anciennes IA, profils, scénario et ressources graphiques/BD sont vérifiés identiques à V84. Le moteur natif est entièrement inchangé, y compris Normal 10 % et Difficile 20 %. La branche prussienne et les décisions Normal restent conservées ; seul le sélecteur français Hard charge le nouveau contrôleur.

APK release **0.8.85 / code 32**, compilé et signé avec le même paquet/certificat de prototype que V84. Signature, version, absence de drapeau debug, structure/CRC et alignement vérifiés. **62 scripts compilés moteur/IA identiques** au runtime du test complet, scénario JSON exact et **42 ressources importées identiques** entre APK V84 et V85. SDK/JDK et modèles d’export sont des outils externes au ZIP.

Scène principale release lancée pendant 90 images sous Linux headless : sortie 0, aucune erreur de script. À la fermeture forcée, ObjectDB signale toujours les deux ressources Ogg de musique déjà identifiées en V84 ; limite héritée non corrigée, sans prétendre avoir validé la libération audio.

**Aucun essai physique Android, installation sur émulateur, test tactile matériel ou benchmark smartphone réalisé.** Les temps de calcul du serveur partagé ne sont pas des performances Android.
