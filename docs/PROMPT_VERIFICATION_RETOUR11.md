PROMPT DE VÉRIFICATION — Retour d'usage n°11 (unifier « Gérer la maison ») — projet Nickel
TYPE : finale

Tu es le vérificateur. Tu n'as pas codé cette mission. Tu ne modifies aucun fichier et tu ne corriges rien.
Tu es en lecture seule (Read, Grep, Glob) : tu ne lances aucune commande. Racine : V:\DEV\PROJETS\applications_mobile\Nickel (branche nickel-unification-pieces).
Référence : PROJET_CONTEXTE.md § 37.

CRITÈRE DE FIN DE MISSION (à l'écran, sur le téléphone)
1. Depuis « Maison », « Gérer la maison » s'ouvre en un geste.
2. Chaque pièce s'y reconnaît : même icône, même couleur, mêmes nombres.
3. Une pièce dépliée montre l'état de chaque tâche.
4. Une pièce et une tâche modifiées là se retrouvent modifiées sur l'accueil.
(Le constat sur téléphone est le test de Kinder : aucun appareil ni émulateur n'a été utilisé.)

CRITÈRES (écrits par l'IA au plan, validés par Kinder)
Étape 1
1.1 Chaque pièce qui a des tâches a la même icône, la même couleur de cadre et le même résumé sur les deux écrans.
1.2 Les pièces sont repliées à l'ouverture et se déplient séparément.
1.3 Une pièce vide reste visible, avec un cadre neutre et la mention « Aucune tâche ».
1.4 Dans « Modifier la pièce », l'icône affichée est entourée. Enregistrer sans rien changer ne modifie pas la pièce.
1.5 Une pièce dépliée permet toujours de la modifier, de la supprimer et d'ajouter des tâches (« faire la pièce » compris).
Étape 2
2.1 Chaque ligne affiche le même état que sur l'accueil (en retard, aujourd'hui, à venir, jamais faite, faite) et, s'il y en a un, le tour.
2.2 Elle affiche aussi sa fréquence et son produit. L'astuce reste visible dans « Modifier ».
2.3 « Faire la pièce » reste la première ligne, et les tâches suivent le même ordre que sur l'accueil.
2.4 Toucher une ligne propose « Modifier » et « Supprimer ». On ne coche rien depuis cet écran.
Étape 3
3.1 Un bouton « Gérer la maison », à côté de « Paramètres » dans l'onglet « Maison », ouvre l'écran.
3.2 Le bouton de l'onglet « Équipe » reste en place.
3.3 Les messages qui disent « Équipe → Gérer la maison » indiquent le nouveau chemin.
3.4 Les deux boutons restent lisibles avec la police Android au maximum.
Étape 4 : version 1.7.0 (5006), APK installable par-dessus la 1.6.0.

ÉCARTS À SIGNALER (à rapporter à Kinder, pas des échecs en soi)
- « Modifier » et « Supprimer » de la pièce sont l'un sous l'autre.
- Les lignes de tâche ont la case emoji de l'accueil.
- L'astuce n'est plus sur la ligne.
- ecran_equipe.dart transmet désormais monId à « Gérer la maison ».
- Les boutons de l'en-tête passent sous « Bonjour » si la place manque (c'est le cas à 360 de large, police normale).

CE QUI A ÉTÉ FAIT ET TESTÉ
- Étape 1 (c219b7b) : les pièces — test/gestion_pieces_test.dart, test/faire_piece_test.dart (adapté au repli).
- Étape 2 (d68c0e3) : les tâches — test/gestion_pieces_test.dart.
- Étape 3 (c5eba16) : l'accès — test/acces_gestion_test.dart.
- Étape 4 (33c671b) : version 1.7.0+5006 et APK.

NOUVEAUTÉS À VÉRIFIER EN PRIORITÉ (modification)
- Nouveau comportement : « Gérer la maison » présenté comme l'accueil ; bouton dans l'onglet « Maison ».
- Absence de l'ancien : plus de liste toujours dépliée, plus de séparateur épais, plus d'emoji collé au nom, plus de « Équipe → Gérer » dans les messages.
- Voisins qui partagent les composants (widgets_accueil.dart remanié) : onglet « Maison » (mobile/lib/ecran_accueil.dart : cadres, lignes de tâche, « Fait », annulation, fiche, appui long, tour, trois cases), « Équipe » (ecran_equipe.dart), message d'ecran_piece.dart.
- Base de données ou migration touchée : non. Règles et serveur : inchangés.

PREUVES À LIRE
- Code : mobile/lib/widgets_accueil.dart, ecran_gestion.dart, ecran_accueil.dart (EnTeteAccueil, _ouvrirGestion), ecran_equipe.dart, ecran_piece.dart.
- Banc N3 du 2026-12-05, code 33c671b (Flutter 3.41.4) : analyse « No issues found » ; application 290 tests réussis sur 290 ; serveur (functions) 7 sur 7 ; règles Firestore 5 sur 5 (émulateur local, projet demo-nickel, Java 21 d'Android Studio).
- APK mobile/build/app/outputs/flutter-apk/Nickel-1.7.0.apk (56 895 088 octets), lu avec aapt et apksigner : com.nickelmenage.nickel_mobile, versionName 1.7.0, versionCode 5006, arm64-v8a + armeabi-v7a + x86_64 ; certificat SHA-256 47e556249eb808a4d7983cb79606eab512f14aeb01cff6a284661c51ec56b2d4, identique à celui de Nickel-1.6.0.apk (5005). Installation par-dessus la 1.6.0 non essayée.
- Périmètre (git diff --stat main) : CHANGELOG.md, PROJET_CONTEXTE.md (cadrage), ecran_accueil/equipe/gestion/piece.dart, widgets_accueil.dart, pubspec.yaml, trois fichiers de test ; l'étape 4 ajoute ce prompt et deux captures. Aucun fichier hors périmètre.
- Graphify : aucune carte dans le projet.
- Contrôle rapide : l'application n'a pas été lancée.
- Design touché : oui —
  docs/archive/retour11_gerer-la-maison.png (largeur 360, Cuisine dépliée)
  docs/archive/retour11_onglet-maison.png (largeur 360, les boutons)
  Limites : rendu par un test de widgets temporaire (supprimé), données fictives (d'où les grands nombres de jours), polices du PC (emojis de Windows, certains en carré vide dans le choix d'icône : à ne pas conclure pour Android), sans le menu du bas.
  Observé par l'auteur : gerer-la-maison montre la pièce dépliée (modifier, supprimer, trois états de tâche, fréquence, produit, deux ajouts), cadres rouge et vert ; la pièce vide n'est qu'entamée en bas (non vérifiée par la capture) et aucun tour n'y apparaît. onglet-maison montre les deux boutons côte à côte, sous « Bonjour », lisibles ; police au maximum non vérifiée par capture (voir acces_gestion_test.dart).

CONTRÔLE RAPIDE (R10) : 1. le projet se lance et l'écran d'arrivée s'affiche ; 2. l'écran voisin : l'onglet « Équipe ». S'il ne peut pas être constaté sans commande, écris « non vérifié ».

TON TRAVAIL
1. Juge chaque critère à partir du critère, du code et des résultats des parcours. Pas de capture par défaut.
2. Design touché : regarde chaque capture fournie, une fois, et challenge le visuel.
3. Ne rejoue pas les tests des étapes.
4. Un critère que tu n'as pas pu constater n'est jamais « réussi » : « non vérifié », avec la raison.

RENDU
- Tableau : critère | verdict (réussi / échoué / non vérifié) | ce qui a été constaté, en français
- Contrôle rapide : fait ou non, avec ce qui a été constaté
- L'écran exact que Kinder doit utiliser pour son test, et ce qu'il doit y voir
- Puis le bilan au format R15
