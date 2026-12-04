# V70.4 — essai sur l’efficacité du feu de la France Difficile

1er décembre 2026. Branche distincte `v70-4-french-fire`, base V70.3 publiée `848b3de`. Versions précédentes préservées. **Version d’essai : les cas ciblés sont validés, mais une défense globalement plus difficile n’est pas démontrée. V70.3 reste la référence stable ; cette branche ne la remplace pas et n’est pas fusionnée avec main.**

La France Difficile évalue désormais les cibles de ses canons selon les pertes prévisibles avec la formule native : distance, couverture, retranchement, formation, effectifs et munitions. La valeur des objectifs, les menaces sur les arrières et les ripostes continuent d'intervenir. Les nouveaux calculs ne changent aucun dégât réel et ne lisent pas les positions ennemies cachées.

Une infanterie de soutien sans cible peut ouvrir une ligne de tir par un déplacement d'un seul hexagone, en conservant les PA du tir. Elle ne quitte pas un retranchement, une garnison ou une mission de réserve/protection ; le couvert, les liaisons et les lignes de tir alliées sont préservés, et l’exposition estimée au feu ennemi observé ne doit pas augmenter. La salve suivante est réévaluée depuis l'observation actualisée et annulée si elle devient illégale ou si une évacuation est nécessaire. Aucun franchissement non ponté n'est utilisé pour promettre un tir après un arrêt de rivière.

Les positions de déplacement et de repli des canons sont également évaluées selon leur contribution effective au feu. Une hauteur sans ligne de tir ne reçoit plus une forte préférence automatique. Les conditions de sécurité, d'écran, de liaisons et les coûts d'attelage/déploiement restent respectés ; une retraite urgente demeure possible même sans position de tir immédiatement accessible.

Lorsqu’un tir d’infanterie est déjà retenu, sa cible est réévaluée selon le rendement attendu et la riposte, tout en conservant la valeur des objectifs. Un déplacement facultatif consommant le budget du tir disponible est pénalisé. La préparation des positions couvertes avant le contact, les contre-attaques sur les objectifs, les réserves de dégagement et les évacuations urgentes restent préservées.

La garnison d'infanterie de Wœrth, son occupation légale et son retranchement sont conservés. Le Normal français reste figé sur V70 avant V70.1 ; les deux IA prussiennes sont inchangées. Aucun changement de portée, puissance, coût de PA, riposte, isolement, reddition, commandement, ravitaillement, renforts, effectifs, calendrier, vingt tours, objectifs ou score 60/20/20. Graphisme 12 et BD 2 conservés.

## Installation et sauvegardes

APK `0.8.70.4`, code Android **19**, même application `org.woerth1870.prototype.graphics2dexp` et même certificat que V70.3. Installer par-dessus sans désinstaller pour conserver les données.

Pour évaluer les améliorations : nouvelle partie, joueur **Prusse / Difficile**. Une sauvegarde conserve son mode. Une partie terminée reste terminée ; une reprise en cours utilise les nouvelles décisions futures sans réécrire les événements passés. Aucun nouveau format ni migration de sauvegarde.

Les tests et comparaisons réellement exécutés figurent dans `TESTS_V70_4.md` et `COMPARAISON_IA_V70_4.md`. Un gain dans une situation tactique ne garantit pas une supériorité dans toutes les parties. Aucun essai physique ou émulateur Android revendiqué.
