// « Faire la pièce » dans Gérer la maison : création, modification,
// participants et ordre (retour d'usage n°9, étape 1).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/ecran_gestion.dart';

import 'detecteur_coupure.dart';

const membres = <Map<String, dynamic>>[
  {'id': 'a', 'prenom': 'Alexandrine'},
  {'id': 'b', 'prenom': 'Christophe'},
  {'id': 'c', 'prenom': 'Sam'},
];

void main() {
  setUpAll(chargerRoboto);

  Future<void> monter(WidgetTester tester, Widget page, {double largeur = 360, double echelle = 1}) async {
    tester.view.physicalSize = Size(largeur * 2, 12000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
      home: page,
    ));
    await tester.pumpAndSettle();
  }

  Widget formulaire(List<(String, int, ChoixTour?)> journal, {Map<String, dynamic>? tache, bool fairePiece = true}) => Scaffold(
        body: FormulaireTache(
          maisonId: 'm',
          pieceId: 'cui',
          fairePiece: fairePiece,
          tacheExistante: tache,
          fluxMembres: Stream.value(membres),
          ecriture: (nom, frequence, choix) async => journal.add((nom, frequence, choix)),
        ),
      );

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.ensureVisible(cible);
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  Finder frequence() => find.byWidgetPredicate((w) => w is TextField && w.decoration?.hintText == 'ex. : 7');
  Finder participant(String id) => find.byKey(ValueKey('participant-$id'));
  final designer = find.text('Désigner un responsable');
  final enregistrer = find.text('ENREGISTRER');

  Map<String, dynamic> existante({List<String> tour = const ['a', 'b', 'c'], String? tourDe = 'b'}) =>
      {'id': 't', 'nom': 'Faire la cuisine', 'pieceId': 'cui', 'frequenceJours': 7, 'type': 'piece', 'tour': tour, 'tourDe': tourDe};

  testWidgets('une seule « faire la pièce » par pièce', (tester) async {
    await monter(
      tester,
      EcranGestion(
        maisonId: 'm',
        fluxPieces: Stream.value(const [
          {'id': 'cui', 'nom': 'Cuisine'},
          {'id': 'sdb', 'nom': 'Salle de bain'},
        ]),
        fluxTaches: Stream.value([
          existante(),
          {'id': 'u', 'nom': 'Nettoyer le lavabo', 'pieceId': 'sdb', 'frequenceJours': 7},
        ]),
        fluxMembres: Stream.value(membres),
        fluxRealisations: Stream.value(const []),
      ),
    );
    await toucher(tester, find.byKey(const ValueKey('piece-cui')));
    await toucher(tester, find.byKey(const ValueKey('piece-sdb')));
    expect(find.byKey(const ValueKey('faire-piece-cui')), findsNothing);
    expect(find.byKey(const ValueKey('faire-piece-sdb')), findsOneWidget);
    expect(find.text('+ AJOUTER UNE TÂCHE'), findsNWidgets(2));
  });

  testWidgets('tâche ordinaire : formulaire inchangé, aucun responsable', (tester) async {
    final journal = <(String, int, ChoixTour?)>[];
    await monter(tester, formulaire(journal, fairePiece: false));
    expect(designer, findsNothing);
    expect(find.text('Pictogramme'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Évier');
    await tester.enterText(frequence(), '3');
    await toucher(tester, enregistrer);
    expect(journal.single.$3, isNull);
  });

  testWidgets('création sans responsable : nom prérempli, option éteinte, tour vide', (tester) async {
    final journal = <(String, int, ChoixTour?)>[];
    await monter(tester, formulaire(journal));
    expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isFalse);
    expect(participant('a'), findsNothing);
    await tester.enterText(frequence(), '7');
    await toucher(tester, enregistrer);
    expect(journal.single.$1, 'Faire la pièce');
    expect(journal.single.$2, 7);
    expect(journal.single.$3!.tour, isEmpty);
    expect(journal.single.$3!.tourDe, isNull);
  });

  testWidgets('création avec responsable : au moins un participant, ordre choisi, le premier commence', (tester) async {
    final journal = <(String, int, ChoixTour?)>[];
    await monter(tester, formulaire(journal));
    await tester.enterText(frequence(), '7');
    await toucher(tester, designer);
    await toucher(tester, enregistrer);
    expect(journal, isEmpty);
    expect(find.textContaining('au moins un participant'), findsOneWidget);

    await toucher(tester, participant('a'));
    await toucher(tester, participant('c'));
    await toucher(tester, participant('b'));
    await toucher(tester, find.byKey(const ValueKey('monter-c'))); // c, a, b
    await toucher(tester, enregistrer);
    expect(journal.single.$3!.tour, ['c', 'a', 'b']);
    expect(journal.single.$3!.tourDe, 'c');
  });

  testWidgets('modification : tour conservé si la personne reste', (tester) async {
    final journal = <(String, int, ChoixTour?)>[];
    await monter(tester, formulaire(journal, tache: existante()));
    await toucher(tester, participant('a')); // retire a
    await toucher(tester, enregistrer);
    expect(journal.single.$3, isNotNull);
    expect(journal.single.$3!.tour, ['b', 'c']);
    expect(journal.single.$3!.tourDe, 'b');
    expect(journal.single.$3!.oublierRemplacant, isFalse);
  });

  testWidgets('modification : personne du tour retirée, le premier de la nouvelle liste', (tester) async {
    final journal = <(String, int, ChoixTour?)>[];
    await monter(tester, formulaire(journal, tache: existante()));
    await toucher(tester, participant('b'));
    await toucher(tester, find.byKey(const ValueKey('descendre-a'))); // c, a
    await toucher(tester, enregistrer);
    expect(journal.single.$3!.tour, ['c', 'a']);
    expect(journal.single.$3!.tourDe, 'c');
    expect(journal.single.$3!.oublierRemplacant, isTrue);
  });

  testWidgets('modification sans toucher aux participants : le tour n\'est pas réécrit', (tester) async {
    final journal = <(String, int, ChoixTour?)>[];
    await monter(tester, formulaire(journal, tache: existante()));
    await tester.enterText(frequence(), '14');
    await toucher(tester, enregistrer);
    expect(journal.single.$2, 14);
    expect(journal.single.$3, isNull);
  });

  testWidgets('modification : option éteinte, plus de tour', (tester) async {
    final journal = <(String, int, ChoixTour?)>[];
    await monter(tester, formulaire(journal, tache: existante()));
    await toucher(tester, designer);
    await toucher(tester, enregistrer);
    expect(journal.single.$3!.tour, isEmpty);
    expect(journal.single.$3!.tourDe, isNull);
    expect(journal.single.$3!.oublierRemplacant, isTrue);
  });

  test('champs à la création et membre parti', () {
    expect(champsFairePiece(['b', 'a']), {'type': 'piece', 'tour': ['b', 'a'], 'tourDe': 'b', 'remplacantId': null});
    expect(champsFairePiece([])['tourDe'], isNull);
    // b parti : c, suivant dans l'ordre, a le tour et le garde.
    expect(tourPresent(['a', 'b', 'c'], 'b', {'a', 'c'}), 'c');
    final choix = choixTourModifie(ancienTour: ['a', 'b', 'c'], ancienTourDe: 'b', nouveauTour: ['a', 'c'], membres: {'a', 'c'});
    expect(choix.tourDe, 'c');
    expect(tourPresent(['a'], 'a', {}), isNull);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : formulaire sans coupure', (tester) async {
        await monter(tester, formulaire([], tache: existante()), largeur: largeur, echelle: echelle);
        expect(coupures(tester), isEmpty);
      });

      testWidgets('largeur $largeur, police x$echelle : création avec erreurs sans coupure', (tester) async {
        await monter(tester, formulaire([]), largeur: largeur, echelle: echelle);
        await toucher(tester, designer);
        await toucher(tester, enregistrer);
        expect(find.textContaining('au moins un participant'), findsOneWidget);
        expect(coupures(tester), isEmpty);
      });

      testWidgets('largeur $largeur, police x$echelle : Gérer la maison sans coupure', (tester) async {
        await monter(
          tester,
          EcranGestion(
            maisonId: 'm',
            fluxPieces: Stream.value(const [{'id': 'cui', 'nom': 'Cuisine'}]),
            fluxTaches: Stream.value(const [
              {'id': 'u', 'nom': 'Dégraisser entièrement la hotte', 'pieceId': 'cui', 'frequenceJours': 30, 'produit': 'Dégraissant multi-surfaces', 'prochaineEcheance': '2000-01-01'},
            ]),
            fluxMembres: Stream.value(membres),
            fluxRealisations: Stream.value(const []),
          ),
          largeur: largeur,
          echelle: echelle,
        );
        await toucher(tester, find.byKey(const ValueKey('piece-cui')));
        expect(find.byKey(const ValueKey('faire-piece-cui')), findsOneWidget);
        expect(coupures(tester), isEmpty);
      });
    }
  }
}
