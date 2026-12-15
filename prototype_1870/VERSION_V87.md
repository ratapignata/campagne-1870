# V87 — Positions préparées et stabilité des batteries

Base V86 complète `3c74d3a77c5c10dcc52bf6360a7431267df71151`, branche indépendante `v87-prepared-fire`, Godot 4.5.1 officiel. Version Android 0.8.87 / code 34. Graphisme 12 et BD 2 conservés.

## France Difficile

Les fantassins préparent les postes en bois et village proches d’un objectif tenu ou d’une batterie amie, même avant l’arrivée de l’ennemi à six hexagones. Le poste doit être viable : moral stable, liaisons présentes, absence d’encerclement et de besoin réel de retrait. Une garnison ou un écran qui doit encore rejoindre son poste n’est pas immobilisé. Les relèves nécessaires, soutiens critiques, corridors et sorties urgentes gardent priorité.

Le retranchement est réellement payé 2 PA. Si une cible est déjà disponible, le budget d’une salve doit rester disponible ; avec les seuls 2 PA restants, l’unité tire. Une colonne en contact conserve la priorité de formation de combat. Les postes déjà retranchés et tenables des unités suffisamment fortes ne sont plus quittés pour un simple mouvement facultatif d’affectation. Les petites garnisons nécessitant une relève et les régiments affaiblis restent libérés.

Une batterie productive, stable, encore au-dessus de la moitié de ses servants, reliée et sans danger réel n’est plus déplacée uniquement parce qu’elle a subi des pertes anciennes importantes. Elle peut continuer à tirer. Les équipages à moitié ou davantage détruits, les vraies approches d’assaut, les menaces de feu importantes et les coupures conservent leurs traitements de mise à l’abri. Une batterie silencieuse reste autorisée à rechercher une position utile. Une position de tir viable ne déclenche plus de dérive facultative après épuisement du budget de tir.

Seuls les candidats de déplacement facultatif sont écartés. Le planificateur réutilise son analyse de la position sans relancer une recherche complète après chaque refus. Aucun PA, état « terminé », effectif ou drapeau de l’unité réelle n’est modifié. Les autres unités peuvent encore agir. Les contre-attaques réelles, approches de cavalerie et retraites urgentes ne sont pas assimilées à ces déplacements facultatifs.

Les charges de cavalerie V86 contre une artillerie observée sont conservées : approche payée, réserve des 2 PA de charge, rapport de forces et pertes prévus, liaisons et sorties après capture, puis nouvelle validation de la cible après mouvement ou reprise. Aucun mouvement gratuit et aucune charge au travers d’un terrain interdit. Le brouillard et l’interdiction sous double coupure restent appliqués.

## Normal et règles conservées

**Normal : politique V75 et protection au tir de la France IA de 15 %, inchangées par rapport à V86. Difficile : protection 25 %, inchangée.** La France humaine ne reçoit pas cette protection et les tirs français n’ont aucun bonus de dégâts. Les politiques prussiennes sont conservées.

Le moteur de règles complet est identique à V86 : charge 2 PA, assaut 3, retranchement 2, Chassepot 4 et Dreyse 2 hexagones, canons français/Krupp 6/8 et tirs 3/2 PA, variante B 0,90, ripostes, commandement, ravitaillement, isolement, déroute et reddition. Carte 30 × 20, 20 tours, score 60/20/20, objectifs Frœschwiller 3 / Wœrth 2 / Niederwald 1, effectifs/renforts et correction Raoult inchangés. Aucun bouton TIRER. Aucun changement de carte, de rendu, d’animation ou de commandes.

## Sauvegardes et limites

Format et empreinte de scénario identiques. Les états et pertes passés sont conservés ; l’IA applique ses nouvelles priorités aux décisions futures. Pas de nouveau champ obligatoire. Même paquet et certificat Android de prototype que V86 ; installer comme mise à jour sans désinstaller. Une partie nouvelle est conseillée pour évaluer la version.

Les résultats réellement obtenus figurent dans COMPARAISON_IA_V87.md. Une possibilité ajoutée au planificateur ne constitue pas, à elle seule, une hausse démontrée des tirs ou une meilleure défense globale. L’avertissement audio hérité de deux ressources Ogg peut encore apparaître à la fermeture des tests UI ; la production audio n’a pas été modifiée. Aucun essai physique Android ou émulateur revendiqué.
