# Tests V79 exécutés

Godot 4.5.1 stable officiel. Code final 92a87bd ; base V78 27f6c5a. Aucune opération distante pendant la préparation.

## Réussis

- Campagne de non-régression sur le code de jeu livré : 52 suites, 7430 contrôles, zéro échec. La suite de relève a été réexécutée après adaptation de son assertion à la salve payée avant repli ; les 51 autres suites étaient déjà réussies sur le même code de jeu. Aucun total de relances n’est additionné à ce nombre. Résultats et sorties détaillés dans tests/results/v79/regression.json.
- Contrôle V79 : 27 assertions portant sur les salves payées, la pénalité native de munitions, les replis des QG, les attelages et mouvements des canons, les garnisons, les contre-attaques, le brouillard et les sauvegardes.
- Placement des fusiliers : 22 assertions. Une réserve sans cible peut rejoindre une position couverte en payant son mouvement et en perdant son ancien retranchement. Aucun tir gratuit : un vrai tir a lieu à l’activation suivante. Les prévisions restaurent positions, PA, occupation, états et ressources de combat. Garnisons, gardes, escortes et soutien du Niederwald ne sont pas empruntés ; la sauvegarde reste exacte.
- Tir avant repli : 17 assertions sur le checkpoint T8 et une situation limitée à trois PA. L’ancien ordre et le nouvel ordre sont comparés ; le tir et le repli sont exécutés avec leurs coûts réels. Budget insuffisant, déroute et mission de contre-attaque explicite interdisent la substitution. Le chargement restitue exactement l’état et la prochaine décision.
- Contrôle sur la copie des sources utilisée pour construire l’APK : 6 suites, 2626 contrôles, dont les décisions nouvelles, la parité Normal V75, le contrat Graphisme 12 et la reprise directe sans BD.
- Export personnel V78 T20 : 1 248 contrôles de chargement, intégrité, effectifs, événements et score. Une copie est sauvegardée et rechargée avec état complet identique ; l’original reste intact. Le moteur de sauvegarde est inchangé dans le candidat final. Le test supplémentaire de couverture vérifie aussi la reprise après les nouvelles décisions. Aucun rejeu chronologique de la partie personnelle.
- Scénario à 95 unités : une phase française au T8, 144 contrôles, zéro échec ; 22 salves et 2 tirs de canon. Cette phase partielle ne constitue pas vingt tours complets. Une activation Normal V75 de référence a aussi terminé depuis exactement le même état : 22 salves et 4 tirs de canon ; la référence avant couverture avait 20 salves et 2 tirs. Les trois rapports sont inclus.
- Dix-sept simulations de secteur réellement terminées sur vingt tours avec un adversaire actif et tous les ordres natifs validés. Quatre parties concernent la version finalement livrée ; les références et les candidats remplacés sont identifiés dans le rapport comparatif.
- Intégrité : 256 fichiers de fonctionnement V78 restent identiques. Quatre fichiers existants changent pour le branchement français Difficile et les mentions de version ; trois modules de décision sont ajoutés. Règles natives, scénario, armes, arrivées, géographie, Graphisme 12, BD 2 et modules/profil Normal V75 sont conservés.
- APK release compilé depuis la copie de sources vérifiée ; intégrité ZIP, alignement, signature et présence des nouveaux scripts compilés vérifiés. Version 0.8.79, code 25, même paquet et certificat de prototype que V78.

## Échecs et ajustements pendant le développement

La première priorité de feu empêchait certains fantassins de dégager un canon ou de rejoindre son écran ; les tests V70 et V70.1 l’ont détecté, et ces mouvements sont redevenus prioritaires. Le retranchement des nouvelles garnisons de Wœrth a été conservé après l’échec du test V70.2. Les scénarios sans liaisons strictes suivent leur ancienne politique. Les assertions d’origine de ces suites passent sans assouplissement.

Les tests V75 et V78 de relève qui imposaient un déplacement immédiat ont été adaptés au tir de couverture : ils exécutent désormais le tir natif lorsqu’il est choisi et exigent ensuite le vrai repli, son budget, la relève réelle par la réserve, le maintien des autres garnisons et le rétablissement des liaisons. Une comparaison du nouveau fixture lisait aussi un chemin JSON comme flottants et le comparait au tableau entier du moteur ; la comparaison de l’ordre est maintenant canonisée par JSON, avec contrôle distinct de l’observation inchangée. Aucun moteur de combat n’a été modifié pour ces tests.

Les premiers candidats mesurés protégeaient mieux les batteries mais ne validaient pas l’augmentation globale du feu d’infanterie. La livraison reste un essai avec cette limite ; consulter toutes les mesures dans COMPARAISON_IA_V79.md.

## Non exécuté et limites

Aucun essai sur téléphone physique ni émulateur Android. Aucune nouvelle bataille chronologique complète à 95 unités sur vingt tours. Les exports finaux ne contiennent pas toutes les décisions humaines intermédiaires nécessaires pour rejouer exactement une partie personnelle. Les résultats des secteurs ne garantissent pas la même difficulté ni un tour de capture imposé dans toutes les parties.

Un arrêt headless forcé très court avec la musique active peut laisser deux ressources Ogg/Vorbis en cours de lecture et produire un avertissement ObjectDB. Le même phénomène a été reproduit sur les sources V78 identiques à la livraison précédente. Les tests qui arrêtent explicitement le lecteur avant de libérer la scène passent. Aucun changement audio hors périmètre introduit.
