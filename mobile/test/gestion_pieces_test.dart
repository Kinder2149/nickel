// « Gérer la maison » présente les pièces comme l'accueil (retour d'usage n°11,
// étape 1).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/ecran_gestion.dart';
import 'package:nickel_mobile/palette.dart';
import 'package:nickel_mobile/widgets_accueil.dart';

const _membres = <Map<String, dynamic>>[
  {'id': 'a', 'prenom': 'Alex'},
];
const _pieces = <Map<String, dynamic>>[
  {'id': 'cui', 'nom': 'Cuisine'},
  {'id': 'sdb', 'nom': 'Salle de bain', 'emoji': '🏠'},
  {'id': 'bur', 'nom': 'Bureau', 'emoji': '📚'},
  {'id': 'vide', 'nom': 'Garage'},
];
final _taches = <Map<String, dynamic>>[
  {'id': 'r', 'nom': 'Évier', 'pieceId': 'cui', 'frequenceJours': 7, 'prochaineEcheance': '2000-01-01'},
  {'id': 'p', 'nom': 'Faire la salle de bain', 'pieceId': 'sdb', 'frequenceJours': 7, 'type': 'piece', 'tour': ['a'], 'tourDe': 'a'},
  {'id': 'v', 'nom': 'Poussière', 'pieceId': 'bur', 'frequenceJours': 7, 'prochaineEcheance': '2999-01-01'},
  {'id': 'o', 'nom': 'Orpheline', 'pieceId': 'disparue', 'frequenceJours': 7},
];

void main() {
  Future<void> monter(WidgetTester tester, Widget page) async {
    tester.view.physicalSize = const Size(720, 8000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pumpAndSettle();
  }

  Widget gestion({List<(String, String, String)>? journal}) => EcranGestion(
        maisonId: 'm',
        fluxPieces: Stream.value(_pieces),
        fluxTaches: Stream.value(_taches),
        fluxMembres: Stream.value(_membres),
        fluxRealisations: Stream.value(const []),
        ecriturePiece: (id, nom, emoji) async => journal?.add((id, nom, emoji)),
      );

  Widget accueil() {
    final enAttente = FaitsEnAttente(surChangement: () {});
    return Scaffold(
      body: VueAccueil(
        classement: classerTaches(_taches, realisations: const [], enAttente: const {}, nomPiece: (_) => ''),
        pieces: _pieces,
        enAttente: enAttente,
        nomPiece: (_) => '',
        prenomMembre: (id) => id == 'a' ? 'Alex' : null,
        membres: const {'a'},
        surFait: (_) {},
        surFiche: (_) {},
      ),
    );
  }

  Future<void> toucher(WidgetTester tester, Finder cible) async {
    await tester.ensureVisible(cible);
    await tester.tap(cible);
    await tester.pumpAndSettle();
  }

  Finder cadre(String id) => find.byKey(ValueKey('cadre-piece-$id'));
  Finder entete(String id) => find.byKey(ValueKey('piece-$id'));
  BoxBorder? bord(WidgetTester tester, String id) => (tester.widget<Container>(cadre(id)).decoration as BoxDecoration).border;
  List<String> textes(WidgetTester tester, String id) => [
        for (final t in tester.widgetList<RichText>(find.descendant(of: entete(id), matching: find.byType(RichText))))
          if (t.text.toPlainText().runes.first < 0xE000 || t.text.toPlainText().runes.first > 0xF8FF) t.text.toPlainText(),
      ];

  testWidgets('même icône, même cadre et même résumé que sur l\'accueil', (tester) async {
    const ids = ['cui', 'sdb', 'bur', ''];
    await monter(tester, accueil());
    final attendu = {for (final id in ids) id: (textes(tester, id), bord(tester, id))};
    await tester.pumpWidget(const SizedBox());
    await monter(tester, gestion());
    for (final id in ids) {
      expect(textes(tester, id), attendu[id]!.$1, reason: id);
      expect(bord(tester, id), attendu[id]!.$2, reason: id);
    }
    expect(textes(tester, 'cui'), ['🍳', 'Cuisine', '1 à faire · 1 en retard']);
    expect(textes(tester, 'sdb').last, contains('Tour de Alex'));
  });

  testWidgets('repliées à l\'ouverture, dépliées séparément', (tester) async {
    await monter(tester, gestion());
    expect(find.text('Évier'), findsNothing);
    expect(find.text('Poussière'), findsNothing);
    expect(find.text('+ AJOUTER UNE TÂCHE'), findsNothing);
    await toucher(tester, entete('cui'));
    expect(find.text('Évier'), findsOneWidget);
    expect(find.text('Poussière'), findsNothing);
    await toucher(tester, entete('bur'));
    await toucher(tester, entete('cui'));
    expect(find.text('Évier'), findsNothing);
    expect(find.text('Poussière'), findsOneWidget);
  });

  testWidgets('pièce vide visible, cadre neutre, « Aucune tâche »', (tester) async {
    await monter(tester, gestion());
    expect(textes(tester, 'vide'), ['🚗', 'Garage', 'Aucune tâche']);
    expect(bord(tester, 'vide'), Border.all(color: Palette.trait, width: 1));
  });

  testWidgets('pièce dépliée : modifier, supprimer, ajouter ; « Autres » sans actions sur la pièce', (tester) async {
    await monter(tester, gestion());
    await toucher(tester, entete(''));
    expect(find.text('Orpheline'), findsOneWidget);
    for (final t in ['MODIFIER', 'SUPPRIMER', '+ AJOUTER UNE TÂCHE', '+ FAIRE LA PIÈCE']) {
      expect(find.text(t), findsNothing, reason: t);
    }
    await toucher(tester, entete('vide'));
    for (final t in ['MODIFIER', 'SUPPRIMER', '+ AJOUTER UNE TÂCHE', '+ FAIRE LA PIÈCE']) {
      expect(find.descendant(of: cadre('vide'), matching: find.text(t)), findsOneWidget, reason: t);
    }
    await toucher(tester, find.text('SUPPRIMER'));
    expect(find.text('Supprimer cette pièce ?'), findsOneWidget);
  });

  bool entoure(WidgetTester tester, String emoji) {
    final c = tester.widget<Container>(find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(Container, emoji)).first);
    return ((c.decoration as BoxDecoration).border as Border).top.width == 2.5;
  }

  Future<void> ouvrirModification(WidgetTester tester, String id) async {
    await toucher(tester, entete(id));
    await toucher(tester, find.text('MODIFIER'));
  }

  for (final (id, icone) in [('cui', '🍳'), ('sdb', '🚿'), ('bur', '📚')]) {
    testWidgets('$id : icône affichée entourée, enregistrer sans changer n\'écrit rien', (tester) async {
      final journal = <(String, String, String)>[];
      await monter(tester, gestion(journal: journal));
      await ouvrirModification(tester, id);
      expect(entoure(tester, icone), isTrue);
      expect(entoure(tester, '🏠'), isFalse);
      // Retoucher l'icône entourée ne change rien non plus.
      await toucher(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text(icone)));
      await toucher(tester, find.text('Enregistrer'));
      expect(journal, isEmpty);
    });
  }

  testWidgets('renommer garde l\'icône enregistrée, en choisir une l\'écrit', (tester) async {
    final journal = <(String, String, String)>[];
    await monter(tester, gestion(journal: journal));
    await ouvrirModification(tester, 'cui');
    await tester.enterText(find.byType(TextField).last, 'Chambre');
    await tester.pumpAndSettle();
    expect(entoure(tester, '🛏️'), isTrue);
    await toucher(tester, find.text('Enregistrer'));
    expect(journal.single, ('cui', 'Chambre', ''));
    await toucher(tester, find.text('MODIFIER'));
    await toucher(tester, find.descendant(of: find.byType(AlertDialog), matching: find.text('🌿')));
    await toucher(tester, find.text('Enregistrer'));
    expect(journal.last, ('cui', 'Cuisine', '🌿'));
  });
}
