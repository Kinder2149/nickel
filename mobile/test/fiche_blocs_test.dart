// Mon profil : les blocs « Marché » et « Personnaliser » en haut de la page
// (retour d'usage n°7, étape 2).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/catalogue_distant.dart';
import 'package:nickel_mobile/ecran_fiche.dart';
import 'package:nickel_mobile/jeu.dart';
import 'package:nickel_mobile/widgets_fiche.dart';

import 'detecteur_coupure.dart';

void main() {
  setUpAll(chargerRoboto);

  final membre = <String, dynamic>{'prenom': 'Val', 'couleur': '#2E7D6B', 'achats': <String>[]};

  /// Écarte l'alerte connue de la barre d'XP (libellé d'accessibilité non
  /// numérique), sans rapport avec cette étape.
  void ecarterAlerteXp(WidgetTester tester) {
    final alerte = tester.takeException();
    if (alerte != null && !alerte.toString().contains('Progress bar value')) throw alerte;
  }

  Future<void> ouvrir(WidgetTester tester, {bool estMoi = true, double largeur = 360, double echelle = 1, int solde = 128, List<String>? actions}) async {
    objetsDistants.value = const [];
    tester.view.physicalSize = Size(largeur * 2, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
      home: Builder(
        builder: (context) => Scaffold(
          appBar: barreFiche(context, titre: estMoi ? 'Mon profil' : 'Val', onAide: () => actions?.add('aide')),
          body: CorpsFiche(
            membre: membre,
            stats: calculerStats('a', const [], const []),
            estMoi: estMoi,
            solde: solde,
            badges: const [null, null, null],
            onMarche: () => actions?.add('marche'),
            onModifier: () => actions?.add('personnaliser'),
          ),
        ),
      ),
    ));
    await tester.pump();
    ecarterAlerteXp(tester);
  }

  Finder bloc(String titre) => find.ancestor(of: find.text(titre), matching: find.byType(InkWell)).first;

  for (final largeur in [320.0, 360.0]) {
    testWidgets('largeur $largeur : blocs côte à côte tout en haut, avec le solde', (tester) async {
      await ouvrir(tester, largeur: largeur);
      final marche = tester.getRect(bloc('Marché'));
      final perso = tester.getRect(bloc('Personnaliser'));
      expect(perso.top, marche.top);
      expect(perso.height, marche.height);
      expect(perso.left, greaterThan(marche.right));
      // Le solde est dans le bloc Marché, et n'est écrit qu'une fois.
      expect(find.descendant(of: bloc('Marché'), matching: find.text('128 Bulles')), findsOneWidget);
      expect(find.text('128 Bulles'), findsOneWidget);
      // Premiers éléments de la page : sous la barre, au-dessus de la couverture.
      expect(marche.top - tester.getRect(find.byType(AppBar)).bottom, inInclusiveRange(0, 16));
      expect(tester.getRect(find.byType(PastilleMembre)).top, greaterThan(marche.bottom));
    });

    for (final echelle in [1.0, 1.3, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : rien de coupé', (tester) async {
        await ouvrir(tester, largeur: largeur, echelle: echelle, solde: 12480);
        expect(find.text('Marché'), findsOneWidget);
        expect(find.text('Personnaliser'), findsOneWidget);
        // L'avatar chevauche volontairement le bas de la couverture : son
        // initiale « V » sort de la pile sans être coupée.
        expect(coupures(tester).where((p) => p != '« V » : sort de sa boîte (RenderStack)'), isEmpty);
      });
    }
  }

  testWidgets('toucher les blocs et l\'aide déclenche les actions', (tester) async {
    final actions = <String>[];
    await ouvrir(tester, actions: actions);
    await tester.tap(bloc('Marché'));
    await tester.tap(bloc('Personnaliser'));
    await tester.tap(find.byTooltip('Comment ça marche ?'));
    expect(actions, ['marche', 'personnaliser', 'aide']);
  });

  for (final echelle in [1.0, 2.0]) {
    testWidgets('barre : l\'aide seule, police x$echelle', (tester) async {
      await ouvrir(tester, echelle: echelle);
      Finder dansBarre(Finder f) => find.descendant(of: find.byType(AppBar), matching: f);
      expect(dansBarre(find.byType(IconButton)), findsOneWidget);
      expect(dansBarre(find.byIcon(Icons.help_outline)), findsOneWidget);
      expect(dansBarre(find.byIcon(Icons.storefront_outlined)), findsNothing);
      expect(dansBarre(find.byType(PopupMenuButton<int>)), findsNothing);
      expect(find.text('MODIFIER'), findsNothing);
    });
  }

  testWidgets('fiche d\'un autre membre : pas de blocs', (tester) async {
    await ouvrir(tester, estMoi: false);
    expect(find.byType(BlocsProfil), findsNothing);
    expect(find.text('Marché'), findsNothing);
    expect(find.text('Personnaliser'), findsNothing);
    expect(find.textContaining('Bulles'), findsNothing);
  });
}
