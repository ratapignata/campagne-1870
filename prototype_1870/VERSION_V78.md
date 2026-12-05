# V78 — défense française Difficile

Version 0.8.78, code Android 24. Branche locale v78-france-defense. Base V77 13066cd ; Normal français conservé exactement sur la politique V75, ses sept modules et son profil. Les deux politiques prussiennes sont conservées.

## Base de décision

Le premier candidat reprenant l’ensemble des décisions V77 est écarté après deux batailles complètes : il inflige en moyenne 476,5 pertes militaires prussiennes supplémentaires, mais produit aussi 1 373 prisonniers français supplémentaires et dégrade l’écart de score de 2,09 points. Le comportement ordinaire de la V75 est repris pour le nouveau Difficile ; seuls les garde-fous ciblés et la gestion des garnisons sont ajoutés. Le Normal conserve sa copie V75 indépendante.

Un deuxième candidat, 2acbfa5, termine également les deux batailles : davantage de tirs de canons, Frœschwiller pris un tour plus tard dans chaque essai et score français augmenté, mais 1 280,5 prisonniers français supplémentaires en moyenne. Son avantage moyen d’écart de score reste de 0,10 point et un essai régresse : il reste un résultat mixte, sans être déclaré globalement supérieur. Les deux candidats précédents sont conservés séparément dans les preuves.

Les corrections utiles sont préservées : occupation et relève payée de Niederwald ; contre-attaques locales légales ; abri des batteries très éprouvées ; vérification d’un trajet de canon après découverte ; tir maintenu face à une cavalerie réellement bloquée. Les batteries saines gardent les décisions ordinaires de tir et de déplacement V75.

## Changements

- Une garnison d’infanterie trop petite ou éprouvée peut être relevée par un régiment local nettement plus fort. Le contrôleur vérifie d’abord une entrée légale et connectée du remplaçant, avec au moins le budget natif de deux PA restant pour se retrancher ou tirer. La garnison initiale sort seulement si un refuge légal et un remplaçant existent. Les autres objectifs et écrans de batteries ne sont pas dégarnis. Une place momentanément vacante est remplie par un ordre ordinaire ; le plan reste récupérable après sauvegarde sans nouveau champ ni état privé indispensable. Le cas natif d’une petite unité de 700 hommes remplacée par le régiment existant de 2 000 hommes est testé sans modifier aucun effectif.
- Une pénétration ennemie visible est évaluée selon les liaisons qu’un assaut de dégagement pourrait effectivement rétablir. Le moteur doit autoriser l’assaut, son rapport de forces doit rester favorable et ses pertes prévisibles limitées. Une simple coupure de commandement ne constitue pas une interdiction inventée par l’IA ; la double coupure reste soumise aux interdictions natives.
- Un QG menacé ou séparé de plusieurs formations recherche un abri qui dessert son groupe. Aller au bord arrière ne rapporte plus, dans cette décision de regroupement, une valeur indépendante de la couverture de ses troupes.
- Une batterie encore intacte peut préparer un retour vers de l’infanterie connectée dès une première liaison coupée, en présence d’une menace arrière connue ou d’une coupure de ravitaillement. L’attelage et chaque déplacement sont payés et revalidés.
- Plusieurs formations coupées recherchent une seconde ligne réellement connectée. Un court mouvement conservant le budget d’un tir est préféré quand il suffit. Une garnison encore ravitaillée n’est pas évacuée par le regroupement pour la seule perte du commandement ; une relève distincte peut remplacer une unité trop faible.
- Le contrôleur réserve le budget nécessaire aux replis : la nouvelle priorité de dégagement ne dépense pas les activations en tirs facultatifs contre un bloqueur impossible à éliminer. Les plans de feu existants continuent à décider des tirs.

Toutes ces décisions restent fondées sur l’observation autorisée. Une coupure que le monde observé ne suffit pas à expliquer reste marquée inconnue. La relève refuse une garnison connue comme non ravitaillée et ne suppose pas qu’un échange d’unités du même groupe répare une coupure de commandement inexpliquée. Toute prévision de reconnexion doit ensuite être confirmée par le moteur après l’action réelle.

## Conservation

Moteur, règles de combat, ripostes, commandement/ravitaillement, isolement/reddition, effectifs et renforts, portée et coût des armes, cavalerie 2 PA, vingt tours, score 60/20/20 et objectifs 3/2/1 : fichiers natifs et scénario inchangés. Aucun bonus de dégâts, de PA ou de renseignement. Graphisme 12, BD 2, illustrations de soldats, interface et correctif Raoult conservés. Seuls les libellés de version et la description du Difficile changent dans la présentation.

## Sauvegardes

Format et empreinte du scénario conservés. Chargements et réenregistrements exacts de sauvegardes V75 et V77 testés sur des copies ; originaux intacts. Le niveau enregistré reste celui de la partie : une ancienne sauvegarde Difficile emploiera les nouvelles décisions Difficile lors des prochaines activations. Pour retrouver la politique V75, démarrer une nouvelle partie en Normal ; le chargement ne change pas le niveau enregistré dans une ancienne partie.

## Limites

Version d’essai : les deux comparaisons améliorent l’écart de score français, avec des résultats variables sur les pertes, Niederwald et les batteries survivantes. Les mesures et leurs divergences figurent dans COMPARAISON_IA_V78.md. La victoire ou la résistance contre un joueur humain ne peut pas être garantie par deux paires de simulations. APK Release signé avec le certificat de test habituel, sans essai physique Android ni émulateur. Aucune publication distante ni fusion sur main pendant cette préparation.
