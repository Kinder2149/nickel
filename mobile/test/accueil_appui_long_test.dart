// Accueil : appui long sur une tâche et emoji de pièce (retour d'usage n°8).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/widgets_accueil.dart';

void main() {
  testWidgets("appui long : modification ; appui court : fiche ; emoji devant le nom de la pièce", (tester) async {
    tester.view.physicalSize = const Size(720, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final fiches = <String>[];
    final modifiees = <String>[];
    final enAttente = FaitsEnAttente(surChangement: () {});
    final taches = <Map<String, dynamic>>[
      {'id': 't', 'nom': 'Nettoyer le lavabo', 'pieceId': 'sdb', 'frequenceJours': 7, 'prochaineEcheance': ajouterJours(dateAujourdhui(), -1)},
      {'id': 'u', 'nom': 'Dégraisser la hotte', 'pieceId': 'cui', 'frequenceJours': 7, 'prochaineEcheance': ajouterJours(dateAujourdhui(), 4)},
    ];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: VueAccueil(
          classement: classerTaches(taches, realisations: const [], enAttente: enAttente.ids, nomPiece: (_) => ''),
          pieces: const [
            {'id': 'cui', 'nom': 'Cuisine'},
            {'id': 'sdb', 'nom': 'Salle de bain', 'emoji': '🚿'},
          ],
          enAttente: enAttente,
          nomPiece: (_) => '',
          prenomMembre: (_) => null,
          surFait: (_) {},
          surFiche: (t) => fiches.add(t['id'] as String),
          surModifier: (t) => modifiees.add(t['id'] as String),
        ),
      ),
    ));
    expect(find.text('🚿'), findsOneWidget);
    expect(find.text('Salle de bain'), findsOneWidget);
    expect(find.text('Cuisine'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('piece-sdb')));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Nettoyer le lavabo').last);
    await tester.pumpAndSettle();
    expect(modifiees, ['t']);
    expect(fiches, isEmpty);

    await tester.tap(find.text('Nettoyer le lavabo').last);
    await tester.pumpAndSettle();
    expect(fiches, ['t']);
    expect(modifiees, ['t']);
  });
}
