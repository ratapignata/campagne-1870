# Tests V86 réellement exécutés

Godot **4.5.1 stable officiel**. Référence V85 : **58 suites / 8 525 contrôles réussis** exécutés avant modification. V86 : **59 suites / 8 555 contrôles fonctionnels réussis**, zéro échec d’assertion final. Le test UI a été repris séparément après nettoyage de sa fermeture ; son résultat n’est compté qu’une fois. Résultats finaux et essais intermédiaires sont distingués ; aucune répétition n’augmente le total.

## Nouveaux cas ciblés

29 contrôles V86 : retranchement réel en forêt puis tir à quatre hexagones ; deux salves natives depuis la position déjà préparée au tour suivant ; conservation de la seule salve restante en village ; réserve silencieuse renforçant réellement le point majeur et gardant son budget de tir, sans retirer les autres défenseurs ; contre-attaque locale favorable et coût 3 PA ; charge contre batterie observée à 2 PA, prévisions restaurant état/occupation/force/PA ; approche payée et sauvegarde/reprise exacte avant une charge réellement exécutée ; refus sous double coupure, avec PA insuffisants, contre cible cachée ou à travers une rivière interdite. Facteurs 0,85/0,75 et absence de protection de la France humaine vérifiés.

Les anciennes suites conservent coûts, réactions, variante B, formations, QG Raoult, renfort adjacent, isolement/reddition, brouillard, sauvegardes/export Android, politiques Normal/Prusse, Graphisme 12, bandeaux et reprise directe sans intro.

Les assertions de protection des tests V82/V84/V85 ont été adaptées aux **15/25 % explicitement demandés**, sans supprimer les vérifications de terrain, aléatoire, dégâts sortants, coûts et sauvegardes. Deux cas V79/V82 qui demandaient auparavant deux tirs depuis un bois non préparé vérifient désormais le retranchement payé puis la salve payée ; les deux salves depuis une position préparée restent testées séparément. Les règles n’ont pas été ajustées pour satisfaire ces tests.

## Incidents détectés et corrigés

La première prévision de charge conservait un ancien réseau de sorties bloquées après la capture simulée : le réseau natif est maintenant recalculé dans la copie, puis toutes les données sont restaurées. Le premier scénario poursuivait aussi son test après un ordre sans trajet : il a été sécurisé pour signaler proprement cet échec de mise au point, qui avait provoqué un délai de 300 secondes.

La première intégration faisait tirer un fantassin avant son déplacement d’écran devant un canon. Le test existant V70 l’a détecté : la couverture réelle de batterie a retrouvé sa priorité, et une préparation prématurée ne bloque plus cet écran. Les cas corrigés passent sans retrait de leur contrôle de protection.

L’interface passait ses 30 contrôles mais signalait parfois deux ressources Ogg à la fermeture. Le test libère désormais explicitement ses quatre flux audio désactivés et laisse finir le serveur audio. Une reprise locale passe sans avertissement ; l’import froid et la fermeture forcée de la scène release peuvent encore le produire. **La fuite audio héritée de production n’est donc pas déclarée corrigée.** Aucun changement audio du jeu.

## Bataille complète

Une nouvelle bataille V86 : **95 unités originales, 20 tours, 40 phases**, 4 923 contrôles natifs et zéro échec. IA prussienne active, observations filtrées, sauvegarde/reprise complète et score aux tours 1/10/20. Comparaison à la V85 complète archivée, dont la protection était de 20 % contre 25 % ici. Ce ne sont pas deux nouvelles batailles exécutées pour V86. Résultats et compromis dans COMPARAISON_IA_V86.md.

## Sources vierges et compatibilité

Archive intermédiaire extraite sans caches, import Godot neuf ; **9 suites / 1 309 contrôles fonctionnels réussis**. Huit suites passent également la classification stricte des sorties ; la neuvième, UI, réussit 30/30 mais reproduit l’avertissement Ogg de fermeture. Les sorties originales sont conservées. Aucun de ces contrôles n’est additionné au total principal.

Les **175 fichiers de fonctionnement et ressources figés** sont vérifiés identiques à cette copie froide et aux sources du runtime complet, sauf le préréglage privé Linux remplacé par le préréglage Android dans le ZIP livré. Les documents et preuves ajoutés ensuite ne changent pas ce code.

L’export personnel V85 a été chargé, sauvegardé dans une copie et relu exactement : **1 373 contrôles réussis**, état et score conservés, original intact. Les anciennes pertes ne sont pas recalculées ; les nouvelles protections s’appliquent seulement aux futurs combats. Aucun fichier personnel ni journal privé n’est publié.

## Conservation, APK et limites

284 fichiers existants de règles, scénarios, anciennes IA, profils, plateformes et ressources restent identiques à V85. La seule modification du moteur est la ligne donnant les protections 15/25 %. Les politiques Normal/Prusse et le scénario sont conservés ; les nouvelles priorités sont sélectionnées pour la France Difficile.

APK release **0.8.86 / code 33**, même paquet/certificat que V85. Signature, version, absence de drapeau debug, structure, CRC et alignement vérifiés. **64 scripts compilés moteur/IA identiques** entre APK et runtime de la bataille complète ; scénario JSON exact et **42 ressources importées identiques** à l’APK V85.

Scène principale release lancée sous Linux headless pendant 90 images : sortie 0, aucune erreur de script, avertissement hérité concernant deux ressources Ogg à la fermeture forcée. Aucun essai physique Android, émulateur, validation tactile matérielle ni benchmark smartphone réalisé. SDK/JDK et modèles d’export sont des outils externes au ZIP.
