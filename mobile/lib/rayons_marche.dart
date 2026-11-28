// NICKEL — la répartition des objets dans les rayons du marché (§ 34).
//
// Fonctions pures : tout ce qui est lu est passé en paramètre, rien ne vient
// de Firebase ni de l'écran.

import 'catalogue.dart';

/// Les quatre rayons, toujours affichés dans cet ordre.
enum Rayon { saison, avatars, couvertures, bientot }

extension NomRayon on Rayon {
  String get nom => switch (this) {
        Rayon.saison => 'Saison',
        Rayon.avatars => 'Avatars',
        Rayon.couvertures => 'Couvertures',
        Rayon.bientot => 'Bientôt',
      };
}

class RepartitionMarche {
  const RepartitionMarche({
    required this.saisonsEnCours,
    required this.objetsSaison,
    required this.avatars,
    required this.couvertures,
    required this.prochaines,
    required this.couvertureVitrine,
  });

  /// Saisons à durée limitée en vente aujourd'hui (la première fait la vitrine).
  final List<Saison> saisonsEnCours;

  /// Objets de chaque saison en cours (clé : identifiant de la saison).
  final Map<String, List<Objet>> objetsSaison;

  final List<Objet> avatars;
  final List<Objet> couvertures;

  /// Saisons hors vente, la plus proche d'abord.
  final List<Saison> prochaines;

  /// La couverture à image la plus rare de la saison en vitrine, s'il y en a une.
  final Objet? couvertureVitrine;
}

/// Répartit le catalogue dans les rayons.
///  - Saison : les objets (payants ou à gagner) des saisons en cours ;
///  - Avatars et Couvertures : tout ce qui est en vente aujourd'hui, saison
///    comprise, plus les objets à gagner par un succès ;
///  - Bientôt : les saisons hors vente.
/// Les objets gratuits et retirés de la vente n'apparaissent nulle part.
RepartitionMarche repartirMarche({
  required List<Objet> objets,
  required List<Saison> saisons,
  required Set<String> retires,
  required Set<String> possedes,
  required DateTime maintenant,
}) {
  final parId = {for (final s in saisons) s.id: s};
  final visibles = objets.where((o) => !o.estGratuit && !retires.contains(o.id)).toList();

  // à acheter d'abord, puis à gagner, puis déjà possédés
  int groupe(Objet o) => possedes.contains(o.id) ? 2 : (o.estAchetable ? 0 : 1);
  List<Objet> trier(Iterable<Objet> os) => os.toList()
    ..sort((a, b) {
      if (groupe(a) != groupe(b)) return groupe(a) - groupe(b);
      if (a.rarete.index != b.rarete.index) return a.rarete.index - b.rarete.index;
      return a.prix - b.prix;
    });

  final enCours = saisons.where((s) => !s.permanente && s.enCours(maintenant)).toList();
  final prochaines = saisons.where((s) => !s.permanente && !s.enCours(maintenant)).toList()
    ..sort((a, b) => a.prochainRetour(maintenant).compareTo(b.prochainRetour(maintenant)));

  final enRayon = visibles.where((o) {
    final s = parId[o.saison]; // sans saison connue : objet permanent
    final ouverte = s == null || s.enCours(maintenant);
    return ouverte && (o.estAchetable || o.succesRequis != null);
  }).toList();

  Objet? vitrine;
  if (enCours.isNotEmpty) {
    for (final o in visibles) {
      if (o.saison != enCours.first.id || o.type != TypeObjet.couverture || o.image == null) continue;
      if (vitrine == null || o.rarete.index > vitrine.rarete.index) vitrine = o;
    }
  }

  return RepartitionMarche(
    saisonsEnCours: enCours,
    objetsSaison: {for (final s in enCours) s.id: trier(visibles.where((o) => o.saison == s.id))},
    avatars: trier(enRayon.where((o) => o.type == TypeObjet.avatar)),
    couvertures: trier(enRayon.where((o) => o.type == TypeObjet.couverture)),
    prochaines: prochaines,
    couvertureVitrine: vitrine,
  );
}
