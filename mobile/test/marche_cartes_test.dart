// Les grandes cartes du marché : l'image remplit la carte, avatars sur deux
// colonnes, couvertures en pleine largeur (retour d'usage n°7, étape 4).

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/catalogue.dart';
import 'package:nickel_mobile/jeu.dart';
import 'package:nickel_mobile/widgets_objet.dart';

import 'detecteur_coupure.dart';

const picto = Objet(id: 'p', type: TypeObjet.avatar, nom: 'Corbeau et chaîne de mestre', rarete: Rarete.legendaire, prix: 600, icone: Icons.pets);
const photo = Objet(id: 'i', type: TypeObjet.avatar, nom: 'Silverwing', rarete: Rarete.epique, prix: 250, image: 'silver.png');
const couv = Objet(id: 'c', type: TypeObjet.couverture, nom: 'Salle du trône de balais', rarete: Rarete.epique, prix: 250, couleurs: [Color(0xFF1B2A49)]);
const couvImage = Objet(id: 'ci', type: TypeObjet.couverture, nom: 'Neige', prix: 40, image: 'neige.png');
const autre = Objet(id: 'a', type: TypeObjet.avatar, nom: 'Casque', prix: 40, icone: Icons.headphones);

void main() {
  setUpAll(chargerRoboto);

  final maintenant = DateTime(2026, 11, 28);

  Future<void> ouvrir(WidgetTester tester, List<(Objet, EtatObjet)> objets,
      {double largeur = 360, double echelle = 1, List<String>? journal}) async {
    tester.view.physicalSize = Size(largeur * 2, 12000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GrilleObjets(enfants: [
            for (final (o, etat) in objets)
              CarteObjet(
                objet: o,
                couleur: Colors.teal,
                onTap: () => journal?.add('fiche ${o.id}'),
                bouton: BoutonObjet(
                  objet: o,
                  etat: etat,
                  solde: 100,
                  maintenant: maintenant,
                  nomSucces: 'Légende du ménage',
                  onAcheter: () => journal?.add('acheter ${o.id}'),
                  onEquiper: () => journal?.add('équiper ${o.id}'),
                ),
              ),
          ]),
        ),
      ),
    ));
    await tester.pump();
  }

  Finder carte(Objet o) => find.byWidgetPredicate((w) => w is CarteObjet && w.objet.id == o.id);

  Finder dans(Objet o, Type type) => find.descendant(of: carte(o), matching: find.byType(type));

  /// L'image touche les bords de la carte (à la bordure de 2 près).
  void rempli(WidgetTester tester, Objet o, Finder image, {required double proportion}) {
    final c = tester.getRect(carte(o));
    final i = tester.getRect(image);
    expect(i.left, moreOrLessEquals(c.left + 2), reason: o.id);
    expect(i.right, moreOrLessEquals(c.right - 2), reason: o.id);
    expect(i.top, moreOrLessEquals(c.top + 2), reason: o.id);
    expect(i.width / i.height, moreOrLessEquals(proportion, epsilon: 0.01), reason: o.id);
  }

  for (final largeur in [320.0, 360.0]) {
    testWidgets('largeur $largeur : l\'image remplit la carte (avatars et couverture)', (tester) async {
      await ouvrir(tester, [(picto, EtatObjet.achetable), (photo, EtatObjet.possede), (couv, EtatObjet.achetable)], largeur: largeur);
      rempli(tester, picto, dans(picto, AspectRatio), proportion: 1);
      rempli(tester, photo, dans(photo, CachedNetworkImage), proportion: 1);
      rempli(tester, couv, dans(couv, AspectRatio), proportion: 2);
      // pictogramme : fond couleur du joueur sur toute l'image, dessin agrandi
      final fond = find.descendant(of: carte(picto), matching: find.byWidgetPredicate((w) => w is ColoredBox && w.color == Colors.teal));
      expect(tester.getRect(fond), tester.getRect(dans(picto, AspectRatio)));
      final image = tester.getSize(dans(picto, AspectRatio)).width;
      expect(tester.getRect(find.descendant(of: carte(picto), matching: find.byIcon(Icons.pets))).width, moreOrLessEquals(image * 0.52, epsilon: 1));
    });

    testWidgets('largeur $largeur : une couverture à image remplit la carte', (tester) async {
      await ouvrir(tester, [(couvImage, EtatObjet.achetable)], largeur: largeur);
      final fond = find.descendant(
          of: carte(couvImage), matching: find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).image != null));
      rempli(tester, couvImage, fond, proportion: 2);
    });

    testWidgets('largeur $largeur : deux avatars par rangée, une couverture en pleine largeur', (tester) async {
      // la couverture s'intercale : l'avatar suivant complète la première rangée
      await ouvrir(tester, [(picto, EtatObjet.achetable), (couv, EtatObjet.achetable), (autre, EtatObjet.achetable)], largeur: largeur);
      final a = tester.getRect(carte(picto)), b = tester.getRect(carte(autre)), c = tester.getRect(carte(couv));
      expect(a.top, b.top);
      expect(a.width, moreOrLessEquals((largeur - 32 - 12) / 2));
      expect(b.width, a.width);
      expect(b.left, moreOrLessEquals(a.right + 12));
      expect(c.width, moreOrLessEquals(largeur - 32));
      expect(c.top, greaterThanOrEqualTo(a.bottom));
    });
  }

  testWidgets('police agrandie : avatars sur une colonne', (tester) async {
    await ouvrir(tester, [(picto, EtatObjet.achetable), (autre, EtatObjet.achetable)], echelle: 1.5);
    expect(tester.getRect(carte(picto)).width, moreOrLessEquals(328));
    expect(tester.getRect(carte(autre)).top, greaterThan(tester.getRect(carte(picto)).bottom));
  });

  testWidgets('boutons de 48 px au moins, actions et fiche déclenchées', (tester) async {
    final journal = <String>[];
    await ouvrir(tester, [(picto, EtatObjet.achetable), (autre, EtatObjet.possede), (couv, EtatObjet.achetable)], journal: journal);
    for (final f in [dans(picto, ElevatedButton), dans(autre, OutlinedButton), dans(couv, ElevatedButton)]) {
      expect(tester.getSize(f).height, greaterThanOrEqualTo(48));
      await tester.tap(f);
    }
    expect(journal, ['acheter p', 'équiper a', 'acheter c']);
    journal.clear();
    for (final o in [picto, autre, couv]) {
      await tester.tap(dans(o, AspectRatio)); // toucher l'image
      await tester.tap(find.descendant(of: carte(o), matching: find.text(o.nom)));
    }
    expect(journal, ['fiche p', 'fiche p', 'fiche a', 'fiche a', 'fiche c', 'fiche c']);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.15, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : aucune coupure', (tester) async {
        await ouvrir(tester, [
          (picto, EtatObjet.pasAssez),
          (autre, EtatObjet.equipe),
          (autre, EtatObjet.possede),
          (picto, EtatObjet.exclusif),
          (picto, EtatObjet.horsSaison),
          (autre, EtatObjet.bientot),
          (couv, EtatObjet.achetable),
          (couv, EtatObjet.pasAssez),
        ], largeur: largeur, echelle: echelle);
        expect(coupures(tester), isEmpty);
      });
    }
  }
}
