# V84 — Soutien français, batteries et seconde ligne

Base : V83 complète, commit `99c187d54f843652b834bcc2fc48c462d1495472`. Branche indépendante `v84-france-defence`. Godot 4.5.1 officiel. Version 0.8.84/code Android 31. Graphisme 12 et introduction BD 2 conservés.

## Réglages explicitement demandés

La France IA reçoit désormais 10 % de pertes de tir de moins en Normal (facteur 0,90) et 20 % en Difficile (0,80), au lieu de 5 % et 10 %. Même périmètre que V83 : scénario V43, joueur prussien ; la France humaine et les Prussiens ne reçoivent pas ce bonus. Application avant arrondi et plafonnement aux effectifs ; dégât minimal conservé. Balles, obus et salves défensives sont concernés. Les coefficients de corps à corps et les conditions/budgets de réaction restent inchangés.

Le menu et l’aide annoncent ces valeurs. Le Normal garde sa politique V75 : seul son facteur de protection change, avec les conséquences normales sur ses estimations de risque et sur les combats.

## France Difficile : trois corrections de décision

### 1. Soutien et relève de Wœrth

Une garnison pouvait subir un feu concentré sans recevoir un soutien assez tôt. V84 peut préparer un soutien proche lorsque les pertes connues et le feu prévisible des ennemis observés menacent de dépasser le seuil de pertes importantes existant. La réserve gagne une position couverte en conservant un budget de tir, sans retirer les défenseurs déjà sur les autres objectifs ni les protections de batterie et de ravitaillement.

Une garnison usée peut être relevée par un régiment plus frais et plus fort, même si celui-ci ne satisfait pas l’ancien minimum de 1,5 fois l’effectif restant. Les deux déplacements sont séparés, payés et vérifiés. Le défenseur quitte d’abord l’hexagone seulement si un remplaçant peut réellement l’atteindre ; il ne bloque pas son trajet. La mission de la case vacante est recalculée pour un régiment sain plutôt que renvoyer automatiquement le défenseur usé. La relève peut se poursuivre après sauvegarde/rechargement sans nouveau champ obligatoire ni téléportation.

### 2. Protection et contribution des batteries

Une contre-attaque défensive favorable peut précéder l’évacuation du canon menacé. Elle conserve la prévision d’assaut, sa borne de risque et ses vrais coûts. Les écrans réels, tirs de couverture et refuges de V83 restent disponibles.

Une destination rapprochant le canon de l’ennemi à portée de tir doit conserver une infanterie proche en avant du canon. Le contrôle porte aussi sur l’ordre final venant de l’ancien planificateur de secours, afin que celui-ci ne contourne pas la protection. Une exclusion temporaire ne modifie que la copie de planification ; les vrais PA et indicateurs de l’unité restent intacts.

Une batterie éloignée peut toujours avancer par étapes hors de sa portée pour rejoindre ses soutiens. Une position sûre déjà productive est conservée. Si aucune fuite sûre n’est proposée, une salve légale reste possible ; aucun tir gratuit, déploiement gratuit ou changement de portée. Un tir français coûte toujours 3 PA.

### 3. Seconde ligne utile et contre-attaques locales

Une unité réellement menacée cherche d’abord un repli court vers une position couverte proche d’un objectif encore tenu, avec sorties et liaisons praticables. Elle préserve un budget de feu lorsque possible. Les retraits de secours plus longs restent disponibles si aucun emplacement local sûr n’existe ; une unité condamnée n’est pas forcée à rester.

Une opportunité favorable près d’un objectif récemment perdu peut être retenue avant que les tirs facultatifs consomment le budget d’approche et d’assaut. Les garnisons ne sont pas retirées pour cette action et les règles normales de réaction, d’occupation, de retraite et de combat s’appliquent.

## Conservation du jeu

Moteur de combat inchangé hors du facteur de tir demandé ; scénario et empreinte identiques à V83, sans déplacement de terrain, objectif, route, pont ou rivière. Source française [5,0] vers Reichshoffen conservée. Carte 30 × 20, 95 unités déclarées et 95 000 Prussiens ; renforts et correction du QG Raoult conservés.

20 tours, score 60/20/20, objectifs Frœschwiller 3/Wœrth 2/Niederwald 1. Charge 2 PA, assaut 3 PA, aménagement 2 PA, 4 PA de base ; Chassepot 4 hexagones, Dreyse 2, canons 6/8 ; tir des canons français 3 PA/Krupp 2 PA, variante B 0,90, munitions, ripostes, commandement, ravitaillement, isolement et reddition conservés. Pas de bouton TIRER.

Les politiques prussiennes, le Graphisme 12, la BD 2, les illustrations, animations et commandes existantes sont conservés. Le titre et les métadonnées d’export portent V84/code 31.

## Sauvegardes et installation

Même format et même empreinte de scénario que V83 : aucune migration nouvelle. Les pertes, positions et événements anciens ne sont pas recalculés ; les nouveaux facteurs et décisions s’appliquent aux actions futures. Une partie terminée reste terminée avec son score. Une nouvelle partie est préférable pour mesurer l’ensemble de V84.

APK signé avec le même paquet et certificat que V83, code augmenté de 30 à 31 : installation comme mise à jour, sans désinstallation. Les sources nécessitent Godot 4.5.1 ; SDK/JDK et modèles d’export sont des outils externes, non inclus dans l’archive.

Lire TESTS_V84.md et COMPARAISON_IA_V84.md pour les résultats réels et leurs limites. Aucun essai physique Android n’est revendiqué.
