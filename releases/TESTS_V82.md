# Tests V82 réellement exécutés

Godot 4.5.1 stable officiel. **55 suites et 8 414 assertions finales réussies**. Résultats détaillés : `tests/results/v82/regression.json`. Les relances ne sont pas additionnées. Compatibilité de l’export personnel V81 vérifiée séparément : **1 278 contrôles réussis**, sauvegarde originale intacte ; aucun fichier personnel n’est inclus.

## Cas V82 ciblés

- Résistance native : 10 % Difficile, 5 % Normal, aucun bonus pour le joueur français ni pour les Prussiens ; cohérence de la copie de planification quand l’ancien contrôleur Normal emploie l’identifiant interne « hard ».
- Deux vraies salves à quatre hexagones pour une unité affaiblie, avec munitions faibles et coût réel de deux PA chacune ; pas de veto lié au seuil arbitraire de rendement.
- Tir réel d’un canon faible à six hexagones avec pénalité de munitions : comparaison V81 récupération / V82 tir, coût réel de trois PA.
- Écran payé fermant une approche d’assaut réellement possible, avec ligne de tir d’artillerie surélevée préservée au-dessus d’une unité amie ; positions, champs, occupation et caches restaurés après prévision.
- Fuite de batterie et retraite d’infanterie avant encerclement ; salve de couverture uniquement si elle laisse le trajet payable ; relèves et reprises d’objectifs conservées.
- Occupation de Wœrth payée avant de consommer les PA sur une cible déjà visible, pour préserver une mission interrompue par repérage.
- Source sur la route [5,0], initialement connectée ; ancien point [11,1] ne coupe plus l’entrée par sa seule proximité ; nouvelle source soumise aux règles normales de blocage.
- Empreinte V81 reconnue ; sauvegarde terminée, unités, événements et score conservés ; original intact.
- Régressions : QG Raoult, renforts, variante B, charges, ripostes, portées/coûts, formations, isolement, reddition, sauvegardes/export, brouillard, objectifs, profils Normal/prussiens, Graphisme 12 et BD 2.

## Incidents préliminaires et adaptations explicites

Les premiers essais ont révélé que des tirs pouvaient consommer les PA d’un retrait ou d’un écran, et que l’approche vers Wœrth pouvait être interrompue puis abandonnée au profit d’un tir. Les priorités ont été corrigées et les actions natives réexécutées. Un premier prototype donnant trop de priorité au deuxième tir en contact a été écarté ; le tir à longue portée reste prioritaire, mais la protection au contact est conservée lorsque creuser et tirer peuvent être payés.

Des tests historiques ont été adaptés aux décisions autorisées : coordonnées de source dérivées des données ; ancien cas de sauvetage de source V80 gardé explicitement en [11,1] ; salve de couverture payée puis retrait réellement exigé ; tir plutôt que creusement lorsque seuls deux PA restent ; deux salves à trois hexagones plutôt qu’une préparation facultative. Le test de variante B isole désormais son étude du nouvel avantage Normal5% en utilisant une France humaine dans son montage, pour continuer à comparer uniquement la formule de mêlée des deux camps. Les coûts, résultats natifs et invariants n’ont pas été supprimés pour masquer une erreur.

Un manque d’import dans un script de test et deux comparaisons de coordonnées JSON flottantes/entières ont été corrigés dans les tests. Le premier vérificateur de compatibilité ne transmettait pas la table de migration au chargeur, et le premier inspecteur APK recherchait encore le sélecteur FrenchHard80 ; les outils de vérification ont été corrigés. Ces tentatives ne sont pas comptées comme réussies. Les traces préliminaires restent hors des résultats finaux.

## Compilation et limites

APK release **0.8.82/code 29**, compilé et signé avec le même paquet et certificat que V81. Structure ZIP, signature, alignement et présence des modules/paramètres dans le code compilé contrôlés. Données du scénario et texte français embarqués comparés exactement aux sources.

Les mesures de secteur figurent dans COMPARAISON_IA_V82.md. Ce n’est pas une reproduction de la partie humaine ni une nouvelle bataille chronologique de 95 unités. Aucun test sur téléphone ou émulateur, aucune validation tactile physique. Aucun gain global de difficulté garanti pour toutes les parties.

## Vérification des sources sans cache

Archive ZIP extraite dans un dossier vierge, importée par Godot 4.5.1, puis tests de règles et de feu V82 exécutés : **955/955 assertions réussies**. Les fichiers de fonctionnement sont identiques aux sources figées ayant servi à compiler l’APK. Les fichiers de cache créés pour cette vérification restent hors archive.
