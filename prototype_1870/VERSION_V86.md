# V86 — Défense française, feu et charges contre les canons

Base V85 complète `8ea6b9a9f2539f721ff56b0a35a3751c9384ae47`. Branche indépendante `v86-france-defence`. Godot 4.5.1 officiel, version 0.8.86 / code Android 33. Graphisme 12 et BD 2 conservés.

## Protection explicitement demandée

La France jouée par l’IA reçoit **15 % de pertes de tir de moins en Normal** (facteur 0,85) et **25 % en Difficile** (0,75), avant arrondi, contre respectivement 10 % et 20 % en V85. Cela concerne tirs de fusils, canons, ripostes et salves défensives. La réduction ne modifie pas les pertes de contact elles-mêmes et ne protège pas la France humaine ni la Prusse. Les tirs français ne reçoivent aucun bonus de dégâts.

Le Normal conserve sa politique V75 et ses profils. Ses prévisions utilisent la nouvelle protection réelle, même lorsque son contrôleur conservé réécrit temporairement la difficulté de sa copie de planification. Les politiques prussiennes sont conservées. Les nouveautés tactiques ci-dessous concernent la France Difficile.

## Frœschwiller et couverture des replis

La réserve locale existante est mobilisée plus tôt autour de l’objectif à trois points, avant que ses liaisons soient coupées. Le planificateur sélectionne une formation silencieuse disponible et une position couverte conservant commandement, ravitaillement, sorties et budget d’une salve. Les objectifs déjà occupés, escortes et gardes indispensables ne sont pas retirés pour cela. Une case majeure vide reçoit également plus tôt la mission d’occupation existante.

Les alertes de corridors V85 et leurs vraies retraites restent prioritaires. Le maintien d’une ville n’interdit pas la sortie d’une garnison réellement encerclée, coupée ou condamnée. L’occupation et la relève de Wœrth, y compris le contrôle final empêchant un départ volontaire sans remplaçant viable, restent conservées.

## Feu et seconde ligne des canons

Les canons prêts tirent avant les déplacements facultatifs. Les ouvertures de ligne de feu, écrans d’infanterie réels et réserves nécessaires de limber/repli gardent leur priorité de sécurité. Les trajectoires existantes vers une nouvelle position de tir utile sont examinées avant les missions facultatives plus éloignées de l’arrière.

Les salves d’infanterie légalement disponibles sont utilisées avant les repositionnements facultatifs. Des réserves silencieuses peuvent ouvrir une courte ligne de tir lorsque les coûts, le couvert, les liaisons, les escortes et les autres lignes de feu restent préservés. Cette ouverture garde le budget réel de la salve et sa continuation est revérifiée après mouvement ou découverte.

Le nombre global de tirs dépend aussi de la situation, de la visibilité, des déplacements et des pertes. Les quantités réellement observées figurent dans COMPARAISON_IA_V86.md ; davantage de tirs ou de dégâts ne sont pas revendiqués sans mesure.

## Retranchements et contre-attaques

Une infanterie dans un bois ou un village peut préparer sa position plus tôt lorsque la situation lui permet d’y tenir. Avec 4 PA, 2 PA de retranchement laissent encore 2 PA pour une salve si une cible reste légale. Déjà retranchée lors d’une activation suivante à 4 PA, elle peut payer deux salves. Avec seulement 2 PA et un tir disponible, elle tire. Les colonnes en contact conservent leur priorité de formation de combat ; les écrans de batterie devant encore rejoindre leur poste ne sont pas immobilisés par une préparation prématurée.

Les contre-attaques locales contre un ennemi désorganisé ou fortement diminué près d’un objectif sont examinées avant de dépenser tous les PA en tirs. Elles utilisent le rapport de forces et la borne de pertes déjà appliqués aux contre-attaques existantes. Aucun coefficient de combat n’a changé pour cela.

## Cavalerie contre l’artillerie prussienne

La cavalerie française peut payer une approche conservant les **2 PA de charge** contre une batterie observée. La prévision inclut la riposte, le rapport de forces natif, les pertes estimées et les liaisons/sorties de la case prévue après une capture favorable. Elle conserve une borne prudente de pertes, sans bonus de cavalerie. La position et le budget réels sont revérifiés après déplacement ; une découverte, une nouvelle menace ou une perte de vue peut annuler la continuation. Une reprise sans indice de planification reconstruit aussi une opportunité encore légale.

Aucun franchissement illégal ni téléportation. La double coupure interdit toujours la charge même si son prix est de 2 PA. Les restrictions de terrain et les ripostes restent natives.

## Conservation et compatibilité

Seule la ligne du moteur donnant la protection française change, conformément à la demande. Autres règles inchangées : charge 2 PA, assaut 3, retranchement 2, Chassepot 4 et Dreyse 2 hexagones, canons 6/8 et tirs 3/2 PA, variante B 0,90, réactions, commandement, ravitaillement, isolement, reddition, brouillard, 20 tours et score 60/20/20. Trois objectifs Frœschwiller 3 / Wœrth 2 / Niederwald 1, carte 30 × 20, effectifs/renforts et correction Raoult conservés ; 95 unités et 95 000 Prussiens. Graphisme 12, BD 2, soldats, bandeaux, animations et commandes conservés. Aucun bouton TIRER.

Même paquet/certificat Android que V85, code 32 → 33. Installation comme mise à jour sans désinstaller. Format et empreinte de scénario inchangés ; état et score des anciennes parties préservés. Les nouvelles protections s’appliquent aux combats futurs sans recalcul des pertes historiques. Une partie nouvelle est conseillée pour évaluer l’ensemble de V86.

Limite héritée : deux ressources Ogg peuvent encore être signalées à la fermeture forcée. Le test UI libère désormais explicitement ses flux désactivés ; cela ne constitue pas une correction audio de production. Aucun essai physique Android ni émulateur revendiqué.
