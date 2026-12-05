// L'accès à « Gérer la maison » depuis l'onglet « Maison » (retour d'usage
// n°11, étape 3).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/ecran_accueil.dart';

import 'detecteur_coupure.dart';

String _source(String fichier) => File('lib/$fichier').readAsStringSync();

Future<List<String>> _monter(WidgetTester tester, {double largeur = 360, double echelle = 1}) async {
  tester.view.physicalSize = Size(largeur * 2, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final touches = <String>[];
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
    home: Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EnTeteAccueil(prenom: 'Alexandrine', surGerer: () => touches.add('gerer'), surParametres: () => touches.add('parametres')),
        ],
      ),
    ),
  ));
  return touches;
}

void main() {
  setUpAll(chargerRoboto);

  testWidgets('« Gérer la maison » à côté de « Paramètres », chacun son action', (tester) async {
    final touches = await _monter(tester);
    expect(tester.getCenter(find.text('Gérer la maison')).dy, tester.getCenter(find.text('Paramètres')).dy);
    await tester.tap(find.text('Gérer la maison'));
    await tester.tap(find.text('Paramètres'));
    expect(touches, ['gerer', 'parametres']);
  });

  // L'accueil et « Équipe » lisent Firestore : on vérifie leur code source.
  test('l\'accueil ouvre l\'écran avec monId ; le bouton d\'« Équipe » reste', () {
    expect(_source('ecran_accueil.dart'), contains('surGerer: _ouvrirGestion'));
    expect(_source('ecran_accueil.dart'), contains('EcranGestion(maisonId: widget.maisonId, monId: widget.profil.id)'));
    expect(_source('ecran_equipe.dart'), contains('EcranGestion(maisonId: widget.maisonId, monId: widget.profil.id)'));
    expect(_source('ecran_equipe.dart'), contains('GÉRER LA MAISON : PIÈCES ET TÂCHES'));
  });

  test('les messages indiquent le chemin depuis l\'onglet « Maison »', () {
    for (final fichier in ['ecran_accueil.dart', 'ecran_piece.dart']) {
      expect(_source(fichier), contains(r"depuis l\'onglet « Maison » → Gérer la maison."), reason: fichier);
      expect(_source(fichier), isNot(contains('Équipe → Gérer')), reason: fichier);
    }
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : en-tête sans coupure', (tester) async {
        await _monter(tester, largeur: largeur, echelle: echelle);
        expect(coupures(tester), isEmpty);
      });
    }
  }
}
