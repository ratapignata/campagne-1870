# V94.2 — tests réellement exécutés

Godot 4.5.1 stable officiel sous Linux. APK Android exporté en release, version 0.8.94.2 / code 45.

## Non-régression

**79 suites, 9 103 assertions fonctionnelles réussies, aucune assertion échouée.** Elles couvrent notamment combat, formations, PA, réactions, isolement, encerclement, renforts et QG Raoult, sauvegardes/export, brouillard de guerre, Normal V75, politiques françaises, cavalerie contre batterie, Graphisme 12 et BD 2. Les données détaillées et les sorties sont dans `tests/results/v94_2/regression.json`.

Le lanceur strict classe initialement **78/79** suites comme entièrement propres : `v43/test_ui` réussit ses 30 assertions et quitte avec code 0, mais signale des instances ObjectDB et deux ressources encore utilisées à la fermeture. Le même test reproduit cet avertissement sur la copie V94.1. Une relance isolée en V94.2 passe 30/30 sans avertissement. Aucun correctif de fuite n’est revendiqué ; le problème historique reste documenté.

Les seules assertions historiques modifiées sont celles identifiant le contrôleur actif et les métadonnées Android dans les tests V91/V92. Aucun résultat de combat n’a été assoupli.

## Cas ciblés

| Exécution nouvelle | Résultat |
| --- | --- |
| Recrutement de l’infanterie orientale, mouvement réel, liaisons, issues, préparation, sauvegarde et exclusions | 34/34 |
| Comparaison V94.1/V94.2 de trois activations d’arrivée, quatre régiments actifs | 38/38 |
| Comparaison V94.1/V94.2 sous pince prussienne active, huit tours de secteur par politique | 697/697 |
| Vérification dans le programme Linux compilé, réactions, repli, relève de Wœrth, forêt et nouvelle approche | 58/58 |
| Import sans caches d’une archive candidate puis six suites | 2543/2543 |

Ces exécutions distinctes ne sont pas ajoutées artificiellement au total de non-régression. Les six suites de l’archive propre couvrent le nouveau comportement (34), l’ancien bois/repli V94 (36), l’affichage V94.1 (15), la portée attelée (16), le contrat Graphisme 12 (2433) et la reprise directe avec BD 2 (9).

Le test de recrutement vérifie qu’un écran de batterie indispensable et une garnison ne sont pas détournés, que les canons/cavaliers/QG sont exclus et qu’aucune entrée n’est proposée si les issues prévues sont bloquées. Le déplacement dans le bois consomme les coûts natifs ; formation et retranchement sont de vraies actions, pas des drapeaux gratuits. Les hypothèses de placement préservent l’observation, la carte et les occupants.

## Comparaison d’arrivée

Carte et positions initiales réelles des quatre fantassins de Lartigue, sélection de 13 unités ; les adversaires éloignés et les autres Français restent immobiles. Les arrivées sont avancées dans ce banc pour disposer du secteur complet au tour 3. Même état initial, même graine et mêmes règles pour les deux politiques. Ce n’est ni une reconstruction exacte de la capture ni une bataille chronologique depuis le tour 1.

V94.2 : quatre régiments dans le bois à la fin de la phase française du tour 3, puis les quatre retranchés au tour 4. V94.1 : deux dans le bois au tour 3, puis trois dans le bois dont deux retranchés au tour 4. Au tour 5, trois y sont retranchés en V94.1, quatre en V94.2. Les positions et liaisons détaillées sont conservées dans `opening_comparison.json`.

Ce résultat démontre la priorité locale demandée dans cette situation contrôlée ; il ne garantit pas les mêmes tours d’arrivée contre une autre manœuvre prussienne.

## Secteur contre encerclement

Deux nouvelles simulations sur le même état synthétique de 21 unités, huit tours chronologiques T6–T13 chacune, soit 16 phases par politique. La Prusse suit des axes explicites de pince et utilise les déplacements, tirs et assauts natifs. Tous les ordres et états sont vérifiés.

Résultats identiques V94.1/V94.2 dans ce secteur : 48 salves actives françaises d’infanterie, 7 canonnades, 12 ordres de retranchement, 1 274 pertes françaises et 2 915 pertes prussiennes, aucun captif, aucun encerclement constaté, pic de trois doubles coupures temporaires. Cette égalité est une vérification de non-régression d’un front déjà constitué, pas la preuve d’une défense globalement supérieure.

## APK et sources

- Signature, même certificat prototype que V94.1, même identifiant d’application, code croissant 45, absence du mode débogable, CRC et alignement vérifiés.
- Les **97 scripts compilés de moteur/IA de l’APK correspondent aux octets du programme natif testé**. Les trois scripts de présentation vérifiés correspondent aussi à ce programme.
- Par rapport à V94.1, seuls le routeur `tactical_ai.gdc`, le point d’extension `french_hard_v94.gdc` et les métadonnées de `main.gdc` changent parmi les fichiers déjà présents des répertoires moteur/packs/BD/ressources. Deux nouveaux modules d’IA et leurs redirections Godot sont ajoutés ; 312 fichiers existants de ces répertoires restent identiques.
- Moteur de règles, scénario, profils, ressources du Graphisme 12 et de la BD 2, affichage de carte V94.1 et format des sauvegardes identiques à V94.1. Normal 15 % et Difficile 25 % conservés.
- 394 entrées de compilation sont figées puis comparées à la source, à la copie de build et à la copie extraite sans caches. L’archive finale reprend les fichiers suivis du projet et est vérifiée par CRC et comparaison des octets.

Les rapports JSON, empreintes, contrôles de signature et journaux utiles sont inclus dans `tests/results/v94_2/`.

## Limites

**Aucune nouvelle bataille complète de 95 unités sur 20 tours n’a été exécutée pour V94.2.** Les tests de secteur ci-dessus ne sont pas présentés comme une bataille complète. Les résultats globaux de la V94 restent des mesures antérieures ; aucune supériorité globale nouvelle n’est revendiquée.

Aucun essai physique sur téléphone et aucun émulateur Android. Le pilote ADB de l’environnement ne dispose pas d’un appareil connecté ; cela n’empêche pas l’export signé ni ses vérifications statiques.

La prudence de l’IA repose sur les ennemis observés et des issues prévisionnelles : elle ne peut garantir l’absence d’encerclement face à une manœuvre inconnue. Le retranchement reste conditionné aux PA, à la formation et à la situation tactique réelle. Une position forestière ne donne pas une immunité aux canons.
