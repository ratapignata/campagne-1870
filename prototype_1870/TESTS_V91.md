# Tests V91 réellement exécutés

Godot 4.5.1 stable officiel. Gameplay corrigé et gelé au commit 550c9a4.

- Campagne finale : 67 suites / 8832 assertions, zéro échec et zéro diagnostic d’erreur dans cette exécution.
- V91 : 29/29. V85 actif : 35/35. Stabilité des positions/canons active : 26/26. Cavalerie de lisière active : 33/33. Wœrth et réserve active : 74/74.
- Import d’une copie sans cache puis cinq suites : 284 assertions fonctionnelles réussies ; quatre suites propres, UI 30/30 avec avertissement ObjectDB/2 ressources restant utilisées à la fermeture (code de sortie 0). Les sources du projet et celles de cette copie sont identiques pour le code de jeu.
- Une nouvelle bataille complète V91 : 95 unités, 20 tours / 40 phases, graine769233/style1, adversaires actifs. 4911 contrôles natifs, zéro échec. Contrôles de sauvegarde/relecture aux tours1/10/20 et points de reprise atomiques par phase.
- Référence comparative V90 : bataille complète déjà exécutée lors de sa livraison, pas une nouvelle simulation V91 ni une partie humaine. État initial, scénario et moteur identiques, même protection25 %.
- Réconciliation indépendante des événements avec les pertes, prisonniers, effectifs et score60/20/20. Suivi séparé des tirs actifs et ripostes.
- Signature, package, version0.8.91/code39, CRC et alignement APK vérifiés ; identité des82 scripts compilés de moteur/IA avec la bataille finale.
- Les premiers tests ont détecté des continuations de charge et des priorités de préparation à intégrer ; le poste silencieux immobilisé a fait échouer un vrai test actif. Il a été corrigé, testé en déplacement payé puis tir réel ; la bataille incomplète et l’APK de mise au point sont exclus de la livraison. Des anciennes attentes de stratégie ont été explicitement séparées de la politique actuelle.
- Ancien avertissement UI ObjectDB/ressources observé en mise au point et dans la copie sans cache, absent de la campagne principale finale ; aucun correctif de fuite revendiqué.
- Aucun essai physique Android ou sur émulateur.

## Reproduction

```sh
godot --headless --path prototype_1870 --script res://tests/v43/test_v91_defence.gd
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v91_full.gd -- V91 /tmp/bataille_v91.json 769233 hard 1
```

Le test de bataille utilise le scénario original, avec un checkpoint après chaque phase. Les empreintes des scripts compilés protègent la reprise dans un exécutable exporté, comme celui utilisé pour la validation livrée. En lançant directement les sources, utiliser un nouveau chemin de sortie après tout changement de code : les fichiers .gdc ne sont alors pas présents et cette protection de reprise ne couvre pas les scripts .gd. Utiliser des dossiers XDG accessibles dans un environnement Cloud. Les fichiers de mise au point ne constituent pas des validations finales.
