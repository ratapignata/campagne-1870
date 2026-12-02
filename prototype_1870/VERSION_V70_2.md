# V70.2 — défense française et garnison de Wœrth

## Bilan de cette version d’essai

Wœrth tombe au T6 au lieu du T3 dans les deux secteurs testés. L’infanterie tire davantage : 91 contre 82, puis 56 contre 46. Le cas ciblé de crise montre un vrai tir de canon supplémentaire à la place d’une récupération, avec le facteur de munitions 0,65 conservé.

**L’objectif d’une hausse globale des tirs d’artillerie n’est pas atteint dans ces comparaisons** : 13 contre 17 tirs sur douze tours, 12 contre 12 sur huit tours. Les pertes prussiennes diminuent aussi dans ces secteurs. Dans le premier, Frœschwiller tombe au T11 avec la candidate, alors qu’il reste français au T12 du témoin. Cette version ne doit donc pas être présentée comme une défense globalement plus forte déjà validée. C’est un essai séparé ; V70.1 et main restent préservés. Une nouvelle bataille complète du scénario réel et des essais humains restent nécessaires pour juger l’équilibre général.

29 novembre 2026. Branche indépendante `v70-2-defense-woerth`, base V70.1 `d65334d`. Les versions précédentes sont préservées.

France **Difficile** uniquement :

- Une infanterie déjà affectée à Wœrth rejoint effectivement l’hexagone du village lorsqu’il est libre, accessible, relié au ravitaillement et défendable. Déplacement payé, aucun ajout de troupes, téléportation ou empilement. Elle se retranche selon les règles existantes. La position n’est pas tenue à tout prix dans une poche.
- Sous menace directe sur un objectif ou les arrières, et durant les trois derniers tours, un canon disposant d’une cible légale peut différer sa récupération de munitions. Il tire avec le facteur natif 0,65 des munitions faibles ; aucune recharge ni salve gratuite. En dehors de ces crises, la récupération conserve sa préférence antérieure.
- Les fusils privilégient davantage les tirs utiles depuis leurs positions ; les déplacements sans amélioration de tir ou de sécurité sont moins intéressants. La préparation des positions couvertes est conservée, ainsi que le ralliement et la récupération des munitions. Les approches gardant de quoi tirer sont mieux valorisées.
- Une formation en double coupure peut prioriser un mouvement légal vers une liaison estimée rétablie et des unités amies proches. Le moteur actualise ensuite les liaisons réelles ; une prévision sous brouillard n’est pas une garantie. Aucun changement du compteur d’isolement ni de la reddition.
- Les réserves peuvent mieux privilégier une contre-attaque locale déjà acceptée par les seuils habituels. Les tirs peuvent viser les menaces observées sur les arrières. Aucun abaissement général des seuils ni nouvel avantage de combat.
- Lorsqu’une batterie menacée doit se replier, les hauteurs disposant de vraies lignes de vue sont mieux valorisées. Le choix initial de positionnement de V70.1 est conservé ; aucun avantage de dégâts n’est ajouté.
- Un écran disponible rejoint sa position de protection d’une batterie en conservant le budget d’un tir de fusil. Les garnisons, gardes et unités retranchées sont préservées. Le plan de feu des canons de V70.1 utilise désormais la prévision des approches d’assaut d’infanterie : un écran proche ne garantit pas une route barrée. Le budget public et les routes réellement praticables de l’ennemi observé sont utilisés, sans connaître ses PA cachés ; Si une destination sûre existe sous menace imminente, un ordre de dégagement réel peut précéder le tir ordinaire ; sinon le canon conserve la possibilité de tirer. Aucune salve gratuite.

France Normal et les deux doctrines prussiennes strictement conservées. Graphisme 12 et BD 2 exacte inchangés. Carte, effectifs, renforts, 20 tours, objectifs 3/2/1 et score 60/20/20 conservés. Chassepot quatre hexagones en tir actif/trois en riposte, Dreyse deux ; canon français trois PA et portée six, Krupp deux PA et portée huit ; charge deux PA. Ripostes, combat, commandement et ravitaillement inchangés. Aucun bouton TIRER ajouté.

## Installation

APK `0.8.70.2`, code Android **17**, même application `org.woerth1870.prototype.graphics2dexp` et même certificat que V70.1 Graphisme 12 + BD 2. Installer **par-dessus sans désinstaller**. Pour tester : nouvelle partie, joueur Prusse / Difficile. Une partie déjà terminée reste terminée. Aucun nouveau format de sauvegarde ni migration.

APK compilé et signé sous Godot 4.5.1 ; aucun essai physique ou émulateur Android. Comparaisons détaillées dans COMPARAISON_IA_V70_2.md ; tests et limites dans TESTS_V70_2.md. Les résultats d’un scénario de test ne garantissent pas un tour précis de capture dans une partie humaine.
