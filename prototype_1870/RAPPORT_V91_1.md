# V91.1 — sécurité des sorties autour de Niederwald

## Diagnostic et portée

La capture du joueur au tour 8 montre des Français hors du bois et une artillerie prussienne encore présente. Sans la sauvegarde JSON de cette partie, les effectifs réels, les ordres et les résultats exacts de ses combats ne sont pas reconstitués.

Deux limites sont confirmées dans les sources V91 : `french_tactics_v86.gd / charge_forecast` retire la cible de la projection de capture avant de compter les issues ; `french_prepared_defence.gd / prepare` limite une projection de déplacement adverse à 4 quarts de PA, alors que le budget normal vaut 16 quarts de PA. Ces fonctions historiques restent conservées ; la nouvelle politique V91.1 ajoute une vérification finale locale des ordres au lieu de changer toutes les anciennes versions.

Le contrôle concerne les Français à pied et à cheval à cinq hexagones de l’objectif public Niederwald, ou un mouvement vers cette zone. Il utilise uniquement l’observation autorisée : portée native des déplacements, réseau natif de retraite vers l’arrière, terrains franchissables, occupation et liaisons. Une batterie restée sur place compte aussi lorsqu’une seule unité mobile peut refermer une issue. Les simulations restaurent positions, PA, états et occupation avant de rendre un ordre.

## Cas reproductible confirmé

Carte de test synthétique 30 × 20, positions exprimées en coordonnées du moteur : cavalerie française `fr_29` en (23,8), batterie prussienne `art_pr_Schachtmeyer0` en (23,9), QG français en (19,3), infanteries prussiennes en (25,5) et (27,9). Le terrain est une plaine de test avec un bois en (21,7). Ce dispositif représente un risque de sortie ; ce n’est pas la reproduction exacte de la capture ni une modification de la carte du jeu.

La V91 choisit réellement une charge dans ce cas. Son estimation immédiate est favorable (rapport 6,4), mais une menace mobile peut refermer les passages. La V91.1 choisit le mouvement natif (23,8) → (23,7) → (22,7), vers la lisière. Les tests exécutent ce mouvement, vérifient son coût et contrôlent l’état natif obtenu. Le cas avec une seule infanterie mobile et la batterie encore présente est également vérifié.

Un autre cas refuse la destination exposée d’une infanterie sortant d’un bois. Les contrôles conservent une salve réelle depuis une position retranchée. Sur la carte originale, l’interception d’une batterie isolée conserve son approche payée puis la charge native à 2 PA. Le résultat de combat reste exactement celui du moteur, vérifié contre un état jumeau.

Un ancien test a également décelé un repli bloqué par la première version de la sécurité. La correction finale conserve le mouvement de dégagement dès le premier constat de double coupure, avec ses PA disponibles, sans prétendre avoir déjà rétabli les deux liaisons. Ce cas fait partie des validations finales ; les essais incomplets précédents ne sont pas comptés.

Les replis d’urgence hérités de V85 sont conservés lorsqu’ils réduisent le risque estimé et gardent une liaison logistique praticable, même si une menace résiduelle subsiste. Les tests couvrent une seconde ligne boisée et un dégagement sans autre case boisée disponible ; la sécurité ne doit pas immobiliser une unité en attendant une destination parfaite.

## Artillerie et déroute

Faire reculer une batterie ou prendre son hexagone ne garantit pas sa déroute. Moral, effectifs, réactions et retraite restent régis par le moteur existant. Cette correction n’impose aucune déroute, aucune perte supplémentaire et aucun bonus de charge. L’IA doit éviter l’engagement lorsque son issue de repli est menacée, y compris si la cible résiste.

## Limites

La projection analyse les mouvements légaux d’ennemis observés ; elle n’explore pas exhaustivement toutes les combinaisons adverses ni des unités cachées. Elle réduit un risque identifié, sans garantir l’absence de tout encerclement. Un repli peut rester impossible si aucun trajet légal n’existe ou si l’unité a déjà dépensé ses PA.

La partie exacte du joueur n’a pas été rejouée, faute de JSON de ce tour. Aucune nouvelle bataille complète de 20 tours n’a été exécutée pour V91.1 : la bataille V91 publiée précédemment concerne son propre code et ne doit pas être présentée comme une validation de cette correction. Aucun essai physique Android ni sur émulateur. Les protections et règles restent identiques à V91 ; le comportement Normal et les scripts prussiens sont conservés.
