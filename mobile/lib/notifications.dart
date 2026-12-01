import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'donnees.dart';
import 'firebase_options.dart';
import 'stockage_local.dart';

/// Rappel quotidien des tâches du jour (§ 20 PROJET_CONTEXTE.md).
///
/// Un seul rappel par jour, à l'heure choisie sur CE téléphone, jamais une
/// notification par tâche. Rien à faire = pas de notification. Pour que le
/// compte soit juste (un autre membre a pu cocher entre-temps), le téléphone
/// relit la base au moment du rappel : le travail est donc programmé en
/// arrière-plan (WorkManager), pas figé à l'avance. Conséquence assumée :
/// Android décale ces réveils pour économiser la batterie, le rappel peut
/// arriver avec quelques minutes de retard.

const _tacheRappel = 'nickel-rappel-quotidien';
const _canalId = 'nickel-rappel';
const _canalNom = 'Rappel quotidien';

final _notifications = FlutterLocalNotificationsPlugin();

Future<void> initialiserNotifications() async {
  await _notifications.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
  await Workmanager().initialize(pointEntreeRappel);
}

/// Demande l'autorisation d'afficher des notifications (Android 13+).
/// Retourne false si l'utilisateur refuse.
Future<bool> demanderAutorisationNotifications() async {
  final android = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  if (android == null) return true;
  return await android.requestNotificationsPermission() ?? false;
}

/// (Ré)installe ou supprime le rappel quotidien selon le réglage local.
Future<void> appliquerReglageRappel() async {
  final prefs = await SharedPreferences.getInstance();
  await Workmanager().cancelByUniqueName(_tacheRappel);
  if (!rappelActif(prefs)) return;

  await Workmanager().registerPeriodicTask(
    _tacheRappel,
    _tacheRappel,
    frequency: const Duration(days: 1),
    initialDelay: _delaiJusqua(rappelHeure(prefs)),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );
}

Duration _delaiJusqua(String heureHHmm) {
  final parties = heureHHmm.split(':').map(int.parse).toList();
  final maintenant = DateTime.now();
  var prochain = DateTime(maintenant.year, maintenant.month, maintenant.day, parties[0], parties[1]);
  if (!prochain.isAfter(maintenant)) prochain = prochain.add(const Duration(days: 1));
  return prochain.difference(maintenant);
}

/// Point d'entrée appelé par Android à l'heure du rappel, dans un isolat
/// séparé : rien de l'application en cours d'exécution n'est disponible ici,
/// tout doit être réinitialisé (Firebase compris).
@pragma('vm:entry-point')
void pointEntreeRappel() {
  Workmanager().executeTask((tache, donneesEntree) async {
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      await _notifications.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
      );
      final compte = await compterTachesDuJour();
      if (compte != null && compte.aFaire > 0) {
        await afficherRappel(compte);
      }
    } catch (_) {
      // Un rappel manqué ne doit jamais faire remonter d'erreur à
      // l'utilisateur : on réessaiera demain.
    }
    return true;
  });
}

/// Ce que le rappel annonce. [tours] : les « faire la pièce » à faire dont
/// c'est le tour de la personne de ce téléphone (§ 35).
typedef CompteRappel = ({int aFaire, int enRetard, List<String> tours});

/// [uid] est l'identifiant Firebase de ce téléphone : c'est aussi celui de
/// sa fiche membre (recalé au démarrage, main.dart).
CompteRappel compterRappel(List<Map<String, dynamic>> taches, Set<String> membres, String uid) {
  var aFaire = 0, enRetard = 0;
  final tours = <String>[];
  for (final t in taches) {
    final statut = statutTache(t);
    if (statut == 'avenir') continue;
    aFaire++;
    if (statut == 'retard') enRetard++;
    if (responsablePiece(t, membres) == uid) tours.add(t['nom'] as String);
  }
  return (aFaire: aFaire, enRetard: enRetard, tours: tours);
}

String texteRappel(CompteRappel compte) {
  final base = compte.enRetard > 0
      ? '${compte.aFaire} à faire, dont ${compte.enRetard} en retard'
      : '${compte.aFaire} à faire';
  return compte.tours.isEmpty ? base : '$base\nVotre tour : ${compte.tours.join(', ')}';
}

/// Compte les tâches à faire de la maison affichée sur cet appareil.
/// Retourne null si aucune maison, ou si la base n'est pas lisible (session
/// expirée en arrière-plan) : dans ce cas, pas de rappel plutôt qu'un
/// rappel faux.
Future<CompteRappel?> compterTachesDuJour() async {
  final prefs = await SharedPreferences.getInstance();
  final maisonId = chargerMaisonIdLocal(prefs);
  if (maisonId == null) return null;

  final utilisateur = FirebaseAuth.instance.currentUser ??
      await FirebaseAuth.instance.authStateChanges().first.timeout(
            const Duration(seconds: 10),
            onTimeout: () => null,
          );
  if (utilisateur == null) return null;

  final taches = await lireTaches(maisonId);
  // Les membres ne sont lus que si une pièce avec un tour est à faire.
  final unTour = taches.any((t) => t['type'] == 'piece' && tourDeTache(t).isNotEmpty && statutTache(t) != 'avenir');
  final membres = unTour ? await lireIdsMembres(maisonId) : <String>{};
  return compterRappel(taches, membres, utilisateur.uid);
}

// ---------------------------------------------------------------------------
// Notification « un membre a fait une tâche » (D14, § 33).
//
// Envoyée par le programme serveur (functions/index.js) aux autres membres
// qui l'ont allumée ; affichée par Android même application fermée. Ce
// téléphone s'inscrit dans `appareils/{uid}` avec son jeton et ses maisons.
// Le jeton n'est créé qu'à l'allumage (création automatique coupée dans
// AndroidManifest.xml) : un téléphone qui n'allume pas n'en a aucun.

const _canalMembresId = 'nickel-membres'; // le même que dans functions/logique.js
const _canalMembresNom = 'Tâches faites par les autres';

Future<void> _creerCanalMembres() async {
  await _notifications
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(const AndroidNotificationChannel(
        _canalMembresId,
        _canalMembresNom,
        description: 'Quand un autre membre de la maison fait une tâche',
        importance: Importance.defaultImportance,
      ));
}

/// Allume : canal, jeton, inscription, puis réglage local. En cas d'échec,
/// rien n'est allumé et une inscription restée en attente est annulée.
Future<void> allumerNotificationsMembres() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) throw Exception('Nickel n\'est pas connecté. Rouvrez l\'application et réessayez.');
  final prefs = await SharedPreferences.getInstance();
  try {
    await _creerCanalMembres();
    final messagerie = FirebaseMessaging.instance;
    await messagerie.setAutoInitEnabled(true);
    final jeton = await messagerie.getToken().timeout(const Duration(seconds: 15));
    if (jeton == null) throw Exception('Ce téléphone ne peut pas recevoir ces notifications.');
    await enregistrerAppareil(uid, jeton, chargerMaisonsLocales(prefs)).timeout(const Duration(seconds: 8));
    await enregistrerNotifMembres(prefs, true);
  } catch (_) {
    supprimerAppareil(uid).catchError((_) {});
    rethrow;
  }
}

/// Éteint : réglage local coupé tout de suite, inscription et jeton retirés
/// (hors connexion, Firestore envoie la suppression au retour du réseau).
Future<void> eteindreNotificationsMembres() async {
  final prefs = await SharedPreferences.getInstance();
  await enregistrerNotifMembres(prefs, false);
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid != null) supprimerAppareil(uid).catchError((_) {});
  final messagerie = FirebaseMessaging.instance;
  messagerie.setAutoInitEnabled(false).then((_) => messagerie.deleteToken()).catchError((_) {});
}

/// Remet l'inscription à jour (jeton renouvelé, maison ajoutée, quittée ou
/// supprimée). Sans effet si l'interrupteur est éteint. Jamais d'erreur
/// remontée : on réessaiera au prochain démarrage.
Future<void> synchroniserNotificationsMembres() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    if (!notifMembresActif(prefs)) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _creerCanalMembres();
    final jeton = await FirebaseMessaging.instance.getToken().timeout(const Duration(seconds: 15));
    if (jeton == null) return;
    await enregistrerAppareil(uid, jeton, chargerMaisonsLocales(prefs)).timeout(const Duration(seconds: 8));
  } catch (_) {}
}

/// Application ouverte, Android n'affiche pas lui-même la notification :
/// on l'affiche, avec la même étiquette (remplace la précédente du même
/// membre). Et un jeton renouvelé est réinscrit aussitôt.
void ecouterNotificationsMembres() {
  FirebaseMessaging.onMessage.listen((message) {
    final n = message.notification;
    if (n == null) return;
    _notifications.show(
      0,
      n.title,
      n.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _canalMembresId,
          _canalMembresNom,
          channelDescription: 'Quand un autre membre de la maison fait une tâche',
          tag: n.android?.tag,
        ),
      ),
    );
  });
  FirebaseMessaging.instance.onTokenRefresh.listen((_) => synchroniserNotificationsMembres());
}

/// Les actions du réglage, regroupées pour pouvoir les remplacer dans les
/// tests de l'écran.
class ServicesNotificationsMembres {
  const ServicesNotificationsMembres();

  Future<bool> lireReglage() async => notifMembresActif(await SharedPreferences.getInstance());
  Future<bool> demanderAutorisation() => demanderAutorisationNotifications();
  Future<void> allumer() => allumerNotificationsMembres();
  Future<void> eteindre() => eteindreNotificationsMembres();
}

// ---------------------------------------------------------------------------
// Bloc « Mes notifications » de Paramètres : ce que le téléphone autorise.

const _reglagesAndroid = MethodChannel('nickel/reglages'); // MainActivity.kt

typedef EtatTelephone = ({bool autorisees, bool batterieSansLimite});

/// Les actions du bloc, regroupées pour pouvoir les remplacer dans les tests.
class ServicesEtatNotifications {
  const ServicesEtatNotifications();

  /// « Autorisées » : ni l'application ni l'une de ses catégories de
  /// notification n'est bloquée dans les réglages Android.
  Future<EtatTelephone> lire() async {
    final android = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    var autorisees = await android?.areNotificationsEnabled() ?? false;
    if (autorisees) {
      final canaux = await android?.getNotificationChannels() ?? const <AndroidNotificationChannel>[];
      autorisees = !canaux.any((c) => (c.id == _canalId || c.id == _canalMembresId) && c.importance == Importance.none);
    }
    final sansLimite = await _reglagesAndroid.invokeMethod<bool>('batterieSansLimite') ?? false;
    return (autorisees: autorisees, batterieSansLimite: sansLimite);
  }

  Future<void> ouvrirReglagesNotifications() => _reglagesAndroid.invokeMethod('ouvrirNotifications');
  Future<void> ouvrirReglagesBatterie() => _reglagesAndroid.invokeMethod('ouvrirBatterie');

  /// Notification immédiate fabriquée par ce téléphone, sans serveur.
  Future<void> envoyerTest() async {
    await _creerCanalMembres();
    await _notifications.show(
      2,
      'Nickel : notification de test',
      'Ce téléphone affiche bien les notifications de Nickel.',
      const NotificationDetails(
        android: AndroidNotificationDetails(_canalMembresId, _canalMembresNom),
      ),
    );
  }
}

Future<void> afficherRappel(CompteRappel compte) async {
  final corps = texteRappel(compte);

  await _notifications.show(
    1,
    'Tâches du jour',
    corps,
    NotificationDetails(
      android: AndroidNotificationDetails(
        _canalId,
        _canalNom,
        channelDescription: 'Le rappel quotidien des tâches à faire',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        // Deux lignes quand « Votre tour » s'ajoute : sans ce style, Android
        // coupe après la première.
        styleInformation: BigTextStyleInformation(corps),
      ),
    ),
  );
}
