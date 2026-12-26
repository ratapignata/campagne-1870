# V94 — défense boisée, feu et portée des canons attelés

**Statut : version d’essai.** La bataille complète ne valide pas une amélioration globale du Difficile français. Les tirs passent à 257 salves d’infanterie et 43 canonnades, contre 258 et 52 pour la V93. Niederwald reste insuffisamment tenu ; les retraits évitent certaines poches mais les captifs français augmentent. L’aperçu jaune des canons attelés fonctionne dans les tests. La V93 stable et le Normal sont préservés.

## Version et périmètre

Godot 4.5.1 stable officiel. Android **0.8.94 / code 43**, branche `v94-forest-fire-support`, issue de V93. La version stable et la branche principale sont préservées. Les 152 entrées de jeu ont été figées avant la simulation et les exports ; le moteur natif, le scénario JSON, les contrôleurs V85/V88, le Normal et la Prusse restent identiques octet par octet. V93 expose uniquement un point d’extension de repli, désactivé par défaut et laissant son ancien comportement inchangé ; seul V94 conserve le cavalier déjà sûr. La différence de source est vérifiée et le secteur V93 est rejoué pour vérifier son comportement inchangé. Le Normal garde la politique V75 et la protection 15 %, le Difficile conserve 25 %. Graphisme 12 et BD 2 sont inchangés.

La V94 étend V93 → V91 → V85 avec les acquis V88 sélectionnés. Elle ne repart pas d’une ancienne copie du jeu. Portées Chassepot actif/riposte 4, canon français 6, Krupp 8, coûts, charges 2 PA, réactions, isolement, effectifs/renforts, QG Raoult,20 tours et score 60/20/20 sont conservés. Aucun nouveau bonus de dégâts ni bouton TIRER.

## Niederwald et encerclement

Le massif est identifié à partir de la composante d’hexagones forestiers contenant l’objectif Niederwald. Aucune case de terrain n’est modifiée. Une unité sûre reste dans le bois et conserve ses travaux. Si un canon observé peut l’atteindre selon la ligne de vue native, un déplacement payé vers une case du même bois masquée par les arbres ou le relief est préféré. Les positions vérifient les occupants, les PA, le commandement et le ravitaillement après déplacement, ainsi que les issues menacées. Le changement de formation et le retranchement restent des actions payées : une unité ayant dépensé ses PA attend une activation réelle, sans travaux gratuits.

Les groupes coupés recherchent un rapprochement payé de leur propre QG. Les débouchés de la source vers Reichshoffen peuvent recevoir des défenseurs locaux ; les adversaires qui bloquent réellement la source deviennent des cibles de dégagement. La proximité d’un chariot ne suffit pas à affirmer une liaison. Le contrôle final des destinations évite de créer une double coupure ou un encerclement par un déplacement facultatif.

**Priorité à la survie :** en cas de fermeture imminente, une unité peut quitter le bois pour se retirer légalement. La consigne de rester dans les arbres ne constitue pas un ordre de se laisser enfermer. Aucun contrôle fondé sur les unités ennemies cachées n’a été ajouté. Le bois masque certaines géométries, pas toutes : les unités n’y gagnent aucune immunité au canon.

## Feu et priorités

Les batteries productives tirent avant les trajets facultatifs de réserve. Les bloqueurs de leurs lignes de tir sont dégagés. Les fantassins emploient leurs salves légales depuis les positions couvertes ; les positions de Niederwald peuvent se retrancher avant un déplacement facultatif, puis tirer avec le budget restant. Les évacuations urgentes, la relève d’une garnison fatiguée, les écrans et les contre-attaques favorables de dégagement sont conservés avant le feu facultatif. Les charges favorables contre les batteries utilisent toujours les règles existantes.

Un objectif de nombre de tirs n’est pas garanti par du code. Les mesures réelles ci-dessous permettent de distinguer le volume, les pertes et la survie. Sur la bataille complète, l’écart V94−V93 est de **-1 salves d’infanterie et -9 canonnades**. Les situations tactiques divergent après les premières décisions ; tirer davantage n’est pas automatiquement défendre mieux.

## Nouvelle bataille complète et référence

Une **nouvelle bataille V94 réellement terminée**, de T1 à T20 :95 unités,45550 Français/95000 Prussiens,40 phases. Comparaison avec la bataille complète V93 déjà exécutée lors de sa livraison, conservée dans les sources V93. Même état initial, même scénario, graine 769233/style 1, mêmes règles et protection 25 %, Prusse Difficile active. Les deux camps utilisent le véritable contrôleur avec observations filtrées ; ce n’est ni une défense française immobile ni un rejeu des ordres humains. Les scripts compilés communs de moteur/IA sont identiques, hormis le routeur, le point d’extension transparent de V93 et les trois nouveaux modules V94. Les deux exceptions existantes sont vérifiées séparément ; le comportement par défaut V93 est conservé.

V94 : **4764 contrôles sans échec**. Référence V93 :5166 contrôles déjà réussis, non recomptés comme une nouvelle exécution. Chaque ordre natif est payé et validé, observation immuable, sauvegardes relues aux tours 1/10/20, pertes/prisonniers et score rapprochés de l’état final.

| Mesure | V93, référence complète déjà exécutée | V94, nouvelle bataille complète |
|---|---:|---:|
| Pertes de combat françaises | 17523 | 19814 |
| Pertes de combat prussiennes | 16038 | 14895 |
| Français capturés | 0 | 1882 |
| Prussiens capturés | 0 | 194 |
| Salves actives françaises d’infanterie | 258 | 257 |
| Canonnades actives françaises | 52 | 43 |
| Batteries françaises survivantes | 6 | 5 |
| QG français survivants | 5 | 5 |
| Ordres de retranchement français | 91 | 90 |
| Pic d’infanteries françaises en double coupure | 3 | 6 |
| Pic d’infanteries françaises encerclées | 3 | 3 |
| Score français | 18.21 | 14.843 |


**Dans cette bataille complète, la défense V94 est moins efficace que la V93 : moins de canonnades et de pertes prussiennes, davantage de pertes et de captifs français, et un score français inférieur. L’objectif d’augmentation du feu et de meilleure tenue de Niederwald n’est pas validé. La V94 est publiée comme essai, sans remplacer la V93 stable.**

Chronologie des objectifs dans cette simulation : Niederwald est pris par la Prusse au tour 8 dans les deux versions. La V94 le reprend temporairement au tour 10, puis le reperd au tour 11. Wœrth tombe au tour 11 en V94 contre 15en V93 ; Frœschwiller tombe au tour 15 contre 19. À la fin du tour 12, aucune infanterie française n’est encore dans le massif de Niederwald ; la présence ultérieure d’une unité ne constitue pas une défense collective du bois.

L’identifiant technique `elsasshausen` désigne l’objectif à deux étoiles déplacé à Wœrth. Niederwald conserve une étoile et Frœschwiller trois. Chronologie détaillée et calcul des trois parts du score dans [full_comparison.json](tests/results/v94/full_comparison.json).

Réflexion française moyenne sur ce cloud :7.38s par décision, maximum164.13s. Référence :4.26s et 41.25s. Ces mesures ne sont pas un test de performances Android ; les fronts et le nombre d’ordres diffèrent. Les décisions coûteuses restent une limite à mesurer sur téléphone.

## Reprise après interruption du cloud

Le calcul a été interrompu après 32 phases complètes, à la fin du tour 16. La sauvegarde native, son checksum, le scénario, l’état initial, les 95 scripts compilés de moteur/IA et les liaisons ont été contrôlés lors de la reprise au tour 17. La suite conserve la même graine et les mêmes règles. Les ordres de la phase17 partielle abandonnée ne sont pas comptés deux fois ; seules les 40 phases terminées figurent dans les résultats. Les détails sont conservés dans `resume_events` du rapport JSON. Les durées additionnent les phases terminées et excluent l’indisponibilité du cloud et les calculs partiels abandonnés.

## Observations de Niederwald dans la V94

Relevés à la fin de chaque phase française. « Masquée » signifie absence de ligne de feu native des canons alors observés, pas connaissance des canons cachés. Les cinq formations fr_15 àfr_19 sont suivies aussi après leur sortie ; toutes les infanteries présentes dans la composante forestière sont comptées.

| Tour après phase française | Infanteries dans le massif | Retranchées | Masquées des canons observés | Encerclées |
|---|---:|---:|---:|---:|
| 1 | 1 | 0 | 1 | 0 |
| 2 | 2 | 1 | 2 | 0 |
| 3 | 7 | 3 | 7 | 0 |
| 4 | 8 | 7 | 8 | 0 |
| 5 | 7 | 5 | 7 | 0 |
| 6 | 6 | 0 | 5 | 0 |
| 7 | 3 | 1 | 2 | 0 |
| 8 | 2 | 1 | 2 | 1 |
| 9 | 4 | 3 | 4 | 1 |
| 10 | 3 | 2 | 3 | 0 |
| 11 | 3 | 2 | 3 | 0 |
| 12 | 0 | 0 | 0 | 0 |
| 13 | 1 | 0 | 1 | 1 |
| 14 | 1 | 0 | 1 | 0 |
| 15 | 1 | 0 | 1 | 0 |
| 16 | 1 | 0 | 1 | 0 |
| 17 | 1 | 0 | 1 | 0 |
| 18 | 1 | 0 | 1 | 0 |
| 19 | 0 | 0 | 0 | 0 |
| 20 | 0 | 0 | 0 | 0 |


Le détail des positions, effectifs, liaisons et expositions est conservé dans les relevés. Une ligne avec zéro unité dans le bois ne démontre pas une défense réussie du massif. Les retraits et pertes doivent être lus avec les objectifs et le score.

## Secteur d’encerclement ciblé

Un nouvel essai synthétique de21 unités joue huit tours chronologiques6–13 contre une pince prussienne explicite et active :348/348 contrôles. Même état initial, même protection 25 % et mêmes règles que les références de secteur V85/V88/V85+V88/V93 déjà exécutées. Ce secteur n’est pas une bataille complète et ne reconstitue pas la partie personnelle du joueur.

| Contrôleur | Tirs français | Travaux payés | Pertes françaises | Pertes prussiennes | Pic double coupure | Pic encerclées |
|---|---:|---:|---:|---:|---:|---:|
| v85 | 69 | 7 | 1331 | 2804 | 3 | 0 |
| v85_v88 | 44 | 13 | 1379 | 2151 | 3 | 0 |
| v88 | 43 | 13 | 1362 | 2046 | 3 | 0 |
| v93 | 79 | 10 | 1358 | 2825 | 1 | 0 |
| v94 | 59 | 12 | 1274 | 2915 | 3 | 0 |


Dans ce secteur, V94 tire moins que V93, mais subit moins de pertes et en inflige davantage ; les captifs français et les encerclements sont nuls dans les deux. V94 présente davantage de doubles coupures temporaires. Ce résultat ne permet pas de promettre une absence d’encerclement contre une autre manœuvre.

## Artillerie attelée : déplacement et portée simultanés

Les points blancs montrent les déplacements natifs accessibles. Les hexagones jaunes montrent une portée **conditionnelle après mise en batterie depuis la position actuelle**, avec budget d’activation normal ; ils peuvent rester visibles lorsque les PA actuels sont épuisés, pour préparer le prochain tour. Le budget, les occupants connus, le terrain et les lignes de vue sont calculés dans une copie séparée. Ni mise en batterie, ni tir, ni PA ne sont accordés à l’unité réelle. Une cible dans cette zone n’est pas déclarée immédiatement tirable. Les deux touchers sur une cible ne font pas tirer une batterie attelée.

Après la mise en batterie payée1 PA, la zone utilise à nouveau les seules cases de tir actuellement légales ; le canon français paie3 PA pour son tir. Les portées françaises6 et prussiennes8 sont conservées. Aucune case de la carte historique n’est changée.

Captures du véritable rendu compilé sur le même état contrôlé, avec bois et village :

- Avant V93 : [canon attelé, déplacements seuls](captures/v94_artillery/artillery_v93_mixed_limbered.png).
- Après V94 : [points blancs et portée conditionnelle jaune](captures/v94_artillery/artillery_v94_mixed_limbered.png).
- Zooms0,6/1/1,8 : trois captures supplémentaires du test d’interface dans ce dossier.

Rendu OpenGL logiciel Godot, pas capture Android. Les terrains de ce cas de test sont synthétiques afin de vérifier les masques de visibilité.

## Tests, corrections intermédiaires et limites

**77 suites,9054 assertions fonctionnelles : toutes réussies**. Le classement strict passe77/77. Un avertissement historique de ressources à la fermeture UI a été observé dans les essais précédents, sans réapparition dans cette campagne finale. Aucun correctif de fuite revendiqué. Nouveaux cas bois/feu/ravitaillement36/36 et aperçu16/16. Programme natif compilé50/50 ; ses 95 scripts moteur/IA et 3 scripts de présentation correspondent aux octets de l’APK. Import d’une archive propre sans caches, puis6 suites/2548 contrôles réussis. Ces exécutions distinctes ne sont pas additionnées artificiellement au total de non-régression.

La première candidate préemptait certaines urgences avec du feu facultatif : évacuation de batterie, écran, relève de Wœrth, dégagement de ligne et approche d’une contre-attaque. Les anciens tests ont révélé ces régressions ; leurs priorités ont été restaurées avant la version figée et la campagne complète. Une première simulation complète a ensuite été arrêtée au tour 4 : la cavalerie fr_26 oscillait entre deux cases de route, en payant de vrais PA. Un classement de progrès des seuls replis de cavalerie empêche désormais cette alternance sur un front inchangé, sans filtrer les charges. Cette simulation interrompue est exclue du résultat complet final. Une seconde candidate, arrêtée avant terme, a montré une recherche coûteuse de repli alors que le cavalier satisfaisait déjà les contrôles natifs de position et de feu. V94 conserve désormais ce poste stable lorsque les liaisons, les issues, le modèle global de risque et l’exposition au feu le permettent ; la copie de planification passe aux autres unités sans refaire une recherche de repli. Des variantes intermédiaires de cette optimisation ont été abandonnées avant terme et ne comptent pas comme batailles complètes. Les extractions réellement nécessaires et les charges favorables restent disponibles. La nouvelle différence V93 se limite au point d’extension transparent qui permet ce contrôle en V94. Des erreurs de fixtures ont également été corrigées : case intérieure réellement masquée selon la géométrie native, PA de terrain réellement consommés, nom de commande UI existant, changement payé colonne→ligne avant travaux. Aucun ancien coefficient ni mécanisme n’a été changé pour obtenir un succès. Le rejeu causal final de cette phase T4 passe73/73, avec 0 mouvements de fr_26 et 0 inversion. Sa fixture issue de notre propre simulation et son script `verify_v94_retreat_phase.gd` sont fournis. Ce rejeu d’une phase n’est pas assimilé à une bataille complète. Les essais intermédiaires échoués ne comptent pas comme validation.

Un premier lancement de l’éditeur pour le contrôle d’archive n’a pas achevé l’import ; la commande dédiée `--import`, qui attend la fin de l’import, a ensuite réussi depuis une nouvelle extraction sans caches. Aucun fichier de jeu n’a changé pour ce contrôle. Un avertissement historique de ressources à la fermeture UI a été observé dans les essais précédents, sans réapparition dans cette campagne finale. Aucun correctif de fuite revendiqué. La batterie choisie affiche toujours les deux zones même si le message ponctuel de sélection remplace momentanément la légende de contexte ; l’aide explique le caractère conditionnel du jaune.

La V94 est mesurée sur une graine complète et un secteur : pas de série statistique multigraines ni nouvelle bataille complète Normal. Le Normal est vérifié par comparaison de décisions et de sources inchangées. Aucun essai physique Android ni émulateur : signature, format, alignement, entrées et code sont vérifiés, installation restant à tester sur téléphone. Aucun export personnel du joueur n’est publié.

## Sauvegardes et installation

Même scénario et format que V93 ; aucune nouvelle donnée de planification persistante. Les sauvegardes V93 sont relues sans réécriture de l’original ; les prochaines décisions utilisent V94. Un encerclement déjà produit n’est pas annulé au chargement. Les migrations précédentes restent présentes.

Même identifiant Android et certificat de prototype que V93 ; installation prévue par-dessus l’application précédente sans désinstallation. Un essai réel d’installation n’a pas été effectué. Garder une copie exportée de sa partie avant essai. Sources complètes et APK sur la nouvelle branche/tag, sans remplacement de la branche principale.
