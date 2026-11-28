// Étape 4 du retour d'usage n°6 : interrupteur « Me prévenir quand un membre
// fait une tâche » (D14). Les services (autorisation Android, inscription
// Firebase) sont remplacés par des faux.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/ecran_parametres.dart';
import 'package:nickel_mobile/notifications.dart';

import 'detecteur_coupure.dart';

class _FauxServices extends ServicesNotificationsMembres {
  _FauxServices({this.reglage = false, this.autorise = true, this.echec = false});

  final bool reglage;
  final bool autorise;
  final bool echec;
  final appels = <String>[];

  @override
  Future<bool> lireReglage() async => reglage;
  @override
  Future<bool> demanderAutorisation() async {
    appels.add('autorisation');
    return autorise;
  }

  @override
  Future<void> allumer() async {
    appels.add('allumer');
    if (echec) throw Exception('réseau');
  }

  @override
  Future<void> eteindre() async => appels.add('eteindre');
}

Future<void> _monter(WidgetTester tester, _FauxServices services, {double echelle = 1}) async {
  tester.view.physicalSize = const Size(720, 1600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
    home: Scaffold(body: ListView(padding: const EdgeInsets.all(22), children: [ReglageNotificationsMembres(services: services)])),
  ));
  await tester.pumpAndSettle();
}

bool _valeur(WidgetTester tester) => tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

void main() {
  setUpAll(chargerRoboto);

  testWidgets('éteint par défaut', (tester) async {
    await _monter(tester, _FauxServices());
    expect(find.text('Me prévenir quand un membre fait une tâche'), findsOneWidget);
    expect(_valeur(tester), isFalse);
  });

  testWidgets('allumer : autorisation demandée, puis inscription', (tester) async {
    final s = _FauxServices();
    await _monter(tester, s);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(s.appels, ['autorisation', 'allumer']);
    expect(_valeur(tester), isTrue);
  });

  testWidgets('autorisation refusée : reste éteint et le dit clairement', (tester) async {
    final s = _FauxServices(autorise: false);
    await _monter(tester, s);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(s.appels, ['autorisation']);
    expect(_valeur(tester), isFalse);
    expect(find.textContaining('Notifications refusées'), findsOneWidget);
  });

  testWidgets('inscription impossible (réseau) : reste éteint, message', (tester) async {
    final s = _FauxServices(echec: true);
    await _monter(tester, s);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(_valeur(tester), isFalse);
    expect(find.textContaining("n'a pas été allumée"), findsOneWidget);
  });

  testWidgets('éteindre : désinscription, sans redemander l\'autorisation', (tester) async {
    final s = _FauxServices(reglage: true);
    await _monter(tester, s);
    expect(_valeur(tester), isTrue);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(s.appels, ['eteindre']);
    expect(_valeur(tester), isFalse);
  });

  for (final echelle in [1.0, 1.5, 2.0]) {
    testWidgets('lisible à la police x$echelle (largeur 360)', (tester) async {
      await _monter(tester, _FauxServices(), echelle: echelle);
      expect(coupures(tester), isEmpty);
    });
  }
}
