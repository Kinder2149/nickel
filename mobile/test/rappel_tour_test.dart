// « Votre tour : … » dans le rappel « tâches du jour » (§ 35, étape 5).
import 'package:flutter_test/flutter_test.dart';
import 'package:nickel_mobile/donnees.dart';
import 'package:nickel_mobile/notifications.dart';

Map<String, dynamic> _piece(String nom, {String? echeance, List<String> tour = const ['a', 'b'], String? tourDe = 'a', String? remplacant}) => {
      'id': nom,
      'nom': nom,
      'type': 'piece',
      'tour': tour,
      'tourDe': tourDe,
      'remplacantId': remplacant,
      'prochaineEcheance': echeance,
    };

void main() {
  const membres = {'a', 'b', 'c'};
  final aujourdhui = dateAujourdhui();
  final hier = ajouterJours(aujourdhui, -1);
  final demain = ajouterJours(aujourdhui, 1);

  test('seule la personne responsable reçoit la mention', () {
    final taches = [
      _piece('Faire la cuisine', echeance: aujourdhui),
      {'id': 'x', 'nom': 'Vaisselle', 'prochaineEcheance': hier},
    ];
    final moi = compterRappel(taches, membres, 'a');
    expect(texteRappel(moi), '2 à faire, dont 1 en retard\nVotre tour : Faire la cuisine');
    for (final autre in ['b', 'c']) {
      expect(texteRappel(compterRappel(taches, membres, autre)), '2 à faire, dont 1 en retard');
    }
  });

  test('en retard ou jamais faite : annoncée, réunies ; à venir : non', () {
    final taches = [
      _piece('Faire la cuisine', echeance: hier),
      _piece('Faire le salon'),
      _piece('Faire l\'entrée', echeance: demain),
    ];
    expect(compterRappel(taches, membres, 'a').tours, ['Faire la cuisine', 'Faire le salon']);
    expect(texteRappel(compterRappel(taches, membres, 'a')), endsWith('Votre tour : Faire la cuisine, Faire le salon'));
  });

  test('remplaçant et membres partis', () {
    final remplacee = [_piece('Faire la cuisine', echeance: aujourdhui, remplacant: 'c')];
    expect(compterRappel(remplacee, membres, 'c').tours, ['Faire la cuisine']);
    expect(compterRappel(remplacee, membres, 'a').tours, isEmpty);
    // Remplaçant parti : ignoré.
    expect(compterRappel(remplacee, {'a', 'b'}, 'a').tours, ['Faire la cuisine']);
    // Personne prévue partie : la suivante.
    final sansA = [_piece('Faire la cuisine', echeance: aujourdhui)];
    expect(compterRappel(sansA, {'b', 'c'}, 'b').tours, ['Faire la cuisine']);
  });

  test('sans responsable : aucune mention', () {
    final taches = [_piece('Faire la cuisine', echeance: aujourdhui, tour: const [], tourDe: null)];
    expect(texteRappel(compterRappel(taches, membres, 'a')), '1 à faire');
  });
}
