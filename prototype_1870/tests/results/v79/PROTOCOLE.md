# Reproduire les essais V79

Utiliser Godot 4.5.1, depuis le dossier contenant prototype_1870. Exemple Linux :

```sh
XDG_DATA_HOME=/tmp/1870-v79-reproduction godot --headless --path prototype_1870 --script res://tests/v43/simulate_v79.gd -- v79_fire sector /tmp/v79-secteur.json 20 929344 1
```

Créer des chemins de sortie distincts pour chaque essai. Politiques françaises :

- `v75` : référence indépendante V75, conservée dans le Normal.
- `v78` : contrôleur V78.
- `v79` : premier candidat 4cc1e4d, conservé dans tests/reference_v79_initial ; non livré comme politique active.
- `v79_fire` : contrôleur français Difficile livré dans V79, c1c01b4.

Recommencer avec la graine `480148`. La Prusse utilise toujours la référence V75 Difficile active. Le secteur change explicitement les positions de 21 unités originales et les fait toutes arriver au tour 1 ; statistiques, carte et règles restent natives. Comparer les empreintes starting_hash et vérifier complete=true, finished=true, last_turn=20, failures=0 et 40 phases. Ces secteurs ne sont pas la bataille complète ni un replay humain.

Le checkpoint `full_t8` exécute seulement la phase française de l’état chronologique préexistant au tour 8, avec 95 unités déclarées. Il ne faut pas le présenter comme vingt tours complets. Le mode `full` permet une nouvelle bataille chronologique à 95 unités, mais aucune nouvelle simulation complète de ce type n’a été exécutée pour V79.

Tests ciblés :

```sh
XDG_DATA_HOME=/tmp/1870-v79-tests godot --headless --path prototype_1870 --script res://tests/v43/test_v79.gd
```

Les exports personnels du joueur ne sont pas inclus dans les sources.
