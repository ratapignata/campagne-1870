# V78 — tests réellement exécutés

Godot 4.5.1 stable officiel, Linux cloud. Résultats détaillés et ordres reproductibles dans tests/results/v78.

## Réussis

- 49 suites de non-régression, 7360 contrôles : règles, variante B, cavalerie, ripostes, renforts adjacents/QG Raoult, interface, exports, brouillard de guerre, sauvegardes et politiques IA.
- Les 49 suites ont été réexécutées sur le candidat final après l’ajout de la relève des garnisons.
- Les nouveaux cas V78 vérifient un dégagement légal, l’absence de fausse reconnexion sous brouillard, le retour payé d’un QG, le retour payé d’une batterie intacte et un regroupement conservant le budget d’un tir sans dégarnir les objectifs. Les 19 contrôles de relève vérifient la restauration de la copie de planification, les deux mouvements natifs, le budget conservé, le refus d’emprunter la garnison d’un autre objectif et la reprise après sauvegarde entre les deux déplacements.
- Parité Normal V75, y compris les continuations et les deux politiques prussiennes ; profil Normal indépendant d’une modification des paramètres Difficile.
- 2611 contrôles sur les sauvegardes V75 et V77 : chargement natif, validation, conservation des effectifs, événements et score, réenregistrement exact et originaux intacts. Ces chargements ne sont pas des rejeux chronologiques humains.
- Archive extraite et ressources importées : 194 contrôles sur cette copie, comprenant Normal, nouvelles décisions, batteries et accès direct à une sauvegarde sans introduction.
- Quatre batailles complètes servent au comparatif final, deux par politique française : scénario natif de 95 unités, vingt tours, adversaire actif, observations immuables et ordres natifs valides. Les deux batailles E3 et les deux batailles 2ac, également terminées, sont documentées séparément comme candidats rejeté ou mixte et ne sont pas mélangées au comparatif final. Huit batailles distinctes de 95 unités sont terminées au total ; les deux références V75 sont réutilisées dans les comparaisons et ne sont pas recomptées. Comparaison et limites dans COMPARAISON_IA_V78.md.
- APK Release compilé avec les modèles 4.5.1, signature vérifiée avec apksigner, alignement zipalign, CRC de l’archive et présence du nouveau module compilé contrôlés. Même identifiant et certificat que V77.
- Fichiers de règles, scénario, armes, ressources Graphisme 12/BD 2 et Normal V75 comparés par empreintes ; source finale comparée aux fichiers utilisés pour la compilation et à l’archive testée.

## Échecs intermédiaires et essais écartés

- **Candidats écartés ou mixtes :** E3 dégrade l’écart de score dans les deux batailles complètes ; 2ac progresse en moyenne de seulement 0,10 point et régresse dans un des essais. Leurs mesures sont conservées séparément. Une variante avec les seuls replis passe les 24 contrôles de regroupement, mais échoue sur les batteries (19/24) et Niederwald (10/18) : elle est écartée. Les simulations interrompues de ces pilotes ne sont pas comptées comme batailles terminées.
- **Défauts corrigés avant validation :** trajet de batterie devenu périmé après découverte, repli encore exposé, puis deux fausses reconnexions de garnison sous brouillard. Le contrôleur revalide les trajets et refuse désormais une relève vers une position connue comme non ravitaillée ou une réparation fictive du commandement par une unité du même groupe. Les cas natifs finaux passent.
- **Cas de test corrigés :** réserve initialement marquée comme ayant terminé son activation ; refuge positif placé dans une zone de charge réelle ; interdiction de tir inventée à tort par un test de double coupure ; comparaison de nombres JSON flottants à des valeurs entières. Les préconditions et comparaisons sont corrigées, sans modifier les règles pour satisfaire les tests.
- **Import à froid :** le premier essai avec l’éditeur a subi un arrêt natif pendant l’import des polices ; le test UI démarré avant la fin de cet import a échoué sur les ressources manquantes. Le nouvel import complet avec --import et les cinq suites de la copie finale passent.

Les deux simulations partielles arrêtées pour corriger la relève sous brouillard ne sont pas déclarées terminées. Leurs phases achevées sont vérifiées à nouveau en recalculant chaque décision française avant la poursuite des batailles finales. Aucun échec intermédiaire n’est compté comme test réussi.

## Non réalisés

Installation et jeu sur téléphone Android, essai sur émulateur, nouvelle comparaison tactile manuelle. Aucun rejeu exact des ordres du joueur à partir de l’export final V77 : l’export ne contient pas tout l’historique des déplacements. Pas de preuve statistique de supériorité universelle du Difficile.
