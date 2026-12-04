# Références des modes — V70.5

| Camp contrôlé par l’IA | Normal | Difficile |
| --- | --- | --- |
| France, joueur Prusse | Dernière stratégie V70.4 Difficile, figée | V70.4 Difficile inchangée |
| Prusse, joueur France | V70.4 Normal inchangée | V70.4 Difficile inchangée |

Le Normal français utilisait auparavant V70 avant V70.1. Il utilise maintenant V70.4, conformément à la demande. Les deux modes français ont la même stratégie à ce stade ; aucun nouveau renforcement du Difficile n’est présenté comme réalisé.

Six scripts `v704_normal_*` et `ai_profiles_v704.json` conservent la référence. Le routage modifie le niveau uniquement dans une copie de planification pour exécuter l’ancien contrôleur Hard ; le véritable état du moteur et les sauvegardes restent Normal (`medium`). Les règles actuelles, y compris les calendriers natifs, sont conservées. Les calendriers du joueur Prusse sont vérifiés identiques dans les tests de règles.

Les copies de production et le témoin indépendant des tests sont comparés au commit publié V70.4. Seuls leurs chemins de préchargement sont adaptés. Le corps tactique courant du Difficile et des deux politiques prussiennes reste identique octet pour octet après le routage Normal.
