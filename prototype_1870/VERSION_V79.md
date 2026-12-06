# V79 — défense française Difficile, Graphisme 12 et BD 2

Base : V78, commit local 27f6c5a. Branche dédiée : v79-france-defense.

## Décisions françaises Difficile

1. QG et replis : destination latérale, proximité d’une escorte et couverture du groupe de commandement ; le nouveau classement ne récompense pas une destination simplement située au bord arrière. Une pénétration arrière observée peut déclencher l’alerte d’une formation de réserve avant la première rupture effective d’une liaison. Les garnisons d’objectifs gardent leurs propres règles de maintien et de relève.
2. Batteries : évacuation native des batteries menacées avant la dépense de leurs PA de tir, y compris à effectif complet. Recherche d’une marge de sécurité supplémentaire et d’une vraie ligne de tir pour les batteries sans escorte proche. Un attelage, le mouvement et la remise en batterie restent payants et revalidés.
3. Wœrth : occupation du village réel à deux étoiles par une réserve saine et connectée si le village est vacant et tenable. Aucun autre objectif occupé n’est dépouillé. Les relèves V78 restent en place, ainsi que le retranchement des garnisons fraîches. Une reprise immédiate et favorable d’un objectif reste prioritaire sur une salve ordinaire.
4. Infanterie : des salves légales et suffisamment productives passent avant les déplacements facultatifs. Une formation non retranchée en terrain découvert peut contribuer si elle ne doit pas se retirer et si la riposte estimée reste acceptable. Deux salves utilisent toujours les quatre PA existants. Une réserve couverte garde sa dernière salve quand le retranchement consommerait tout son budget ; lorsqu’elle peut payer les deux, elle peut se retrancher puis tirer. Les garnisons fraîches restent une exception défensive. Même avec des munitions réduites, une occasion encore suffisamment productive peut précéder la récupération native, en conservant sa pénalité de puissance.

Les réserves silencieuses peuvent rejoindre une position couverte offrant une vraie perspective de tir. Ce placement conserve les garnisons, les gardes et la dernière escorte naturelle d’un QG ou d’une batterie. Il paie le mouvement et ne crée aucun tir gratuit : le feu peut n’être possible qu’à l’activation suivante.

Une formation qui doit déjà effectuer un court repli peut tirer avant de partir si ses PA paient encore le parcours complet et si la riposte estimée reste limitée. Le repli est recalculé après le tir ; la V79 n’annule aucune conséquence d’un combat natif.

Les dégagements de lignes de tir des canons et les déplacements d’escorte précèdent les tirs d’infanterie facultatifs : ces priorités ont été restaurées après détection d’un conflit pendant les tests.

## Préservation

Le Normal français reste la politique V75 gelée, avec ses sept modules et son profil inchangés. Les deux politiques prussiennes sont conservées. Graphisme 12, BD 2, scénario, effectifs, arrivées, géographie, armes, portée, dégâts, PA, ripostes, commandement, ravitaillement, isolement, reddition, vingt tours et score 60/20/20 restent identiques à V78.

Le Chassepot conserve quatre hexagones, le Dreyse deux ; la charge conserve deux PA. Aucun bouton TIRER ajouté. Aucun champ de sauvegarde obligatoire ajouté.

## Compatibilité et distribution

Version application 0.8.79, code Android 25. Identifiant et signature de prototype identiques à V78, pour une mise à jour par-dessus l’application existante. Les anciennes sauvegardes gardent leur format et leur empreinte de scénario. Les règles natives n’ont pas été modifiées.

Les changements de présentation se limitent aux mentions V79 et au nom du fichier exporté. Les préférences nouvelles de décision sont isolées dans french_hard_v79.gd, french_plan_v79.gd et french_rifle_positions.gd ; tactical_ai.gd les appelle uniquement pour la France Difficile du scénario régimentaire.

Consulter TESTS_V79.md et COMPARAISON_IA_V79.md pour les mesures réellement exécutées et leurs limites. Aucun test sur téléphone ni émulateur Android effectué.

## Résultat expérimental à retenir

La V79 reste une version d’essai, distincte du Normal V75. Dans les deux secteurs à 21 unités, les pertes prussiennes et le score français augmentent, et les deux batteries françaises survivent. Frœschwiller tombe un à deux tours plus tard. Le nombre de salves françaises reste inférieur au Normal : 136 contre 157, et 137 contre 150. La tenue de Wœrth ne progresse pas dans ces secteurs.

Deux secteurs à 26 unités éprouvent aussi les réserves et une pression ennemie supplémentaire. Leurs mesures sont incluses intégralement dans COMPARAISON_IA_V79.md. Les résultats restent contrastés : ni une augmentation globale des salves ni une difficulté supérieure dans toutes les situations ne sont validées. La priorité de survie peut encore réduire excessivement la contribution au feu.

Code de décision final : 92a87bd. Les tests comparent les références et les candidats remplacés séparément de la version livrée. Aucun bonus de combat ou de renseignement ajouté pour obtenir artificiellement davantage de pertes.
