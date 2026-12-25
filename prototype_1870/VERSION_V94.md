# V94 — défense boisée, feu et prévisualisation des canons

Version Android 0.8.94, code 43. Branche v94-forest-fire-support, V93 et branche principale préservées.

Le Difficile conserve la base V85 et les acquis V88 de V93. Il ajoute des positions de Niederwald dans le même massif boisé, choisies selon la ligne de vue réelle des canons observés, puis des retranchements payés. Une issue doit rester ouverte ; un repli d’urgence peut quitter le bois si la fermeture menace. Il n’existe aucune immunité dans les arbres et aucune information sur les ennemis cachés.

Les groupes coupés recherchent un rapprochement payé de leur propre QG. Les débouchés de Reichshoffen reçoivent des défenseurs et les unités ennemies qui bloquent la source deviennent des cibles de dégagement. Les destinations proposées sont vérifiées avec les réseaux après déplacement ; une simple proximité de la source ne suffit pas.

Les évacuations urgentes, la relève et les écrans sont conservés avant le feu facultatif. Les lignes de tir des canons sont dégagées avant les travaux ou les déplacements de réserve. Les positions productives tirent avec les coûts et les munitions natifs ; aucun objectif de nombre de tirs n’est garanti avant mesure.

Quand un canon est attelé, les points blancs des déplacements sont visibles en même temps que les cases jaunes de portée après mise en batterie depuis la position actuelle. Cette portée est une prévision, avec budget d’activation normal, distincte d’un tir disponible ce tour. Les cibles ne sont pas déclarées immédiatement tirables. Ni mise en batterie, ni PA, ni tir ne sont accordés par la prévision. Le brouillard et la géométrie des lignes de vue sont conservés.

Normal : politique V75 et protection 15 % inchangées. Difficile : protection 25 %. Graphisme 12, BD 2, Chassepot actif/riposte 4, canons français 6/Krupp 8, charges 2 PA, réactions, isolement, effectifs/renforts, QG Raoult, 20 tours, score 60/20/20, terrain et sauvegardes conservés. Le scénario JSON reste identique octet par octet à V93 : aucune migration ni modification du format n’est nécessaire.

Les mesures finales, captures et limites figurent dans RAPPORT_V94.md et TESTS_V94.md à la livraison. Aucun essai physique Android n’est revendiqué.

La validation a révélé une oscillation de repli de cavalerie : les déplacements de repli doivent désormais améliorer des critères ordonnés de liaison, exposition et profondeur. Les charges favorables ne sont pas filtrées par ce contrôle. Aucun état de sauvegarde supplémentaire.

La recherche de repli inutile d’un cavalier déjà sûr est supprimée en V94. V93 expose un point d’extension désactivé par défaut, qui laisse son ancien comportement inchangé ; seul V94 conserve un poste stable encore lié, avec plusieurs issues, sans alerte du modèle global existant ni exposition au feu jugée excessive. La copie de planification passe alors aux autres unités. Les charges favorables et les extractions d’urgence restent actives.
