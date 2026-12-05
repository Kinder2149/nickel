// « Faire la pièce » sur l'accueil : à qui est le tour, « Changer cette
// semaine », départ d'un membre (retour d'usage n°9, étape 4).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/widgets_accueil.dart';

import 'detecteur_coupure.dart';

final _jour = dateAujourdhui();

const _prenoms = {'a': 'Alexandrine', 'b': 'Christophe', 'c': 'Dominique'};
const _tous = {'a', 'b', 'c'};

Map<String, dynamic> _tache(String id, String nom, int? dansJours) => {
      'id': id,
      'nom': nom,
      'pieceId': 'cui',
      'frequenceJours': 7,
      'prochaineEcheance': dansJours == null ? null : ajouterJours(_jour, dansJours),
    };

Map<String, dynamic> _piece({String? tourDe = 'a', String? remplacant, List<String> tour = const ['a', 'b', 'c'], int dansJours = 0}) => {
      ..._tache('piece', 'Faire la cuisine', dansJours),
      'type': 'piece',
      'tour': tour,
      'tourDe': tourDe,
      'remplacantId': remplacant,
    };

final _retard = _tache('retard', 'Dégraisser la hotte', -2);

Future<({List<String> faites, List<String> modifiees})> _monter(WidgetTester tester,
    {Map<String, dynamic>? piece, String monId = 'a', Set<String> membres = _tous, double largeur = 360, double echelle = 1}) async {
  tester.view.physicalSize = Size(largeur * 2, 4000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final traces = (faites: <String>[], modifiees: <String>[]);
  String? prenom(String? id) => membres.contains(id) ? _prenoms[id] : null;
  await tester.pumpWidget(MaterialApp(
    key: UniqueKey(),
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
    home: Scaffold(
      body: VueAccueil(
        classement: classerTaches([_retard, piece ?? _piece()], realisations: [], enAttente: {}, nomPiece: (_) => 'Cuisine'),
        pieces: const [
          {'id': 'cui', 'nom': 'Cuisine'},
        ],
        enAttente: FaitsEnAttente(surChangement: () {}),
        nomPiece: (_) => 'Cuisine',
        prenomMembre: prenom,
        membres: membres,
        monId: monId,
        surFait: (t) => traces.faites.add(t['id'] as String),
        surFiche: (_) {},
        surModifier: (t) => traces.modifiees.add(t['id'] as String),
      ),
    ),
  ));
  return traces;
}

Future<void> _toucher(WidgetTester tester, Key cle) async {
  await tester.tap(find.byKey(cle));
  await tester.pumpAndSettle();
}

const _entete = ValueKey('piece-cui');

String _textesEntete(WidgetTester tester) => tester
    .widgetList<Text>(find.descendant(of: find.byKey(_entete), matching: find.byType(Text)))
    .map((t) => t.data ?? t.textSpan!.toPlainText())
    .join(' | ');

List<String> _lignes(WidgetTester tester) =>
    tester.widgetList<LigneTache>(find.byType(LigneTache)).map((l) => '${l.tache['id']} | ${l.sousTitre}').toList();

void main() {
  setUpAll(chargerRoboto);

  testWidgets('première ligne de la pièce, « Votre tour », prénom sur la ligne repliée', (tester) async {
    await _monter(tester);
    expect(_textesEntete(tester), '🍳 | Cuisine | 2 à faire · 1 en retard · Tour de Alexandrine');
    await _toucher(tester, _entete);
    expect(_lignes(tester), ['piece | Votre tour · Aujourd\'hui', 'retard | En retard de 2 j']);
  });

  testWidgets('un autre membre voit « Tour de … », dans « À faire » aussi', (tester) async {
    await _monter(tester, monId: 'b');
    await _toucher(tester, const ValueKey(BlocAccueil.aFaire));
    expect(_lignes(tester), ['retard | En retard de 2 j · Cuisine', 'piece | Tour de Alexandrine · Aujourd\'hui · Cuisine']);
  });

  testWidgets('à venir : toujours en première ligne, avec le tour', (tester) async {
    await _monter(tester, piece: _piece(dansJours: 3));
    await _toucher(tester, _entete);
    expect(_lignes(tester).first, 'piece | Votre tour · Dans 3 j');
  });

  testWidgets('sans responsable : rien de plus', (tester) async {
    await _monter(tester, piece: _piece(tour: [], tourDe: null));
    expect(_textesEntete(tester), '🍳 | Cuisine | 2 à faire · 1 en retard');
    await _toucher(tester, _entete);
    expect(_lignes(tester), ['piece | Aujourd\'hui', 'retard | En retard de 2 j']);
  });

  testWidgets('remplaçant affiché ; parti, il est ignoré ; responsable parti : le suivant', (tester) async {
    await _monter(tester, piece: _piece(remplacant: 'c'), monId: 'c');
    expect(_textesEntete(tester), endsWith('Tour de Dominique'));
    await _toucher(tester, _entete);
    expect(_lignes(tester).first, 'piece | Votre tour · Aujourd\'hui');

    await _monter(tester, piece: _piece(remplacant: 'c'), membres: {'a', 'b'});
    expect(_textesEntete(tester), endsWith('Tour de Alexandrine'));

    await _monter(tester, membres: {'b', 'c'}, monId: 'c');
    expect(_textesEntete(tester), endsWith('Tour de Christophe'));
  });

  testWidgets('tâche ordinaire : « FAIT » et appui long inchangés, aucun responsable', (tester) async {
    final traces = await _monter(tester);
    await _toucher(tester, _entete);
    final ligne = find.widgetWithText(LigneTache, 'Dégraisser la hotte');
    await tester.tap(find.descendant(of: ligne, matching: find.text('FAIT')));
    await tester.longPress(find.text('Dégraisser la hotte'));
    expect(traces.faites, ['retard']);
    expect(traces.modifiees, ['retard']);
    expect(responsablePiece(_retard, _tous), isNull);
  });

  test('« Changer cette semaine » vaut une fois, puis le suivant de la personne remplacée', () {
    final champs = champsRemplacement(_piece(), _tous, 'c')!;
    expect(champs, {'tourDe': 'a', 'remplacantId': 'c'});
    final remplacee = {..._piece(), ...champs};
    expect(responsablePiece(remplacee, _tous), 'c');

    final apres = ecrituresPiece(
      piece: remplacee,
      cochees: [_retard],
      taches: [_retard, remplacee],
      membres: _tous,
      profilId: 'c',
      dateISO: _jour,
      enregistreLe: 'x',
    ).taches['piece']!;
    expect(apres['tourDe'], 'b');
    expect(apres['remplacantId'], isNull);
    expect(responsablePiece({...remplacee, ...apres}, _tous), 'b');
  });

  test('remplacement : retour à la personne prévue, membres partis', () {
    expect(champsRemplacement(_piece(remplacant: 'c'), _tous, 'a'), {'tourDe': 'a', 'remplacantId': null});
    // « a » est parti : c'est « b » qu'on remplace.
    expect(champsRemplacement(_piece(), {'b', 'c'}, 'c'), {'tourDe': 'b', 'remplacantId': 'c'});
    expect(champsRemplacement(_piece(), {'a', 'b'}, 'c'), isNull);
    expect(champsRemplacement(_piece(tour: [], tourDe: null), _tous, 'a'), isNull);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : accueil, fiche et choix sans coupure', (tester) async {
        for (final monId in ['a', 'b']) {
          await _monter(tester, largeur: largeur, echelle: echelle, monId: monId);
          expect(coupures(tester), isEmpty);
          await _toucher(tester, _entete);
          await _toucher(tester, const ValueKey(BlocAccueil.aFaire));
          expect(coupures(tester), isEmpty);
        }

        // La fiche (même marge qu'à l'écran) puis la fenêtre de choix.
        tester.view.physicalSize = Size(largeur * 2, 640 * 2);
        String? choisi;
        await tester.pumpWidget(MaterialApp(
          key: UniqueKey(),
          builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
          home: Scaffold(
            body: Builder(
              builder: (context) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: TourFiche(
                  libelle: 'Tour de Alexandrine',
                  surChanger: () async => choisi = await choisirRemplacant(
                    context,
                    membres: [for (final p in _prenoms.entries) {'id': p.key, 'prenom': p.value}],
                    monId: 'b',
                  ),
                ),
              ),
            ),
          ),
        ));
        expect(coupures(tester), isEmpty);
        await tester.tap(find.text('CHANGER CETTE SEMAINE'));
        await tester.pumpAndSettle();
        expect(find.text('Christophe (vous)'), findsOneWidget);
        expect(coupures(tester), isEmpty);
        await tester.ensureVisible(find.byKey(const ValueKey('remplacant-c')));
        await tester.pumpAndSettle();
        await _toucher(tester, const ValueKey('remplacant-c'));
        expect(choisi, 'c');
      });
    }
  }
}
