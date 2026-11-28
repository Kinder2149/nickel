// Fenêtre « Modifier » : chaque case montre son contenu, centré et entier
// (retour d'usage n°7, étape 1).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/catalogue_distant.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/ecran_fiche.dart';
import 'package:nickel_mobile/jeu.dart';

import 'detecteur_coupure.dart';

void main() {
  setUpAll(chargerRoboto);

  final membre = <String, dynamic>{'prenom': 'Val', 'couleur': '#2E7D6B', 'achats': <String>[], 'collections': <String>[]};
  final debloques = succes.take(6).map((s) => s.id).toSet();

  Finder caseDe(Finder contenu) => find.ancestor(of: contenu, matching: find.byType(GestureDetector)).first;
  Finder dansEditeur(Finder f) => find.descendant(of: find.byType(EditeurProfil), matching: f);
  final avatars = dansEditeur(find.byType(PastilleMembre));
  final couvertures = dansEditeur(find.byWidgetPredicate((w) => w is Container && w.child == null && w.decoration != null));
  // Les pictogrammes de badge font 24 (ceux des avatars sont plus petits).
  final badges = dansEditeur(find.byWidgetPredicate((w) => w is Icon && w.size == 24));

  Future<void> ouvrir(WidgetTester tester, double echelle) async {
    objetsDistants.value = const [];
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
      home: Scaffold(
        body: EditeurProfil(
          maisonId: 'm',
          profil: const Profil(id: 'a', prenom: 'Val', couleur: Colors.teal),
          membre: membre,
          debloques: debloques,
        ),
      ),
    ));
    await tester.pump();
  }

  /// Le contenu est centré dans sa case et n'en dépasse pas.
  void centreEtEntier(Rect contenu, Rect boite) {
    expect(contenu.center.dx, moreOrLessEquals(boite.center.dx, epsilon: 0.5));
    expect(contenu.center.dy, moreOrLessEquals(boite.center.dy, epsilon: 0.5));
    expect(boite.expandToInclude(contenu), boite);
    expect(boite.height, greaterThanOrEqualTo(46));
  }

  for (final echelle in [1.0, 2.0]) {
    testWidgets('cases avatar : rond entier et centré, police x$echelle', (tester) async {
      await ouvrir(tester, echelle);
      final n = avatars.evaluate().length;
      expect(n, greaterThan(0));
      for (var i = 0; i < n; i++) {
        final pastille = avatars.at(i);
        expect(tester.getSize(pastille), const Size(34, 34));
        centreEtEntier(tester.getRect(pastille), tester.getRect(caseDe(pastille)));
        // Le pictogramme ou l'initiale, dans le rond de couleur.
        final dedans = find.descendant(of: pastille, matching: find.byType(RichText));
        final rect = tester.getRect(dedans);
        expect(rect.isEmpty, isFalse);
        expect(rect.center.dx, moreOrLessEquals(tester.getCenter(pastille).dx, epsilon: 0.5));
        expect(rect.center.dy, moreOrLessEquals(tester.getCenter(pastille).dy, epsilon: 0.5));
      }
    });

    testWidgets('cases couverture : la couverture remplit la case, police x$echelle', (tester) async {
      await ouvrir(tester, echelle);
      final n = couvertures.evaluate().length;
      expect(n, greaterThan(0));
      for (var i = 0; i < n; i++) {
        final image = tester.getRect(couvertures.at(i));
        final boite = tester.getRect(caseDe(couvertures.at(i)));
        centreEtEntier(image, boite);
        // Toute la case, au trait de bordure près (2,5 au plus).
        expect(boite.width - image.width, inInclusiveRange(0, 5));
        expect(boite.height - image.height, inInclusiveRange(0, 5));
      }
    });

    testWidgets('cases badge : pictogramme entier et centré, police x$echelle', (tester) async {
      await ouvrir(tester, echelle);
      expect(badges.evaluate().length, debloques.length);
      for (var i = 0; i < debloques.length; i++) {
        expect(tester.getSize(badges.at(i)), const Size(24, 24));
        centreEtEntier(tester.getRect(badges.at(i)), tester.getRect(caseDe(badges.at(i))));
      }
    });
  }

  testWidgets('la case se touche jusque dans son coin', (tester) async {
    await ouvrir(tester, 1.0);
    final boite = caseDe(badges.first);
    BorderSide trait() => ((tester.widget<Container>(find.descendant(of: boite, matching: find.byType(Container)).first).decoration! as BoxDecoration).border! as Border).top;
    await tester.ensureVisible(boite);
    await tester.pump();
    final avant = trait().width;
    await tester.tapAt(tester.getTopLeft(boite) + const Offset(4, 4));
    await tester.pump();
    expect(trait().width, isNot(avant));
  });
}
