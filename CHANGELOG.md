# CHANGELOG — Nickel

## 2026-12-31 — Envoi de la 1.7.0 clos
- [DOC] Validé par Kinder (« c'est ok ») ; mission sortie du bloc STATUT, projet « En production », version-1.7.0 fusionnée dans main.

## 2026-12-30 — 1.7.0 (5006) : paquet Play prêt, rien d'envoyé
- [BUILD] `publication/app-release.aab` signé (même certificat que la 1.5.0) ; `flutter analyze` sans problème, 290 tests sur 290 ; notes de version en section 12 de `publication/PUBLICATION_PLAYSTORE.md`.

## 2026-12-19 — Famille Proche-petit groupe
- [DOC] Fiche : famille « Proche-petit groupe » au lieu de « Perso » (décision de Kinder, D18) ; sections 5 et 7 ajoutées.

## 2026-12-16 — Fiche remise à plat
- [DOC] Remise à plat de `PROJET_CONTEXTE.md` (2260 → moins de 400 lignes) : un seul bloc STATUT, ligne Famille (Perso, D1), sections 1 à 10 du gabarit. Historique déplacé mot pour mot dans `docs/historique_fiche.md`.

## 2026-12-05 — Retour d'usage n°10 clos
- [DOC] Validation écrite de Kinder : « Je valide le 10 ». Détail dans `docs/archive/missions_closes.md`. Le n°11 passe « En attente de ton test ».

## 2026-12-05 — Retour d'usage n°11 fusionné dans main
- [DOC] Sur accord de Kinder (« Oui, fusionne ») : `nickel-unification-pieces` fusionnée dans `main`, branche supprimée. Le n°11 passera « En attente de ton test » après la validation du n°10.

## 2026-12-05 — Retour d'usage n°11 : vérifié, accord de fusion attendu
- [CHECK] Vérification finale par une session neuve : critères des étapes 1 à 3, version et APK réussis, aucun échec. Non vérifiés : critères à l'écran, installation par-dessus la 1.6.0, contrôle rapide.
- [DOC] Bilan : « Gérer la maison » s'ouvre depuis « Maison » et reprend ses pièces et l'état des tâches ; version 1.7.0 (5006). Rien d'envoyé au Play Store.

## 2026-12-05 — Retour d'usage n°11, étape 4 : version 1.7.0
- [BUILD] Version 1.7.0 (5006), APK signé comme la 1.6.0 ; 290 tests de l'application, 7 du serveur, 5 des règles réussis ; captures et prompt de vérification prêts.

## 2026-12-05 — Retour d'usage n°11, étape 3 : l'accès
- [UI] « Gérer la maison » s'ouvre aussi depuis l'onglet « Maison », à côté de « Paramètres » (le bouton d'« Équipe » reste) ; les messages d'aide indiquent ce chemin.

## 2026-12-05 — Retour d'usage n°11, étape 2 : les tâches
- [UI] Dans « Gérer la maison », chaque tâche montre le même état et le même tour que l'accueil, dans le même ordre, avec sa fréquence et son produit ; l'astuce reste dans « Modifier » ; toucher la ligne propose « Modifier » et « Supprimer », rien ne se coche.

## 2026-12-05 — Retour d'usage n°11, étape 1 : les pièces
- [UI] « Gérer la maison » présente les pièces comme l'accueil (icône, cadre, résumé), repliées à l'ouverture ; pièce vide en cadre neutre « Aucune tâche » ; icône affichée entourée dans « Modifier la pièce » ; « Modifier » et « Supprimer » l'un sous l'autre.

## 2026-12-05 — Retour d'usage n°11 : pause forfait avant l'étape 1
- [DOC] Forfait à 85 % sur 5 h au démarrage du chantier : rien lancé ni codé, relais. Reprise à l'étape 1.

## 2026-12-05 — Retour d'usage n°11 : plan validé
- [DOC] « Gérer la maison » à unifier avec l'onglet « Maison » ; plan (4 étapes) et critères validés par Kinder (§ 37). Statut « Plan prêt », rien de codé.

## 2026-12-05 — Retour d'usage n°10 fusionné dans main
- [DOC] Sur accord de Kinder (« Oui, fusionne ») : `nickel-retour-n10` fusionnée dans `main`, branche supprimée. Mission « En attente de ton test » (1.6.0 à installer).

## 2026-12-05 — Retour d'usage n°10 : vérifié, accord de fusion attendu
- [CHECK] Vérification finale par une session neuve : critères 1 à 7 et APK 1.6.0 réussis, aucun échec. Non vérifiés : installation par-dessus la 1.5.0 et contrôle rapide (service d'installation de l'émulateur en panne, deux essais).
- [DOC] Bilan : dans l'onglet « Maison », chaque pièce a son cadre, un grand emoji (choisi d'après le nom à défaut) et un bord rouge, vert ou noir ; version 1.6.0 (5005). Rien d'envoyé au Play Store.

## 2026-12-05 — Retour d'usage n°10, clôture : suite au vert, vérification à lancer
- [CHECK] N3 sur `nickel-retour-n10` (285a63c) : analyse sans problème, 270 tests de l'application, 7 du serveur, 5 des règles (émulateur local), APK 1.6.0 présent, même certificat que la 1.5.0. Captures de l'onglet « Maison » (rendu de test, données fictives) dans `docs/archive/`, prompt dans `docs/PROMPT_VERIFICATION_RETOUR10.md`. Rien vu sur appareil, rien d'envoyé.

## 2026-12-05 — Retour d'usage n°10, étape 2 : APK 1.6.0 construit
- [CODE] [CHECK] Version 1.6.0+5005 ; `mobile/build/app/outputs/flutter-apk/Nickel-1.6.0.apk` (universel, même certificat que la 1.5.0), construit avec une copie à part de Flutter 3.41.4 (`G:\DEV_RAPIDE\flutter-3.41.4\flutter`, accord de Kinder) : analyse sans problème, 270 tests réussis. Non essayé sur appareil, rien d'envoyé. Le passage au Flutter 3.50.1 reste à faire à part.

## 2026-12-05 — Retour d'usage n°10, étape 2 : arrêtée avant l'APK, accord attendu
- [CHECK] APK 1.6.0 non produit : Flutter 3.50.1 (stable) refuse l'outil de construction Android du projet (Gradle 8.14, minimum 9.3.1). Avant ce refus : analyse sans erreur (45 avis « déprécié »), 270 tests réussis. Rien d'installé, version restée 1.5.0+5004, modifications automatiques annulées.

## 2026-12-05 — Retour d'usage n°10, étape 1 : emoji et bordure des pièces
- [FEAT] Onglet « Maison » : chaque pièce dans son cadre, grand emoji devant le nom (choisi à la main, sinon d'après le nom), bord rouge si retard, vert si rien à faire, noir fin sinon. Affichage seulement ; 270 tests réussis, 45 avis connus, rien vu sur appareil.

## 2026-12-05 — Retour d'usage n°10 : plan validé
- [DOC] Pièces de l'onglet « Maison » : maquette en tuiles refusée, menus dépliants gardés avec emoji et bordure de couleur ; plan et critères validés par Kinder (§ 36). Statut « Plan prêt », rien de codé.

## 2026-12-05 — Retours d'usage n°6, 7, 8 et 9 clos
- [DOC] Validation écrite de Kinder : « Je valide les retours 6 à 9 ». Détail dans `docs/archive/missions_closes.md`.
- [DOC] À sa demande, retours d'usage relus (conversations, fiche, code) : quatre manques ajoutés aux idées parquées (onglet « Maison » en tuiles, modèle générique, images du jeu, thèmes de l'an 2). Rien de codé.

## 2026-12-05 — Retour d'usage n°8 vérifié, APK 1.5.0 confirmé comme dernière version
- [CHECK] Vérification finale du n°8 par une session neuve, sur `main` (1.5.0+5004) : 5 critères sur 5 et contrôle rapide réussis, sans aucun écran vu (critères 1, 2 et 4 jugés sur le code seul ; suite du 2026-12-01 reprise, non relancée).
- [CHECK] `Nickel-1.5.0.apk` : version 1.5.0 (5004), universel, même certificat que la 1.4.0 ; aucun changement de code depuis sa construction, non reconstruit.
- [DOC] Flutter du PC fixe passé à 3.50.1 (après la construction) : il modifie `pubspec.lock` et quatre autres fichiers au premier lancement et signale 45 avis « material déprécié » ; modifications annulées, aucun APK construit avec. À traiter avant la prochaine version.

## 2026-12-01 — Retour d'usage n°9 : maisons de test supprimées
- [DOC] Sur accord de Kinder (la maison réellement utilisée ne doit pas être touchée) : « TEST N9 » (J4J4HS) et « TEST N9 VERIF » (EECRGT) supprimées par leur identifiant, nom et code vérifiés avant ; les trois autres maisons de la base (« Chez nous » et deux « Chez nous (test) ») non touchées.

## 2026-12-01 — Retour d'usage n°9 fusionné dans main
- [DOC] Sur accord de Kinder : `nickel-retour-9` fusionnée dans `main` (d577ad5), branche supprimée. La mission reste « En attente de ma capture ». Maisons jetables « TEST N9 » et « TEST N9 VERIF » encore en base.

## 2026-12-01 — Retour d'usage n°9 : 1.5.0 (5004) envoyée en test fermé
- [DOC] Sur accord de Kinder : version 1.5.0 (5004) envoyée pour examen en test fermé (Alpha), fichier .aab déposé par Kinder, aucun appareil compatible perdu ; contrôles automatiques de Google en cours au moment de la note, puis examen. Testeurs et pays inchangés, fiche non modifiée.

## 2026-12-01 — Retour d'usage n°9, clôture : vérifié, accords attendus
- [CHECK] Vérification finale par une session neuve (émulateur, variante x86_64 construite depuis la branche) : 10 critères sur 10 et contrôle rapide réussis ; maison jetable « TEST N9 VERIF » créée, avec « TEST N9 » à supprimer sur accord. Non vus : deux vrais téléphones, rappel, notification, départ d'un membre, largeurs 320 et 360.
- [DOC] Bilan : « Faire la pièce » (une par pièce, fréquence, tour facultatif), écran à cocher avec annulation, bonus de 10 XP, « Votre tour » sur l'accueil et dans le rappel, « Changer cette semaine ». Remarques de la vérification notées en idées parquées. Reste : envoi en test fermé, fusion, test final de Kinder.

## 2026-12-01 — Retour d'usage n°9, clôture : suite complète au vert
- [CHECK] N3 sur `nickel-retour-9` : analyse propre, 261 tests de l'application, 7 du serveur, 5 des règles (Java 21 d'Android Studio), APK 1.5.0 présent. Graphify : aucune carte dans le projet. Envoi en test fermé reporté après la vérification finale (choix de Kinder).

## 2026-12-01 — Retour d'usage n°9, étape 6 : version 1.5.0 (5004) prête, rien d'envoyé
- [CODE] [DOC] Version 1.5.0+5004 ; APK universel signé `mobile/build/app/outputs/flutter-apk/Nickel-1.5.0.apk` et paquet signé `publication/app-release.aab` (même certificat que la 1.4.0 et la 5002 ; manifeste Android identique hors numéro de version) ; notes de version dans `publication/PUBLICATION_PLAYSTORE.md` (section 10). N1 : `flutter analyze` sans problème. Non essayés : ni émulateur ni téléphone. Reste, sur accord de Kinder : l'envoi dans la Play Console.

## 2026-12-01 — Retour d'usage n°9, étape 5 close : programme serveur mis en ligne
- [SERVEUR] Sur accord de Kinder (« Oui, mettre en ligne ») : fonction `prevenirMembres` seule mise à jour (europe-west1, projet `nickel-menage-57692`, code de fb892e7) ; règles et index inchangés. Effet réel non essayé depuis la mise en ligne.

## 2026-12-01 — Retour d'usage n°9, étape 5 : rappel du jour et notification entre membres (non mis en ligne)
- [CODE] Le rappel « tâches du jour » ajoute « Votre tour : … » à la seule personne dont c'est le tour (remplaçant et membres partis pris en compte), quand la pièce est à faire, en retard ou jamais faite. Programme serveur : la ligne « pièce » n'est ni annoncée ni comptée ; modifié dans le code seulement, non mis en ligne (accord de Kinder attendu). N1 : `flutter analyze` sans problème, tests ciblés 37 sur 37 (nouveau `rappel_tour_test.dart`), serveur 7 sur 7. Rappel non essayé sur un téléphone.

## 2026-12-01 — Retour d'usage n°9, étape 4 : tour sur l'accueil, « Changer cette semaine », départ d'un membre
- [CODE] « Faire la pièce » est la première ligne de sa pièce, avec « Votre tour » ou « Tour de [prénom] » (aussi dans les listes) ; prénom sur la ligne repliée. « Changer cette semaine » dans la fiche de la tâche (remplacement d'une fois). Un membre parti sort du tour, un remplaçant parti est ignoré. Tâches ordinaires inchangées. N1 : `flutter analyze` sans problème, tests ciblés 89 sur 89 (nouveau `tour_accueil_test.dart`, 320 et 360 de large, police x1 à x2). Non essayé sur émulateur.

## 2026-12-01 — Retour d'usage n°9, étape 3 : bonus et comptages
- [CODE] « Faire la pièce » donne 10 XP à la personne qui valide si la pièce n'a plus rien en retard, du jour ou jamais fait. La ligne « pièce » compte dans l'XP, les niveaux et les Bulles, jamais comme une tâche de plus (quêtes, séries, succès, compteurs de l'Équipe et du profil). Simulation de trois mois relancée avec le bonus, aucun réglage changé : XP de la maison 4075 sans bonus, 4425 avec. N1 : `flutter analyze` sans problème, tests ciblés 95 sur 95.

## 2026-11-30 — Retour d'usage n°9, étape 2 : écran à cocher et tour
- [CODE] « FAIT » sur « Faire la pièce » (listes, pièce dépliée, « C'EST FAIT » de la fiche) ouvre un écran à cocher en trois groupes ; au moins une case ; un seul lot (tâches cochées, ligne « pièce » à 0 XP, échéances, tour), annulable quelques secondes. Le tour passe au suivant seulement si le responsable ou son remplaçant valide. N1 : `flutter analyze` sans problème, tests ciblés 72 sur 72. N2 (émulateur, second membre simulé, 1 passage) : trois groupes, annulation sans aucune écriture, tour passé au suivant après le responsable puis inchangé après un autre. Maison jetable « TEST N9 » conservée (suppression à accorder).

## 2026-11-30 — Retour d'usage n°9, étape 1 : créer et modifier « Faire la pièce »
- [CODE] « Gérer la maison » : chaque pièce propose « + FAIRE LA PIÈCE » tant qu'elle n'en a pas (nom, fréquence, option responsable avec participants et ordre) ; même formulaire à la modification, appui long compris ; formulaire des tâches ordinaires inchangé. Nouveau test `faire_piece_test.dart` (320 et 360 de large, police x1 à x2) ; `flutter analyze` sans problème, tests ciblés 28 sur 28.

## 2026-11-30 — Décision D17 : responsable possible sur une tâche « faire la pièce »
- [DOC] Contradiction signalée avec D11 et la décision du 2026-09-30 (§ 23) ; Kinder choisit l'ajustement. Réflexion en cours (phase 2), rien de codé.
- [DOC] Décisions du retour d'usage n°9 figées (« Je valide » de Kinder) et plan écrit (§ 35) puis validé (« Je valide le plan ») ; mission « Plan prêt ».

## 2026-11-30 — Retour d'usage n°8 : version 1.4.0 (5003), APK construit
- [CODE] Version 1.4.0+5003 ; deux remarques d'analyse corrigées ; nouveau test `accueil_appui_long_test.dart` (appui long, appui court, emoji de pièce).
- [CHECK] `flutter analyze` sans problème, 192 tests sur 192. APK `mobile/build/app/outputs/flutter-apk/Nickel-1.4.0.apk`, même certificat que la 1.3.0. Essai sur émulateur (variante x86_64 de la même version, installée par-dessus une version plus ancienne) : bouton « Gérer la maison » dans Équipe, appui long puis modification enregistrée, emoji de pièce choisi et affiché sur l'accueil, bouton retiré de Paramètres. Non vus : police au maximum sur ces écrans, APK universel sur un vrai téléphone. Rien d'envoyé au Play Store. Fusionnée dans `main` (bca21a1) sur accord de Kinder.

## 2026-11-29 — Retour d'usage n°8 : modification par appui long, gestion dans Équipe, emoji de pièce
- [CODE] Appui long sur une tâche (accueil) : ouvre sa modification au lieu de son explication. Bloc bouton « Gérer la maison : pièces et tâches » en haut de l'onglet Équipe (retiré de Paramètres). Chaque pièce a un emoji (choisi à la création et dans « Modifier la pièce », avec le nom), affiché devant son nom dans les menus déroulants de l'accueil ; les pièces existantes n'en ont pas tant qu'on n'en choisit pas. Non vérifié : Flutter absent de cet environnement (ni analyse ni tests lancés).
- [DOC] Sur accord écrit de Kinder : fusion dans `main` sans capture de test (dispense notée). À faire demain (2026-11-30, rappel à 18 h) : mettre à jour le dépôt local de la machine, lancer analyse et tests, construire l'APK à jour.

## 2026-11-28 — Retour d'usage n°7 fusionné dans main
- [DOC] Sur accord de Kinder : `nickel-retour-7` fusionnée dans `main` (e8ff51b), branche supprimée. La mission reste « En attente de ma capture ».

## 2026-11-28 — Retour d'usage n°7, clôture : vérifié, en attente de la capture de Kinder
- [CHECK] N3 : analyse propre, 191 tests de l'application, 6 du serveur, 5 des règles (avec le Java 21 d'Android Studio), paquet construit. Vérification finale par une session neuve (émulateur, 1.3.0 construite depuis la branche) : 9 critères sur 9 et contrôle rapide réussis ; non vus : acheter, équiper, récupérer le cadeau, fiche d'un autre membre ; maison jetable supprimée. Graphify : aucune carte dans le projet, rien à mettre à jour.
- [DOC] Bilan : fenêtre « Modifier » réparée, blocs « Marché » et « Personnaliser » sur Mon profil, marché avec vitrine de saison, quatre rayons et grandes cartes ; 1.3.0 (5002) en cours d'examen chez Google. Remarques visuelles notées en idées parquées. Reste : accord de fusion, test final de Kinder.

## 2026-11-28 — Retour d'usage n°7, étape 5 : 1.3.0 (5002) envoyée pour examen
- [DOC] Sur accord de Kinder (« Envoyer maintenant », avant la vérification finale) : version 1.3.0 (5002) envoyée en test fermé (Alpha), fichier .aab déposé par Kinder, aucun appareil compatible perdu ; Google l'examine après ses contrôles automatiques. Capture « profil » de la fiche Play Store non refaite.

## 2026-11-28 — Retour d'usage n°7, étape 5 (préparation) : version 1.3.0 (5002) prête, rien d'envoyé
- [CODE] [DOC] Version 1.3.0+5002, paquet signé construit (`publication/app-release.aab`, même certificat que la 5001, manifeste Android identique hors numéro de version) ; notes de version dans `publication/PUBLICATION_PLAYSTORE.md` (section 9). Capture 7 (profil) de la fiche Play Store désormais ancienne, non refaite ; description inchangée. `flutter analyze` sans problème. Reste, sur accord de Kinder : l'envoi dans la Play Console.

## 2026-11-28 — Retour d'usage n°7, étape 4 : grandes cartes
- [CODE] Au marché, l'image remplit la carte : avatars sur deux colonnes (une seule à police agrandie), couvertures en pleine largeur, nom plus grand, boutons alignés en bas ; un avatar à pictogramme a son fond à la couleur du joueur sur toute l'image. Acheter, équiper, fiche d'un objet, objectif et lecteur d'écran inchangés. Nouveau test `marche_cartes_test.dart` (320 et 360 de large, police x1 à x2) ; `flutter analyze` sans problème, tests ciblés 55 sur 55.

## 2026-11-28 — Retour d'usage n°7, étape 3 : vitrine et rayons du marché
- [CODE] En haut du marché, la saison en cours avec une grande image (sa couverture la plus rare), les jours restants, la collection et le cadeau (ou « Aucune saison en cours ») ; solde, connexions et objectif resserrés ; quatre rayons toujours visibles : Saison (détail de la collection replié), Avatars, Couvertures, Bientôt, à la place du filtre Tout / Avatars / Couvertures. Les objets retirés de la vente et gratuits ne s'affichent dans aucun rayon ; deux phrases du guide corrigées. Prix, objets et base inchangés. Nouveau test `marche_test.dart` (320 et 360 de large, police x1 à x2) ; `flutter analyze` sans problème, tests ciblés 42 sur 42.

## 2026-11-28 — Retour d'usage n°7, étape 2 : deux blocs sur Mon profil
- [CODE] En haut de Mon profil, deux blocs côte à côte : « Marché » (avec le solde de Bulles) et « Personnaliser » (ouvre la fenêtre « Modifier ») ; l'un sous l'autre quand la police est agrandie. L'icône boutique, « MODIFIER » et le menu groupé quittent la barre (l'aide « ? » reste seule), la ligne de solde sous la barre d'XP est retirée, la fiche d'un autre membre n'a pas ces blocs. Nouveau test d'écran `fiche_blocs_test.dart` (320 et 360 de large, police x1 à x2) ; `flutter analyze` sans problème, tests ciblés tous réussis.

## 2026-11-28 — Retour d'usage n°7, étape 1 : fenêtre « Modifier » réparée
- [CODE] Dans la fenêtre « Modifier » du profil, chaque case montre de nouveau son contenu, centré et entier : avatar dans son rond de couleur, couverture remplissant la case, badge (le contenu était réduit à une taille nulle). Nouveau test d'écran `fiche_cases_modifier_test.dart` (police x1 et x2), en échec avant la correction ; `flutter analyze` sans problème, tests ciblés 31 sur 31.

## 2026-11-28 — Retour d'usage n°7 : plan validé
- [DOC] Profil (deux blocs Marché et Personnaliser), fenêtre « Modifier » à réparer (cause trouvée), marché avec vitrine et rayons : 6 étapes et 9 critères de fin validés par Kinder (§ 34), statut « Plan prêt », branche `nickel-retour-7`. Aucun code modifié.

## 2026-11-28 — Retour d'usage n°6 fusionné dans main
- [DOC] Sur accord de Kinder : `nickel-retour-6` fusionnée dans `main` (1cf9134), branche supprimée. La mission reste « En attente de ma capture ».

## 2026-11-28 — Retour d'usage n°6, clôture : vérifié, en attente de la capture de Kinder
- [CHECK] N3 : analyse propre, 136 tests de l'application, 6 du serveur, 5 des règles, paquet construit. Vérification finale par une session neuve (émulateur, 1.2.0) : 11 critères sur 11 et contrôle rapide réussis ; limite : second membre simulé et un seul appareil, pas deux vrais téléphones. Graphify : aucune carte dans le projet, rien à mettre à jour.
- [DOC] Bilan : menu Maison / Équipe / Mon profil, bibliothèque d'astuces retirée, trois blocs et tâches par pièce à l'accueil, notification quand un membre fait une tâche, bloc « Mes notifications ». Play Console : publication constatée le 28/11, plus de modification en attente. Défauts notés hors critères (déjà en 1.1.0) : écran « MODIFIER » du profil, « Bonjour » après changement de prénom. Reste : accord de fusion, test final de Kinder.

## 2026-11-28 — Retour d'usage n°6, étape 6 : 1.2.0 (5001) envoyée pour examen
- [DOC] Sur accord de Kinder : politique de confidentialité en ligne (datée du 28/11) ; Play Console : 4 modifications envoyées pour examen (version 1.2.0 (5001) en test fermé, description, captures, « Sécurité des données » avec l'identifiant d'appareil), fiche déclarée sans élément généré par IA. Fichier .aab déposé par Kinder. Examen Google en cours.

## 2026-11-28 — Retour d'usage n°6, étape 6 (préparation) : version 1.2.0 (5001) prête, rien d'envoyé
- [CODE] [DOC] Version 1.2.0+5001, paquet signé construit (`publication/app-release.aab`, même certificat que la 5000 ; seule autorisation ajoutée : réception des notifications). Fiche sans la bibliothèque d'astuces, notes de version, « Sécurité des données » avec l'identifiant d'appareil, 7 captures refaites (maison de démonstration supprimée), politique de confidentialité réécrite pour les notifications (**non mise en ligne**). `flutter analyze` sans problème. Restent, sur accord de Kinder : mise en ligne de la politique et envoi dans la Play Console.

## 2026-11-28 — Retour d'usage n°6, étape 5 : bloc « Mes notifications »
- [CODE] Dans Paramètres, un seul bloc « Mes notifications » : notifications autorisées ou bloquées, batterie « sans limite » ou « peut les retarder » (relus au retour dans l'application), boutons vers les deux réglages Android, « Envoyer un test » (notification locale ; si bloquées, c'est dit), puis le rappel quotidien et l'interrupteur entre membres. Aucune permission ni dépendance ajoutée (lecture et ouverture des réglages dans `MainActivity.kt`). N1 : `flutter analyze` sans problème, 19 tests ciblés sur 19 (320 et 360 de large, police x1 à x2). N2 (1 passage, émulateur) : états bloquées / autorisées et batterie limitée / sans limite, deux écrans de réglage ouverts, notification de test reçue ; maison jetable supprimée.

## 2026-11-28 — Retour d'usage n°6, étape 4 : notification « quelqu'un a fait une tâche »
- [CODE] [SERVEUR] Interrupteur « Me prévenir quand un membre fait une tâche » dans Paramètres (éteint par défaut, propre au téléphone, autorisation Android demandée, refus dit clairement) ; premier programme côté serveur `functions/` (fonction `prevenirMembres`, europe-west1, 2 instances au plus) : « [prénom] a fait N tâche(s) aujourd'hui, dernière : [tâche] », une par membre, remplacée à chaque coche, jamais à l'auteur ; jetons dans `appareils/{uid}` (écrits par leur seul propriétaire, lus par personne), retirés à l'extinction, suivis à chaque changement de maison, nettoyés s'ils sont invalides. Déployés : fonction et règles (ajout seul). N1 : `flutter analyze` sans problème, 8 tests d'écran, 6 tests de logique, 5 tests de règles sur émulateur Firestore. N2 (1 passage) : émulateur application balayée, notification reçue puis remplacée (« 2 tâches »), rien pour l'auteur, rien après extinction.

## 2026-11-28 — Retour d'usage n°6, étape 3 : les tâches par pièce
- [CODE] Sous les trois blocs, les pièces repliées avec leur nombre à faire et en retard ; dépliée : toutes ses tâches (en retard d'abord, faites aujourd'hui en dernier) avec leur état et « Fait », sauf celles faites aujourd'hui (D16) ; tâche sans pièce connue dans « Autres ». `flutter analyze` sans problème, tests ciblés 46 sur 46.

## 2026-11-28 — Retour d'usage n°6, étape 2 : trois blocs en haut de l'accueil
- [CODE] « À faire », « Fait », « À venir » en trois cases sur une ligne avec leur nombre (retard en rouge) ; une seule liste ouverte à la fois, aucune à l'ouverture ; « Fait » et annulation inchangés, pas de second « Fait » le jour même (D16, y compris depuis la fiche) ; nouveau `widgets_accueil.dart`. `flutter analyze` sans problème, tests ciblés 57 sur 57.

## 2026-11-28 — Retour d'usage n°6, étape 1 : menu du bas et retrait de la bibliothèque
- [CODE] Menu « Maison, Équipe, Mon profil » (troisième onglet : sa propre fiche, sans flèche retour) ; bouton « Mon profil » retiré de Paramètres ; bibliothèque d'astuces et page Sécurité supprimées (D15), le champ astuce d'une tâche reste. `flutter analyze` sans problème, tests ciblés 73 sur 73.

## 2026-11-28 — Retour d'usage n°6, étape 0 : version publiée et travail en cours réunis
- [GIT] `systeme-v8` puis `publication-test-ferme` fusionnées dans `main` (accord écrit de Kinder), puis `main` dans `nickel-retour-6`. Version 1.1.0+5000. `flutter analyze` sans problème, `flutter test` 84 sur 84. Aucun code modifié hors fusion.

## 2026-11-28 — Retour d'usage n°6 : cadrage et plan validés (« Plan prêt »)
- [DOC] Décisions D14 à D16 (notification entre membres et forfait Blaze, suppression des astuces, pas de second « Fait » le même jour) ; plan en 8 étapes au § 33. Aucun code touché.

## 2026-11-28 — Statuts à jour (chantier final, étape 1)
- Publication Play Store : étape 2 close (constat Play Console : test fermé depuis le 27/10) ; mission toujours « En attente (1) ». Ligne « Publié » ajoutée en section 1.

## 2026-11-24 — Mise à plat (v7.7, lot 4) : statut unique En pause

## 2026-11-11 — Clôture de la mission « Jeu, missions 1 à 3 »
- [DOC] Statut Close : police au maximum réparée, validée par Kinder le 2026-11-11, fusionnée dans main (c6ec4e4). « Publication Play Store » reste « En attente (1) ». Renvois aux annexes de la Revue remplacés par leurs verdicts.

## 2026-11-10 — Nouvelle vérification : Marché à police maximum (lot 5, R10)
- [CHECK] Autre IA, émulateur, maison jetable (supprimée) : Marché à police max réussi, la fenêtre d'objet défile et un objectif a été posé depuis elle ; fiche, Équipe, Quêtes, Collection sans coupure ; Marché à police normale sain. Verdict : 6 critères sur 6 réussis à police au maximum, objectif posé depuis la fenêtre d'objet ; mission validée ensuite par Kinder.

## 2026-11-10 — Police au maximum, étape 4 (fenêtre d'objet du Marché)
- [FIX] FicheObjet (widgets_objet.dart) rendue défilable : à grande police la fenêtre ne déborde plus, prix et « En faire mon objectif » restent atteignables ; test à x1.0 / x1.5 / x2.0 (échoue avant, vert après). Rendu inchangé quand le contenu tient.

## 2026-11-10 — Vérification finale : police au maximum (lot 5)
- [CHECK] Vérification à l'écran sur émulateur, maison jetable : fiche, Équipe, Quêtes, Collection réussis ; Marché partiel (la fenêtre de détail d'un objet est coupée à police max : bouton de prix coupé, « En faire mon objectif » hors écran). Verdict : fiche, Équipe, Quêtes, Collection réussis ; Marché partiel (fenêtre de détail d'objet coupée à police max), réparé ensuite à l'étape 4.

## 2026-11-10 — Jeu 1-3 : police au maximum, étape 3 (Équipe, Quêtes, menu du bas)
- [FIX] Carte membre et menu du bas extraits dans widgets_equipe.dart, test à police x1.0 / x1.5 / x2.0 (carte membre échoue avant, vert après) ; à grande police : les 3 chiffres s'empilent et les badges passent sous le nom ; bouton « RÉCUPÉRER » de la quête en hauteur minimale. Rendu à police normale inchangé.

## 2026-11-10 — Jeu 1-3 : police au maximum, étape 2 (fiche)
- [FIX] Fiche (Mon profil) : blocs extraits dans widgets_fiche.dart et test à police x1.0 / x1.5 / x2.0 (échoue avant, vert après) ; à grande police : actions regroupées en un menu et titre qui se réduit, 4 statistiques en 2 × 2, badges l'un sous l'autre, cases de hauteur minimale (84 et 46), ligne de succès qui se replie. Rendu à police normale inchangé.

## 2026-11-10 — Jeu 1-3 : police au maximum, étape 1 (Marché)
- [FIX] Détecteur de coupure (test/detecteur_coupure.dart) et test à police x1.0 / x1.5 / x2.0 sur le Marché (étiquettes, boutons, filtre, objectif, cadeau, collection) ; corrigé : hauteurs minimales au lieu de fixes, plus de limite de lignes qui coupe, grille en 1 colonne à police agrandie, filtre et cadeau qui se replient. Rendu à police normale inchangé.

## 2026-11-10 — Jeu 1-3 : plan de la réparation « police au maximum » (lot 5)
- [DOC] Plan en 3 étapes cadré dans le bloc STATUT (PHASE « 5 Plan à valider »), base git `main` → branche `nickel-police-maximum`. Aucun code touché, aucune branche créée.

## 2026-11-10 — Tri des projets (lot 6)
- [DOC] « Publication Play Store » seule mission active ; « Jeu, missions 1 à 3 » En attente (1) (reste ouverte, défaut police déjà noté) ; « Vérifications terrain » En attente (2). Critère de l'étape 2 écrit d'après la fiche de publication. Branche `publication-test-ferme` non fusionnée, rien touché. `PROMPT_PEAUFINAGE_V2.md` déplacé dans `docs\` (limite de 5 fichiers .md ; aucun renvoi dans les autres fichiers).

## 2026-11-10 — Validation sur émulateur (t2)
- [DOC] Retour d'usage n°5 : mission Close, validée sur émulateur le 2026-11-10 (réserve : essai téléphone de Kinder à sa convenance). Vérifié à l'écran : champs vides en rouge avec phrase, historique avec « N j après », Dernières réalisations dans Équipe, plus de bouton Historique dans Paramètres (4 critères sur 4).
- [DOC] Jeu, missions 1 à 3 : reste ouverte (police au maximum échouée : boutons coupés au Marché, titre et libellés coupés sur la fiche) ; réparation notée dans PROJET_CONTEXTE.md (« Réparation à planifier »), mission à part après la Revue. Aucune branche touchée ni fusionnée.

- 2026-11-11 — Clôture lot 5 : vérification finale réussie après l'étape 4 ; branche `nickel-police-maximum` envoyée en ligne (non fusionnée) ; mission « En attente de ma capture ».
