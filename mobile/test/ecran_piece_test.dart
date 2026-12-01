// « Faire la pièce » : l'écran à cocher, le tour, le lot d'écritures et
// l'annulation (retour d'usage n°9, étape 2).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/ecran_piece.dart';
import 'package:nickel_mobile/widgets_accueil.dart';

import 'detecteur_coupure.dart';

final _jour = dateAujourdhui();

Map<String, dynamic> _tache(String id, String nom, int? dansJours, {String piece = 'cui'}) => {
      'id': id,
      'nom': nom,
      'pieceId': piece,
      'frequenceJours': 3,
      'prochaineEcheance': dansJours == null ? null : ajouterJours(_jour, dansJours),
    };

final _piece = <String, dynamic>{
  ..._tache('piece', 'Faire la cuisine', 0),
  'frequenceJours': 7,
  'type': 'piece',
  'tour': ['a', 'b', 'c'],
  'tourDe': 'a',
  'remplacantId': null,
};

final _taches = [
  _piece,
  _tache('retard', 'Dégraisser la hotte aspirante', -2),
  _tache('jamais', 'Détartrer la bouilloire', null),
  _tache('avenir', 'Nettoyer le réfrigérateur', 4),
  _tache('faite', 'Vider la poubelle', 3),
  _tache('ailleurs', 'Nettoyer le miroir', 0, piece: 'sdb'),
];

final _realisations = <Map<String, dynamic>>[
  {'id': 'r1', 'tacheId': 'faite', 'realiseParId': 'b', 'dateRealisation': _jour},
];

class _Banc extends StatefulWidget {
  const _Banc({required this.taches, required this.realisations, required this.validations});
  final List<Map<String, dynamic>> taches;
  final List<Map<String, dynamic>> realisations;
  final List<List<String>> validations;

  @override
  State<_Banc> createState() => _BancState();
}

class _BancState extends State<_Banc> {
  late final enAttente = FaitsEnAttente(surChangement: () => setState(() {}));

  @override
  Widget build(BuildContext context) => VueAccueil(
        classement: classerTaches(widget.taches, realisations: widget.realisations, enAttente: enAttente.ids, nomPiece: (_) => 'Cuisine'),
        pieces: const [
          {'id': 'cui', 'nom': 'Cuisine'},
        ],
        enAttente: enAttente,
        nomPiece: (_) => 'Cuisine',
        prenomMembre: (_) => 'Christophe',
        surFiche: (_) {},
        surFait: (t) => faireLaPiece(
          context,
          piece: t,
          nomPiece: 'Cuisine',
          monPrenom: 'Alexandrine',
          taches: () => widget.taches,
          realisations: () => widget.realisations,
          prenomMembre: (_) => 'Christophe',
          enAttente: enAttente,
          enregistrer: widget.validations.add,
        ),
      );
}

Future<List<List<String>>> _monter(WidgetTester tester,
    {double largeur = 360, double hauteur = 1600, double echelle = 1, List<Map<String, dynamic>>? taches, List<Map<String, dynamic>>? realisations}) async {
  tester.view.physicalSize = Size(largeur * 2, hauteur * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final validations = <List<String>>[];
  await tester.pumpWidget(MaterialApp(
    // Repart de zéro à chaque montage.
    key: UniqueKey(),
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
    home: Scaffold(body: _Banc(taches: taches ?? _taches, realisations: realisations ?? _realisations, validations: validations)),
  ));
  await tester.tap(find.byKey(const ValueKey('piece-cui')));
  await tester.pumpAndSettle();
  return validations;
}

Finder _dansLigne(String nom, String texte) => find.descendant(of: find.widgetWithText(LigneTache, nom), matching: find.text(texte));

Future<void> _ouvrir(WidgetTester tester) async {
  await tester.scrollUntilVisible(find.text('Faire la cuisine'), 200);
  await tester.ensureVisible(_dansLigne('Faire la cuisine', 'FAIT'));
  await tester.pumpAndSettle();
  await tester.tap(_dansLigne('Faire la cuisine', 'FAIT'));
  await tester.pumpAndSettle();
}

Future<void> _cocher(WidgetTester tester, String id) async {
  await tester.ensureVisible(find.byKey(ValueKey('cocher-$id')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey('cocher-$id')));
  await tester.pumpAndSettle();
}

bool _validerActif(WidgetTester tester) => tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed != null;

Future<void> _valider(WidgetTester tester) async {
  await tester.tap(find.text('VALIDER'));
  await tester.pumpAndSettle();
}

({String tourDe})? _tourApres(String validePar, {String tourDe = 'a', String? remplacant, Set<String> membres = const {'a', 'b', 'c'}}) =>
    tourApresValidation(tour: ['a', 'b', 'c'], tourDe: tourDe, remplacantId: remplacant, membres: membres, validePar: validePar);

void main() {
  setUpAll(chargerRoboto);

  group('tour', () {
    test('le responsable valide : au suivant, en boucle', () {
      expect(_tourApres('a')!.tourDe, 'b');
      expect(_tourApres('c', tourDe: 'c')!.tourDe, 'a');
    });

    test('un autre valide : inchangé', () {
      expect(_tourApres('b'), isNull);
    });

    test('remplaçant : le tour reprend après la personne remplacée', () {
      expect(_tourApres('c', remplacant: 'c')!.tourDe, 'b');
      // La personne remplacée n'est plus responsable cette fois-ci.
      expect(_tourApres('a', remplacant: 'c'), isNull);
    });

    test('membres partis', () {
      // a parti : b prend sa place.
      expect(_tourApres('b', membres: {'b', 'c'})!.tourDe, 'c');
      // b, le suivant, est parti.
      expect(_tourApres('a', membres: {'a', 'c'})!.tourDe, 'c');
      // Remplaçant parti : le responsable prévu le redevient.
      expect(_tourApres('a', remplacant: 'c', membres: {'a', 'b'})!.tourDe, 'b');
      expect(_tourApres('a', membres: {'a'})!.tourDe, 'a');
      expect(_tourApres('a', membres: {}), isNull);
    });

    test('sans responsable : rien', () {
      expect(tourApresValidation(tour: [], tourDe: null, remplacantId: null, membres: {'a'}, validePar: 'a'), isNull);
    });
  });

  group('lot d\'écritures', () {
    EcrituresPiece ecritures(String qui, {String? remplacant}) => ecrituresPiece(
          piece: {..._piece, 'remplacantId': remplacant},
          cochees: [_taches[1], _taches[3]],
          taches: _taches,
          membres: {'a', 'b', 'c'},
          profilId: qui,
          dateISO: _jour,
          enregistreLe: 'x',
        );

    test('tâches cochées, ligne « pièce » sans bonus, échéances et tour', () {
      final e = ecritures('a');
      expect([for (final r in e.realisations) r['tacheId']], ['retard', 'avenir', 'piece']);
      expect(e.realisations.every((r) => r['realiseParId'] == 'a' && r['dateRealisation'] == _jour), isTrue);
      expect([for (final r in e.realisations) r['xp']], [10, 10, 0]);
      expect([for (final r in e.realisations) r['type']], [null, null, 'piece']);
      expect(e.taches.keys, ['retard', 'avenir', 'piece']);
      expect(e.taches['retard'], {'prochaineEcheance': ajouterJours(_jour, 3)});
      expect(e.taches['piece'], {'prochaineEcheance': ajouterJours(_jour, 7), 'tourDe': 'b', 'remplacantId': null});
    });

    test('un autre valide : l\'échéance repart, le tour n\'est pas réécrit', () {
      expect(ecritures('b').taches['piece'], {'prochaineEcheance': ajouterJours(_jour, 7)});
      expect(ecritures('a', remplacant: 'c').taches['piece'], {'prochaineEcheance': ajouterJours(_jour, 7)});
    });
  });

  group('bonus', () {
    // La pièce entière : « retard », « jamais », « avenir » et « faite ».
    int bonus(List<String> cochees, {List<Map<String, dynamic>> enPlus = const []}) {
      final toutes = [..._taches, ...enPlus];
      final lot = ecrituresPiece(
        piece: _piece,
        cochees: [for (final t in toutes) if (cochees.contains(t['id'])) t],
        taches: toutes,
        membres: {'a'},
        profilId: 'a',
        dateISO: _jour,
        enregistreLe: 'x',
      );
      return lot.realisations.singleWhere((r) => r['type'] == 'piece')['xp'] as int;
    }

    test('plus rien à faire : 10 XP (ni les tâches à venir ni les autres pièces ne gênent)', () {
      // « ailleurs » est due aujourd'hui, dans une autre pièce.
      expect(bonus(['retard', 'jamais']), 10);
    });

    test('une tâche en retard ou jamais faite non cochée : pas de bonus', () {
      expect(bonus(['jamais']), 0);
      expect(bonus(['retard']), 0);
      expect(bonus(['avenir']), 0);
    });

    test('une tâche du jour non cochée : pas de bonus ; cochée : bonus', () {
      final duJour = _tache('jour', 'Essuyer la table', 0);
      expect(bonus(['retard', 'jamais'], enPlus: [duJour]), 0);
      expect(bonus(['retard', 'jamais', 'jour'], enPlus: [duJour]), 10);
    });
  });

  testWidgets('« FAIT » ouvre les trois groupes, rien de coché, validation impossible', (tester) async {
    await _monter(tester);
    await _ouvrir(tester);
    final hauts = [
      for (final titre in ['À FAIRE', 'À VENIR', 'DÉJÀ FAITES AUJOURD\'HUI']) tester.getTopLeft(find.text(titre)).dy,
    ];
    expect(hauts, [...hauts]..sort());
    final cases = tester.widgetList<CheckboxListTile>(find.byType(CheckboxListTile)).toList();
    expect([for (final c in cases) (c.key! as ValueKey).value], ['cocher-retard', 'cocher-jamais', 'cocher-avenir']);
    expect(cases.every((c) => c.value == false), isTrue);
    expect(tester.widget<ListTile>(find.byKey(const ValueKey('faite-faite'))).enabled, isFalse);
    expect(find.text('Fait par Christophe'), findsOneWidget);
    expect(find.textContaining('miroir'), findsNothing);
    expect(_validerActif(tester), isFalse);
    await _cocher(tester, 'retard');
    expect(_validerActif(tester), isTrue);
    await _cocher(tester, 'retard');
    expect(_validerActif(tester), isFalse);
  });

  testWidgets('validation : enregistrée une fois à la fin du délai, pièce non revalidable', (tester) async {
    final validations = await _monter(tester);
    await _ouvrir(tester);
    await _cocher(tester, 'retard');
    await _cocher(tester, 'avenir');
    await _valider(tester);
    expect(find.text('« Faire la cuisine » : 2 tâches cochées'), findsOneWidget);
    expect(_dansLigne('Faire la cuisine', 'FAIT'), findsNothing);
    expect(find.text('Fait · annulable quelques secondes'), findsOneWidget);
    expect(_dansLigne('Détartrer la bouilloire', 'FAIT'), findsOneWidget);
    expect(validations, isEmpty);
    await tester.pump(FaitsEnAttente.delai);
    expect(validations, [
      ['retard', 'avenir'],
    ]);
    await tester.pumpAndSettle();
  });

  for (final depuis in ['le message', 'la ligne d\'une tâche cochée']) {
    testWidgets('ANNULER depuis $depuis : tout est défait', (tester) async {
      final validations = await _monter(tester);
      await _ouvrir(tester);
      await _cocher(tester, 'retard');
      await _cocher(tester, 'jamais');
      await _valider(tester);
      await tester.tap(depuis == 'le message'
          ? find.widgetWithText(SnackBarAction, 'ANNULER')
          : _dansLigne('Détartrer la bouilloire', 'ANNULER'));
      await tester.pumpAndSettle();
      for (final nom in ['Faire la cuisine', 'Dégraisser la hotte aspirante', 'Détartrer la bouilloire']) {
        expect(_dansLigne(nom, 'FAIT'), findsOneWidget);
      }
      await tester.pump(FaitsEnAttente.delai);
      expect(validations, isEmpty);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('retour sans valider : rien', (tester) async {
    final validations = await _monter(tester);
    await _ouvrir(tester);
    await _cocher(tester, 'retard');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pump(FaitsEnAttente.delai);
    expect(validations, isEmpty);
    expect(_dansLigne('Faire la cuisine', 'FAIT'), findsOneWidget);
  });

  testWidgets('pièce sans tâche ordinaire : message, validation impossible', (tester) async {
    await _monter(tester, taches: [_piece], realisations: []);
    await _ouvrir(tester);
    expect(find.textContaining('pas encore d\'autre tâche'), findsOneWidget);
    expect(_validerActif(tester), isFalse);
  });

  test('quitter l\'accueil enregistre la validation une seule fois', () {
    var fois = 0;
    final enAttente = FaitsEnAttente(surChangement: () {});
    expect(enAttente.cocherEnsemble(['piece', 'a', 'b'], realisations: [], enregistrer: () => fois++), isTrue);
    expect(enAttente.cocherEnsemble(['piece', 'c'], realisations: [], enregistrer: () => fois++), isFalse);
    enAttente.toutEnregistrer();
    expect(fois, 1);
    expect(enAttente.ids, isEmpty);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : écran à cocher sans coupure', (tester) async {
        // Écran très haut : toutes les lignes sont construites et contrôlées.
        await _monter(tester, largeur: largeur, hauteur: 2400, echelle: echelle);
        await _ouvrir(tester);
        expect(coupures(tester), isEmpty);
        await _cocher(tester, 'retard');
        await _valider(tester);
        expect(coupures(tester), isEmpty);
        await tester.pump(FaitsEnAttente.delai);
        await tester.pumpAndSettle();

        // Petit écran : la liste défile, le bouton reste en bas.
        await _monter(tester, largeur: largeur, hauteur: 640, echelle: echelle);
        await _ouvrir(tester);
        expect(coupures(tester), isEmpty);
        await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(coupures(tester), isEmpty);

        await _monter(tester, largeur: largeur, hauteur: 640, echelle: echelle, taches: [_piece], realisations: []);
        await _ouvrir(tester);
        expect(coupures(tester), isEmpty);
      });
    }
  }
}
