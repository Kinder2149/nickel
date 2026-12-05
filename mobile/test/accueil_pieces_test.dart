// Accueil : les tâches par pièce sous les trois blocs (§ 33, critères 7 et 8).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/palette.dart';
import 'package:nickel_mobile/widgets_accueil.dart';

import 'detecteur_coupure.dart';

final _jour = dateAujourdhui();

Map<String, dynamic> _tache(String id, String nom, String piece, int? dansJours) => {
      'id': id,
      'nom': nom,
      'pieceId': piece,
      'frequenceJours': 7,
      'prochaineEcheance': dansJours == null ? null : ajouterJours(_jour, dansJours),
    };

// Déjà triées par nom, comme les donne `ecouterPieces`.
const _pieces = <Map<String, dynamic>>[
  {'id': 'cui', 'nom': 'Cuisine'},
  {'id': 'vide', 'nom': 'Entrée'},
  {'id': 'sdb', 'nom': 'Salle de bain'},
];

final _taches = [
  _tache('faite', 'Vider la poubelle', 'sdb', 7),
  _tache('avenir', 'Détartrer le pommeau', 'sdb', 4),
  _tache('jamais', 'Laver le tapis', 'sdb', null),
  _tache('jour', 'Nettoyer le miroir', 'sdb', 0),
  _tache('retard1', 'Nettoyer le lavabo', 'sdb', -1),
  _tache('retard5', 'Nettoyer les toilettes', 'sdb', -5),
  _tache('cuisine', 'Dégraisser la hotte', 'cui', 1),
  _tache('perdue', 'Arroser les plantes', 'disparue', -2),
];

final _realisations = <Map<String, dynamic>>[
  {'id': 'r1', 'tacheId': 'faite', 'realiseParId': 'm', 'dateRealisation': _jour},
];

class _Banc extends StatefulWidget {
  const _Banc({super.key, required this.taches, required this.pieces, required this.realisations, required this.prenom, required this.enregistrees, required this.fiches});
  final List<Map<String, dynamic>> taches;
  final List<Map<String, dynamic>> pieces;
  final List<Map<String, dynamic>> realisations;
  final String? prenom;
  final List<String> enregistrees;
  final List<String> fiches;

  @override
  State<_Banc> createState() => _BancState();
}

class _BancState extends State<_Banc> {
  late final enAttente = FaitsEnAttente(surChangement: () => setState(() {}));

  String _nomPiece(Map<String, dynamic> t) {
    for (final p in widget.pieces) {
      if (p['id'] == t['pieceId']) return p['nom'] as String;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) => VueAccueil(
        classement: classerTaches(widget.taches, realisations: widget.realisations, enAttente: enAttente.ids, nomPiece: _nomPiece),
        pieces: widget.pieces,
        enAttente: enAttente,
        nomPiece: _nomPiece,
        prenomMembre: (_) => widget.prenom,
        surFait: (t) => enAttente.cocher(t['id'] as String,
            realisations: widget.realisations, enregistrer: () => widget.enregistrees.add(t['id'] as String)),
        surFiche: (t) => widget.fiches.add(t['id'] as String),
      );
}

typedef _Traces = ({List<String> enregistrees, List<String> fiches});

Future<_Traces> _monter(WidgetTester tester,
    {double largeur = 360,
    double hauteur = 2000,
    double echelle = 1,
    String? prenom = 'Alexandrine',
    List<Map<String, dynamic>>? taches,
    List<Map<String, dynamic>>? realisations,
    List<Map<String, dynamic>> pieces = _pieces}) async {
  tester.view.physicalSize = Size(largeur * 2, hauteur * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final _Traces traces = (enregistrees: [], fiches: []);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
    home: Scaffold(
      body: _Banc(
        // Repart de zéro (tout replié) à chaque montage.
        key: UniqueKey(),
        pieces: pieces,
        taches: taches ?? _taches,
        realisations: realisations ?? _realisations,
        prenom: prenom,
        enregistrees: traces.enregistrees,
        fiches: traces.fiches,
      ),
    ),
  ));
  return traces;
}

Finder _entete(String id) => find.byKey(ValueKey('piece-$id'));

Future<void> _deplier(WidgetTester tester, String id) async {
  await tester.tap(_entete(id));
  await tester.pumpAndSettle();
}

List<String> _textesEntete(WidgetTester tester, String id) => tester
    .widgetList<Text>(find.descendant(of: _entete(id), matching: find.byType(Text)))
    .map((t) => t.data ?? t.textSpan!.toPlainText())
    .toList();

/// Les lignes affichées, de haut en bas : « tâche | état | bouton ».
List<String> _lignes(WidgetTester tester) => tester.widgetList<LigneTache>(find.byType(LigneTache)).map((l) {
      final bouton = l.bouton as OutlinedButton?;
      return '${l.tache['id']} | ${l.sousTitre} | ${bouton == null ? '-' : (bouton.child! as Text).data}';
    }).toList();

Finder _dansLigne(String nom, String texte) => find.descendant(of: find.widgetWithText(LigneTache, nom), matching: find.text(texte));

void main() {
  setUpAll(chargerRoboto);

  testWidgets('à l\'ouverture : pièces repliées, avec le nombre à faire et en retard', (tester) async {
    await _monter(tester);
    expect(find.byType(LigneTache), findsNothing);
    expect(_textesEntete(tester, 'cui'), ['🍳', 'Cuisine', 'Rien à faire']);
    expect(_textesEntete(tester, 'sdb'), ['🚿', 'Salle de bain', '4 à faire · 2 en retard']);
    expect(_textesEntete(tester, ''), ['🏠', 'Autres', '1 à faire · 1 en retard']);
    // Pièce sans tâche absente ; sous les blocs, ordre des pièces, « Autres » en dernier.
    expect(_entete('vide'), findsNothing);
    final hauts = [for (final id in ['cui', 'sdb', '']) tester.getTopLeft(_entete(id)).dy];
    expect(hauts, [...hauts]..sort());
    expect(hauts.first, greaterThan(tester.getBottomLeft(find.byKey(const ValueKey(BlocAccueil.aFaire))).dy));
  });

  testWidgets('pièce dépliée : toutes ses tâches, en retard d\'abord, avec état et « Fait »', (tester) async {
    await _monter(tester);
    await _deplier(tester, 'sdb');
    expect(_lignes(tester), [
      'retard5 | En retard de 5 j | FAIT',
      'retard1 | En retard de 1 j | FAIT',
      'jour | Aujourd\'hui | FAIT',
      'jamais | Jamais faite | FAIT',
      'avenir | Dans 4 j | FAIT',
      'faite | Fait par Alexandrine | -', // D16
    ]);

    // Plusieurs pièces restent ouvertes en même temps.
    await _deplier(tester, 'cui');
    await _deplier(tester, '');
    expect(_lignes(tester).length, _taches.length);
    expect(_lignes(tester).first, 'cuisine | Demain | FAIT');
    expect(_lignes(tester).last, 'perdue | En retard de 2 j | FAIT');

    await _deplier(tester, 'sdb');
    expect(_lignes(tester).length, 2);
  });

  testWidgets('membre inconnu : « Fait » seul', (tester) async {
    await _monter(tester, prenom: null);
    await _deplier(tester, 'sdb');
    expect(_lignes(tester).last, 'faite | Fait | -');
  });

  testWidgets('toucher une ligne ouvre la fiche', (tester) async {
    final traces = await _monter(tester);
    await _deplier(tester, 'sdb');
    await tester.tap(find.text('Vider la poubelle'));
    await tester.tap(find.text('Nettoyer le miroir'));
    expect(traces.fiches, ['faite', 'jour']);
  });

  testWidgets('« Fait » : annulable, y compris à venir, puis enregistré une fois', (tester) async {
    final traces = await _monter(tester);
    await _deplier(tester, 'sdb');
    const nom = 'Détartrer le pommeau';

    await tester.tap(_dansLigne(nom, 'FAIT'));
    await tester.pumpAndSettle();
    expect(_dansLigne(nom, 'FAIT'), findsNothing);
    expect(_lignes(tester).where((l) => l.startsWith('avenir |')).single, endsWith('annulable quelques secondes | ANNULER'));
    await tester.tap(_dansLigne(nom, 'ANNULER'));
    await tester.pumpAndSettle();
    expect(_dansLigne(nom, 'Dans 4 j'), findsOneWidget);
    await tester.pump(FaitsEnAttente.delai);
    expect(traces.enregistrees, isEmpty);

    // En retard : les nombres de la pièce suivent la coche.
    await tester.tap(_dansLigne('Nettoyer les toilettes', 'FAIT'));
    await tester.pumpAndSettle();
    expect(_textesEntete(tester, 'sdb')[2], '3 à faire · 1 en retard');
    await tester.pump(FaitsEnAttente.delai);
    expect(traces.enregistrees, ['retard5']);
  });

  test('emoji d\'après le nom, sans majuscules ni accents', () {
    const attendus = {
      'Cuisine': '🍳',
      'CUISINE d\'été': '🍳',
      'Salle de bain': '🚿',
      'Salle de bains': '🚿',
      'Salle-de-bain enfants': '🚿',
      'Douche': '🚿',
      'WC': '🚽',
      'W.C.': '🚽',
      'Toilettes du bas': '🚽',
      'Salon': '🛋️',
      'Séjour': '🛋️',
      'SÉJOUR': '🛋️',
      'Chambre d\'amis': '🛏️',
      'Entrée': '🚪',
      'entree': '🚪',
      'Couloir': '🚪',
      'Buanderie': '🧺',
      'Coin linge': '🧺',
      'Bureau': '💻',
      'Garage': '🚗',
      'Salle à manger': '🍽️',
      'SALLE A MANGER': '🍽️',
      'Jardin': '🌿',
      'Balcon': '🌿',
      'Terrasse': '🌿',
      // Plusieurs mots reconnus : le premier écrit.
      'Chambre avec douche': '🛏️',
      'Salon / salle à manger': '🛋️',
      'Cave': '🏠',
      'Salle de jeux': '🏠',
      'Lingerie': '🏠',
      'Autres': '🏠',
    };
    for (final MapEntry(key: nom, value: emoji) in attendus.entries) {
      for (final choisi in ['', '🏠']) {
        expect(emojiDePiece(nom, choisi), emoji, reason: '$nom ($choisi)');
      }
    }
  });

  testWidgets('emoji choisi à la main gardé ; rien n\'est écrit dans la pièce', (tester) async {
    final pieces = [
      {'id': 'cui', 'nom': 'Cuisine', 'emoji': '🐾'},
      {'id': 'sdb', 'nom': 'Salle de bain', 'emoji': '🏠'},
    ];
    await _monter(tester, pieces: pieces);
    expect(_textesEntete(tester, 'cui').first, '🐾');
    expect(_textesEntete(tester, 'sdb').first, '🚿');
    expect([for (final p in pieces) p['emoji']], ['🐾', '🏠']);
  });

  testWidgets('bord : rouge en retard, vert sans rien à faire, noir fin sinon', (tester) async {
    BorderSide bord(String id) => ((tester.widget<Container>(find.byKey(ValueKey('cadre-piece-$id'))).decoration! as BoxDecoration).border! as Border).top;
    await _monter(tester);
    expect(bord('sdb').color, Palette.rouge);
    expect(bord('cui').color, Palette.vert);

    await _monter(tester, taches: [_tache('j', 'Nettoyer le miroir', 'sdb', 0)], realisations: []);
    expect(bord('sdb').color, Palette.encre);
    expect(bord('sdb').width, 1);

    // La coche, encore annulable, met le bord au vert.
    await _deplier(tester, 'sdb');
    await tester.tap(find.text('FAIT'));
    await tester.pumpAndSettle();
    expect(bord('sdb').color, Palette.vert);
    await tester.pump(FaitsEnAttente.delai);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : noms de pièces longs sans coupure', (tester) async {
        const pieces = <Map<String, dynamic>>[
          {'id': 'cui', 'nom': 'Salle à manger'},
          {'id': 'sdb', 'nom': 'Buanderie et dépendances'},
        ];
        await _monter(tester, largeur: largeur, hauteur: 6000, echelle: echelle, pieces: pieces);
        await _deplier(tester, 'cui');
        await _deplier(tester, 'sdb');
        expect(coupures(tester), isEmpty);
      });
    }
  }

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : aucune coupure', (tester) async {
        // Écran très haut : toutes les lignes sont construites et contrôlées.
        await _monter(tester, largeur: largeur, hauteur: 6000, echelle: echelle);
        expect(coupures(tester), isEmpty);
        for (final id in ['cui', 'sdb', '']) {
          await _deplier(tester, id);
        }
        expect(coupures(tester), isEmpty);
        await tester.tap(find.text('FAIT').first);
        await tester.pumpAndSettle();
        expect(coupures(tester), isEmpty);
        await tester.pump(FaitsEnAttente.delai);

        // Nombres à trois chiffres, sur un écran de taille normale qui défile.
        final nombreuses = [for (var i = 0; i < 120; i++) _tache('n$i', 'Dépoussiérer', 'sdb', -12)];
        await _monter(tester, largeur: largeur, hauteur: 640, echelle: echelle, taches: nombreuses, realisations: []);
        await _deplier(tester, 'sdb');
        expect(coupures(tester), isEmpty);
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(find.byType(LigneTache), findsWidgets);
        expect(coupures(tester), isEmpty);
      });
    }
  }
}
