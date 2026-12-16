# Tests V88 réellement exécutés

Godot 4.5.1 officiel. Référence ciblée avant modification : 5 suites /253 contrôles réussis.

Régression finale : **63 suites, 8 709 contrôles fonctionnels réussis**, zéro échec d’assertion. **62 suites strictes**. Le test UI réussit ses 30 contrôles mais reproduit l’avertissement hérité de deux ressources encore utilisées à la fermeture. L’avertissement de fermeture hérité reste connu des essais antérieurs ; aucune correction de production audio n’est revendiquée. Les répétitions ne gonflent pas ce total principal.

## Nouveaux contrôles et incidents de développement

39 contrôles V88 : prévision ennemie avec 4 PA natifs et restauration complète de l’observation ; maintien face à un adversaire frontal isolé ; deux salves réellement payées et préparation + tir à quatre hexagones ; retranchement réel de la garnison de Wœrth ; dégagement par étapes vers la source, dont un cas où les deux liaisons restent réellement coupées après le premier mouvement payé ; arrivée puis retranchement d’un écran forestier ; canon productif effectuant son tir de 3 PA ; approche et charge réelle contre artillerie à 2 PA, interdiction sous double coupure ; mouvement payé de réserve vers une batterie observée en marche ; regroupement effectif d’un survivant très affaibli au tour 13 et absence avant ce tour ; mouvement de QG restaurant deux liaisons natives ; sauvegarde/reprise et décision déterministe ; brouillard ; protections 15/25 %.

Quatorze contrôles d’interception et 74 contrôles du cas de réserve de Wœrth sont inclus dans la régression finale. L’interception exécute prépositionnement → activation suivante → sauvegarde/reprise → approche payée → charge contre une batterie de Schachtmeyer demeurée attelée. Le cas Wœrth rejoue les ordres natifs enregistrés du premier tour d’un benchmark complet de 95 unités puis vérifie que le régiment central frais rejoint une position de relève au lieu des bois éloignés.

Le secteur synthétique complémentaire exécute huit tours 6–13 contre des itinéraires de débordement préprogrammés, en contrôlant chaque ordre natif des deux politiques. Il reste distinct des batailles complètes. Une première mise au point du pilote avait démarré au tour 1 au lieu du 6 annoncé ; ce résultat a été écarté, le début et les 16 phases ont reçu des contrôles explicites, puis le secteur a été relancé. Un appel ultérieur du pilote depuis le runtime exporté a échoué parce que celui-ci exclut les classes de test ; le secteur final est lancé depuis le projet source avec Godot 4.5.1, et cet échec de lancement n’est pas compté comme une réussite.

Les premières versions des priorités ont échoué à préserver certains dégagements, relèves, soutiens, dégagements de lignes de tir, reconnexions de batteries et contre-attaques. Les anciennes suites ont identifié ces régressions. Un premier essai complet en cours a ensuite révélé Wœrth perdue au tour 6 au lieu du 10 : l’affectation forestière recrutait trop loin et privait la ville de son régiment de relève. Le recrutement a été limité aux troupes locales dans les trois hexagones de Niederwald, avec un test de régression sur l’état réel avant la mauvaise décision. Les deux essais V88 partiels ont été arrêtés et exclus des batailles complètes. Deux autres essais partiels ont ensuite révélé une dispersion de la cavalerie : deux réserves étaient sélectionnées pour chaque batterie, ce qui permettait de recruter beaucoup plus de deux régiments au total. La sélection a été plafonnée globalement et stabilisée pour le secteur tenu de Niederwald ; six contrôles supplémentaires couvrent plusieurs batteries, un mouvement réellement payé, la stabilité du groupe malgré le déplacement et les PA dépensés, ainsi que la fin du prépositionnement quand le secteur est perdu. Un premier lancement de cette nouvelle fixture avait laissé le troisième cavalier inactif par défaut ; les trois cavaliers y sont maintenant explicitement activés pour éprouver le défaut. Ces deux essais ont également été arrêtés. Quatre préversions partielles sont donc exclues de la validation finale, sans être comptées comme des batailles complètes. Les deux batailles finales ont été relancées depuis le tour 1 sur le code plafonné. L’ordre V87 a été rétabli, avec des insertions limitées pour les nouveaux comportements ; les assertions existantes ont été conservées. Des essais de mise au point interrompus ou arrivés au délai de test après une action inattendue ne sont pas comptés comme réussis.

Un test positif de regroupement a identifié qu’un ancien prédicat d’écran excluait les unités sous 35 % de leur effectif. Les fonctions de dégagement/regroupement utilisent maintenant une classification incluant aussi ces survivants ; l’aptitude à tenir un écran reste distincte. Le placement forestier ne détourne pas une garnison assignée. Une première coupure non étayée par une menace visible ne vide pas immédiatement un point majeur retranché ; les alertes et conséquences natives suivantes restent actives.

## Batailles complètes

Deux nouvelles V88, chacune 95 unités originales, 20 tours, 40 phases, IA prussienne active, observations filtrées, contrôle de chaque ordre/état et sauvegardes/reprises exactes aux tours 1/10/20. Une nouvelle V87 témoin de 40 phases est exécutée en style 0 ; la référence style 1 V87 est archivée. Total : trois nouvelles batailles et une référence archivée, quatre comparées. Mêmes états initiaux, règles et protection à 25 % dans chaque paire. Les compteurs natifs et mesures figurent dans COMPARAISON_IA_V88.md et les preuves JSON ; ils ne sont pas ajoutés au total principal de régression.

## Projet extrait sans caches

Archive intermédiaire complète extraite dans un dossier vierge puis importée. **12 suites /2 905 contrôles fonctionnels réussis**, 11 suites strictes. Avertissement UI de fermeture dans cette exécution : oui. Les 183 fichiers figés de fonctionnement et ressources sont identiques à la copie testée ; les documents et preuves ajoutés ensuite ne modifient pas le code.

## Sauvegarde réelle et intégrité

La sauvegarde V87 T10 fournie est validée et relue par le moteur natif V88 : état complet conservé, fichier original inchangé. Sur une copie seulement, le tour prussien est terminé immédiatement sans inventer d’ordre humain, puis une décision française est choisie et exécutée légalement. Ce n’est pas une reproduction de la bataille entière, et la mise à jour ne retire pas les coupures déjà produites. Aucun export personnel publié.

**295 fichiers existants protégés identiques à V87**, dont moteur, règles, anciennes IA, politiques Normal/Prusse, carte/scénario, ressources Graphisme 12, BD 2 et plateformes. Les nouveautés sont sélectionnées uniquement pour la France Difficile. Format/empreinte de sauvegarde inchangés.

## APK et limites

APK release 0.8.88 /code 35, même paquet et certificat que V87. Signature, version, absence du drapeau debug, CRC et alignement vérifiés. **72 scripts compilés moteur/IA identiques au runtime des batailles** ; 66 scripts existants et 42 ressources importées identiques à V87.

Scène principale Linux release lancée pendant 90 images, sortie 0, sans erreur de script ; l’avertissement audio hérité est apparu à la fermeture. Aucun test physique sur Android, émulateur, validation tactile matérielle ou benchmark smartphone. SDK/JDK et modèles d’export restent externes au ZIP.
