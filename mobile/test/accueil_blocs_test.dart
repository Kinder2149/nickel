// Accueil : trois blocs sur une ligne, leurs listes, « Fait » et annulation,
// pas de second « Fait » le même jour, grande police sur petit écran.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/widgets_accueil.dart';

import 'detecteur_coupure.dart';

final _jour = dateAujourdhui();

Map<String, dynamic> _tache(String id, String nom, int? dansJours) => {
      'id': id,
      'nom': nom,
      'pieceId': 'p',
      'frequenceJours': 7,
      'prochaineEcheance': dansJours == null ? null : ajouterJours(_jour, dansJours),
    };

final _taches = [
  _tache('retard', 'Nettoyer les toilettes', -3),
  _tache('jamais', 'Dépoussiérer les étagères', null),
  _tache('avenir', 'Détartrer la bouilloire', 4),
  _tache('faite', 'Aspirer le salon', 7),
];

final _realisations = <Map<String, dynamic>>[
  {'id': 'r1', 'tacheId': 'faite', 'realiseParId': 'm', 'dateRealisation': _jour},
  {'id': 'r0', 'tacheId': 'retard', 'realiseParId': 'm', 'dateRealisation': ajouterJours(_jour, -10)},
];

/// Ce que fait l'écran d'accueil, sans Firebase.
class _Banc extends StatefulWidget {
  const _Banc({required this.taches, required this.realisations, required this.enregistrees});
  final List<Map<String, dynamic>> taches;
  final List<Map<String, dynamic>> realisations;
  final List<String> enregistrees;

  @override
  State<_Banc> createState() => _BancState();
}

class _BancState extends State<_Banc> {
  late final enAttente = FaitsEnAttente(surChangement: () => setState(() {}));

  String _piece(Map<String, dynamic> t) => 'Salle de bain';

  @override
  Widget build(BuildContext context) => VueAccueil(
        classement: classerTaches(widget.taches, realisations: widget.realisations, enAttente: enAttente.ids, nomPiece: _piece),
        pieces: const [
          {'id': 'p', 'nom': 'Salle de bain'},
        ],
        enAttente: enAttente,
        nomPiece: _piece,
        prenomMembre: (_) => 'Alexandrine',
        surFait: (t) => enAttente.cocher(t['id'] as String,
            realisations: widget.realisations, enregistrer: () => widget.enregistrees.add(t['id'] as String)),
        surFiche: (_) {},
      );
}

Future<List<String>> _monter(WidgetTester tester,
    {double largeur = 360, double echelle = 1, List<Map<String, dynamic>>? taches, List<Map<String, dynamic>>? realisations}) async {
  tester.view.physicalSize = Size(largeur * 2, 1600);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final enregistrees = <String>[];
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
    home: Scaffold(body: _Banc(taches: taches ?? _taches, realisations: realisations ?? _realisations, enregistrees: enregistrees)),
  ));
  return enregistrees;
}

Future<void> _toucher(WidgetTester tester, BlocAccueil bloc) async {
  await tester.tap(find.byKey(ValueKey(bloc)));
  await tester.pumpAndSettle();
}

String _nombre(WidgetTester tester, BlocAccueil bloc) =>
    tester.widgetList<Text>(find.descendant(of: find.byKey(ValueKey(bloc)), matching: find.byType(Text))).first.data!;

void main() {
  setUpAll(chargerRoboto);

  test('classement : chaque tâche dans un seul bloc, en retard d\'abord', () {
    final c = classerTaches(_taches, realisations: _realisations, enAttente: {'avenir'}, nomPiece: (_) => '');
    expect(c.aFaire.map((t) => t['id']), ['retard', 'jamais']);
    expect(c.fait.map((t) => t['id']), ['faite', 'avenir']);
    expect(c.aVenir, isEmpty);
    expect(c.enRetard, 1);
  });

  testWidgets('trois cases de même largeur sur une ligne, avec leurs nombres, aucune liste ouverte', (tester) async {
    await _monter(tester);
    final cases = [for (final b in BlocAccueil.values) tester.getRect(find.byKey(ValueKey(b)))];
    expect(cases.map((r) => r.top).toSet().length, 1);
    expect(cases.map((r) => r.height).toSet().length, 1);
    expect(cases[0].width, closeTo(cases[1].width, 0.5));
    expect(cases[1].width, closeTo(cases[2].width, 0.5));
    expect([for (final b in BlocAccueil.values) _nombre(tester, b)], ['2', '1', '1']);
    expect(find.text('1 en retard'), findsOneWidget);
    expect(find.byType(LigneTache), findsNothing);
  });

  testWidgets('chaque case ouvre sa liste, une seule à la fois, et la referme', (tester) async {
    await _monter(tester);
    await _toucher(tester, BlocAccueil.aFaire);
    expect(find.byType(LigneTache), findsNWidgets(2));
    expect(find.text('Nettoyer les toilettes'), findsOneWidget);
    expect(find.text('En retard de 3 j · Salle de bain'), findsOneWidget);

    await _toucher(tester, BlocAccueil.fait);
    expect(find.byType(LigneTache), findsOneWidget);
    expect(find.text('Fait par Alexandrine · Salle de bain'), findsOneWidget);
    // D16 : déjà faite aujourd'hui, aucun bouton « Fait ».
    expect(find.text('FAIT'), findsNothing);

    await _toucher(tester, BlocAccueil.aVenir);
    expect(find.byType(LigneTache), findsOneWidget);
    expect(find.text('Dans 4 j · Salle de bain'), findsOneWidget);
    expect(find.text('FAIT'), findsOneWidget); // cochable en avance (D7)

    await _toucher(tester, BlocAccueil.aVenir);
    expect(find.byType(LigneTache), findsNothing);
  });

  testWidgets('listes vides : un message par bloc', (tester) async {
    await _monter(tester, taches: [], realisations: []);
    for (final (bloc, message) in [
      (BlocAccueil.aFaire, 'Rien à faire pour l\'instant. 🎉'),
      (BlocAccueil.fait, 'Rien de coché aujourd\'hui.'),
      (BlocAccueil.aVenir, 'Rien de prévu.'),
    ]) {
      await _toucher(tester, bloc);
      expect(find.text(message), findsOneWidget);
    }
  });

  testWidgets('« Fait » puis annulation : rien n\'est enregistré', (tester) async {
    final enregistrees = await _monter(tester);
    for (final depart in [BlocAccueil.aFaire, BlocAccueil.aVenir]) {
      await _toucher(tester, depart);
      await tester.tap(find.text('FAIT').first);
      await tester.pumpAndSettle();
      expect(_nombre(tester, BlocAccueil.fait), '2');
      await _toucher(tester, BlocAccueil.fait);
      expect(find.text('FAIT'), findsNothing);
      await tester.tap(find.text('ANNULER'));
      await tester.pumpAndSettle();
      expect(_nombre(tester, BlocAccueil.fait), '1');
      await _toucher(tester, BlocAccueil.fait);
    }
    await tester.pump(FaitsEnAttente.delai);
    expect(enregistrees, isEmpty);
  });

  testWidgets('« Fait » sans annulation : enregistré une fois, à la fin du délai', (tester) async {
    final enregistrees = await _monter(tester);
    await _toucher(tester, BlocAccueil.aFaire);
    await tester.tap(find.text('FAIT').first);
    await tester.pump();
    expect(enregistrees, isEmpty);
    await tester.pump(FaitsEnAttente.delai);
    expect(enregistrees, ['retard']);
  });

  testWidgets('pas de second « Fait » le même jour (D16)', (tester) async {
    var ecrites = 0;
    final attente = FaitsEnAttente(surChangement: () {});
    bool cocher(String id) => attente.cocher(id, realisations: _realisations, enregistrer: () => ecrites++);

    expect(attente.dejaFaite('faite', _realisations), isTrue);
    expect(cocher('faite'), isFalse);
    expect(attente.dejaFaite('retard', _realisations), isFalse); // faite un autre jour
    expect(cocher('retard'), isTrue);
    expect(attente.dejaFaite('retard', _realisations), isTrue); // encore annulable
    expect(cocher('retard'), isFalse);
    attente.toutEnregistrer();
    await tester.pump(FaitsEnAttente.delai);
    expect(ecrites, 1);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : aucune coupure', (tester) async {
        // Beaucoup de tâches : nombres à trois chiffres sur les cases.
        final nombreuses = [for (var i = 0; i < 120; i++) _tache('n$i', 'Dépoussiérer', -12)];
        await _monter(tester, largeur: largeur, echelle: echelle, taches: nombreuses, realisations: []);
        expect(coupures(tester), isEmpty);

        await _monter(tester, largeur: largeur, echelle: echelle);
        for (final bloc in BlocAccueil.values) {
          await _toucher(tester, bloc);
          expect(coupures(tester), isEmpty, reason: '$bloc');
        }
        // Liste « Fait » avec une coche encore annulable.
        await _toucher(tester, BlocAccueil.aFaire);
        await tester.tap(find.text('FAIT').first);
        await tester.pumpAndSettle();
        await _toucher(tester, BlocAccueil.fait);
        expect(find.text('ANNULER'), findsOneWidget);
        expect(coupures(tester), isEmpty);
        await tester.pump(FaitsEnAttente.delai);
      });
    }
  }
}
