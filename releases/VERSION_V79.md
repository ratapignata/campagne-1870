# V79 — défense française Difficile, Graphisme 12 et BD 2

Base : V78, commit local 27f6c5a. Branche dédiée : v79-france-defense.

## Décisions françaises Difficile

1. QG et replis : destination latérale, proximité d’une escorte et couverture du groupe de commandement ; le nouveau classement ne récompense pas une destination simplement située au bord arrière. Une pénétration arrière observée peut déclencher l’alerte d’une formation de réserve avant la première rupture effective d’une liaison. Les garnisons d’objectifs gardent leurs propres règles de maintien et de relève.
2. Batteries : évacuation native des batteries menacées avant la dépense de leurs PA de tir, y compris à effectif complet. Recherche d’une marge de sécurité supplémentaire et d’une vraie ligne de tir pour les batteries sans escorte proche. Un attelage, le mouvement et la remise en batterie restent payants et revalidés.
3. Wœrth : occupation du village réel à deux étoiles par une réserve saine et connectée si le village est vacant et tenable. Aucun autre objectif occupé n’est dépouillé. Les relèves V78 restent en place, ainsi que le retranchement des garnisons fraîches. Une reprise immédiate et favorable d’un objectif reste prioritaire sur une salve ordinaire.
4. Infanterie : des salves légales et suffisamment productives passent avant les déplacements facultatifs. Une formation non retranchée en terrain découvert peut contribuer si elle ne doit pas se retirer et si la riposte estimée reste acceptable. Deux salves utilisent toujours les quatre PA existants. Une réserve couverte garde sa dernière salve quand le retranchement consommerait tout son budget ; lorsqu’elle peut payer les deux, elle peut se retrancher puis tirer. Les garnisons fraîches restent une exception défensive. Même avec des munitions réduites, une occasion encore suffisamment productive peut précéder la récupération native, en conservant sa pénalité de puissance.

Les dégagements de lignes de tir des canons et les déplacements d’escorte précèdent les tirs d’infanterie facultatifs : ces priorités ont été restaurées après détection d’un conflit pendant les tests.

## Préservation

Le Normal français reste la politique V75 gelée, avec ses sept modules et son profil inchangés. Les deux politiques prussiennes sont conservées. Graphisme 12, BD 2, scénario, effectifs, arrivées, géographie, armes, portée, dégâts, PA, ripostes, commandement, ravitaillement, isolement, reddition, vingt tours et score 60/20/20 restent identiques à V78.

Le Chassepot conserve quatre hexagones, le Dreyse deux ; la charge conserve deux PA. Aucun bouton TIRER ajouté. Aucun champ de sauvegarde obligatoire ajouté.

## Compatibilité et distribution

Version application 0.8.79, code Android 25. Identifiant et signature de prototype identiques à V78, pour une mise à jour par-dessus l’application existante. Les anciennes sauvegardes gardent leur format et leur empreinte de scénario. Les règles natives n’ont pas été modifiées.

Les changements de présentation se limitent aux mentions V79 et au nom du fichier exporté. Les préférences nouvelles de décision sont isolées dans french_hard_v79.gd et french_plan_v79.gd ; tactical_ai.gd les appelle uniquement pour la France Difficile du scénario régimentaire.

Consulter TESTS_V79.md et COMPARAISON_IA_V79.md pour les mesures réellement exécutées et leurs limites. Aucun test sur téléphone ni émulateur Android effectué.

## Résultat expérimental à retenir

Les deux tests de secteur de la version livrée augmentent les pertes prussiennes et le score français, et conservent leurs deux batteries. Frœschwiller tombe un à deux tours plus tard. Le nombre de salves françaises reste toutefois inférieur au Normal (136 contre 157 ; 137 contre 150). L’objectif d’augmenter leur volume global n’est donc pas encore validé, malgré les nouvelles priorités de tir. La tenue de Wœrth ne progresse pas dans ces secteurs. Les autres résultats et limites sont détaillés dans le rapport comparatif.
