# Références des modes — V70.3

| IA et mode | Référence appliquée |
| --- | --- |
| France — Normal, joueur Prusse | Ancien **Difficile V70**, publié avant V70.1, commit bab7655 |
| France — Difficile, joueur Prusse | Difficile V70.2 inchangé |
| Prusse — Normal, joueur France | Normal V70.2 inchangé |
| Prusse — Difficile, joueur France | Difficile V70.2 inchangé |

Avant V70.3, le Normal français utilisait la référence V43.17 Difficile. Le changement demandé remplace cette référence par la défense Difficile de V70. Le mode sauvegardé reste Normal (ID interne medium), même si le contrôleur historique est exécuté avec son ancien profil Hard dans une copie de planification.

Le chargement d’une ancienne stratégie ne charge pas les anciennes règles du jeu. Les règles natives et les calendriers de renfort du mode effectivement choisi sont conservés. Aucune règle ou caractéristique militaire ne change selon cette délégation.

La référence Normal inclut quatre fichiers v70_normal_* et ai_profiles_v70.json. Le test compare leurs décisions et plans de déplacement à un témoin indépendant issu de la V70 publiée, sur plusieurs états et les deux styles. Le Difficile français et les deux politiques prussiennes sont comparés séparément au témoin V70.2.
