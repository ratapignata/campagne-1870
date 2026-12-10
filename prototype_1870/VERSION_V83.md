# V83 — Défense française Difficile

Base complète : V82, commit ea889c62f1f64bb12d2e93465d685d238878ea71. Branche indépendante `v83-france-defence`. Godot 4.5.1. Application 0.8.83, code Android 30, Graphisme 12 et BD 2.

## Trois améliorations de décision, exclusivement pour la France Difficile

### Batteries actives après un repli

Une batterie sans ligne de tir recherche une position réellement productive face aux seuls ennemis observés, avec ravitaillement, commandement préservé lorsqu'il existe, absence d'encerclement et proximité de l'infanterie. La menace d'assaut et le trajet sont contrôlés par les prévisions natives existantes. Une position déjà sûre et productive n'est pas abandonnée pour un meilleur score de placement.

Une position utile peut demander deux activations de déplacement : seul un préfixe légal et payable est exécuté immédiatement. La situation est recalculée après chaque ordre ; aucune cible future ni arrivée ne sont garanties. Atteler, déplacer, mettre en batterie puis tirer sont des actions distinctes payées. Le canon français garde son coût de tir de 3 PA ; aucun second tir gratuit ni munition supplémentaire.

Pour une fuite urgente, une destination sûre offrant une ligne de tir est recherchée avant le repli de secours V82. Si aucune position productive sûre n'existe, les mécanismes de fuite V82 restent disponibles. Les tirs réels gardent leurs priorités V82.

### Sorties de Niederwald avant fermeture

À six hexagones au maximum de l'objectif Niederwald, l'IA peut reconnaître une menace observée de flanc/arrière avant la rupture effective des liaisons, y compris pour la garnison. Elle exige plusieurs adversaires significatifs, une pression supérieure à la défense locale, des sorties réelles réduites et une perspective de fermeture du corridor. Un adversaire frontal isolé ne provoque pas l'évacuation.

Le retrait réutilise les vrais chemins et contrôles de liaison. Une salve de couverture n'est autorisée que si le trajet de retrait reste entièrement payable. Les règles de commandement, ravitaillement, ZOC, déroute et reddition ne changent pas. Une prévision ne rend pas une liaison réelle automatiquement sûre ; un nouvel ordre est toujours réévalué après le mouvement.

### Réserves proches et contre-attaques locales

Une formation disponible et suffisamment forte, sans tir immédiatement disponible, peut gagner une position couverte derrière un objectif menacé. Elle conserve le budget d'une salve. Les garnisons, unités retranchées, escortes désignées, gardes de ravitaillement et lignes de tir des canons sont préservées.

Une contre-attaque locale contre un ennemi désorganisé ou une cavalerie près d'un objectif encore tenu peut passer avant un tir facultatif. La prévision d'assaut existante et sa limite de pertes estimées restent requises. Une approche, un assaut et une réaction défensive sont payés et résolus normalement. Aucune charge ni riposte nouvelle.

## Éléments conservés

- Normal : même politique française V75 que dans V82 et réduction de 5 % des dégâts de tir reçus par cette IA.
- Difficile : réduction de 10 % des dégâts de tir reçus, inchangée. Aucun autre bonus de dégâts, PA, renseignement ou munition.
- Politiques prussiennes inchangées ; Graphisme 12, BD 2, illustrations, animations, bandeaux et commandes inchangés hors libellé de version et texte explicatif de difficulté.
- Moteur et scénario strictement identiques à V82 : source française [5,0] sur la route vers Reichshoffen, carte 30×20, 20 tours, 95 unités et 95 000 Prussiens, objectifs 3/2/1, score 60/20/20.
- Charge 2 PA, Chassepot 4 hexagones, Dreyse 2, canons français/Krupp 6/8 et 3/2 PA. Variante B, ripostes, effectifs, renforts, isolement, reddition, brouillard et coûts conservés. Aucun bouton TIRER ajouté.

## Sauvegardes et installation

Même empreinte de scénario et même format que V82 : aucune nouvelle migration ni donnée obligatoire. Les sauvegardes V82 restent chargeables ; la décision de la France Difficile change lors de ses prochaines activations. Une partie terminée n'est pas rejouée ni recalculée sous les nouvelles décisions. Une nouvelle partie est préférable pour évaluer la V83 depuis le départ.

Même identifiant Android et certificat que V82, code de version augmenté de 29 à 30. L'APK est une compilation release signée pour le prototype ; aucun essai physique Android effectué ici. Ne pas désinstaller l'ancienne application pour effectuer une simple mise à jour et exporter préalablement les parties importantes.

Les résultats et limites des essais réellement exécutés figurent dans TESTS_V83.md et COMPARAISON_IA_V83.md. Cette version ne garantit pas une supériorité dans toutes les situations contre un joueur humain.
