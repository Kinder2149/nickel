# Nickel — Publication Google Play (test fermé)

> Préparé le 2026-10-10 (étape 1, Claude Code). L'étape 2 se fait dans Chrome avec Claude : copier le **prompt de la section 6** dans une conversation Claude in Chrome, sur la page « Créer une application » de la Play Console.
> Publication **telle quelle** (modèles actuels). Le modèle générique sera revu avant la production.
> Mis à jour le 2026-11-28 pour la **1.2.0 (5001)** (retour d'usage n°6, étape 6) : **mise en ligne et envoyée pour examen le 2026-11-28** (section 8). Les sections 2 et 6 ont servi à la première publication.
> Mis à jour le 2026-11-28 pour la **1.3.0 (5002)** (retour d'usage n°7, étape 5) : **envoyée pour examen le 2026-11-28** (section 9).
> Mis à jour le 2026-12-01 pour la **1.5.0 (5004)** (retour d'usage n°9, étape 6) : **prête, rien d'envoyé** (section 10).

---

## 1. Ce qui est prêt (dossier `publication/`)

| Élément | Fichier | Note |
|---|---|---|
| Paquet à téléverser | `app-release.aab` (46 Mo) | version **1.7.0 (5006)** (construite le 2026-12-30, **pas encore envoyée**, section 12), signé avec la clé `nickel-release` ; non versionné dans git |
| Icône 512 × 512 | `icone-512.png` | |
| Image de présentation 1024 × 500 | `image-presentation-1024x500.png` | |
| 7 captures téléphone | `captures/1_accueil.png` … `7_profil.png` | 1140 × 2240 (rapport accepté par Play) |
| Politique de confidentialité | `public/confidentialite.html` | en ligne depuis le 2026-10-11  ; version du 2026-11-28 en ligne |
| Sauvegarde de la clé de signature | `V:\DEV\keys\nickel-release.keystore` + `nickel-key.properties` | **ne jamais perdre** : sans elle, plus aucune mise à jour possible |

Ordre des captures : 1 accueil (trois blocs, pièces repliées) · 2 tâches par pièce · 3 fiche d'une tâche + son historique · 4 fait aujourd'hui · 5 équipe et quêtes · 6 succès débloqués · 7 profil. Refaites le 2026-11-28 sur une maison de démonstration créée puis supprimée (prénom fictif « Camille »).
Capture du **Marché volontairement écartée** (voir § 7).

Changements de code faits pour la publication : version 1.1.0+5000 ; retrait de 3 permissions « service au premier plan » ajoutées par la bibliothèque du rappel et jamais utilisées (sinon Google exige une déclaration avec vidéo). Rappel quotidien re-testé après coup : il fonctionne.

---

## 2. Création de l'application (page « Créer une application »)

| Champ | Valeur |
|---|---|
| Nom de l'application | `Nickel : ménage partagé` |
| Nom du package | `com.nickelmenage.nickel_mobile` (**doit être exactement celui-ci**, c'est celui du paquet) |
| Langue par défaut | Français (France) – fr-FR |
| Application ou jeu | Appli |
| Gratuite ou payante | Gratuite |
| Déclarations | cocher les deux (règles du programme pour les développeurs, lois export États-Unis) |

---

## 3. Fiche Play Store principale

**Nom** : `Nickel : ménage partagé`

**Description courte** (69 / 80) :
```
Le ménage partagé de la maison : cocher, suivre, progresser ensemble.
```

**Description complète** :
```
Nickel organise le ménage d'une maison partagée — colocation, famille, couple — sans tableau sur le frigo ni rappels à répétition.

CHACUN VOIT CE QUI EST À FAIRE
Chaque tâche a sa fréquence (tous les 7 jours, tous les 30 jours…). Nickel calcule tout seul ce qui est en retard, ce qui est à faire aujourd'hui et ce qui arrive. L'accueil le résume en trois blocs : « À faire », « Fait », « À venir ». Un geste suffit : « Fait ». La prochaine échéance se recalcule à partir du jour où la tâche a vraiment été faite.

PIÈCE PAR PIÈCE
Sous les trois blocs, chaque pièce se déplie sur toutes ses tâches, avec leur état et qui a fait quoi aujourd'hui.

SAVOIR QUAND C'EST FAIT
Si vous le souhaitez, votre téléphone vous prévient quand un autre membre fait une tâche, même application fermée : une seule notification par personne, mise à jour au fil de la journée. « Mes notifications » indique ce que le téléphone autorise et envoie un test.

UNE FICHE POUR CHAQUE TÂCHE
Produit, ustensile, astuce, ce qu'il faut éviter, durée… et tout l'historique de la tâche : quand elle a été faite, par qui, et si le rythme prévu est tenu.

UNE MAISON, PLUSIEURS TÉLÉPHONES
Créez votre maison, partagez son code d'invitation, et tout le monde est synchronisé en temps réel. Pas de compte, pas d'e-mail, pas de mot de passe.

DÉMARRER EN UNE MINUTE
Partez d'une maison vide ou d'un modèle déjà rempli (pièces et tâches courantes), puis ajustez à votre logement.

PROGRESSER ENSEMBLE
Chaque tâche rapporte de l'expérience. La maison monte de niveau quand tout le monde s'y met. Quêtes de la semaine, 30 succès à débloquer, avatars et couvertures à collectionner avec les Bulles gagnées en jouant. Esprit coopératif : personne n'est classé.

ET AUSSI
• Un rappel quotidien optionnel, une seule notification par jour, aucune s'il n'y a rien à faire
• Votre profil à portée de main dans le menu : niveau, succès, collections
• Annulation possible si vous avez coché par erreur
• Plusieurs maisons sur le même téléphone

Gratuit, sans publicité, sans achat intégré.
```

**Éléments graphiques** : icône `icone-512.png`, image de présentation `image-presentation-1024x500.png`, captures téléphone `captures/1_…` à `7_…` dans l'ordre des numéros.

**Catégorie** : Appli · **Maison et habitat** (à défaut : Productivité). Tags : laisser vide si proposé.

**Coordonnées** : e-mail `atelierconnecte.contact@gmail.com` (le même que dans la politique de confidentialité). Site web : vide. Téléphone : vide.

---

## 4. Contenu de l'application (questionnaires)

| Rubrique | Réponse |
|---|---|
| Règles de confidentialité | `https://nickel-menage-57692.web.app/confidentialite.html` (adresse inchangée) |
| Accès à l'application | Toutes les fonctionnalités sont disponibles sans accès particulier (pas de connexion : on crée une maison librement) |
| Annonces | Non, l'application ne contient pas d'annonces |
| Classification du contenu | e-mail de contact `atelierconnecte.contact@gmail.com` ; catégorie **« Toutes les autres catégories d'applications »** (utilitaire/productivité) ; violence, sexualité, langage, drogues, jeux d'argent : **Non** partout ; « Les utilisateurs peuvent-ils interagir ou échanger du contenu ? » : **Oui** (les membres d'une maison voient les prénoms et les tâches saisies par les autres) ; partage de position : Non ; achats numériques : Non ; contenu généré par l'utilisateur modéré : non applicable |
| Public cible | **18 ans et plus** uniquement ; l'application n'attire pas particulièrement les enfants : Non |
| Applications d'actualités | Non |
| Applications gouvernementales | Non |
| Fonctionnalités financières | Aucune |
| Santé | Aucune fonctionnalité de santé |
| Sécurité des données | voir ci-dessous |

**Sécurité des données**
- L'appli collecte-t-elle ou partage-t-elle des données utilisateur des types requis ? **Oui**
- Toutes les données sont-elles chiffrées en transit ? **Oui**
- Méthode de suppression : **les utilisateurs peuvent demander la suppression** (et supprimer la maison dans l'app)
- Création de compte : **l'application ne permet pas de créer de compte** (identifiant anonyme, pas de connexion) — si la question est posée ainsi ; sinon « Autre » : pas de compte
- Types de données **collectés** (aucun n'est **partagé** au sens Google : Firebase est un sous-traitant, et ce que voient les autres membres est à l'initiative de l'utilisateur) :

| Catégorie Google | Type | Obligatoire ? | Finalité | Traité de façon éphémère ? |
|---|---|---|---|---|
| Informations personnelles | Nom (prénom choisi) | Obligatoire | Fonctionnalités de l'appli | Non |
| Informations personnelles | ID utilisateur (identifiant anonyme) | Obligatoire | Fonctionnalités de l'appli | Non |
| Activité dans les applis | Autre contenu généré par l'utilisateur (maison, pièces, tâches, astuces) | Obligatoire | Fonctionnalités de l'appli | Non |
| Activité dans les applis | Interactions avec l'appli (tâches cochées : quoi, quand, par qui) | Obligatoire | Fonctionnalités de l'appli | Non |
| Appareil ou autres ID | Appareil ou autres ID (jeton de notification, identifiant d'installation Firebase) — **nouveau en 1.2.0** | **Facultatif** (seulement si l'interrupteur « Me prévenir… » est allumé) | Fonctionnalités de l'appli | Non |

Pour la nouvelle ligne : **collecté** (pas partagé : Google est un sous-traitant), chiffré en transit, supprimé quand l'utilisateur éteint l'interrupteur (ou sur demande). Références : [formulaire Sécurité des données](https://support.google.com/googleplay/android-developer/answer/10787469) et [données collectées par les outils Firebase](https://firebase.google.com/docs/android/play-data-disclosure), lues le 2026-11-28.

Rien d'autre : pas de position, contacts, photos, e-mail, téléphone, données financières, santé, journaux de plantage, identifiants publicitaires.

---

## 5. Avant l'étape 2 — à faire / à décider

1. **E-mail de contact** : `atelierconnecte.contact@gmail.com` — fait, inscrit dans `public/confidentialite.html`.
2. **Politique de confidentialité en ligne** : fait le 2026-10-11 (`firebase deploy --only hosting`), adresse vérifiée : https://nickel-menage-57692.web.app/confidentialite.html
3. **Testeurs** : liste déjà enregistrée dans la Play Console (Kinder) — la sélectionner, ne pas en créer une nouvelle.

---

## 6. Prompt pour l'étape 2 (Claude in Chrome)

*Historique de la première publication (1.1.0) — pour la mise à jour 1.2.0, suivre la section 8.*

```
Tu m'aides à publier mon application Android « Nickel » en TEST FERMÉ sur la Google Play Console (je suis déjà connecté, la page « Créer une application » est ouverte). Toutes les valeurs à saisir sont dans le document ci-dessous : n'invente rien, et si un champ n'y figure pas, demande-moi.

Règles :
- Avant chaque bouton qui enregistre, envoie ou publie (« Créer l'application », « Enregistrer », « Envoyer pour examen », « Démarrer le déploiement »), montre-moi ce que tu vas valider et attends mon OK.
- Les fichiers à téléverser sont dans V:\DEV\PROJETS\applications_mobile\Nickel\publication\ ; quand une fenêtre de choix de fichier s'ouvre, dis-moi quel fichier choisir et je le sélectionne.
- Ne coche jamais une case d'accord juridique sans me la lire.

Étapes :
1. Créer l'application (section 2 du document).
2. Tableau de bord → « Configurer votre application » : remplir chaque rubrique de la section 4 (confidentialité, accès, annonces, classification, public cible, actualités, sécurité des données, gouvernement, finances, santé), puis la fiche Play Store (section 3) et la catégorie.
3. Tests → Test fermé → piste « Closed testing » (Alpha) : sélectionner la liste de testeurs DÉJÀ enregistrée dans mon compte (ne pas en créer une nouvelle ; si plusieurs listes existent, demande-moi laquelle), choisir les pays (France, Belgique, Suisse, Canada).
4. Créer une version dans ce test fermé. ARRÊTE-TOI à l'écran de la clé de signature de l'application : je dois choisir « utiliser ma propre clé » (exporter et importer depuis un keystore Java). Télécharge l'outil PEPK et la clé de chiffrement proposés, dis-moi où ils sont enregistrés, et attends : Claude Code va produire le fichier chiffré à téléverser.
5. Ensuite : téléverser app-release.aab, nom de version « 1.1.0 (5000) », notes de version :
   <fr-FR>Première version de test : tâches à fréquence, fiche et historique de chaque tâche, équipe et progression, astuces, rappel quotidien.</fr-FR>
6. Vérifier la version, me montrer les avertissements éventuels, puis « Envoyer pour examen » seulement avec mon accord.

[COLLER ICI TOUT LE CONTENU DU FICHIER PUBLICATION_PLAYSTORE.md]
```

---

## 7. Points d'attention

- **Clé de signature — choisir « ma propre clé »** (et non la clé générée par Google). Les téléphones de la maison ont aujourd'hui l'APK installé à la main, signé avec `nickel-release`. Avec la même clé, la version du Play Store s'installe **par-dessus**, sans rien perdre. Avec une clé Google, il faudrait désinstaller l'app : profil local perdu, nouvel identifiant, il faut rejoindre la maison à nouveau, et l'historique et l'XP déjà gagnés ne seraient plus rattachés à la personne. L'outil PEPK de Google chiffre la clé ; Claude Code lance la commande (Java présent sur le poste).
- **Accès à la production (comptes personnels récents)** : Google exige un test fermé avec **au moins 12 testeurs** inscrits pendant **14 jours d'affilée** avant de pouvoir demander la production. Si le compte est concerné, il faudra recruter au-delà des habitants.
- **Saison 1 du Marché « Trônes et dragons »** : objets et noms inspirés de Game of Thrones (« Fantôme », « Corbeau messager »…). Risque de refus ou de retrait pour propriété intellectuelle. Les images ne figurent pas dans les captures, mais les objets sont dans l'app (catalogue distant). **À traiter avant la production** ; le catalogue étant distant, un remplacement ne demanderait pas de nouvelle version de l'app.
- Le nom du package `com.nickelmenage.nickel_mobile` est définitif une fois l'application créée.
- Chaque nouvelle version doit avoir un numéro supérieur à la précédente envoyée (`version:` dans `mobile/pubspec.yaml`) : après la 5004, au moins 5005.

---

## 8. Mise à jour 1.2.0 (5001) : ce qu'il faut changer cette fois

**Fait le 2026-11-28 sur accord de Kinder : envoyé pour examen** (fiche déclarée sans élément généré par IA). Marche suivie :

0. **Avant la Play Console** : mettre en ligne la politique de confidentialité (`firebase deploy --only hosting`) et vérifier l'adresse (date affichée : 28 novembre 2026).
1. **Contenu de l'application → Sécurité des données** : ajouter le type « Appareil ou autres ID » (dernière ligne du tableau de la section 4). Les autres réponses ne changent pas.
2. **Fiche Play Store principale → Description complète** : recoller le texte de la section 3. Nom, description courte, icône, image de présentation : inchangés.
3. **Fiche Play Store principale → Captures téléphone** : retirer les 7 anciennes, ajouter les 7 nouvelles de `publication/captures/`, dans l'ordre des numéros.
4. **Test fermé (Alpha) → Créer une version** : téléverser `publication/app-release.aab`, nom de version « 1.2.0 (5001) », notes de version ci-dessous. Testeurs et pays : inchangés.
5. Vérifier les avertissements, puis envoyer pour examen.

Classification du contenu, public cible, annonces, accès à l'application, règles de confidentialité (adresse) : **inchangés**. Autorisation Android ajoutée depuis la 5000 : une seule, `com.google.android.c2dm.permission.RECEIVE` (réception des notifications), sans déclaration à remplir.

**Notes de version** (420 caractères sur 500) :
```
<fr-FR>
Nouveautés :
• Accueil en trois blocs : À faire, Fait, À venir
• Les tâches pièce par pièce
• « Mon profil » dans le menu du bas
• Au choix : être prévenu quand un membre fait une tâche, même application fermée (Paramètres)
• « Mes notifications » : vérifier le téléphone et envoyer un test
• Une tâche faite aujourd'hui ne se coche plus deux fois
• La bibliothèque d'astuces est retirée (l'astuce de chaque tâche reste)
</fr-FR>
```

---

## 9. Mise à jour 1.3.0 (5002) : envoyée pour examen le 2026-11-28

**Fait le 2026-11-28 sur accord de Kinder.** Marche suivie :

1. **Test fermé (Alpha) → Créer une version** : téléverser `publication/app-release.aab`, nom de version « 1.3.0 (5002) », notes de version ci-dessous. Testeurs et pays : inchangés.
2. Vérifier les avertissements, puis envoyer pour examen.

Vérifié face à la 5001 : même certificat de signature ; manifeste Android identique hors numéro de version (aucune autorisation ajoutée ni retirée). « Sécurité des données », politique de confidentialité et questionnaires : rien à changer.

**Fiche Play Store** : une capture montre l'ancien écran, `captures/7_profil.png` (icône boutique et « MODIFIER » dans la barre, solde de Bulles sous la barre d'XP, sans les blocs « Marché » et « Personnaliser ») ; elle n'a pas été refaite. Les captures 1 à 6 ne montrent pas d'écran modifié par cette version. Description complète (section 3) : relue, aucune phrase devenue fausse.

**Notes de version** :
```
<fr-FR>
Nouveautés :
• La fenêtre « Modifier » du profil est réparée : avatars, couvertures et badges s'affichent
• Sur Mon profil, deux blocs : « Marché » et « Personnaliser »
• Marché : une vitrine pour la saison en cours
• Quatre rayons : Saison, Avatars, Couvertures, Bientôt
• De grandes cartes pour mieux voir les avatars et les couvertures
</fr-FR>
```

---

## 10. Mise à jour 1.5.0 (5004) : envoyée le 2026-12-01

**Envoyée en test fermé (Alpha) le 2026-12-01 sur accord de Kinder** ; contrôles automatiques puis examen de Google. Marche suivie :

1. **Test fermé (Alpha) → Créer une version** : téléverser `publication/app-release.aab`, nom de version « 1.5.0 (5004) », notes de version ci-dessous. Testeurs et pays : inchangés.
2. Vérifier les avertissements, puis envoyer pour examen.

**Avant d'utiliser « Faire la pièce » : les trois téléphones de la maison doivent avoir la 1.5.0.** Un téléphone resté sur une ancienne version voit une tâche ordinaire : il peut la cocher sans l'écran à cocher et sans que le tour avance.

La 1.4.0 (5003) n'a pas été envoyée au Play Store : les notes ci-dessous reprennent aussi ses nouveautés.

Vérifié face à la 5002 (paquet) et à la 1.4.0 (APK) : même certificat de signature ; manifeste Android identique hors numéro de version (aucune autorisation ajoutée ni retirée). « Sécurité des données » et questionnaires : rien à changer (le tour et le responsable sont des contenus de la maison, déjà déclarés).

**Politique de confidentialité** : rien de devenu faux. Elle ne cite pas nommément le tour de rôle (couvert par « ses pièces et ses tâches ») ni la mention « Votre tour » du rappel quotidien, calculée sur le téléphone.

**Fiche Play Store** : description complète (section 3) relue, aucune phrase devenue fausse ; elle ne parle pas de « Faire la pièce ». Captures anciennes, non refaites : `captures/5_equipe.png` (sans le bouton « Gérer la maison », depuis la 1.4.0) et `captures/7_profil.png` (depuis la 1.3.0).

**Notes de version** :
```
<fr-FR>
Nouveau : « Faire la pièce »
• Une tâche pour toute une pièce : cochez ce que vous avez fait
• Au choix, un responsable à tour de rôle, remplaçable une fois
• Mettez à jour les trois téléphones de la maison avant de l'utiliser
Aussi :
• « Gérer la maison » est dans l'onglet Équipe
• Un emoji pour chaque pièce
• Appui long sur une tâche de l'accueil pour la modifier
</fr-FR>
```

---

## 11. Version 1.6.0 (5005) : APK seul, rien d'envoyé

**Préparée le 2026-12-05** (APK à installer à la main, aucun `.aab` ; envoi au Play Store hors mission).

**Notes de version** :
```
<fr-FR>
Onglet « Maison » : les pièces se repèrent mieux
• Un grand emoji devant chaque pièce
• Bord rouge s'il y a du retard, vert s'il n'y a rien à faire
</fr-FR>
```

---

## 12. Version 1.7.0 (5006) : paquet prêt, rien d'envoyé

**Préparée le 2026-12-30** : `publication/app-release.aab`, même certificat que la 1.5.0. La 1.6.0 (5005) n'a pas été envoyée : les notes reprennent ses nouveautés.

**Notes de version** :
```
<fr-FR>
Les pièces se repèrent mieux
• Onglet « Maison » : un grand emoji devant chaque pièce
• Bord rouge s'il y a du retard, vert s'il n'y a rien à faire
« Gérer la maison » repensé
• Accessible aussi depuis l'onglet « Maison »
• Mêmes pièces qu'à l'accueil, repliées à l'ouverture
• Chaque tâche affiche son état, son tour, sa fréquence et son produit
• Touchez une tâche pour la modifier ou la supprimer
</fr-FR>
```
