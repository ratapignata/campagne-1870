# V88.1 — Réserve de cavalerie à la lisière orientale de Niederwald

## Demande et cause confirmée
La V88 recherchait une batterie en marche puis rapprochait une réserve de cette cible. Elle ne réservait pas précisément la lisière entre Niederwald et Albrechtshäuser. Une fois arrivée, cette cavalerie pouvait être réaffectée par les décisions générales de l’IA.

## Correction limitée au mode Difficile français
La réserve compte au maximum deux régiments sains et reliés au commandement et au ravitaillement, choisis par proximité de la lisière. Sur la carte actuelle, les postes sont [21,6], [21,7] et [21,8], à l’est du bois et près d’Albrechtshäuser [22,7]. Niederwald reste en [18,6]. Les coordonnées des unités initiales et des renforts ne changent pas.

Les régiments rejoignent ces postes par les déplacements légaux et paient leurs PA. Une route peut permettre d’arriver dans le tour ; un parcours plus coûteux se poursuit au tour suivant. Une fois en place, ils attendent au lieu de repartir vers le centre. Une batterie identifiée en marche dans cet axe devient une cible d’interception ; une batterie identifiée de Schachtmeyer est prioritaire si une charge viable existe. Les prévisions de combat, le coût de charge de 2 PA et les règles de terrain restent ceux de V88. Une observation partielle ne permet pas de déduire le corps ou la mise en batterie cachés.

Le placement reste conditionnel : risque immédiat, liaisons coupées, pertes importantes ou perte de Niederwald libèrent la mission. Les évacuations urgentes et la relève d’infanterie à Niederwald précèdent le placement facultatif. Aucun succès ni maintien de deux cavaliers dans toute partie n’est garanti.

## Périmètre préservé
Normal V75 et sa protection de 15 %, Difficile à 25 %, Graphisme 12, BD 2, moteur de combat, ravitaillement, commandement, isolement, reddition, brouillard, carte et renforts inchangés. Seules les chaînes de version du menu et des exports passent à V88.1 ; le schéma des sauvegardes reste identique.

## Vérifications réellement exécutées
- Godot 4.5.1 officiel : 33/33 contrôles ciblés de la nouvelle réserve (placement par l’IA complète, attente, trajets payés sur un et deux tours, charge native à 2 PA, sécurité, données cachées et sauvegarde/reprise).
- Régression spécifique Niederwald : 18/18 contrôles. Une première tentative donnait priorité au placement de cavalerie devant une relève d’infanterie ; cette régression a été corrigée avant livraison.
- Export utilisateur V88 T3 : chargement natif valide, état complet conservé et fichier original inchangé. Test sur une copie en terminant immédiatement le tour prussien, sans inventer d’ordres humains ; première décision française valide au T4. Ce test ne reproduit pas la capture T5.
- Campagne générale et compilation Android : résultats détaillés dans TESTS_V88_1.md.

Aucune nouvelle bataille complète de 20 tours, aucune reproduction exacte de la partie du joueur au T5 et aucun essai sur appareil Android ne sont revendiqués pour ce correctif.

## Fichiers concernés
- war_engine/ai/french_cavalry_eastern_edge.gd et son UID : placement, attente et interception.
- war_engine/ai/french_hard_v88.gd : insertion dans les priorités du mode Difficile.
- tests/v43/test_cavalry_eastern_edge.gd et son UID : contrôles reproductibles.
- project.godot, export_presets.cfg, war_engine/presentation/main.gd : version 0.8.88.1, code Android 36, nom du menu et des fichiers exportés.
- CORRECTIF_V88_1_CAVALERIE.md, TESTS_V88_1.md : documentation.

La branche v88-cavalry-eastern-edge est distincte de la V88 publiée ; aucun ancien APK n’est remplacé.
