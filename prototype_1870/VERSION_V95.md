# V95 — continuité du feu français en Difficile

Base : V94.2 publiée, commit `281c1490b86f4641852ff8cd36c6caa78dd0136d`.
Branche : `v95-french-sustained-fire`. Godot 4.5.1 stable officiel.
Android : 0.8.95 / code 46, même identifiant et même certificat prototype.

## Priorités de feu

La France Difficile conserve le contrôleur V94.2 (V85/V88 puis ses corrections) et ajoute une préférence locale pour le feu depuis les postes sûrs, avant une entrée facultative dans le bois qui ferait perdre une occasion de tir. Les cibles sont uniquement celles de l’observation autorisée et les ordres utilisent les règles natives.

Les occupations et relèves d’objectifs, les replis urgents, les canons réellement menacés et les escortes indispensables conservent leurs priorités. Une ligne de tir de canon bloquée est dégagée avant que ses fantassins bloqueurs ne dépensent leurs PA en salves. Au contact rapproché, les retranchements et contre-attaques favorables conservent leur ordre existant. Les positions forestières réellement exposées aux canons observés peuvent encore rechercher une meilleure couverture.

Un fantassin stable en poste sûr peut donc employer ses tirs à trois/quatre hexagones avant une marche facultative. Chaque salve paie les 2 PA existants. Un canon français paie toujours 1 PA pour se mettre en batterie et 3 PA pour tirer. Aucun tir, déploiement, stock de munitions ou point d’action gratuit n’est accordé.

## Batteries

Une batterie productive et suffisamment en sécurité conserve sa ligne de tir plutôt que d’entreprendre un déplacement facultatif. Une batterie silencieuse peut rejoindre un poste productif ou effectuer une approche payée vers un engagement observé. La destination est vérifiée avec les liaisons après déplacement et des fantassins de soutien ; près de l’ennemi, leur proximité exigée est plus resserrée.

Une urgence réelle conserve l’évacuation vers un refuge temporairement silencieux. Le déplacement coordonné d’un canon pour laisser un objectif à une infanterie capable de le remplacer reste possible. La préférence de feu ne doit pas immobiliser une batterie condamnée ni empêcher une relève vérifiée.

Ces protections ne garantissent pas la survie d’une batterie contre une menace inconnue du brouillard de guerre. Les nombres de tirs et les résultats de bataille doivent être lus dans les tests réels.

## Éléments conservés

- Normal : politique V75 et protection française de 15 %.
- Difficile : protection française de 25 %, sans autre bonus de combat.
- Graphisme 12, BD 2, scénario, effectifs, arrivées, commandement, ravitaillement, isolement, reddition, sauvegardes et mécanismes de riposte.
- Chassepot actif et riposte à 4 hexagones ; canons français 6, Krupp 8 ; charge à 2 PA ; 20 tours ; score 60/20/20.
- Correctifs de Niederwald, du QG Raoult et de l’interface d’artillerie V94.1 : en batterie, cibles éclaircies sans jaune ; attelé, portée jaune prévisionnelle et points blancs.

## Fichiers

- Nouveaux `war_engine/ai/french_hard_v95.gd` et `french_fire_v95.gd` : politique de feu et garde des déplacements facultatifs.
- `french_hard_v94.gd` : point d’extension désactivé par défaut pour préserver les politiques archivées.
- `tactical_ai.gd` : France Difficile dirigée vers V95 uniquement.
- `project.godot`, `export_presets.cfg`, `presentation/main.gd` : métadonnées et noms V95.
- Tests V91/V92 : version active et comparaison de l’ordre natif hors marqueur de diagnostic V95.
- Tests et programmes de validation V95, rapports et résultats.

Le format de sauvegarde et le scénario sont inchangés. Les anciennes parties restent chargeables ; le nouveau contrôleur prend ses décisions sur la position effectivement reprise, sans réécrire les tours déjà joués. Les versions antérieures et la branche principale sont préservées.

## Résultats de livraison

Une nouvelle bataille complète de 95 unités et 20 tours, avec les deux véritables IA Difficile actives, est terminée : **4 768 contrôles sans échec**. Reprise native vérifiée après la coupure cloud à la fin du tour 6, sur les mêmes sources et le même binaire.

Dans cet essai, la France effectue **283 salves d’infanterie et 60 canonnades**, contre 257 et 43 pour la référence complète V94 déjà exécutée. Les pertes prussiennes au combat passent de 14 895 à 16 506 ; les prisonniers français de 1 882 à 260. Frœschwiller tombe au tour 17 au lieu de 15 et Wœrth au tour 12 au lieu de 11. Les trois objectifs sont néanmoins perdus à la fin ; quatre batteries françaises survivent contre cinq, et Niederwald n’est pas repris après sa chute au tour 8. La référence V94 précède l’ajout local de Niederwald en V94.2 : ce test unique ne prouve pas une supériorité dans toutes les parties humaines.

**9 136 assertions fonctionnelles réussies dans 80 suites**. Le test UI conserve son avertissement ObjectDB/deux ressources à la fermeture, reproduit sur V94.2 ; classement strict 79/80. Vérifications supplémentaires du programme natif compilé, du secteur comparatif et de l’import sans caches détaillées dans `TESTS_V95.md`.

APK signé et vérifié ; aucun essai physique Android ni émulateur. Les temps de calcul cloud et les limites sont documentés sans les présenter comme des performances sur téléphone.
