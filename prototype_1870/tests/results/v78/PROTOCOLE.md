# Reproduire les comparaisons

Depuis le dossier contenant project.godot, avec Godot 4.5.1 :

```sh
godot --headless --path . --script res://tests/v43/simulate_v78b.gd -- v75 full /tmp/v75_s1.json 20 929344 1
godot --headless --path . --script res://tests/v43/simulate_v78b.gd -- v78 full /tmp/v78_s1.json 20 929344 1
godot --headless --path . --script res://tests/v43/simulate_v78b.gd -- v75 full /tmp/v75_s0.json 20 971650 0
godot --headless --path . --script res://tests/v43/simulate_v78b.gd -- v78 full /tmp/v78_s0.json 20 971650 0
```

Les JSON de résultats et états natifs finaux sont livrés. Utiliser des répertoires utilisateur séparés pour les tests de sauvegardes et d’interface. Les simulations utilisent uniquement le scénario initial et des graines explicites, sans sauvegarde personnelle. L’argument facultatif de reprise est un rapport de phases terminées, pas un état de jeu inventé : les ordres enregistrés repassent par les API natives et les décisions françaises du préfixe sont recalculées. Au premier changement, la phase entière reprend depuis son état natif exact, sans fabriquer de PA ni de continuation.
