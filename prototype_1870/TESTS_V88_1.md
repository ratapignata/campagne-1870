# Tests V88.1 — cavalerie de lisière

Godot 4.5.1 stable officiel. Correctif de la branche `v88-cavalry-eastern-edge`.

- 63 suites historiques réexécutées : 8 709 assertions fonctionnelles réussies, aucun échec d’assertion ni erreur de script.
- Nouvelle suite `tests/v43/test_cavalry_eastern_edge.gd` : 33/33 assertions réussies. Total : 8 742 assertions dans 64 suites distinctes.
- Résultat strict des processus : 63/64 suites propres. `v43/test_ui` réussit ses 30/30 assertions mais conserve l’avertissement ObjectDB et l’erreur de fermeture « 2 resources still in use at exit », déjà observés en V88. Il ne s’agit donc pas d’une campagne entièrement sans diagnostic.
- Après mise à jour du numéro de version : nouvelle suite 33/33, UI V43.14 14/14 et référence Normal V75 118/118, soit 165/165 vérifications supplémentaires, non additionnées au total distinct ci-dessus.
- Sauvegarde V88 T3 du joueur : chargement intégral et validation natifs, observation inchangée, premier ordre français T4 légal, SHA-256 du fichier original inchangé. Le tour prussien est terminé immédiatement sur une copie ; la capture T5 n’est pas reproduite.
- Scénarios contrôlés sur la vraie géographie : deux cavaliers à la lisière, attente quand aucune charge n’est viable, trajet routier payé en un tour, progression forestière payée sur deux tours, charge réelle après approche payée, maintien après sauvegarde/reprise, libération d’un poste menacé et absence de cible cachée.
- Import du projet et export Android release réussis. APK 0.8.88.1, code 36, même identifiant et même certificat prototype que V88. Signature, alignement et CRC vérifiés. Le démon ADB était absent : aucun essai Android sur appareil ou émulateur.
- Comparaison avec l’APK V88 : 265 fichiers du moteur/règles/ressources comparés restent identiques ; seuls les scripts existants `french_hard_v88.gdc` et `presentation/main.gdc` diffèrent dans cet ensemble, et le nouveau module de cavalerie est présent. Le moteur natif, la carte et les politiques Normal sont identiques.

Aucune nouvelle bataille complète de 20 tours n’a été exécutée pour ce correctif ciblé. Les simulations de V88 décrites dans les anciens rapports ne sont pas attribuées à V88.1. La tenue de la lisière dans toutes les parties et une amélioration globale du score ne sont pas établies.

Les essais initiaux qui échouaient sur la priorité d’une relève d’infanterie ont conduit à une correction, puis la suite Niederwald a été réexécutée avec succès. Une première attente de test supposait aussi à tort qu’un détour routier légal ne pouvait pas finir en un tour ; les scénarios finaux vérifient séparément ce détour et l’approche nécessitant deux tours.
