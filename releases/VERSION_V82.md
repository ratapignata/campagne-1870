# V82 — Feu français, protection des batteries et ravitaillement

Base : V81 à 10 %, commit bf0647cb7dd1b3e3b3b1f6aa9a71cb464d736b80. Branche indépendante `v82-france-fire-supply`. Version 0.8.82, code Android 29. Graphisme 12 et introduction BD 2 conservés.

## IA française Difficile

Les tirs d’infanterie légaux à trois et quatre hexagones sont prioritaires sur les mouvements, préparations et récupérations facultatifs. Suppression des refus fondés uniquement sur un dégât attendu inférieur à dix, le faible effectif restant ou un rapport d’échange jugé insuffisant. Les colonnes et formations affaiblies restent soumises à la légalité native du tir. Une unité qui peut payer deux salves peut les utiliser ; aucun PA supplémentaire n’est accordé.

La préparation de combat réutilise le choix de formation V75 lorsqu’une colonne peut payer son changement et garder un vrai tir ; si seuls les PA du tir restent, celui-ci n’est pas annulé.

À courte portée, en terrain protecteur, creuser puis tirer reste possible lorsque les PA permettent les deux. Le creusement ne consomme jamais les derniers PA d’un tir disponible. Les relèves confirmées, sorties urgentes de double coupure/encerclement, protections des batteries et reprises d’objectifs favorables restent prioritaires. Une salve de couverture n’est proposée que si le vrai trajet de retrait reste payable après elle.

Les canons prennent un tir légal même avec faible rendement ou munitions faibles, au lieu d’une récupération facultative. Le malus existant de munitions reste appliqué. Une batterie attelée doit payer sa mise en batterie ; le canon français conserve trois PA par tir et ne reçoit pas un second tir gratuit.

Un écran d’infanterie n’est proposé par la nouvelle logique que si son déplacement payé ferme réellement une approche ennemie permettant mouvement puis assaut, sans masquer la ligne de feu du canon. Les autres écrans de protection existants sont conservés. Quand une fuite est nécessaire, elle passe avant le tir ; un dernier tir reste possible si aucune protection ou retraite payée et sûre n’a été trouvée. Les prévisions utilisent uniquement les unités observées et le budget de mouvement public, sans connaître les PA ou positions des ennemis cachés.

L’approche assignée vers Wœrth est poursuivie, tant qu’elle reste légale et défendable, même si un repérage interrompt le mouvement et révèle une cible. Les tirs ne doivent pas consommer le budget nécessaire pour finir d’occuper le village. Aucun empilement ni téléportation.

## Source française sur la route vers Reichshoffen

La source passe de [11,1] à **[5,0]**, coordonnées internes. Cette case forestière est l’extrémité de la route existante 5–35 et correspond au `arrow_cell` du libellé « Vers Reichshoffen ». La même composante routière dessert Frœschwiller et Wœrth ; le ravitaillement peut toujours emprunter les autres terrains autorisés. Les formations françaises présentes au départ restent ravitaillées.

Ce déplacement s’applique au scénario dans les deux difficultés, que la France soit humaine ou IA. Aucun terrain, route, pont, rivière, objectif, texte ou flèche cartographique n’est déplacé. La nouvelle source reste vulnérable aux règles existantes d’occupation, de ZOC et d’interdiction ; elle ne devient pas invulnérable.

## Normal et résistance au tir

La politique française du Normal reste la V75. À la demande du joueur, elle reçoit désormais **5 % de dégâts de tir de moins**. Le Difficile conserve **10 %**. Ces réductions concernent l’IA française contre un joueur prussien dans le scénario V43 ; la France jouée par le joueur ne reçoit pas ce bonus. Le Normal n’est donc plus strictement identique à une ancienne partie V75 : source et résistance sont les changements communs autorisés.

Le facteur s’applique avant arrondi et plafonnement aux effectifs, à tous les types français recevant balles ou obus, y compris ripostes et salves défensives. Dégât minimal d’un soldat conservé. Les coefficients de corps à corps et conditions des réactions ne changent pas. Les réductions sont annoncées dans le menu et l’aide ; les exports JSON indiquent version, build et facteur réel.

## Règles et présentation conservées

Charge 2 PA ; infanterie, cavalerie et artillerie 4 PA de base ; assaut standard 3 PA ; tir français 3 PA, Krupp 2 PA ; portées Chassepot 4, Dreyse 2, canons 6/8 ; variante B 0,90 ; réactions, commandement, isolement, reddition, munitions, effectifs et renforts inchangés. 20 tours, carte 30 × 20, objectifs 3/2/1 et score 60/20/20 conservés. Politiques prussiennes, Graphisme 12, BD 2, pions et animations conservés ; aucun bouton TIRER.

## Sauvegardes

Le contenu des sauvegardes n’ajoute aucun champ obligatoire. Le scénario change d’empreinte à cause de la source : l’ancienne empreinte V81 `c1b927a7c29e8a63b403df53ea6ecd00c06a0794b7fcaa8c7bd8cd8191a3faa1` est explicitement acceptée. Les anciennes parties utilisent ensuite la nouvelle source et les règles de difficulté V82, sans réécriture des tirs et pertes passés. La migration d’une partie terminée conserve son dénominateur de durée et son score.

Une nouvelle partie est préférable pour évaluer l’ensemble de la V82 depuis le départ. Le chargement d’une partie terminée ne rejoue pas la bataille sous les nouvelles règles. Les fichiers personnels de validation ne figurent pas dans l’archive.
