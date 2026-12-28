# V95 — tests et bataille complète

Godot 4.5.1 stable officiel. Android **0.8.95 / code 46**. Branche indépendante `v95-french-sustained-fire`, issue de V94.2 ; main et les versions précédentes sont préservées.

## Non-régression

**80 suites, 9 136 assertions fonctionnelles réussies, zéro assertion échouée.** Le classement strict passe 79/80. Le test UI réussit ses 30 assertions et sort avec code 0 mais signale encore ObjectDB et deux ressources en usage à la fermeture. Le même avertissement est reproduit sur V94.2 ; aucun correctif de fuite revendiqué.

La portée active et la riposte du Chassepot 4, les canons 6/8, les coûts, la charge 2 PA, les formations, déplacements, combats, QG Raoult, renforts, isolement, reddition, brouillard, sauvegardes/export, Normal V75, Graphisme 12 et BD 2 sont couverts par les suites disponibles. Les seules adaptations des tests historiques portent sur les métadonnées/contrôleur actif et l’exclusion du marqueur de diagnostic V95 dans une comparaison d’ordre natif ; cible, unité et action restent comparées exactement.

## Cas ciblés et compilation

- Nouveau test de feu : **31/31**. Sur le même état synthétique à 4 hexagones, V94.2 emploie son activation à se déplacer et ne tire pas ; V95 conserve son poste et paie deux vraies salves. Ce test n’est pas une bataille complète.
- Dégagement de lignes de canon, relèves, renforcement de Wœrth, abri des batteries affaiblies et prise de relais d’un canon sur un objectif vérifiés. Les conflits de priorité détectés pendant le développement ont été corrigés avant la campagne finale.
- Programme natif compilé : **63/63**. Réactions réelles, coûts, repli, relève coordonnée, sauvegarde/reprise, forêt et deux nouvelles salves natives.
- Import d’une archive candidate sans caches, mêmes 396 entrées runtime que le build final, puis sept suites : **2 574/2 574**. Les nouveaux rapports et textes de livraison n’affectent pas ces entrées.

Les exécutions distinctes ne sont pas ajoutées artificiellement au total de non-régression. Journaux et données dans `tests/results/v95/`.

## Bataille complète réellement exécutée

Une **nouvelle bataille V95 de 95 unités, 20 tours et 40 phases**, de T1 jusqu’à la fin, avec les deux véritables IA Difficile actives. Carte, positions, 45 550 Français / 95 000 Prussiens, renforts, brouillard, PA, munitions, commandement, ravitaillement, combats et score natifs. Graine 769233/style 1. Aucun rejeu d’ordres humains, aucune défense immobile, aucun état synthétique au tour 12.

**4 768 contrôles sans échec** : chaque ordre natif et chaque état validés, observations immuables, phases terminées sous 600 ordres, sauvegarde/relecture exacte aux tours 1/10/20, pertes et prisonniers rapprochés des événements, score vérifié. Les checkpoints automatiques permettent une reprise à frontière de phase sur le même binaire. Après la coupure cloud, reprise vérifiée à la fin du tour 6 (12 phases terminées) : état natif complet, scénario, empreintes des 99 scripts compilés, pertes, prisonniers et objectifs contrôlés. Le début incomplet du tour 7 a été recalculé depuis cette frontière ; seuls les ordres des phases effectivement terminées sont comptés. Les versions intermédiaires écartées ne sont pas comptées comme la bataille finale.

Référence : **V94, bataille complète déjà exécutée lors de sa livraison**, même scénario, même état initial, même graine/style et même protection 25 %. La V94 précède l’ajout local de Niederwald en V94.2 : cette comparaison ne permet pas d’isoler uniquement l’effet du feu V95. Ce n’est ni la partie humaine V94.2 récemment analysée ni une nouvelle simulation Normal. Les autres scripts communs de moteur/IA restent identiques, sauf routeur et point d’extension transparent de V94.

| Mesure | V94 — référence déjà terminée | V95 — nouvel essai |
|---|---:|---:|
| Salves actives françaises | 257 | 283 |
| Canonnades actives françaises | 43 | 60 |
| Pertes françaises au combat | 19814 | 17946 |
| Pertes prussiennes au combat | 14895 | 16506 |
| Prisonniers français | 1882 | 260 |
| Français restants | 23854 | 27344 |
| Batteries françaises survivantes | 5 | 4 |
| QG français survivants | 5 | 5 |
| Ordres de retranchement français | 90 | 89 |
| Score français | 14.843 | 17.336 |


Écart V95−V94 : **+26 salves d’infanterie, +17 canonnades**. Le volume de feu progresse sur les deux armes dans cet essai. Un total de tirs supérieur ne suffit pas à démontrer une meilleure défense : les pertes, captures, objectifs et appuis doivent être lus ensemble. Dans cet essai, le score français, les pertes infligées et le nombre de prisonniers français s’améliorent, mais les trois objectifs finaux sont encore perdus et quatre batteries survivent contre cinq dans la référence. Niederwald reste le point faible : son contrôle français dure sept tours contre huit ; Frœschwiller tient seize tours contre quatorze, et Wœrth onze contre dix. Les décisions ultérieures divergent après les premières actions.

La France termine à 17.336, la Prusse à 75.161. Détails de prises et durée de contrôle dans `full_comparison.json`. Le calcul 60/20/20 est rapproché du résultat natif ; les scores des camps ne sont pas normalisés pour totaliser 100.

## Comparaison de secteur

Deux nouveaux essais synthétiques de 21 unités sur huit tours T6–T13, avec la même pince prussienne explicite et active, les mêmes règles et 25 % de protection : **703/703**. Ce secteur n’est pas une bataille complète ni la reconstruction de la sauvegarde humaine.

| Politique | Salves inf. FR | Canonnades FR | Pertes FR / PR | Captifs FR |
|---|---:|---:|---:|---:|
| v942 | 48 | 7 | 1274 / 2915 | 0 |
| v95 | 48 | 7 | 1269 / 2901 | 0 |


## APK, sources et sauvegardes

L’APK est exporté en release, signé avec le même certificat prototype et le même identifiant que V94.2, code 46 croissant. Signature, alignement, CRC et absence du mode débogable vérifiés. Ses **99 scripts compilés IA/moteur et 3 scripts de présentation vérifiés sont identiques aux octets du programme natif testé**, également contrôlés dans la bataille complète. Les 396 entrées de compilation correspondent aux sources et à la copie extraite sans caches.

Par rapport à V94.2, les seules anciennes ressources modifiées dans les répertoires moteur/packs/BD/ressources sont `tactical_ai.gdc`, `french_hard_v94.gdc` et les métadonnées de `main.gdc` ; deux nouveaux modules 95 et leurs redirections Godot sont ajoutés. Moteur natif, scénario, profils, ressources graphiques/BD et rendu de carte V94.1 restent inchangés. Normal 15 % et Difficile 25 % sont préservés.

Le format et le hash du scénario restent inchangés. Aucun nouveau champ de sauvegarde obligatoire ; les anciens tours ne sont pas réécrits. L’archive finale contient les fichiers suivis du projet, sans caches ni compilations, et est vérifiée par CRC et comparaison des octets. Les UID temporaires créés par l’import peuvent être régénérés par Godot ; les chargements utilisent les chemins du projet.

## Limites

**Aucun essai physique Android et aucun émulateur Android.** Le test complet tourne sur le binaire Linux compilé, avec correspondance de ses scripts à l’APK ; cela ne constitue pas un benchmark de performances sur téléphone. La réflexion IA reste coûteuse dans cet essai cloud : moyenne de 5,07 s et maximum de 76,92 s par décision française (ordres natifs de toute la partie). Ces durées incluent les décisions tactiques existantes et ne mesurent pas les performances sur smartphone. Aucun correctif général des performances n’est revendiqué.

Les protections et le choix des positions reposent sur les seules informations autorisées. Aucun nombre de tirs, immunité, absence d’encerclement ou résultat identique face à un joueur humain n’est garanti. Pour comparer une nouvelle doctrine depuis l’ouverture, commencer une nouvelle partie permet d’éviter de mélanger les décisions d’anciennes versions.
