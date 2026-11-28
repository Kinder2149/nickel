// Étape 5 du retour d'usage n°6 : haut du bloc « Mes notifications ». Les
// services (réglages Android, notification de test) sont remplacés par des faux.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/ecran_parametres.dart';
import 'package:nickel_mobile/notifications.dart';

import 'detecteur_coupure.dart';

class _Faux extends ServicesEtatNotifications {
  _Faux({this.autorisees = true});

  bool autorisees;
  bool sansLimite = false;
  final appels = <String>[];

  @override
  Future<EtatTelephone> lire() async => (autorisees: autorisees, batterieSansLimite: sansLimite);
  @override
  Future<void> ouvrirReglagesNotifications() async => appels.add('notifications');
  @override
  Future<void> ouvrirReglagesBatterie() async => appels.add('batterie');
  @override
  Future<void> envoyerTest() async => appels.add('test');
}

Future<void> _monter(WidgetTester tester, _Faux services, {double echelle = 1, double largeur = 360}) async {
  tester.view.physicalSize = Size(largeur * 2, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
    home: Scaffold(body: ListView(padding: const EdgeInsets.all(22), children: [EtatNotifications(services: services)])),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(chargerRoboto);

  testWidgets('dit les deux états', (tester) async {
    await _monter(tester, _Faux());
    expect(find.text('Notifications : autorisées'), findsOneWidget);
    expect(find.text('Batterie : peut les retarder'), findsOneWidget);
  });

  testWidgets('relit au retour dans l\'application', (tester) async {
    final s = _Faux(autorisees: false);
    await _monter(tester, s);
    expect(find.text('Notifications : bloquées'), findsOneWidget);
    s.autorisees = true;
    s.sansLimite = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Notifications : autorisées'), findsOneWidget);
    expect(find.text('Batterie : sans limite'), findsOneWidget);
  });

  testWidgets('les boutons ouvrent les réglages', (tester) async {
    final s = _Faux();
    await _monter(tester, s);
    await tester.tap(find.text('Réglages des notifications'));
    await tester.tap(find.text('Réglages de la batterie'));
    expect(s.appels, ['notifications', 'batterie']);
  });

  testWidgets('test envoyé quand autorisées', (tester) async {
    final s = _Faux();
    await _monter(tester, s);
    await tester.tap(find.text('Envoyer un test'));
    await tester.pumpAndSettle();
    expect(s.appels, ['test']);
    expect(find.textContaining('Test envoyé'), findsOneWidget);
  });

  testWidgets('test bloqué : rien envoyé, et c\'est dit', (tester) async {
    final s = _Faux(autorisees: false);
    await _monter(tester, s);
    await tester.tap(find.text('Envoyer un test'));
    await tester.pumpAndSettle();
    expect(s.appels, isEmpty);
    expect(find.textContaining('Test non envoyé'), findsOneWidget);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('lisible à la police x$echelle (largeur $largeur)', (tester) async {
        await _monter(tester, _Faux(autorisees: false), echelle: echelle, largeur: largeur);
        expect(coupures(tester), isEmpty);
      });
    }
  }
}
