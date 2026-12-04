# Reproduire les contrôles V77

Godot 4.5.1 officiel, depuis le dossier contenant `prototype_1870`. Remplacer `godot` par le chemin du binaire installé. Utiliser un dossier utilisateur Godot isolé pour les tests de sauvegarde et de menu ; ne pas lancer les tests dans le profil contenant sa partie personnelle.

## Cas ciblés

```sh
godot --headless --path prototype_1870 --script res://tests/v43/test_v77_batteries.gd
godot --headless --path prototype_1870 --script res://tests/v43/test_v76_normal.gd
godot --headless --path prototype_1870 --script res://tests/v43/test_v76_nieder.gd
godot --headless --path prototype_1870 --script res://tests/v43/test_v76_counters.gd
```

Les noms V76 des suites conservées sont historiques : elles testent le contrôleur courant et le Normal figé V75. Les résultats détaillés sont dans `tests/results/v77/regression.json`.

## Deux secteurs de 20 tours

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v77.gd -- v77 sector /tmp/v77_style0.json 20 918536 0
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v77.gd -- v77 sector /tmp/v77_style1.json 20 918536 1
```

Chaque secteur utilise 21 unités, leurs statistiques d’origine, la carte réelle et des positions/arrivées synthétiques déclarées dans `sector()`. Les deux camps agissent. La Prusse utilise la référence V75 figée, identique à celle du comparatif V76. Le rapport final doit contenir `complete:true`, `finished:true`, 40 phases et `failures:0`. Le fichier `.state.json` conserve l’état final de simulation.

Les références V76 ont été réellement exécutées lors de sa livraison et sont incluses sous `tests/results/v77/sector_0_v76.json` et `sector_1_v76.json`. Pour les régénérer, ouvrir les sources V76 conservées séparément. Changer simplement l’étiquette de politique dans le simulateur V77 ne restaure pas l’ancienne IA. Les empreintes `starting_hash` doivent correspondre dans chaque paire.

## Phase française du point de contrôle T8

```sh
godot --headless --path prototype_1870 --script res://tests/v43/simulate_v77.gd -- v77 full_t8 /tmp/v77_T8.json 8 918536 0
```

Il s’agit d’une seule phase française, sur un état provenant d’une simulation chronologique antérieure avec 95 unités déclarées. Une réussite ne constitue pas une nouvelle bataille complète de 95 unités ni le rejeu d’une partie humaine.
