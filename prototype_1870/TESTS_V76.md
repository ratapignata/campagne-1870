# Tests V76 — exécutés le 3 décembre 2026

Godot 4.5.1 officiel. 46 suites finales, 7293 contrôles réussis ; dont 163 spécifiques V76. Menu et BD2 : 5/5. Copie native privée V75 T20 : 1310/1310, validation, conservation des effectifs, journal, score et sauvegarde/relecture exacte. Total technique hors simulations et import à froid : 8608. La pièce jointe originale n’est plus montée ; ce contrôle utilise sa copie native intégrale conservée lors de l’audit, sans l’inclure dans les sources livrées.

Références avant changement : 346/346 sur V75, règles et Normal. Les premières itérations de tests ont révélé un écran d’infanterie masquant le canon, une conservation d’occupation pendant une prévision de transit et des contrats historiques de Normal devenus obsolètes ; corrections et recontrôles ciblés effectués. Aucun échec dans les suites finales. Les anciens contrats Normal ont été adaptés à la référence V75 explicitement demandée, sans supprimer les contrôles de légalité.

Périmètre : Niederwald vide/occupé/relève, vraie dépense de PA et retranchement, garnisons conservées, soutien limité, liaisons coupées ; batterie menacée par une approche routière, évacuation, itinéraire ami, nouvelle menace, écran masquant ; contre-attaque adjacente/après approche, vraie riposte, tir du canon protégé, refus d’assaut défavorable/PA insuffisants/arrêt de rivière/liaison nouvellement perdue. Parité Normal V75 sur séquences et styles, observation intacte, mondes cachés, sauvegardes, coûts, renforts Raoult, cavalerie, variante B, interface graphique et introduction.

Simulation : deux secteurs de 21 unités, chacun 20 tours complets avec défense active ; contrôle séparé d’une seule phase française au T8 sur 95 unités déclarées. Résultats et limites dans COMPARAISON_IA_V76.md. Aucune simulation chronologique complète de 95 unités revendiquée.

APK release réellement exporté, signature vérifiée, certificat V75 identique, alignement et CRC vérifiés ; présence des nouveaux modules compilés, du Normal V75, Graphisme12 et BD2 ; tests et dossiers de développement exclus de l’APK. Les images et le moteur natif ont les mêmes empreintes que V75. Un avertissement de connexion ADB au daemon absent apparaît lors de l’import/export ; il n’empêche pas l’export signé. Installation, fluidité et interactions tactiles sur appareil et émulateur : non réalisées.

Les preuves détaillées sont dans tests/results/v76. L’import et les contrôles sur archive extraite sans cache sont consignés séparément dans cold_checks.json.
