# Tests V79 réellement exécutés

Godot 4.5.1 stable officiel. Code de jeu final : c1c01b4 ; base V78 : 27f6c5a. Aucune opération distante pendant la préparation.

## Réussis

- Campagne de non-régression : 50 suites validées, 7387 contrôles, aucun échec final. La campagne complète a été exécutée sur 4cc1e4d ; après le dernier changement limité à la priorité de récupération des fusiliers, les six suites françaises concernées ont été réexécutées sur c1c01b4 (518 contrôles). Les règles, graphismes, politiques Normal et prussiennes sont inchangés octet pour octet par ce dernier changement. Le tableau détaillé et les sorties finales sont dans tests/results/v79/regression.json.
- Le nouveau test V79 compte 27 contrôles : deux vraies salves avec quatre PA ; tir avec la pénalité de munitions 0,65 ; conservation du dernier tir d’une réserve ; retranchement puis tir lorsque les deux sont payables ; repli latéral d’un QG, sauvegarde des occupations amies pendant les prévisions ; attelage et repli payants d’une batterie intacte ; occupation native de Wœrth ; préservation des deux autres garnisons ; contre-attaque favorable ; reprise et absence de renseignements cachés.
- Copie des sources sans cache de jeu préalable : quatre suites validées (2587 contrôles), dont les 27 contrôles V79, la parité Normal V75, le contrat Graphisme 12 et la reprise directe sans BD.
- Compatibilité de l’export personnel V78 T20 : 1 248 contrôles de chargement, intégrité, conservation des effectifs, événements et score ; état complet identique après sauvegarde puis rechargement d’une copie. Original conservé intact. Le test ne rejoue pas la bataille et ne fait pas agir une partie déjà terminée.
- Phase française complète du checkpoint T8, 95 unités déclarées : 146 contrôles, zéro échec, 20 salves et 2 tirs de canon. Un seul demi-tour, pas vingt tours complets du scénario à 95 unités.
- Sept simulations de secteurs réellement terminées : deux références V75, une V78 et quatre candidats V79, vingt tours chacun, 21 unités et adversaire actif. Les deux candidats de développement sont explicitement distingués des deux parties de la version livrée. Initialisation identique au sein de chaque comparaison ; tous les ordres ont été payés et exécutés par le moteur.
- Contrôle d’intégrité : 256 fichiers de fonctionnement V78 restent identiques. Quatre fichiers existants changent seulement pour le branchement français Difficile ou les mentions de version ; deux modules de décision sont ajoutés. Scénario, armes, arrivées, géographie, règles natives, Graphisme 12, BD 2 et sept modules Normal V75/profil conservés.
- Export Android release compilé depuis la copie des sources vérifiée, APK ZIP vérifié, signature et alignement vérifiés, code25, version0.8.79, même paquet et certificat de prototype que V78. Présence des nouveaux scripts compilés et des ressources Graphisme 12/BD2 vérifiée.

## Échecs rencontrés et corrigés pendant la mise au point

La priorité de tir initiale empêchait certains fantassins de dégager une ligne de canon ou de rejoindre leur écran. Les tests V70/V70.1 l’ont détecté ; ces mouvements sont redevenus prioritaires. Le retranchement des nouvelles garnisons de Wœrth a été conservé après l’échec du test V70.2. Les scénarios de compatibilité sans liaisons strictes suivent leur ancienne politique. Les suites concernées passent après correction ; leurs assertions d’origine n’ont pas été assouplies.

Le premier candidat mesuré augmentait la survie des batteries, mais diminuait le total de salves. La préférence supplémentaire pour récupérer des munitions a donc été retirée. Les rapports complets avant/après sont conservés dans le dossier des simulations.

## Avertissement de fermeture et limites

Le lancement natif headless atteint le menu. Un arrêt forcé très court avec la musique active peut laisser deux ressources Ogg/Vorbis en cours de lecture et produire un avertissement ObjectDB. Le même phénomène a été reproduit sur les sources V78 identiques à la livraison précédente. Les tests d’interface qui arrêtent explicitement le lecteur avant de libérer la scène passent. Aucun changement audio hors périmètre n’a été introduit.

Aucun essai sur téléphone physique ni émulateur Android. Pas de nouvelle bataille complète à 95 unités sur vingt tours pendant cette validation ; seules les simulations de secteur atteignent vingt tours. Pas de garantie universelle de difficulté ou de prise/tenue d’un objectif à un tour imposé. L’export final ne contient pas les ordres humains intermédiaires nécessaires pour rejouer exactement la partie personnelle.
