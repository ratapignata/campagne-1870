# V75 — défense française Difficile, Graphisme 12 + BD 2

Livraison préparée localement sur la branche `v75-french-defence`, à partir de V70.5. Les versions précédentes sont conservées.

- [APK Android de test V75](releases/1870_V75_Graphisme12_BD2.apk)
- [Sources complètes V75](releases/1870_V75_Graphisme12_BD2_Sources.zip)
- [Changements et installation](releases/VERSION_V75.md)
- [Tests réellement exécutés](releases/TESTS_V75.md)
- [Comparaison des défenses](releases/COMPARAISON_IA_V75.md)

Pour tester : **Prussiens → Difficile**. Normal français V70.4 figé et IA prussiennes conservés. Même application et certificat ; installer par-dessus sans désinstaller. Aucun essai physique Android revendiqué. Les limites des simulations figurent dans les rapports.

---

# V70.5 — Normal français = dernière IA V70.4

Le Normal français reprend exactement la stratégie française de V70.4, avec ses améliorations du feu et des positions d’artillerie. Les six scripts et les paramètres sont figés pour conserver cette référence.

Le Difficile français reste également V70.4 à ce stade ; aucun nouveau renforcement du Difficile n’est annoncé. Les deux IA prussiennes, les règles, Graphisme 12 et BD 2 sont conservés.

- [APK V70.5](releases/1870_V70_5_Graphisme12_BD2.apk)
- [Sources complètes](releases/1870_V70_5_Graphisme12_BD2_Sources.zip)
- [Références des modes](releases/MODES_V70_5.md), [version](releases/VERSION_V70_5.md), [tests exécutés](releases/TESTS_V70_5.md).

Installer par-dessus V70.4 sans désinstaller, puis choisir une nouvelle partie **Prussiens / Normal**. Les sauvegardes conservent leur mode. Cette livraison vérifie l’identité de la stratégie ; elle n’exécute pas de nouvelle comparaison de bataille ni de test sur appareil Android.

Les versions précédentes restent préservées sur leurs branches et dans les livrables ci-dessous.

---

# V70.3 — Normal français = ancienne IA Difficile V70

Le **Normal français reprend la défense Difficile de V70, avant V70.1**. Scripts et paramètres figés sur la version publiée ; le Difficile français reste V70.2. Les deux IA prussiennes, les règles, Graphisme 12 et BD 2 sont conservés.

- **[Télécharger l’APK V70.3 — environ 97 Mo](https://raw.githubusercontent.com/ratapignata/campagne-1870/v70-3-normal-v70/releases/1870_V70_3_Graphisme12_BD2.apk)**
- [Sources complètes](releases/1870_V70_3_Graphisme12_BD2_Sources.zip)
- [Références des modes](releases/MODES_V70_3.md), [version et installation](releases/VERSION_V70_3.md), [tests exécutés](releases/TESTS_V70_3.md).

Installer par-dessus V70.2 **sans désinstaller** (même application/certificat, code 18). Pour essayer cette référence : **nouvelle partie Prussiens / Normal**. Une sauvegarde conserve son mode.

Comparaison des décisions et déplacements à la référence V70 publiée, sauvegardes et règles contrôlées sous Godot 4.5.1. Aucun nouveau test de victoire globale ni essai sur appareil Android. Le Difficile conserve les limites d’évaluation de V70.2. Nouvelle branche séparée `v70-3-normal-v70`, aucune fusion avec main ou les anciennes branches.

---

# V70.2 — essai de défense française et garnison de Wœrth

France **Difficile** : occupation réelle du village par une infanterie affectée, tirs d’infanterie mieux conservés, dégagement des unités coupées et des canons menacés. En crise sur un objectif, un canon peut tirer avec ses munitions faibles plutôt que terminer son activation pour récupérer. Aucun PA, munition ou dégât gratuit.

- **[Télécharger l’APK V70.2 — environ 97 Mo](https://raw.githubusercontent.com/ratapignata/campagne-1870/v70-2-defense-woerth/releases/1870_V70_2_Graphisme12_BD2.apk)**
- [Sources complètes ZIP](releases/1870_V70_2_Graphisme12_BD2_Sources.zip)
- [Version et installation](releases/VERSION_V70_2.md), [bilan comparatif et limites](releases/COMPARAISON_IA_V70_2.md), [tests réellement exécutés](releases/TESTS_V70_2.md).

**Résultats mixtes :** Wœrth tient jusqu’au T6 contre T3 dans deux secteurs synthétiques, et l’infanterie tire davantage. Les canons totalisent toutefois 13 tirs contre 17 et 12 contre 12 ; Frœschwiller tombe plus tôt dans un essai. La hausse générale des tirs d’artillerie et une défense globalement plus difficile ne sont pas validées. Cette branche reste un essai, sans remplacement de main ou de V70.1.

Normal français, les deux IA prussiennes, les règles, Graphisme 12 et BD 2 conservés. Installer **par-dessus V70.1 sans désinstaller** (même application/certificat, code Android 17). Pour essayer : nouvelle partie Prussiens / Difficile. Sauvegardes conservées. Tests sous Godot 4.5.1 ; aucun essai physique ou émulateur Android, aucune nouvelle bataille complète de 95 unités sur vingt tours.

---

# V70.1 — davantage de tirs d’artillerie française

France **Difficile** : dégagement des lignes de tir et recherche de positions utiles. **Normal français et les deux IA prussiennes conservés**, avec Graphisme 12 et l’introduction BD 2 exacte de V70. Aucun changement des règles de combat, des coûts ou des portées.

- **[Télécharger l’APK V70.1 — environ 97 Mo](https://raw.githubusercontent.com/ratapignata/campagne-1870/v70-1-feu-artillerie/releases/1870_V70_1_Graphisme12_BD2.apk)**
- [Sources complètes ZIP](releases/1870_V70_1_Graphisme12_BD2_Sources.zip)
- [Version et installation](releases/VERSION_V70_1.md), [comparaison mesurée](releases/COMPARAISON_IA_V70_1.md), [tests](releases/TESTS_V70_1.md), [captures réelles](prototype_1870/captures/v701/README.md).

Comparaison depuis le même état, avec adversaire actif, aux tours **2 à 4** : **7 tirs de canon contre 5** pour V70 Difficile, 357 pertes directes contre 257. Une seule graine : ce gain de 40 % ne garantit pas le résultat d’une bataille complète. Pas de nouvelle simulation à vingt tours ni de test physique ou émulateur Android.

Installer **par-dessus V70 sans désinstaller** : même application Graphisme 12 et certificat, code Android 16. Pour essayer le changement : jouer les Prussiens en Difficile. Sauvegardes conservées. Branche séparée `v70-1-feu-artillerie`, aucune fusion avec main ou les versions précédentes.

---

# V70 — France, Graphisme12 et introduction BD 2

Nouvelle branche `v70-france-artillerie-bd2`, basée sur la dernière V43.17. **France Normal = ancienne France Difficile V43.17**. France Difficile reçoit trois améliorations : positionnement, stabilité et protection locale des batteries. Les doctrines prussiennes restent celles de V43.17.

- **[Télécharger l’APK V70 — environ 97 Mo](https://raw.githubusercontent.com/ratapignata/campagne-1870/v70-france-artillerie-bd2/releases/1870_V70_Graphisme12_BD2.apk)**
- [Sources complètes ZIP](releases/1870_V70_Graphisme12_BD2_Sources.zip)
- [Version et installation](releases/VERSION_V70.md), [comparaison tactique](releases/COMPARAISON_IA_V70.md), [tests réellement exécutés](releases/TESTS_V70.md), [captures](prototype_1870/captures/v70/README.md).

Introduction BD **2 exacte**, six illustrations et textes développés ; aucune substitution BD 3. La BD générale précède une nouvelle partie ; une sauvegarde se reprend directement. Graphisme12 conservé, Chassepot actif quatre hexagones/riposte trois, Dreyse deux ; règles, coûts, effectifs, vingt tours et score inchangés.

Installer **par-dessus V43.17 Graphisme12 sans désinstaller** (même paquet/certificat, code Android 15). Une partie chargée garde son mode enregistré ; pour essayer le Normal de référence, commencer une nouvelle partie Prussiens / Normal. Les anciennes branches, la version classique et l’application BD historique restent préservées.

Comparaison des deux politiques sur les huit premiers tours chronologiques du scénario réel de 95 unités, pas une nouvelle bataille complète à vingt tours. APK compilé et signé ; aucun essai physique ou émulateur Android. Voir les mesures et limites dans les rapports. Aucune fusion avec main.

---

# V43.17 — France renforcée, essai Chassepot 4, Graphisme12

Nouvelle branche expérimentale `v43-17-france-difficile`, basée sur V43.16 + Graphisme12. Le Normal français reprend la politique de l’ancienne France Difficile. Le nouveau Difficile prépare davantage ses positions, protège ses arrières et donne priorité à ses canons. Portée active du Chassepot portée à quatre hexagones dans les deux modes, ripostes conservées à trois. Aucun bonus de dégâts/PA/renseignements ; coûts, vingt tours, objectifs et score conservés.

- **[Télécharger l’APK V43.17 Graphisme12 — 95 Mo](https://raw.githubusercontent.com/ratapignata/campagne-1870/v43-17-france-difficile/releases/1870_v0.8.43.17_Graphisme12.apk)**
- [Sources complètes ZIP](releases/1870_v0.8.43.17_Graphisme12_Sources.zip)
- [Changements et installation](releases/VERSION_0843_17.md), [comparaison mesurée des IA](releases/COMPARAISON_IA_V43_17.md), [tests exécutés](releases/TESTS_V43_17.md), [captures](prototype_1870/captures/v4317_graphisme12/README.md).

**Essai à évaluer en partie** : le gain de tirs d’artillerie est mesuré, mais ne garantit pas une meilleure tenue des objectifs. Le rapport expose aussi les résultats défavorables. Quatre batailles synthétiques de 29 unités sur vingt tours ; le véritable scénario de 95 unités n’a été rejoué que sur deux tours. Aucun essai physique Android.

Installer par-dessus V43.16 Graphisme12, sans désinstaller (même paquet/certificat, code Android 14). Pour comparer les deux politiques françaises, lancer une nouvelle partie en jouant les Prussiens. Anciennes branches, version classique et introduction BD préservées ; aucune fusion avec main.

---

# V43.16 + Graphisme 12

Toutes les corrections de la dernière V43.16, avec le rendu exact de l’essai Graphisme 12. L’IA, les règles, les sauvegardes et les animations de combat de V43.16 restent identiques.

- **[Télécharger l’APK — 95 Mo](https://raw.githubusercontent.com/ratapignata/campagne-1870/v43-16-graphisme12/releases/1870_v0.8.43.16_Graphisme12.apk)**
- [Sources complètes ZIP](releases/1870_v0.8.43.16_Graphisme12_Sources.zip)
- [Version et installation](releases/VERSION_0843_16_GRAPHISME12.md), [tests exécutés](releases/TESTS_V43_16_GRAPHISME12.md), [captures réelles](prototype_1870/captures/v4316_graphisme12/README.md).

Met à jour l’application **Graphisme 12** sans la désinstaller (même paquet/signature, code Android 13). La V43.16 classique garde son application et ses données séparées. Aucune introduction BD ajoutée.

7 487 assertions distinctes réussies, six vues identiques pixel par pixel au Graphisme 12 d’origine, archive extraite et testée, APK compilé et signé. Aucun essai sur appareil Android. Branche séparée `v43-16-graphisme12` ; main, V43.16 classique, graphismes et BD d’origine préservés.

---

# V43.16 — défense française Difficile

Candidate issue de la V43.15 stable, branche `v43-16-defense-francaise`. Prévention des encerclements, replis vers le couvert et protection des arrières, sans changement des règles ni de l’IA prussienne. Version stable et essais graphiques/BD préservés.

- [APK Android V43.16](https://raw.githubusercontent.com/ratapignata/campagne-1870/v43-16-defense-francaise/releases/1870_v0.8.43.16.apk)
- [Sources complètes ZIP](releases/1870_v0.8.43.16_Sources.zip)
- [Changements](releases/VERSION_0843_16.md), [analyse de la partie et comparaisons](releases/ANALYSE_PARTIE_V43_15.md), [tests réellement exécutés](releases/TESTS_V43_16.md)

Même paquet et certificat que l’application stable V43.15. Pour tester la nouvelle IA : Prussiens / Difficile. APK compilé et signé ; aucun essai physique Android. Les détails des scénarios synthétiques et les limites de validation figurent dans les rapports.

---

# Prototype courant : V43.15

- [Télécharger l’APK V43.15](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.15.apk)
- [Sources complètes V43.15](releases/1870_v0.8.43.15_Sources.zip)
- [Changements](releases/VERSION_0843_15.md), [tests et comparaisons](releases/TESTS_V43_15.md), [référence tactique](releases/REFERENCE_IA_V43.md)

**Pour jouer les Prussiens contre une défense française renforcée : sélectionner Difficile, puis Prussiens.** L’IA française répartit ses missions entre les objectifs, recherche le couvert, prépare ses formations et ses retranchements, conserve des réserves et contre-attaque les points perdus lorsque le rapport de forces est favorable. Les batteries gardent leurs positions de tir utiles.

L’ossature prussienne V43.14 et les deux politiques Normal sont conservées. Aucun bonus de combat français, aucun changement des effectifs, coûts, portées, ripostes ou règles de sauvegarde. Le calendrier antérieur des renforts prussiens en Difficile reste inchangé.

Comparaison de huit tours chronologiques avec une attaque prussienne active et identique en politique : la nouvelle défense garde **Frœschwiller et Niederwald**, contre Frœschwiller seul pour le témoin. Elle effectue **17 tirs de canon contre 10**, et 3 assauts contre 1. Les Français ont subi davantage de pertes pour défendre plus de terrain ; les pertes prussiennes restent proches. Une seule graine/style sur la grande carte ; calendrier physique commun pour isoler la politique française. Détails et deux graines de franchissement dans le rapport.

**2 490 contrôles techniques réussis**, plus **6 901 contrôles de légalité/état** des simulations. APK compilé et signature vérifiée. Aucun nouveau test T1–T20 ni essai physique Android.

Installer comme mise à jour **sans désinstaller**, pour conserver les sauvegardes.

---

# Archive : V43.14

- [Télécharger l’APK V43.14](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.14.apk)
- [Sources complètes V43.14](releases/1870_v0.8.43.14_Sources.zip)
- [Changements](releases/VERSION_0843_14.md), [tests exécutés](releases/TESTS_V43_14.md) et [référence d’IA conservée](releases/REFERENCE_IA_V43.md)

**Ossature et agressivité V43.13 conservées.** Les fiches Cmd./Ravit. expliquent la double coupure, le QG et les plafonds de PA. Les nouvelles coupures sont documentées dans le journal sans révéler les ennemis cachés. Le rapport final présente objectifs, pertes, prisonniers, capitulations, chronologie et calcul 60/20/20.

En Difficile prussien : une batterie sans ligne de tir peut quitter une garnison devenue inutile pour soutenir un combat observé ; les mouvements individuels abandonnant les deux liaisons sans soutien sous menace visible sont évités. Normal inchangé, aucun nouveau bonus de combat ni modification des règles.

2 560 contrôles techniques réussis, plus 944 contrôles de légalité/état dans la comparaison de reprise T11–T12. Sur ces deux tours : 28 tirs de canon et 10 assauts dans chaque version, trois objectifs conservés. Pas de nouvelle campagne complète T1–T20 ni de test physique Android. APK compilé et signature vérifiée.

Installer comme mise à jour **sans désinstaller** pour conserver la partie. Aucun nouveau départ nécessaire pour les améliorations ; les anciennes dispositions d’objectifs restent respectées.

---

# Archive : V43.13

- [Télécharger l’APK V43.13](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.13.apk)
- [Sources complètes V43.13](releases/1870_v0.8.43.13_Sources.zip)
- [Changements](releases/VERSION_0843_13.md), [tests](releases/TESTS_V43_13.md) et [comparaison Normal / Difficile](releases/COMPARAISON_NORMAL_DIFFICILE_V43_13.md)

**Nouvelles parties : Frœschwiller 3, Wœrth 2, Niederwald 1.** Elsasshausen redevient un village sans objectif. Les anciennes parties conservent leurs anciens objectifs et leurs scores.

Le Normal garde son IA V43.11. Le Difficile stabilise ses batteries en position de tir et conserve les PA d’approche pour lancer les assauts favorables. Comparaison de dix tours sur les mêmes nouveaux objectifs : **144 tirs de canon et 29 assauts en Difficile, contre 117 et 15 en Normal**. Trois objectifs prussiens en fin T8 en Difficile ; Frœschwiller reste français fin T10 en Normal. Une seule graine/style, défense française active de test ; aucune garantie universelle ni simulation de vingt tours.

2 522 contrôles techniques réussis et 4 564 contrôles de légalité/état des deux simulations. Avertissement ObjectDB restant à la fermeture du test UI, documenté dans les tests. APK signé, aucun essai physique Android. Installer sans désinstaller ; démarrer une nouvelle partie pour déplacer l’objectif 2 à Wœrth.

---

# Archive : V43.12

- [Télécharger l’APK V43.12](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.12.apk)
- [Sources complètes V43.12](releases/1870_v0.8.43.12_Sources.zip)
- [Changements](releases/VERSION_0843_12.md), [tests](releases/TESTS_V43_12.md) et [analyse comparative](releases/ANALYSE_IA_V43_12.md)

**Normal reprend le Difficile apprécié de V43.11**, avec son calendrier habituel. Nouveau Difficile : axes Wœrth–Frœschwiller et aile droite française, tirs préparatoires et priorité aux assauts favorables dès T8. Renforts prussiens un tour plus tôt en Difficile, dates françaises inchangées. Balles d’infanterie noires avec contour discret ; canon conservé.

Comparaison chronologique contrôlée : Wœrth occupé T4 contre T9, Frœschwiller contrôlé T8 contre T10. 207 tirs contre 190 ; infanterie 116 contre 79, canon 90 contre 111 ; sept assauts contre neuf au total, mais quatre contre deux au T8. Le gain n’est donc pas uniforme. Elsasshausen reste français en fin T10 dans le nouveau test ; détails, pertes et méthode de rejeu/continuation dans le rapport. Le calendrier avancé contribue au résultat ; aucune validation globale de l’équilibre sur 20 tours.

2 492 contrôles techniques réussis et 2 117 contrôles de rejeu/continuation. APK compilé et signature vérifiée, aucun essai physique Android. Installer sans désinstaller pour conserver les données.

---

# Archive : V43.11

- [Télécharger l’APK V43.11](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.11.apk)
- [Sources complètes V43.11](releases/1870_v0.8.43.11_Sources.zip)
- [Changements](releases/VERSION_0843_11.md) et [tests](releases/TESTS_V43_11.md)
- [Test depuis le début : Wœrth pris au T9 et tenu fin T10](audit_v43/V43_11_T10/RAPPORT.md)
- [Comparaison IA Wœrth](releases/IA_WOERTH_V43_11.md) et [vérification Spachbach](releases/SPACHBACH_V43_11.md)

Difficile : préparation d’artillerie des passages et repositionnement légal. Comparaison depuis T12 : Wœrth occupé au T13 contre T14, avec davantage de pertes prussiennes ; ce n’est pas une validation globale de l’équilibre. Normal inchangé. Projectiles d’infanterie plus visibles ; canon inchangé. Texte de Spachbach repositionné, village et rivière inchangés ; référence historique originale non accessible pour une nouvelle vérification indépendante.

489 contrôles de non-régression et rendu réussis, plus 1 056 contrôles de légalité dans la comparaison. APK signé, aucun essai physique Android. Installer sans désinstaller pour conserver la partie.

---

# Archive : V43.10

- [Télécharger l’APK V43.10](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.10.apk)
- [Sources complètes V43.10](releases/1870_v0.8.43.10_Sources.zip)
- [Changements](releases/VERSION_0843_10.md) et [tests réellement exécutés](releases/TESTS_V43_10.md)
- [Diagnostic réel T12 et comparaison IA](releases/DIAGNOSTIC_IA_T12_V43_10.md)
- [Avis sur Wœrth comme objectif et la fusion](releases/PROPOSITIONS_OBJECTIFS_FUSION_V43_10.md)

Redditions confirmées nommées dans le journal ; noms RI sans suffixe de QG ; effet du canon V43.8 rétabli et nouvelle animation de volée d’infanterie. Correction locale en Difficile : un assaut d’infanterie déjà accepté n’est plus abandonné pour refaire les munitions. La comparaison T12 passe d’un à deux assauts, mais le verrou de Wœrth et les limites de mobilité subsistent ; ce n’est pas une validation globale de l’IA.

Les objectifs actuels sont conservés et aucune fusion n’est ajoutée. Cavalerie en village à 1,25 et autres règles conservées. 431 contrôles réussis, APK signé, aucun essai physique Android. Installer sans désinstaller.

---

# Archive : V43.9

- [Télécharger l’APK V43.9](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.9.apk)
- [Sources complètes V43.9](releases/1870_v0.8.43.9_Sources.zip)
- [Changements, tests et limites](releases/VERSION_0843_9.md)

Noms de l’infanterie prussienne précisés (régiments et bataillons), ligne d’arme retirée aussi pour l’artillerie et la cavalerie, fiche réorganisée avec textes plus grands. Bille d’artillerie noire avec contour gris et traînée sombre. Règles et IA inchangées, réglage de cavalerie à 1,25 et sauvegardes conservés. 246 vérifications réussies ; aucun essai physique Android. Installer sans désinstaller.

---

# Archive : V43.8

- [Télécharger l’APK V43.8](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.8.apk)
- [Sources complètes V43.8](releases/1870_v0.8.43.8_Sources.zip)
- [Changements et vérifications](releases/VERSION_0843_8.md)
- [Partie réelle T20 : diagnostic du flanc droit et propositions IA](audit_v43/ANALYSE_PARTIE_T20_FLANC_DROIT.md)

Nom et portée du fusil retirés de la fiche des fantassins et QG, sans modifier le tir. Cavalerie en village à 1,25 conservée. IA de production inchangée ; diagnostic et proposition de débordement séparés. 85 vérifications réussies ; aucun essai Android physique. Installer sans désinstaller.

---

# Archive : V43.7

- [Télécharger l’APK V43.7](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.7.apk)
- [Sources complètes V43.7](releases/1870_v0.8.43.7_Sources.zip)
- [Règle validée, tests et compatibilité](releases/VERSION_0843_7.md)

Défense de cavalerie en village réduite de 1,50 à 1,25 pour les deux camps, conformément à la validation utilisateur. Infanterie à 1,50, charge à 2 PA, tirs et ripostes conservés. Sauvegardes précédentes compatibles. 4 825 vérifications réussies. APK compilé et signé, aucun essai physique Android. Installer par-dessus sans désinstaller.

---

# Archive : V43.6

- [Télécharger l’APK V43.6](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.6.apk)
- [Sources complètes V43.6](releases/1870_v0.8.43.6_Sources.zip)
- [Correction de l’export, tests et limites](releases/VERSION_0843_6.md)

Correction d’un faux échec d’export après écriture sur Android ; relecture intégrale obligatoire conservée. 67 vérifications réussies. Aucun test physique Android. Installer par-dessus sans désinstaller. Corrections V43.5 conservées, aucune modification de l’IA ou des règles.

---

# Archive : V43.5

- [Télécharger l’APK V43.5](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.5.apk)
- [Sources complètes V43.5](releases/1870_v0.8.43.5_Sources.zip)
- [Changements, tests et limites](releases/VERSION_0843_5.md)

Contour rouge de même taille que le vert fluo. Correction de la coupure logistique causée par un ennemi totalement encerclé sur ses six hexagones voisins. Chiffre de force conservé. 200 vérifications réussies ; aucun essai Android physique. Installer par-dessus sans désinstaller.

---

# Archive : V43.4

- [Télécharger l’APK V43.4](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.4.apk)
- [Sources complètes V43.4](releases/1870_v0.8.43.4_Sources.zip)
- [Changements et vérifications](releases/VERSION_0843_4.md)

Seul le numéro d’unité en haut à droite est retiré. Le chiffre de force reste en bas du pion. Installer sans désinstaller l’application. Règles et IA inchangées.

---

# Archive : V43.3 — pions sans numéros

- [Télécharger l’APK V43.3](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.3.apk)
- [Sources complètes V43.3](releases/1870_v0.8.43.3_Sources.zip)
- [Changements et vérifications](releases/VERSION_0843_3.md)

Numéros d’unité et chiffres d’effectif retirés des pions ; effectifs consultables dans les fiches. Export de sauvegarde et corrections précédentes conservés. Aucun changement de comportement de l’IA. Installer sans désinstaller l’ancienne version. APK compilé et signé ; aucun essai sur appareil physique.

---

# 1870 : Frœschwiller-Wœrth — V43.2

**V43.2 ajoute l’export de la partie courante en JSON. Le comportement de l’IA et toutes les règles V43.1 sont conservés.**

- **[Télécharger l’APK V43.2](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.2.apk)**
- **[Sources complètes V43.2](https://github.com/ratapignata/campagne-1870/raw/refs/heads/main/releases/1870_v0.8.43.2_Sources.zip)**
- [Utilisation et changements](releases/VERSION_0843_2.md)
- [Tests exécutés et limites](releases/TESTS_V43_2.md)
- **[Audit complet de l’IA Difficile V43](audit_v43/AUDIT_IA_V43.md)**
- [Diagnostic : sources de test, traces et données](releases/1870_V43_Diagnostic_IA_2026-10-21.zip)
- [Empreintes SHA256](releases/SHA256SUMS.txt)

Pour transmettre une partie : installer la mise à jour sans désinstaller l’ancienne application, reprendre la partie, ouvrir **Menu → Exporter la sauvegarde**, choisir **Téléchargements**, puis **Enregistrer**. Joindre ensuite le fichier JSON depuis **Mes fichiers / Fichiers → Téléchargements**.

Export natif disponible à partir d’Android 10 avec Godot 4.5.1. L’original et sa copie de secours sont conservés. Le JSON inclut toute la partie, les informations cachées et les paramètres IA, pour permettre un diagnostic exact.

11 suites : **6 103 contrôles fonctionnels réussis**, dont 28 sur l’export. Archive propre extraite et export retesté : 28/28. APK 0.8.43.2, code 59, signature et alignement vérifiés, même certificat de développement que V43.1. Aucun essai physique Android ; le sélecteur Android doit encore être essayé sur appareil.

Raoult entre sur un voisin libre et praticable si un ennemi occupe son entrée. Charge 2 PA, variante B 0,90, ripostes, isolement, commandement, ravitaillement, 20 tours, score 60/20/20, objectifs 3/2/1, 95 000 Allemands/50 unités : inchangés. Normal/Difficile, aucun bouton TIRER, aucun bonus IA.

Sources Godot 4.5.1 dans `prototype_1870`. Le diagnostic de l’IA Difficile est terminé : 20 tours des 95 unités contre une défense française mobile, 1 936 contrôles réussis. Au T12, 17 unités restent sans commande et 106,25 PA sont inutilisés ; les Prussiens finissent par prendre le dernier objectif au T19 et gagnent 82,42 contre 16,65. Congestion de progression, choix de tirs avant assaut et sécurisation des conquêtes sont détaillés dans le rapport. Ce n’est pas une reproduction de la partie personnelle du joueur. Aucune correction du comportement IA n’est appliquée à cet APK ; l’accord de l’utilisateur est attendu. Les versions précédentes restent archivées dans `releases` et l’historique Git.
