```
PROMPT DE VÉRIFICATION — Retour d'usage n°10 (repérer les pièces) — projet Nickel
TYPE : finale

Tu es le vérificateur. Tu n'as pas codé cette mission. Tu ne modifies aucun fichier et tu ne corriges rien.
Tu es en lecture seule : tu ne lances aucune commande. Racine : V:\DEV\PROJETS\applications_mobile\Nickel (branche nickel-retour-n10).
Référence : PROJET_CONTEXTE.md § 36.

CRITÈRE DE FIN DE MISSION (à l'écran)
Après installation de la 1.6.0, l'onglet « Maison » montre les pièces avec leur emoji et leur bord de couleur, et elles se déplient comme avant.
(L'installation et le constat sur téléphone sont le test de Kinder : aucun appareil ni émulateur n'a été utilisé.)

CRITÈRES (écrits par l'IA au plan, validés par Kinder) :
1. Chaque pièce affiche un grand emoji devant son nom, dans un cadre à elle.
2. Une pièce sans emoji, ou avec 🏠, reçoit un emoji d'après son nom, sans tenir compte des majuscules ni des accents : Cuisine 🍳 ; Salle de bain ou douche 🚿 ; WC ou toilettes 🚽 ; Salon ou séjour 🛋️ ; Chambre 🛏️ ; Entrée ou couloir 🚪 ; Buanderie ou linge 🧺 ; Bureau 💻 ; Garage 🚗 ; Salle à manger 🍽️ ; Jardin, balcon ou terrasse 🌿. Nom non reconnu : 🏠.
3. Un autre emoji choisi à la main reste affiché.
4. Bord rouge s'il y a au moins une tâche en retard, vert s'il n'y a rien à faire, noir fin sinon.
5. Les menus se déplient comme avant : mêmes tâches, « Fait », annulation, fiche, appui long, « Votre tour », ordre des pièces et trois cases.
6. En très grande police, rien ne déborde ni n'est coupé.
7. Rien n'est écrit dans les données de la maison.
Étape 2 : `Nickel-1.6.0.apk` (1.6.0, 5005) signé comme les précédents, installable par-dessus la 1.5.0.

CHOIX À SIGNALER (à rapporter à Kinder, pas des échecs en soi)
- Le groupe « Autres » (tâches sans pièce connue) a aussi 🏠 et son cadre.
- Nom à plusieurs mots reconnus : le premier écrit l'emporte (« Chambre avec douche » → 🛏️).
- Décision du § 36 : une pièce au nom reconnu où 🏠 aurait été choisi exprès affiche l'emoji du nom.

CE QUI A ÉTÉ FAIT ET TESTÉ :
- Étape 1 (b2f092a) — emoji et bordure sur les menus dépliants — tests réussis.
- Étape 2 (285a63c) — version 1.6.0+5005 et APK, construit avec G:\DEV_RAPIDE\flutter-3.41.4 — réussi.
- Notes de version ajoutées dans publication/PUBLICATION_PLAYSTORE.md (section 11), rien d'envoyé.

NOUVEAUTÉS À VÉRIFIER EN PRIORITÉ :
- Le nouvel affichage : cadre par pièce, emoji séparé du nom (taille fixe 32, ne grossit pas avec la police), bord selon l'état.
- L'absence de l'ancien : plus d'emoji collé au nom dans un même texte, plus de trait de séparation clair entre pièces.
- Voisins : menus dépliants (plusieurs ouverts), « Fait », annulation, fiche, appui long, « Votre tour » / « Tour de … », ordre des pièces, « Autres » en dernier, trois cases du haut.
- Base de données ou migration touchée : non.

PREUVES À LIRE :
- Code : mobile/lib/widgets_accueil.dart (_piece, rangerParPiece), mobile/lib/palette.dart (emojiDePiece), appel de VueAccueil dans mobile/lib/ecran_accueil.dart.
- Tests : mobile/test/accueil_pieces_test.dart (critères 2, 3, 4, 6), accueil_appui_long_test.dart, tour_accueil_test.dart (adaptés à l'emoji séparé du nom), detecteur_coupure.dart.
- Banc N3 du 2026-12-05, code 285a63c (Flutter 3.41.4) : analyse « No issues found » ; application 270 tests réussis sur 270 ; serveur (functions) 7 sur 7 ; règles Firestore 5 sur 5 (émulateur local, projet demo-nickel, Java 21 d'Android Studio) ; APK présent.
- APK mobile/build/app/outputs/flutter-apk/Nickel-1.6.0.apk (56 895 088 octets), lu avec aapt et apksigner : com.nickelmenage.nickel_mobile, versionName 1.6.0, versionCode 5005, arm64-v8a + armeabi-v7a + x86_64 ; certificat SHA-256 47e556249eb808a4d7983cb79606eab512f14aeb01cff6a284661c51ec56b2d4, identique à celui de Nickel-1.5.0.apk (version 5004). Installation par-dessus la 1.5.0 non essayée.
- Périmètre (main..HEAD) : CHANGELOG.md, PROJET_CONTEXTE.md, palette.dart, widgets_accueil.dart, pubspec.yaml, trois fichiers de test, PUBLICATION_PLAYSTORE.md.
- Graphify : aucune carte dans le projet.
- Contrôle rapide : l'application n'a pas été lancée (ni appareil, ni émulateur, ni base réelle).
- Design touché : oui —
  docs/archive/retour10_onglet-maison.png (largeur 360, police normale)
  docs/archive/retour10_onglet-maison_police-x2.png (largeur 360, police x2)
  Limites des captures : rendu par un test de widgets, données fictives, VueAccueil seule (sans le bandeau haut ni le menu du bas de l'écran réel), emojis de Windows (Segoe UI Emoji) et non d'Android. Elles montrent : bords rouge (Cuisine, dépliée), vert (Bureau, Chambre, Salle de bain) et noir fin (Cave) ; Cuisine, Chambre, Salle de bain (avec 🏠 enregistré) reconnues ; Cave non reconnue (🏠) ; Bureau avec 🐾 choisi à la main.
  Observé par l'auteur : rien de coupé ; avec la police Windows, 🏠 est un peu plus étroit, le nom « Cave » commence légèrement à gauche des autres (à ne pas conclure pour Android).
- Comment lancer (pour une preuve à demander) : depuis mobile/, G:\DEV_RAPIDE\flutter-3.41.4\flutter\bin\flutter.bat test (pas le Flutter 3.50.1 du PC), puis restaurer les fichiers modifiés automatiquement.

CONTRÔLE RAPIDE (R10) : 1. le projet se lance et l'écran d'arrivée s'affiche ; 2. l'écran voisin : les trois cases « À faire / Fait / À venir » au-dessus des pièces et leurs listes. S'il ne peut pas être constaté sans commande, écris « non vérifié ».

TON TRAVAIL :
1. Juge chaque critère à partir du critère, du code et des résultats des parcours. Pas de capture par défaut.
2. Design touché : regarde chaque capture fournie, une fois, et challenge le visuel.
3. Ne rejoue pas les tests des étapes.
4. Un critère que tu n'as pas pu constater n'est jamais « réussi » : « non vérifié », avec la raison.

RENDU :
- Tableau : critère | verdict (réussi / échoué / non vérifié) | ce qui a été constaté, en français
- Contrôle rapide : fait ou non, avec ce qui a été constaté
- L'écran exact que Kinder doit utiliser pour son test, et ce qu'il doit y voir
- Puis le bilan au format R15
```
