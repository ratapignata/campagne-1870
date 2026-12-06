# Reproduire les essais V79

Utiliser Godot 4.5.1, depuis le dossier contenant prototype_1870. Exemple Linux :

```sh
XDG_DATA_HOME=/tmp/1870-v79-reproduction godot --headless --path prototype_1870 --script res://tests/v43/simulate_v79.gd -- v79_cover sector /tmp/v79-secteur.json 20 929344 1
```

Créer des chemins de sortie distincts pour chaque essai. Politiques françaises :

- `v75` : référence indépendante V75, conservée dans le Normal.
- `v78` : contrôleur V78.
- `v79` : premier candidat 4cc1e4d, conservé dans tests/reference_v79_initial ; non livré comme politique active.
- `v79_fire` : candidat c1c01b4, conservé dans tests/reference_v79_fire ; remplacé.
- `v79_positions` : candidat ec83324, conservé dans tests/reference_v79_precover ; remplacé.
- `v79_cover` : contrôleur français Difficile livré, 92a87bd ; prend certains tirs avant un court repli payé.

Recommencer avec la graine `480148`. La Prusse utilise toujours la référence V75 Difficile active. Le secteur change explicitement les positions de 21 unités originales et les fait toutes arriver au tour 1 ; statistiques, carte et règles restent natives. Comparer les empreintes starting_hash et vérifier complete=true, finished=true, last_turn=20, failures=0 et 40 phases. Ces secteurs ne sont pas la bataille complète ni un replay humain.

Utiliser aussi `sector26` : il ajoute trois réserves françaises et deux régiments prussiens originaux, aux positions définies explicitement dans le simulateur. Effectifs : 16 500 Français et 24 600 Prussiens. Positions et arrivées restent identiques entre références et candidat. Le jeu principal conserve intégralement sa géographie, ses effectifs et ses arrivées. Les rapports livrés contiennent toutes les comparaisons, y compris défavorables.

Le nom interne `v79_final` a désigné ec83324 pendant le développement. Les rapports livrés de cette politique portent le nom exact `v79_positions`. Pour reproduire la livraison, utiliser `v79_cover` ; le simulateur le sélectionne explicitement.

Le checkpoint `full_t8` exécute seulement la phase française de l’état chronologique préexistant au tour 8, avec 95 unités déclarées. Il ne faut pas le présenter comme vingt tours complets. Le mode `full` permet une nouvelle bataille chronologique à 95 unités, mais aucune nouvelle simulation complète de ce type n’a été exécutée pour V79.

Tests ciblés :

```sh
XDG_DATA_HOME=/tmp/1870-v79-tests godot --headless --path prototype_1870 --script res://tests/v43/test_v79.gd
XDG_DATA_HOME=/tmp/1870-v79-positions godot --headless --path prototype_1870 --script res://tests/v43/test_v79_positions.gd
XDG_DATA_HOME=/tmp/1870-v79-cover godot --headless --path prototype_1870 --script res://tests/v43/test_v79_cover.gd
```

Les exports personnels du joueur ne sont pas inclus dans les sources.
