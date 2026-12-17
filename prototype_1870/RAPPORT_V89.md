# V89 — Préparation, maintien des postes et repli anticipé

Base : V88.1 publiée, commit bca7ca5f1a72d1b05d80b220ecf82b83703b0aab. Branche distincte `v89-french-prepared-lines`. La V88 et la V88.1 restent disponibles. Ce correctif concerne uniquement les décisions françaises en Difficile ; Normal V75 à 15 %, Difficile à 25 %, Graphisme 12 et BD 2 sont conservés.

## Diagnostic de la sauvegarde fournie
L’export annonce V88, code Android 35, tour 13, camp actif français, difficulté Difficile. Il ne provient pas du correctif V88.1. Chargement natif réussi, état intégral préservé et original inchangé. Les positions ci-dessous décrivent ce T13, pas une reconstruction du T12 de la capture.

| Unité | Position | Hommes | Moral | Retranchée | Commandement / ravitaillement | Encerclement / compteur |
|---|---|---:|---|---|---|---|
| 96e RI | [11,4] | 1 659 | En ordre | Non | Coupés / coupé | Oui / 1 |
| 2e tirailleurs | [12,0] | 1 751 | En ordre | Oui | Coupés / coupé | Oui / 1 |
| 56e RI | [17,0] | 757 | Déroute | Non | Coupé par distance / coupé par l’ennemi | Non / 3 |

Le 96e RI est au voisinage de Frœschwiller désormais prussien. Cinq voisins sont occupés par les Prussiens, et le dernier hexagone libre subit leur influence. Le 2e tirailleurs se trouve au bord de carte : deux de ses trois voisins sont prussiens ; le troisième reste sous leur influence. Les six voisins n’ont pas besoin d’être occupés pour couper les réseaux. Le 56e RI n’est pas encerclé géométriquement au T13, mais reste trop loin de son QG et sa liaison de ravitaillement est bloquée.

Le compteur et les règles de reddition ne sont pas modifiés. Le retranchement du 2e tirailleurs prouve que creuser seul n’évite pas une poche. Une sauvegarde de T13 ne permet pas de reconstruire tous les déplacements humains du T12 ni le moment exact où une occasion de repli plus ancienne a été manquée.

## Trois modifications
1. Préparer plus tôt les postes d’infanterie boisés ou villageois, y compris une ligne arrière soutenue hors des anciens rayons d’objectifs et de batteries. L’unité doit être en ordre, reliée aux deux réseaux et disposer d’au moins deux sorties sûres. Les affectations essentielles sont respectées. Le coût natif reste 2 PA ; le dernier tir payable n’est pas sacrifié. Une relève urgente de Wœrth conserve sa priorité.
2. Garder les unités retranchées sur des postes viables au lieu de les recruter pour un mouvement facultatif de réserve ou de soutien. La conservation ne désactive ni leurs tirs, ni les évacuations urgentes, ni une recherche utile de meilleure ligne de tir par les routines existantes.
3. Anticiper un débordement à partir des seuls ennemis observés et de leurs budgets de déplacement natifs. Deux menaces mobiles, un débordement vers la source réelle et des sorties de repli menacées sont nécessaires ; un adversaire frontal isolé ne déclenche pas la nouvelle alerte. Les mouvements de repli existants restent payants et légaux. Aucun ennemi caché n’est lu, aucune téléportation et aucune règle nouvelle de ZOC ne sont introduites.

Dans un cas synthétique de bois arrière soutenu, le contrôleur V88.1 ordonne un mouvement ; V89 prépare réellement le même poste, paie ses 2 PA et le conserve. Dans un cas synthétique de pince, V89 évacue avant la perte des liaisons, alors que V88.1 estime encore le poste tenable. Les deux liaisons restent actives après le mouvement natif.

## Reprise du tour 13 fourni
Les deux politiques terminent la seule activation française restante, sans nouvel ordre du joueur prussien. Tous les ordres et les survivants finaux sont identiques : 28 mouvements, 12 tirs d’infanterie, 1 canonnade, 3 retranchements toutes armes confondues. Le 96e RI rejoint [9,3] et le 2e tirailleurs [11,0], tous deux de nouveau commandés et ravitaillés, sans perte d’effectif. Le 56e RI reste coupé mais passe de déroute à désorganisation selon le ralliement existant.

Le correctif n’annule donc pas rétroactivement les encerclements présents dans cet export. La V88.1 sait déjà en extraire les deux unités lors de cette reprise contrôlée. La V89 vise surtout les décisions plus précoces et les postes éligibles supplémentaires.

## Comparaison active reproductible
Secteur synthétique de 21 unités, huit tours chronologiques 6–13, seize phases par politique, même état initial, règles natives, protection de 25 %. Les Prussiens exercent une pression active par des points de passage fixes et des combats légaux. Ce n’est ni une bataille complète à 95 unités ni une reproduction de la partie humaine. Le script public reproduit exactement les ordres et phases de la référence V88.1.

| Mesure | V88.1 Difficile | V89 Difficile |
|---|---:|---:|
| Tirs d’infanterie français | 39 | 46 |
| Tirs de canon français | 4 | 7 |
| Ordres de retranchement d’infanterie | 8 | 5 |
| Ordres de mouvement d’infanterie | 16 | 30 |
| Maximum d’unités en double coupure simultanée | 3 | 1 |
| Maximum d’unités encerclées simultanément | 0 | 1 |
| Pertes françaises | 1362 | 775 |
| Pertes prussiennes | 2046 | 2599 |
| Prisonniers français | 0 | 0 |
| Objectifs français à la fin | 3 | 3 |
| Infanteries retranchées à la fin | 3 | 2 |

Ce secteur montre moins de pertes françaises, davantage de feu et moins de doubles coupures simultanées. Il conserve cependant un encerclement temporaire en V89, absent dans la référence, et moins de travaux de retranchement. Une hausse systématique du nombre de retranchements ou une défense meilleure dans toutes les parties ne sont pas établies.

Sur l’ouverture du scénario original à 95 unités, les deux politiques accomplissent exactement les mêmes 24 ordres français au T1 et conservent trois infanteries retranchées. Ce contrôle n’est pas une bataille complète. La préparation plus large est validée dans le cas arrière ciblé, pas démontrée comme un accroissement sur chaque scénario.

## Limites techniques
Les 65 suites fonctionnelles totalisent 8 775 assertions réussies. Un ancien test UI passe ses 30 assertions mais garde les diagnostics ObjectDB et deux ressources en cours d’utilisation à la fermeture ; le lancement bref du projet présente le même diagnostic. L’import et l’export Android réussissent.

La reprise complète de l’activation T13 demande environ 285.4 s en référence et 285.9 s en V89 sur ce cloud avec plusieurs vérifications concurrentes. Les décisions les plus longues dépassent 15 s dans ce cas dense, y compris dans la référence. Ces durées ne constituent pas une mesure sur smartphone ni la preuve d’un gain de performance.

Aucune nouvelle bataille complète de 20 tours, aucun essai physique Android ni essai sur émulateur ne sont revendiqués. Les anciens rapports V88 ne sont pas des résultats V89. Le fichier privé du joueur n’est pas inclus dans les livrables.
