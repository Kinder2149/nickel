# NICKEL — Application de gestion du ménage

> **PROJET_CONTEXTE.md** — document de référence du projet Nickel.
> Cadrage figé : sortie de la phase Vision + phase Figer. Prêt pour l'exécution.
> Créé le 2026-09-07 — Habitat pilote : appartement Val / Sam / Yo
> La **section 4** contient les décisions figées inviolables.

**Famille** : Proche-petit groupe
**Dernière mise à jour** : 2026-12-19

---

## STATUT — fait foi pour les statuts (lu par Pilotage)

```
STATUT DU PROJET : Actif
MISSION : Envoi de la 1.7.0 en test fermé — En attente de ton test
ÉTAPE : 4/4 — Clôture — S — Faite
REPRISE
  Fait : retour n°11 validé par Kinder le 2026-12-30 (« nickel validé ») ; paquet signé 1.7.0 (5006) prêt (publication/app-release.aab), même certificat que la 1.5.0 ; 290 tests verts. En test fermé sur Google : 1.5.0 (5004).
  Reste : envoi de la 1.7.0 en test fermé par Kinder.
  Prochaine action : Kinder téléverse le paquet dans la Play Console, notes de version en section 12 de publication/PUBLICATION_PLAYSTORE.md.
  Branche : version-1.7.0 (à fusionner dans main après accord de Kinder), dépôt Kinder2149/nickel
  Date : 2026-12-30
SERVICES : section 2
IDÉES PARQUÉES :
  - « Gérer la maison » ouvert juste après « Fait » peut montrer la tâche encore à faire (lu dans le code, non essayé)
  - Passer au Flutter 3.50.1 du PC fixe (Gradle 9.3.1 exigé)
  - Marché : mise en page des rayons et prix « il manque » à revoir (voir section 38)
  - Fenêtre « Modifier » : couverture noire choisie sans repère visible
  - Fiche Play Store : refaire la capture « profil » (ancien écran)
```

---

## 1. IDENTITÉ

| Champ | Valeur |
|---|---|
| Nom | Nickel |
| Famille | Proche-petit groupe |
| Type | Mobile |
| Profil de design | à vérifier (non écrit dans la fiche d'origine) |
| Objectif (1 phrase) | Répondre à une seule question : est-ce que cette application est réellement utilisée au quotidien par les 3 habitants ? |
| Statut | Voir le bloc STATUT en tête de fichier |
| Publié | test fermé depuis le 27/10 (Play Console, constat du 2026-11-28) |
| Utilisateurs | 3 habitants de l'appartement pilote : Val, Sam, Yo |
| Dernière mise à jour | 2026-12-19 |

### Objectif du pilote (texte de l'ancienne section 1)

**Publié : test fermé depuis le 27/10** (Play Console, constat du 2026-11-28)

Répondre à **une seule question** : *est-ce que cette application est réellement utilisée au quotidien par les 3 habitants ?*

Ce n'est pas un produit. C'est une V1 configurée en dur sur un logement réel, dont le seul but est de valider l'usage avant d'investir dans un produit générique.

**Critère de succès du pilote** : après 3 semaines, les 3 habitants ouvrent encore l'app et cochent des tâches.

---

## 2. STACK ET SERVICES

**Stack** : application Flutter (`mobile/`, reconstruction du 2026-09-10) ; Firebase (Firestore pour les données, Hosting, programme serveur `functions/`) ; dépendances relevées dans `mobile/pubspec.yaml` : firebase_core, firebase_auth, cloud_firestore, shared_preferences, flutter_local_notifications.

**Services** (R84 ; aucun service = écrire « aucun ». Jamais de clé ni de mot de passe ici)

| Service | À quoi il sert | Outil d'accès (ligne de commande, Kinder, Chrome en lecture) | État de connexion (connecté, à connecter, à vérifier) et date |
|---|---|---|---|
| Firebase (Firestore, données du foyer partagées) | Stockage des tâches, membres et données de la maison | firebase (ligne de commande) | connecté (PC fixe, 2026-12-12) |
| Google Play Console | Publication sur le Play Store (test fermé depuis le 27/10) | Kinder | à vérifier |


### Références techniques (texte de l'ancienne section 9)

Mises en place le 2026-09-07. Infrastructure prête, avant démarrage de l'étape 1.

| Élément | Valeur |
|---|---|
| Projet Firebase | `nickel-menage-57692` |
| Console | https://console.firebase.google.com/project/nickel-menage-57692 |
| Compte propriétaire | vcoutry@gmail.com |
| Base Firestore | `(default)`, mode natif |
| **Région** | **`eur3` (europe-west) — IRRÉVERSIBLE** |
| App web | "Nickel PWA" — `1:888256690555:web:ae6ce6f0d1688e512665de` |
| Plan de facturation | Spark (gratuit) |

### Configuration web publique

Cette configuration n'est pas un secret : Firebase la conçoit pour être embarquée dans le code de la page, donc visible par quiconque ouvre l'application. C'est le fonctionnement normal — la protection vient des règles d'accès, pas de ces valeurs.

```
projectId         nickel-menage-57692
appId             1:888256690555:web:ae6ce6f0d1688e512665de
apiKey            AIzaSyBGgYQLGKDTAw65TUhHDFjySCMg9oBvEcE
authDomain        nickel-menage-57692.firebaseapp.com
storageBucket     nickel-menage-57692.firebasestorage.app
messagingSenderId 888256690555
```

### Fichiers de configuration du projet

| Fichier | Rôle |
|---|---|
| `.firebaserc` | Associe le dossier au projet Firebase |
| `firebase.json` | Déclare les règles et index Firestore |
| `firestore.rules` | Règles d'accès — **déployées le 2026-09-07** |
| `firestore.indexes.json` | Vide — aucun index nécessaire à ce stade |

### DETTE IDENTIFIÉE — accès ouvert

Conséquence directe de D3 (aucune authentification) : la base est **ouverte en lecture et écriture** sur les trois collections du modèle. Toute autre collection est refusée.

Risque accepté par Kinder le 2026-09-07 : les données sont des tâches de ménage d'un foyer de 3 personnes — aucune donnée sensible, aucun enjeu financier.

**Deux conséquences à ne pas perdre de vue :**
- Cette base ne doit contenir **que** des données de ménage tant que ces règles sont en place.
- La fermeture de cette dette fait partie du passage à la V2 générique, avec l'authentification.

Le « mode test » de Firebase a été délibérément écarté : il referme la base après 30 jours sans avertissement, ce qui aurait cassé l'app en plein milieu de la période d'observation.


---

## 3. ARCHITECTURE

### Contraintes à satisfaire

- Pas de serveur domestique permanent
- 3 téléphones, usage mobile
- Installation sans passer par les stores
- Doit pouvoir évoluer vers un produit générique sans être jeté

### Proposition — **PWA (application web installable)**

Une application web, hébergée gratuitement (Firebase Hosting), que chaque habitant ajoute à l'écran d'accueil de son téléphone depuis le navigateur. Elle s'ouvre alors comme une application normale, en plein écran, sans barre de navigateur.

**Pourquoi ce choix plutôt qu'une app native :**

- Pas de compte développeur Apple/Google, pas de soumission au store, pas de délai de validation
- Une mise à jour est un simple redéploiement : les 3 téléphones l'ont au rechargement suivant
- Fonctionne identiquement sur iPhone et Android
- Firebase Hosting + Firestore = même écosystème, une seule configuration
- La bascule vers du natif reste possible en V2 sans rejeter le modèle de données

**Ce que ça coûte :** les notifications push sont limitées sur iPhone en PWA. Sans importance ici — les notifications sont déjà hors V1 (D4). Ce point devra être réexaminé en 1.3.

### Les trois couches (règle : 3 max)

```
INTERFACE       écrans : choix du profil, liste du jour, détail tâche, historique
     ↓
LOGIQUE         calcul des échéances, calcul des statuts, action "cocher"
     ↓
DONNÉES         Firestore : habitants, taches, realisations
```

### Structure Firestore

```
habitants/{id}      → nom, avatar
taches/{id}         → nom, frequenceJours, commentFaire,
                      responsablePrevu (vide), prochaineEcheance
realisations/{id}   → tacheId, realiseParId, dateRealisation
```

Trois collections à plat. Pas de sous-collections, pas d'imbrication : un seul habitat en V1 (D1).

### Synchronisation et conflits

Firestore synchronise en temps réel et gère le mode hors connexion nativement (cache local, envoi différé à la reconnexion). **Aucun code de synchronisation à écrire.**

Sur le seul conflit réellement possible — deux habitants cochent la même tâche en même temps — le comportement est acceptable sans traitement particulier : deux Réalisations sont enregistrées (les deux sont vraies, les deux personnes l'ont bien fait), et `prochaineEcheance` prend la dernière valeur écrite. Les deux valeurs étant identiques ou à quelques secondes d'écart, l'effet est nul.

---

### Ajout du 2026-11-28 — notifications entre membres (D14)

La description ci-dessus est celle de la V1 (l'application est depuis reconstruite en Flutter, § 18). Le retour d'usage n°6 ajoute un seul élément côté serveur : le programme `functions/` (fonction `prevenirMembres`, Europe), déclenché à chaque tâche cochée, qui envoie la notification aux autres membres. Chaque téléphone qui a allumé l'interrupteur dépose son identifiant d'envoi dans `appareils/{uid}` (écrit par lui seul, lu par personne, retiré à l'extinction). Forfait Blaze.

---

## 4. FONCTIONNALITÉS

**À vérifier** : cette section reprend la boucle centrale et le modèle métier de la V1 d'origine (2026-09-07). L'application a depuis été reconstruite en Flutter (§ 18 de `docs/historique_fiche.md`) et le dossier `mobile/lib` contient des écrans d'accueil, boutique, équipe, fiche, gestion, guide, historique, maison, paramètres, pièce et profil, ainsi que le jeu, les quêtes, les collections et les notifications. Aucun graphe `graphify-out` : fonctionnalités non confrontées au code. Le détail de chaque évolution est dans `docs/historique_fiche.md`.

### La boucle centrale (texte de l'ancienne section 2)

Toute l'application tient dans un seul geste :

```
j'ouvre l'app
  → je choisis / retrouve mon profil
  → je vois ce qui est à faire (échéance atteinte ou dépassée)
  → je coche une tâche
  → l'app enregistre QUI l'a faite et QUAND
  → l'app recalcule la prochaine échéance
```

Tout ce qui ne sert pas cette boucle est hors V1.


### Modèle métier — définitif (texte de l'ancienne section 3)

Trois concepts. Aucun autre ne doit être introduit en V1.

### Habitant

| Attribut | Type | Note |
|---|---|---|
| id | identifiant | |
| nom | texte | "Val", "Sam", "Yo" |
| avatar | référence visuelle | couleur ou petit personnage |

Pas de compte, pas de mot de passe, pas d'email. Le téléphone mémorise localement le profil choisi ; on peut en changer à tout moment.

### Tâche

| Attribut | Type | Note |
|---|---|---|
| id | identifiant | |
| nom | texte court | tel qu'affiché sur téléphone |
| frequenceJours | entier | toujours en jours (7, pas "hebdomadaire") |
| commentFaire | texte libre, optionnel | produit + méthode fusionnés |
| responsablePrevu | référence Habitant, **peut être vide** | vide = tâche du foyer |
| prochaineEcheance | date | **une seule**, recalculée à chaque coche |

### Réalisation

| Attribut | Type | Note |
|---|---|---|
| id | identifiant | |
| tacheId | référence Tâche | |
| realiseParId | référence Habitant | **jamais vide** |
| dateRealisation | date | |

Une Réalisation n'est **jamais** modifiée ni supprimée. On en ajoute. L'historique n'est pas une fonctionnalité séparée : c'est la liste des Réalisations.

### Ajout du 2026-12-01 — « Faire la pièce » (§ 35, D17)

Aucun concept nouveau. Une Tâche « faire la pièce » porte en plus `type: 'piece'`, `tour` (ordre des participants), `tourDe` et `remplacantId`. Sa validation écrit les Réalisations des tâches cochées et une Réalisation marquée `type: 'piece'` (0 ou 10 XP), qui compte dans l'XP mais jamais comme une tâche de plus.

### La règle qui relie les trois

> **Cocher une tâche = créer une Réalisation + fixer `prochaineEcheance = date du jour + frequenceJours`.**

### La distinction responsable / réalisateur

`responsablePrevu` est un attribut de la **Tâche** et peut être vide.
`realiseParId` est un attribut de la **Réalisation** et n'est jamais vide.

Ce sont deux endroits différents du modèle : ils ne peuvent pas se confondre. Une tâche assignée à Val mais faite par Sam produit une Réalisation au nom de Sam, sans que la Tâche change de responsable. Aucun code spécifique n'est nécessaire.

---

## 5. RÈGLES SPÉCIFIQUES AU PROJET

- Hygiène git : voir `CLAUDE.md` du projet.
- Autres règles propres au projet : à vérifier.

---

## 6. DÉCISIONS FIGÉES — INVIOLABLES

Ces décisions ne se rouvrent pas sans décision explicite de Kinder.

| # | Décision | Justification |
|---|---|---|
| D1 | V1 en dur sur l'appartement réel. Aucun modèle générique. | Construire du générique avant validation d'usage = structure pour le futur |
| D2 | Firebase / Firestore comme socle données + synchro. Google Drive abandonné. | Pas de serveur domestique 24h/24 ; Drive n'est pas une base de données |
| D3 | Aucune authentification. Chaque téléphone choisit son profil. | 3 personnes de confiance, un seul foyer. L'auth arrive en V2 générique |
| D4 | Périmètre V1 = profils + tâches à fréquence + cocher + historique | Seul le noyau teste la boucle centrale |
| D5 | `prochaineEcheance = date RÉELLE de réalisation + fréquence` | Simple, lisible, ne harcèle pas pour rattraper le retard |
| D6 | Pas d'occurrences pré-générées. Une seule échéance stockée par tâche. | Avec D5, toute date future serait fausse dès le premier retard |
| D7 | Une tâche est toujours cochable, même en avance. | Si c'est fait, on le déclare |
| D8 | Le statut (en retard / aujourd'hui / à venir) est **calculé**, jamais stocké. | Rien à maintenir, rien à désynchroniser entre 3 téléphones |
| D9 | On coche en son propre nom. Pas de "cocher pour un autre". | Évite une friction d'interface pour un cas rare |
| D10 | À la création d'une tâche : saisie de la dernière réalisation connue, ou "jamais faite". | Sinon les 35 tâches sont en retard au premier lancement |
| D11 | `responsablePrevu` existe dans le modèle, mais **aucune interface d'attribution en V1**. | Les 35 tâches réelles sont toutes à "aucun". Le pilote teste si l'attribution est nécessaire |
| D12 | Produit et méthode fusionnés en **un seul champ texte** `commentFaire`. | Reste dans D4 (pas d'entité Produit) sans jeter le travail de recherche |
| D13 | **PWA** (app web installable sur l'écran d'accueil), hébergée sur Firebase Hosting. | Pas de store, pas de compte développeur, mise à jour par redéploiement, iPhone + Android identiques |
| D14 | (2026-11-28) **Notification « un membre a fait une tâche »**, réglable sur chaque téléphone, éteinte par défaut ; une seule notification par personne, mise à jour au fil des coches. Forfait Firebase Blaze accepté. Remplace le refus du § 20 et le « sans Cloud Function » (§ 15 point 5). | Voir quand le ménage est fait sans ouvrir l'app |
| D15 | (2026-11-28) **Bibliothèque d'astuces supprimée** (onglet, page Sécurité, contenu) ; « Mon profil » prend sa place dans le menu. Le champ astuce d'une tâche reste. Remplace « deux portes » (§ 21) ; abandonne la Mission B. | L'onglet ne sert pas |
| D16 | (2026-11-28) **Une tâche déjà faite aujourd'hui ne se coche pas une seconde fois** ; toutes les autres restent cochables (D7). | Éviter les points gagnés deux fois |
| D17 | (2026-11-30) **Une tâche « faire la pièce » peut avoir un responsable désigné** ; les tâches ordinaires n'en ont toujours pas. Détail : § 35. Ajuste D11 et « aucun responsable de tâche, définitivement » (2026-09-30, § 23). | Dans un foyer à trois, une pièce revient chaque semaine à quelqu'un |
| D18 | (2026-12-19) **Famille « Proche-petit groupe »** (décision de Kinder). Remplace « Perso ». | Les utilisateurs forment un cercle connu et fermé |

### Hors périmètre V1 — reporté

| Élément | Version cible |
|---|---|
| Pièces / classement par pièce | 1.2 |
| Entité Produit (stock, compatibilité, avertissements) | 1.3 |
| Notifications push / rappels | 1.3 |
| Interface d'attribution des tâches | 1.2 si le besoin apparaît |
| Statistiques, gamification | ultérieur |
| Authentification, invitation, multi-habitat | V2 générique |
| Liste de courses / achats produits | hors trajectoire app |

### Exclusions de contenu

- Les chambres individuelles sont hors périmètre du ménage commun (gestion perso par habitant).

---

## 7. FICHIERS DE DOCUMENTATION

| Fichier | Rôle |
|---|---|
| PROJET_CONTEXTE.md | Source de vérité (ce fichier) |
| CHANGELOG.md | Historique des changements |
| CLAUDE.md | Configuration de l'outil (hygiène git) |
| docs/historique_fiche.md | Historique déplacé de cette fiche |
| docs/archive/missions_closes.md | Missions closes (archive) |
| docs/PROMPT_PEAUFINAGE_V2.md, docs/PROMPT_VERIFICATION_RETOUR10.md, docs/PROMPT_VERIFICATION_RETOUR11.md | Prompts de mission |
| publication/PUBLICATION_PLAYSTORE.md | Publication Play Store |
| mobile/README.md | à vérifier |

Limite de 5 fichiers .md (famille Proche-petit groupe) : respect à vérifier (archivage ou exception à justifier en section 6).

---

## 8. SESSION EN COURS

**Graphify :** absent (pas de `graphify-out/GRAPH_REPORT.md`) → signalé ; `/graphify` à proposer, Kinder décide (R28)
**Objectif de la session :** aucune session ouverte ; la mission en cours attend le test de Kinder (voir STATUT)
**Résultat fin de session :** voir REPRISE du bloc STATUT

### Dernières suites de mission (texte de l'ancienne section 8, « Ce qui reste à décider »)
### Après le retour d'usage n°10 (2026-12-05)

- 1.6.0 (5005) construite avec une copie à part de Flutter 3.41.4 (`G:\DEV_RAPIDE\flutter-3.41.4`, accord de Kinder). Le Flutter 3.50.1 du PC ne construit pas le projet (Gradle 8.14, 9.3.1 exigé) : passage à faire dans une mission à part.
- Vérification finale : critères 1 à 7 et APK réussis, aucun échec. Non vérifiés : installation par-dessus la 1.5.0, contrôle rapide (service d'installation de l'émulateur en panne, deux essais), tout affichage sur un appareil. Le test de Kinder les couvre.
- Choix faits sans nouvelle décision : « Autres » a aussi 🏠 et son cadre ; nom à deux mots reconnus, le premier écrit l'emporte (« Chambre avec douche » → 🛏️).
- Envoi en test fermé Play : hors mission, accord à part.

### Après le retour d'usage n°11 (2026-12-05)

- 1.7.0 (5006), même certificat que la 1.6.0. Vérification finale : étapes 1 à 3, version et APK réussis, aucun échec. Non vérifiés : les quatre critères à l'écran, l'installation par-dessus la 1.6.0, le contrôle rapide, la police au maximum à l'image (prouvée par test).
- Choix faits sans nouvelle décision : « Modifier » et « Supprimer » l'un sous l'autre (mots coupés côte à côte) ; lignes de tâche identiques à l'accueil, astuce retirée de la ligne ; les deux boutons de « Maison » passent sous « Bonjour » si la place manque.
- Chantier poursuivi au-delà du seuil de forfait (85 %), sur demande de Kinder (« Continue »).
- À regarder au test : dans une pièce dépliée, « Modifier » et « Supprimer » de la pièce passent avant les tâches et ne disent pas qu'ils visent la pièce.
- Envoi en test fermé Play : hors mission, accord à part.

---

## 9. BACKLOG

> Missions à venir, numérotées dans l'ordre où elles passeront.

1. Publication Play Store, test fermé (étapes 1 et 2 closes, test fermé depuis le 27/10) — En attente
2. Vérifications terrain (Mission A) — En attente (statut d'origine « Plan validé », hors liste ; détail au § 22 de `docs/historique_fiche.md`)

### Idées parquées (texte de l'ancienne section 38, sorties du bloc STATUT le 2026-12-12)
  - « Gérer la maison » ouvert dans les 5 secondes après « Fait » peut montrer la tâche encore à faire (lu dans le code, non essayé)
  - Passer le projet au Flutter 3.50.1 du PC fixe (Gradle 9.3.1 exigé, « material » déprécié)
  - Marché : rayons trop bas sous la vitrine, et à garder en haut au défilement
  - Marché : prix « il manque » gris pâle ; objectif non repéré sur sa carte ; objets à succès et couverture « Sommet » pauvres à côté des images ; pointe du « Blason du lion » coupée
  - Fenêtre « Modifier » : couverture noire choisie sans repère visible
  - Équipe : « XP vers le niveau suivant » presque illisible sur fond noir
  - Fiche Play Store : refaire la capture « profil » (ancien écran)
  - Avant la production : noms et enseignes de marques visibles dans des images (SpaceX, ville cyberpunk)
  - Profil : le « Bonjour » qui garde l'ancien prénom jusqu'au redémarrage (défaut déjà présent en 1.1.0)
  - Avant la production : aligner la phrase de confidentialité « visibles uniquement par ses membres » sur les règles d'accès réelles
  - Enrichir produits et astuces du modèle (Mission C)
  - Refonte du modèle de tâches (Mission D)
  - Objets de la Saison 1 inspirés de Game of Thrones, à traiter avant la production
  - Faire la pièce : annoncer le bonus de 10 XP (bandeau, « Comment ça marche ? »)
  - Faire la pièce : le bloc « Fait » compte la ligne comme une tâche de plus ; « Tour de … · Fait par … » prête à confusion ; « 1er · commence » en modification alors que le tour est ailleurs ; rien ne la distingue dans « Gérer la maison » ; ligne « déjà faite » décalée sur l'écran à cocher ; fiche avec « Pas de produit ni d'astuce »
  - Formulaire d'une tâche ordinaire : aide et erreur de fréquence probablement coupées à police x2 (non vu à l'écran)
  - Modèle générique à refaire à partir de « Chez nous » (demandé le 2026-09-30, avant la production)
  - Images du jeu manquantes : « Les Kassos » (saison 4), une couverture en saison 1 et une en saison 3 (fiche 14), les 4 objets offerts à la collection complète (fiche 17)
  - Nouveaux thèmes pour l'an 2 du jeu

## 10. TESTS ET BANC D'ESSAI

- Commandes N1, N2, N3 : à vérifier (non écrites dans la fiche d'origine)
- Tests : 24 fichiers dans `mobile/test` (relevé du 2026-12-16)
- Rouges connus : à vérifier

