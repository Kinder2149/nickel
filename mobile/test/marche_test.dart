// Le marché : répartition par rayon, vitrine de la saison et quatre rayons
// toujours visibles (retour d'usage n°7, étape 3).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/catalogue.dart';
import 'package:nickel_mobile/collections.dart';
import 'package:nickel_mobile/jeu.dart';
import 'package:nickel_mobile/rayons_marche.dart';
import 'package:nickel_mobile/widgets_collections.dart';
import 'package:nickel_mobile/widgets_marche.dart';
import 'package:nickel_mobile/widgets_objet.dart';

import 'detecteur_coupure.dart';

const hiver = Saison(id: 'h', nom: 'Saison 1 — Hiver', theme: 'Trônes et dragons', debut: '2026-10-01', mois: [10, 11, 12]);
const mer = Saison(id: 'm', nom: 'Saison 2 — Grand large', theme: 'La mer et la piraterie', debut: '2027-01-01', mois: [1, 2, 3]);
const classiques = Saison(id: 'c', nom: 'Les classiques', theme: 'Tech', debut: '2026-10-01', mois: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);

const dragon = Objet(id: 'dragon', type: TypeObjet.avatar, nom: 'Corbeau et chaîne de mestre', rarete: Rarete.legendaire, prix: 600, icone: Icons.pets, saison: 'h');
const loup = Objet(id: 'loup', type: TypeObjet.avatar, nom: 'Loup', prix: 40, icone: Icons.pets, saison: 'h');
const salle = Objet(id: 'salle', type: TypeObjet.couverture, nom: 'Salle du trône', rarete: Rarete.legendaire, prix: 600, image: 'salle.png', saison: 'h');
const neige = Objet(id: 'neige', type: TypeObjet.couverture, nom: 'Neige', prix: 40, image: 'neige.png', saison: 'h');
const puce = Objet(id: 'puce', type: TypeObjet.avatar, nom: 'Puce', rarete: Rarete.rare, prix: 100, icone: Icons.memory, saison: 'c');
const retire = Objet(id: 'retire', type: TypeObjet.avatar, nom: 'Retiré', prix: 40, icone: Icons.album);
const gratuit = Objet(id: 'gratuit', type: TypeObjet.avatar, nom: 'Gratuit', icone: Icons.soap);
const trophee = Objet(id: 'trophee', type: TypeObjet.avatar, nom: 'Trophée', rarete: Rarete.legendaire, icone: Icons.emoji_events, succesRequis: 'cinqcents');
const sommet = Objet(id: 'sommet', type: TypeObjet.couverture, nom: 'Sommet', rarete: Rarete.legendaire, couleurs: [Color(0xFF16150F)], succesRequis: 'niveau10');
const offert = Objet(id: 'offert', type: TypeObjet.avatar, nom: 'Offert', rarete: Rarete.legendaire, icone: Icons.star, collectionRequise: 'h', saison: 'h');
const pirate = Objet(id: 'pirate', type: TypeObjet.avatar, nom: 'Pirate', prix: 40, icone: Icons.sailing, saison: 'm');

const tous = [dragon, loup, salle, neige, puce, retire, gratuit, trophee, sommet, offert, pirate];

RepartitionMarche repartir(DateTime maintenant, {List<Objet> objets = tous, Set<String> possedes = const {}, Set<String> retires = const {'retire'}}) =>
    repartirMarche(objets: objets, saisons: const [hiver, mer, classiques], retires: retires, possedes: possedes, maintenant: maintenant);

List<String> ids(List<Objet>? objets) => [for (final o in objets ?? const <Objet>[]) o.id];

void main() {
  setUpAll(chargerRoboto);

  final novembre = DateTime(2026, 11, 28);
  final aout = DateTime(2026, 8, 1); // avant toute saison

  group('répartition', () {
    test('Avatars : seulement des avatars, à acheter d\'abord, puis à gagner, puis possédés', () {
      final r = repartir(novembre, possedes: {'loup'});
      expect(r.avatars.every((o) => o.type == TypeObjet.avatar), isTrue);
      expect(ids(r.avatars), ['puce', 'dragon', 'trophee', 'loup']);
    });

    test('Couvertures : seulement des couvertures, succès compris', () {
      expect(ids(repartir(novembre).couvertures), ['neige', 'salle', 'sommet']);
    });

    test('retirés et gratuits invisibles partout', () {
      final r = repartir(novembre, retires: {'retire', 'loup'});
      final partout = [...ids(r.avatars), ...ids(r.couvertures), ...ids(r.objetsSaison['h'])];
      expect(partout, isNot(contains('retire')));
      expect(partout, isNot(contains('gratuit')));
      expect(partout, isNot(contains('loup')));
    });

    test('Saison : les objets de la saison en cours, exclusif de collection compris', () {
      final r = repartir(novembre);
      expect(r.saisonsEnCours.map((s) => s.id), ['h']);
      expect(ids(r.objetsSaison['h']).toSet(), {'dragon', 'loup', 'salle', 'neige', 'offert'});
    });

    test('Bientôt : les saisons hors vente, la plus proche d\'abord ; leurs objets attendent', () {
      final r = repartir(novembre);
      expect(r.prochaines.map((s) => s.id), ['m']);
      expect(ids(r.avatars), isNot(contains('pirate')));
      expect(repartir(aout).prochaines.map((s) => s.id), ['h', 'm']);
    });

    test('vitrine : la couverture à image la plus rare, sinon rien', () {
      expect(repartir(novembre).couvertureVitrine?.id, 'salle');
      expect(repartir(novembre, retires: {'salle'}).couvertureVitrine?.id, 'neige');
      expect(repartir(novembre, objets: [loup]).couvertureVitrine, isNull);
      expect(repartir(aout).couvertureVitrine, isNull);
    });
  });

  // sans image : aucun accès au réseau pendant les tests d'écran
  const aEcran = [dragon, loup, puce, trophee, sommet, offert, pirate];

  Future<void> ouvrir(WidgetTester tester,
      {DateTime? quand, bool cadeauPris = false, double largeur = 360, double echelle = 1, VoidCallback? onRecuperer, Objet? objectif}) async {
    final maintenant = quand ?? novembre;
    final r = repartir(maintenant, objets: aEcran);
    tester.view.physicalSize = Size(largeur * 2, 12000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(echelle)), child: child!),
      home: Scaffold(
        body: CorpsMarche(
          repartition: r,
          collections: [
            for (final s in r.saisonsEnCours)
              EtatCollection(
                saison: s,
                total: 12,
                possedes: 4,
                paliers: const [
                  PalierCollection(cle: 'h:5', type: TypePalier.cinqObjets, libelle: '5 objets', requis: 5, possedes: 4, recompense: 30),
                  PalierCollection(cle: 'h:complete', type: TypePalier.complete, libelle: 'Collection complète', requis: 12, possedes: 4, recompense: 200),
                ],
                exclusif: offert,
              ),
          ],
          credites: const {},
          couleur: Colors.teal,
          solde: 128,
          joursSemaine: 2,
          maintenant: maintenant,
          cadeauPris: r.saisonsEnCours.isEmpty ? null : cadeauPris,
          objectif: objectif,
          onRecuperer: onRecuperer ?? () {},
          objetsParSaison: const {
            'm': [pirate],
            'h': [loup],
          },
          carte: (o) => CarteObjet(
            objet: o,
            couleur: Colors.teal,
            bouton: BoutonObjet(
              objet: o,
              etat: o.estExclusif ? EtatObjet.exclusif : (o.prix <= 128 ? EtatObjet.achetable : EtatObjet.pasAssez),
              solde: 128,
              maintenant: maintenant,
              nomSucces: 'Légende du ménage',
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
  }

  Finder rayon(String nom) => find.descendant(of: find.byType(BarreRayons), matching: find.text(nom));

  Future<void> choisir(WidgetTester tester, String nom) async {
    await tester.tap(rayon(nom));
    await tester.pumpAndSettle();
  }

  Set<String> cartes(WidgetTester tester) => tester.widgetList<CarteObjet>(find.byType(CarteObjet)).map((c) => c.objet.id).toSet();

  testWidgets('vitrine avec saison : nom, thème, jours restants, collection et cadeau', (tester) async {
    var recupere = 0;
    await ouvrir(tester, onRecuperer: () => recupere++);
    Finder dans(String t) => find.descendant(of: find.byType(VitrineSaison), matching: find.textContaining(t));
    expect(dans('Saison 1 — Hiver'), findsWidgets);
    expect(dans('Trônes et dragons'), findsOneWidget);
    expect(dans('34 jours restants'), findsOneWidget);
    expect(dans('Collection : 4 / 12 objets'), findsOneWidget);
    // sans couverture à image : le repli
    expect(find.descendant(of: find.byType(VitrineSaison), matching: find.byIcon(Icons.auto_awesome)), findsOneWidget);
    await tester.tap(find.text('RÉCUPÉRER'));
    expect(recupere, 1);
    // la vitrine est au-dessus du solde et des rayons
    expect(tester.getRect(find.byType(VitrineSaison)).bottom, lessThanOrEqualTo(tester.getRect(find.byType(BandeauBulles)).top));
  });

  testWidgets('vitrine, cadeau déjà pris : plus de bouton « RÉCUPÉRER »', (tester) async {
    await ouvrir(tester, cadeauPris: true);
    expect(find.text('RÉCUPÉRER'), findsNothing);
    expect(find.text('Cadeau de la saison récupéré.'), findsOneWidget);
  });

  testWidgets('sans saison en cours : la vitrine le dit, les quatre rayons restent', (tester) async {
    await ouvrir(tester, quand: aout);
    expect(find.text('Aucune saison en cours'), findsOneWidget);
    expect(find.text('RÉCUPÉRER'), findsNothing);
    for (final r in Rayon.values) {
      expect(rayon(r.nom), findsOneWidget);
    }
    expect(find.text('Aucune saison en vente en ce moment.'), findsOneWidget);
  });

  testWidgets('quatre rayons : « Saison » ouvert à l\'arrivée, chacun montre ses objets', (tester) async {
    await ouvrir(tester);
    for (final r in Rayon.values) {
      expect(rayon(r.nom), findsOneWidget);
    }
    expect(cartes(tester), {'dragon', 'loup', 'offert'});
    // détail de la collection replié
    expect(find.byType(LigneCollection), findsNothing);
    await tester.tap(find.text('Détail de la collection'));
    await tester.pump();
    expect(find.byType(LigneCollection), findsOneWidget);

    await choisir(tester, 'Avatars');
    expect(cartes(tester), {'dragon', 'loup', 'puce', 'trophee'});
    await choisir(tester, 'Couvertures');
    expect(cartes(tester), {'sommet'});
    await choisir(tester, 'Bientôt');
    expect(cartes(tester), isEmpty);
    expect(find.text('Saison 2 — Grand large'), findsOneWidget);
    expect(find.textContaining('Sort le 1er janvier'), findsOneWidget);
  });

  for (final largeur in [320.0, 360.0]) {
    for (final echelle in [1.0, 1.15, 1.5, 2.0]) {
      testWidgets('largeur $largeur, police x$echelle : aucune coupure dans les quatre rayons', (tester) async {
        for (final quand in [novembre, aout]) {
          await tester.pumpWidget(const SizedBox());
          await ouvrir(tester, quand: quand, largeur: largeur, echelle: echelle, objectif: dragon);
          if (quand == novembre) {
            await tester.tap(find.text('Détail de la collection'));
            await tester.pump();
          }
          for (final r in Rayon.values) {
            await choisir(tester, r.nom);
            expect(coupures(tester), isEmpty, reason: '${r.nom}, mois ${quand.month}');
          }
        }
      });
    }
  }
}
