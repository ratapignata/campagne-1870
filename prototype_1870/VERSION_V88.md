# V88 — Dégagements coordonnés et réserve montée

Base complète V87 `cec7e6216a1fdd137a77c479931ac299e4646c5b`, branche distincte `v88-french-corridors`, Godot 4.5.1 officiel. Android 0.8.88 / code 35, Graphisme 12 et BD 2 conservés.

## Bilan et limites de cette version d’essai

Wœrth est capturée plus tard dans les deux essais (tours 14/13 au lieu de 10/11), de même que Frœschwiller (18/17 au lieu de 15/16). Les canonnades augmentent de 51 à 59 et de 61 à 67 ; les batteries survivantes passent de 5 à 6 dans le premier cas et restent à 5 dans le second. Une charge contre une batterie prussienne est réellement exécutée dans le premier essai.

Les gains restent inégaux : Niederwald est capturée plus tôt dans les deux cas, puis reprise temporairement ; les tirs d’infanterie diminuent dans le premier essai (270 à 230) et augmentent légèrement dans le second (292 à 296). Les prisonniers français diminuent fortement dans le premier cas (2 297 à 335), mais augmentent dans le second (2 405 à 4 484). Le QG Lartigue est perdu dans le premier essai. Le score français progresse dans les deux comparaisons, sans démontrer une meilleure défense sur tous les indicateurs ni une résolution complète des encerclements.

**V88 est livrée en préversion sur une branche distincte. La V87 et le mode Normal conservé restent disponibles ; cette livraison n’est pas une validation d’une supériorité générale de l’IA.**

## France Difficile

Une anticipation supplémentaire des débordements utilise le budget natif complet en quarts de PA des ennemis observés. Les calculs hérités des profils conservés restent inchangés. Une alerte nouvelle exige une voie déjà étroite, plusieurs adversaires proches et un débordement visible par rapport à la source réelle de ravitaillement. Les destinations possibles d’un ennemi ne sont pas assimilées à autant d’ennemis présents simultanément. Un adversaire frontal isolé ne provoque pas une évacuation générale.

Les dégagements locaux couverts existants restent prioritaires. Quand ils échouent, un trajet vers la source réelle peut être parcouru en plusieurs mouvements payés, sans exiger une reconnexion immédiate à chaque étape. Les destinations ennemies, arêtes interdites et mouvements non finançables restent refusés. Le trajet doit progresser sans aggraver le risque estimé ni perdre une liaison conservée. Les mouvements facultatifs des formations en alerte ne doivent pas les éloigner de ce trajet pour simplement gagner le bord de carte.

Les QG peuvent effectuer de courts mouvements jugés sûrs selon les menaces observées pour restaurer le commandement d’au moins une partie de leur groupe séparé, avec contrôle natif des liaisons et des routes d’assaut. Les sorties urgentes des QG restent prioritaires.

Les garnisons présentes sur les objectifs tenables préparent leur formation et leurs retranchements. Des fantassins disponibles peuvent rejoindre des postes boisés reliés dans le secteur de Niederwald et son prolongement inférieur. Les garnisons assignées, écrans de batteries et autres objectifs ne sont pas déshabillés pour cela. Les postes restent évacuables si une poche se ferme. Les relèves et contre-attaques nécessaires, le dégagement des lignes de tir et les reconnexions de batteries conservent leurs priorités antérieures.

Une bonne position de canon reste exploitée ; les tirs légaux disponibles passent avant les déplacements facultatifs. Deux réserves montées au maximum sont rapprochées des batteries observées en marche dans le secteur tenu de Niederwald, ou de sa lisière en l’absence de cible observée. Le même petit groupe est partagé par toutes les cibles, avec une priorité stable entre les régiments ; une réserve ayant dépensé ses PA n’est pas remplacée automatiquement par un autre régiment pour ouvrir un nouvel axe. Le prépositionnement facultatif cesse si Niederwald est perdu ; les charges légales existantes et dégagements urgents restent disponibles. Ce plafond ne limite ni le nombre de charges ni les autres régiments : le plan V86 continue d’examiner toutes les occasions légales avant ce placement facultatif. Le placement doit rester relié, disposer d’issues et limiter le feu subi prévu. La charge V86 conservée paie son approche puis ses 2 PA, avec nouvelle validation de la cible, des liaisons et de la sortie après capture.

À partir du tour 13, les fantassins très affaiblis sans tir disponible et hors objectif tenu peuvent rejoindre des cases de regroupement proches de la source française [5,0]. Cette doctrine ne bloque pas les retraits d’urgence avant le tour 13. La zone ne confère ni immunité, ni téléportation, ni nouvelle source ; elle n’ajoute pas un objectif et ne remplace aucune règle de retraite ou de reddition.

## Paramètres et fonctionnement conservés

**Normal : politique V75 et protection au tir de la France IA 15 %, inchangées. Difficile : protection 25 %, inchangée.** France humaine sans protection supplémentaire. Politiques prussiennes conservées.

Moteur complet identique à V87 : 4 PA, charge 2 PA, assaut d’infanterie 3 PA, retranchement 2 PA, tir d’infanterie 2 PA, canon français 3 PA / Krupp 2 PA, Chassepot 4 / Dreyse 2 hexagones, canons 6/8, variante B 0,90, ripostes, ravitaillement, commandement, isolement, déroute et reddition. Carte 30 × 20, 20 tours, effectifs et renforts, correction Raoult, objectifs Frœschwiller 3 / Wœrth 2 / Niederwald 1 et score 60/20/20 conservés. Aucun bouton TIRER. Aucune modification graphique, d’animation, de bandeau ou de commande.

Avec 4 PA, une infanterie peut effectuer deux tirs de 2 PA, ou creuser puis tirer ; un canon français peut effectuer un tir actif de 3 PA. Une meilleure planification ne crée pas de PA, de tir gratuit ou de dégâts supplémentaires. Une situation exigeant un dégagement peut légitimement réduire les tirs.

## Sauvegardes et limites

Format et empreinte de scénario conservés. La sauvegarde V87 T10 fournie est relue avec son état intégral et sans modification du fichier original. Une mise à jour ne retire pas rétroactivement les coupures, pertes ou positions déjà produites. Commencer une nouvelle partie permet d’évaluer le prépositionnement et l’anticipation.

Même paquet et certificat Android que V87 : installer comme mise à jour sans désinstaller. Aucun essai physique sur téléphone ou émulateur. Avertissement audio hérité encore possible à la fermeture des tests UI. Les résultats et limites réellement mesurés figurent dans COMPARAISON_IA_V88.md ; aucune garantie d’absence absolue d’encerclement ou de hausse de tous les tirs.
