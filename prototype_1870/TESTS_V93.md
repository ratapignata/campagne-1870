# V93 — tests réellement exécutés

Godot 4.5.1 stable officiel ;148 entrées de jeu figées. Résultats bruts dans tests/results/v93.

- 75 suites, 9005 assertions fonctionnelles réussies, zéro assertion échouée. Classement strict :75/75. Les 75 suites passent également le classement strict dans cette exécution. Un avertissement intermittent ObjectDB/ressources à la fermeture UI a été observé dans les essais intermédiaires ; aucun correctif de fuite n’est revendiqué.
- Nouvelles suites : test_v93_defence.gd30/30 ; test_v93_reactions.gd34/34 ; test_v93_artillery_ui.gd13/13 ; test_v93_relief.gd20/20. Programme exporté natif :43/43 ;92 scripts compilés de moteur/IA identiques à l’APK.
- Deux nouvelles batailles complètes de20tours/40phases/95unités, mêmes état initial, scénario, graine et règles V93 : V85+acquisV88 contre V93. Témoin :4922 contrôles sans échec ; V93 :5166. Sauvegarde/relecture aux tours1/10/20. Scores et conservation des pertes recomputés. Voir full_comparison.json et RAPPORT_V93.md.
- Secteur synthétique de21unités sur8tours : quatre politiques comparées dans les mêmes conditions. Seule la version finale de la V93 est retenue. Ce secteur n’est pas présenté comme une bataille complète.
- Ripostes vérifiées par de vrais échanges de tirs : Chassepot3/4hexagones autorisés,5refusé ; canon français6autorisé,7refusé ; riposte sans PA, consommation d’une seule réaction, seconde riposte refusée, canon attelé/ligne masquée/déroute. Aucun tir automatique au déplacement seul.
- Interface exécutée en mode graphique et capturée aux zooms0,6/1/1,8 : cases légales, obstacle boisé, sélection/désélection, attelage, premier toucher de visée et second toucher de tir, coût canon3PA inchangé.
- Anciennes suites : coûts, assauts, cavalerie, ripostes, variantB, isolement, QG Raoult, renforts, sauvegardes et export, brouillard, Normal, objectifs, graphismes et BD. Les contrats adaptés à la portée4, au nouveau contrôleur et au repli anticipé sont décrits dans le rapport. Le comportement historique V92 est testé séparément en injectant explicitement son contrôleur conservé.
- APK0.8.93/code42 : même identifiant et certificat que V92 ; CRC et alignement validés ;294 ressources d’exécution existantes inchangées. Hors quatre nouveaux modules d’IA, seuls le routeur, les libellés de version, le rendu des zones de tir, le texte d’aide et la portée/migration de scénario changent.
- Sources extraites sans caches et réimportées :6 suites / 2 539 contrôles réussis, avec 148 entrées de jeu identiques. Ce total est distinct de la non-régression principale.
- Les calculs partiels abandonnés et essais intermédiaires échoués sont exclus des validations finales. Aucun essai physique Android, émulateur, série multigraine ou nouvelle bataille Normal n’est revendiqué.

Exécution ciblée :

```sh
godot --headless --path prototype_1870 --script res://tests/v43/test_v93_defence.gd
godot --headless --path prototype_1870 --script res://tests/v43/test_v93_reactions.gd
```

Le pilote complet simulate_v93_full.gd accepte après `--` : `V93 /tmp/full_v93.json 769233 hard 1`. Il paie chaque ordre et écrit des points de contrôle de phase ; sa reprise exige les mêmes sources compilées et le même scénario.
