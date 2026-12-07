# V81 — Résistance française au feu : 10 %

Base : V80, commit 0070acefe0adedd0d55b25fb573874a985130fb2. Branche indépendante `v81-france-resistance`. La V80 et ses livrables restent conservés.

## Modification autorisée

À la demande explicite du joueur, les unités de l’IA française reçoivent un facteur 0,90 sur les dégâts des tirs ennemis quand le joueur est prussien et la difficulté Difficile, dans le scénario V43. Ce réglage expérimental est affiché dans la description de difficulté et dans l’aide. Il constitue une modification explicite d’équilibrage, sans prétention à une justification historique.

Le facteur s’applique au calcul avant arrondi à un soldat et avant plafonnement aux effectifs restants. Il se cumule multiplicativement avec les effets existants du terrain, de la formation et du retranchement. Un dégât minimal d’un soldat subsiste : il ne s’agit donc pas de garantir exactement 10 % de pertes en moins dans chaque petit échange ou sur une bataille complète.

Les balles et obus sont concernés, ainsi que les tirs de riposte et les salves défensives avant un assaut. Tous les types d’unités françaises peuvent recevoir cette protection. Les conditions, budgets et coefficients propres des ripostes restent identiques ; leur résultat est réduit uniquement lorsque la cible est française dans ce mode. Les formules de pertes de corps à corps, les charges et leurs coûts ne changent pas. Une salve défensive moins meurtrière peut toutefois modifier indirectement le résultat d’un assaut.

## Défense tactique conservée

Les décisions de la V80 sont conservées : garnisons, relèves, retranchements, protection des batteries et de l’entrée de ravitaillement. Aucun module d’IA ni profil n’a été modifié pour cet essai. L’amélioration globale de la défense face à un joueur humain reste à mesurer.

Normal conserve la V75, y compris les calculs de dégâts. La protection ne s’applique ni au joueur français ni aux Prussiens, ni aux autres scénarios. Les observations de planification transportent uniquement le facteur public du véritable mode : les contrôleurs Normal qui renomment leur copie interne en « hard » ne peuvent pas activer la réduction par erreur.

Graphisme 12 et BD 2, carte, unités, renforts, portée Chassepot 4/Dreyse 2, canons 6/8, coûts, munitions, commandement, ravitaillement, isolement, reddition, 20 tours et score 60/20/20 sont conservés. Le moral n’a aucun bonus supplémentaire ; des pertes moindres peuvent naturellement retarder sa dégradation.

## Sauvegardes

Aucun nouveau champ persistant, format ou changement de l’empreinte du scénario. Les anciennes sauvegardes restent lisibles ; leurs positions, pertes passées et événements ne sont pas réécrits. Si une ancienne partie Difficile du joueur prussien est poursuivie dans la V81, ses prochains tirs contre la France utilisent la réduction. Pour une comparaison propre, commencer deux nouvelles parties dans des conditions identiques. Les sauvegardes personnelles ne sont pas incluses dans les sources.

## Limites

Les tests confirment le calcul et les règles conservées, pas une victoire ou une durée de résistance garantie. Aucune nouvelle bataille chronologique complète de 95 unités et 20 tours ni aucun test physique Android n’a été effectué pour la V81. Les mesures de simulations V80 incluses dans l’historique ne sont pas des simulations V81.

## Révision à 10 %

La révision demandée conserve le nom 0.8.81 ; le code Android passe de 27 à 28 pour permettre la mise à jour. Branche `v81-france-resistance-10pct`, base V81 à 5 % : commit 8373079. Les anciens APK et ZIP V81 à 5 % sont conservés séparément.

Les prochains exports JSON indiquent `build_code: 28` et le facteur réel `french_fire_received_factor` dans `export_info` (0,90 dans le mode concerné, 1,00 ailleurs). Le contenu de sauvegarde et son format restent inchangés. Cette métadonnée permet de reconnaître la révision utilisée lors d’une analyse de partie.
