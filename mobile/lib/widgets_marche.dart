// NICKEL — les blocs du marché (§ 34) : vitrine de la saison, bandeau des
// Bulles et rayons. Aucun accès à Firebase : l'écran passe les données.

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'catalogue.dart';
import 'collections.dart';
import 'jeu.dart';
import 'palette.dart';
import 'rayons_marche.dart';
import 'widgets_collections.dart';
import 'widgets_objet.dart';

const _creme = Color(0xFFD8CFB8);

/// Le contenu de la page du marché. Le rayon « Saison » est ouvert à l'arrivée.
class CorpsMarche extends StatefulWidget {
  const CorpsMarche({
    super.key,
    required this.repartition,
    required this.collections,
    required this.credites,
    required this.couleur,
    required this.solde,
    required this.joursSemaine,
    required this.maintenant,
    required this.carte,
    required this.onRecuperer,
    this.cadeauPris,
    this.objectif,
    this.objetsParSaison = const {},
  });

  final RepartitionMarche repartition;

  /// Avancement de la collection de chaque saison en cours (même ordre).
  final List<EtatCollection> collections;

  /// Paliers de collection déjà payés.
  final Set<String> credites;

  /// Couleur du joueur.
  final Color couleur;
  final int solde;
  final int joursSemaine;
  final DateTime maintenant;

  /// La carte d'un objet (bouton et fiche gérés par l'écran).
  final Widget Function(Objet) carte;
  final VoidCallback onRecuperer;

  /// Cadeau de la saison en vitrine ; null tant que la fiche n'est pas lue.
  final bool? cadeauPris;

  /// L'objet visé, s'il n'est pas encore possédé.
  final Objet? objectif;

  /// Tous les objets des saisons à venir (aperçu et compte).
  final Map<String, List<Objet>> objetsParSaison;

  @override
  State<CorpsMarche> createState() => _CorpsMarcheState();
}

class _CorpsMarcheState extends State<CorpsMarche> {
  Rayon _rayon = Rayon.saison;

  @override
  Widget build(BuildContext context) {
    final r = widget.repartition;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        VitrineSaison(
          saison: r.saisonsEnCours.isEmpty ? null : r.saisonsEnCours.first,
          couverture: r.couvertureVitrine,
          collection: widget.collections.isEmpty ? null : widget.collections.first,
          maintenant: widget.maintenant,
          cadeauPris: widget.cadeauPris,
          onRecuperer: widget.onRecuperer,
        ),
        const SizedBox(height: 10),
        BandeauBulles(
          solde: widget.solde,
          joursSemaine: widget.joursSemaine,
          objectif: widget.objectif,
          couleur: widget.couleur,
          maintenant: widget.maintenant,
        ),
        const SizedBox(height: 12),
        BarreRayons(rayon: _rayon, onChanged: (x) => setState(() => _rayon = x)),
        const SizedBox(height: 12),
        ..._contenu(),
      ],
    );
  }

  List<Widget> _contenu() {
    final r = widget.repartition;
    switch (_rayon) {
      case Rayon.saison:
        if (r.saisonsEnCours.isEmpty) return [_vide('Aucune saison en vente en ce moment.')];
        return [
          for (var i = 0; i < r.saisonsEnCours.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 20),
              Text(r.saisonsEnCours[i].nom, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Palette.encre)),
              const SizedBox(height: 8),
            ],
            if (i < widget.collections.length)
              CollectionRepliee(
                key: ValueKey(r.saisonsEnCours[i].id),
                etat: widget.collections[i],
                credites: widget.credites,
                couleur: widget.couleur,
              ),
            _grille(r.objetsSaison[r.saisonsEnCours[i].id] ?? const [], 'Rien en vente dans cette saison.'),
          ],
        ];
      case Rayon.avatars:
        return [_grille(r.avatars, 'Aucun avatar en vente pour l\'instant.')];
      case Rayon.couvertures:
        return [_grille(r.couvertures, 'Aucune couverture en vente pour l\'instant.')];
      case Rayon.bientot:
        if (r.prochaines.isEmpty) return [_vide('Aucune saison annoncée pour l\'instant.')];
        return [
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text('Chaque saison revient chaque année, à la même période.', style: TextStyle(fontSize: 12, color: Palette.encreDouce)),
          ),
          for (final s in r.prochaines)
            CarteProchaineSaison(saison: s, objets: widget.objetsParSaison[s.id] ?? const [], couleur: widget.couleur, maintenant: widget.maintenant),
        ];
    }
  }

  Widget _vide(String texte) =>
      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(texte, style: const TextStyle(color: Palette.encreFaible)));

  Widget _grille(List<Objet> objets, String vide) =>
      objets.isEmpty ? _vide(vide) : GrilleObjets(enfants: [for (final o in objets) widget.carte(o)]);
}

/// La saison en cours en grand : image, thème, jours restants, collection et
/// cadeau. Sans saison en cours, elle le dit.
class VitrineSaison extends StatelessWidget {
  const VitrineSaison({
    super.key,
    required this.saison,
    required this.maintenant,
    required this.onRecuperer,
    this.couverture,
    this.collection,
    this.cadeauPris,
  });

  final Saison? saison;
  final Objet? couverture;
  final EtatCollection? collection;
  final DateTime maintenant;
  final bool? cadeauPris;
  final VoidCallback onRecuperer;

  @override
  Widget build(BuildContext context) {
    final s = saison;
    if (s == null) {
      return _cadre(const [
        Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aucune saison en cours', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Palette.encre)),
              SizedBox(height: 4),
              Text('Les prochaines sont annoncées dans le rayon « Bientôt ».', style: TextStyle(color: Palette.encreDouce)),
            ],
          ),
        ),
      ]);
    }
    final jours = s.joursRestants(maintenant) + 1; // aujourd'hui compris
    final c = collection;
    return _cadre([
      _image(),
      Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('SAISON EN COURS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Palette.encreFaible)),
            Text(s.nom, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Palette.encre)),
            if (s.theme.isNotEmpty) Text(s.theme, style: const TextStyle(fontSize: 12, color: Palette.encreDouce)),
            const SizedBox(height: 6),
            Text('$jours jour${jours > 1 ? 's' : ''} restant${jours > 1 ? 's' : ''} · jusqu\'au ${dateLongue(s.fin(maintenant))}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: Palette.encre)),
            if (c != null && c.total > 0) ...[
              const SizedBox(height: 8),
              Text('Collection : ${c.possedes} / ${c.total} objets', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Palette.encre)),
              const SizedBox(height: 4),
              ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: c.possedes / c.total,
                  minHeight: 8,
                  color: c.possedes >= c.total ? Palette.vert : Palette.encre,
                  backgroundColor: Palette.trait,
                ),
              ),
            ],
            if (cadeauPris == false) CadeauSaison(nomSaison: s.nom, dotation: dotationSaison, onRecuperer: onRecuperer),
            if (cadeauPris == true) ...[
              const SizedBox(height: 8),
              const Text('Cadeau de la saison récupéré.', style: TextStyle(fontSize: 12, color: Palette.vert, fontWeight: FontWeight.w700)),
            ],
          ],
        ),
      ),
    ]);
  }

  Widget _cadre(List<Widget> enfants) => Container(
        decoration: BoxDecoration(color: Palette.papierClair, border: Border.all(color: Palette.encre, width: 2)),
        padding: const EdgeInsets.all(2),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: enfants),
      );

  /// La couverture de la saison ; à défaut d'image, un fond uni illustré.
  Widget _image() {
    const repli = ColoredBox(color: Palette.encre, child: Center(child: Icon(Icons.auto_awesome, size: 56, color: _creme)));
    final image = couverture?.image;
    return SizedBox(
      height: 160,
      child: image == null
          ? repli
          : Semantics(
              image: true,
              label: 'Couverture ${couverture!.nom}',
              child: CachedNetworkImage(imageUrl: image, fit: BoxFit.cover, errorWidget: (contexte, url, erreur) => repli),
            ),
    );
  }
}

/// Solde, connexions de la semaine et objectif, en version resserrée.
class BandeauBulles extends StatelessWidget {
  const BandeauBulles({super.key, required this.solde, required this.joursSemaine, required this.couleur, required this.maintenant, this.objectif});

  final int solde;
  final int joursSemaine;
  final Objet? objectif;
  final Color couleur;
  final DateTime maintenant;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Palette.encre,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bubble_chart, size: 20, color: Palette.papier),
              const SizedBox(width: 8),
              Expanded(child: Text('$solde Bulles', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Palette.papier))),
            ],
          ),
          Text(
            joursSemaine >= joursPourBonusSemaine
                ? 'Connexions de la semaine : $joursSemaine jours · bonus de la semaine obtenu'
                : 'Connexions de la semaine : $joursSemaine / $joursPourBonusSemaine jours · +$bonusConnexionSemaine Bulles au ${joursPourBonusSemaine}e jour',
            style: const TextStyle(fontSize: 12, color: _creme),
          ),
          if (objectif != null) ...[
            const SizedBox(height: 8),
            BarreObjectif(objet: objectif!, solde: solde, couleur: couleur, maintenant: maintenant, surMarche: true),
          ],
        ],
      ),
    );
  }
}

/// Les quatre rayons, toujours tous affichés : sur une ligne si les noms
/// tiennent, sinon sur deux colonnes, sinon l'un sous l'autre.
class BarreRayons extends StatelessWidget {
  const BarreRayons({super.key, required this.rayon, required this.onChanged});

  final Rayon rayon;
  final ValueChanged<Rayon> onChanged;

  static const _style = TextStyle(fontSize: 13, fontWeight: FontWeight.w800);
  static const _marge = 6.0; // de chaque côté du nom, bordure comprise
  static const _ecart = 6.0;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(_style);
    final echelle = MediaQuery.textScalerOf(context);
    double largeurDe(Rayon r) {
      final mesure = TextPainter(text: TextSpan(text: r.nom, style: style), textDirection: TextDirection.ltr, textScaler: echelle)..layout();
      return mesure.width.ceilToDouble() + 2 * _marge;
    }

    final largeurs = [for (final r in Rayon.values) largeurDe(r)];
    return LayoutBuilder(builder: (context, c) {
      final total = largeurs.reduce((a, b) => a + b) + _ecart * 3;
      if (total <= c.maxWidth) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final r in Rayon.values) ...[
                if (r.index > 0) const SizedBox(width: _ecart),
                Expanded(flex: largeurs[r.index].round(), child: _bouton(r)),
              ],
            ],
          ),
        );
      }
      final plusLarge = largeurs.reduce((a, b) => a > b ? a : b);
      final moitie = (c.maxWidth - _ecart) / 2;
      final largeur = plusLarge <= moitie ? moitie : c.maxWidth;
      return Wrap(
        spacing: _ecart,
        runSpacing: _ecart,
        children: [for (final r in Rayon.values) SizedBox(width: largeur, child: _bouton(r))],
      );
    });
  }

  Widget _bouton(Rayon r) {
    final choisi = r == rayon;
    return Semantics(
      button: true,
      selected: choisi,
      child: Material(
        color: choisi ? Palette.encre : Palette.papierClair,
        shape: const Border.fromBorderSide(BorderSide(color: Palette.encre, width: 2)),
        child: InkWell(
          onTap: () => onChanged(r),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
            child: Text(r.nom, textAlign: TextAlign.center, style: _style.copyWith(color: choisi ? Palette.papier : Palette.encre)),
          ),
        ),
      ),
    );
  }
}

/// Le détail d'une collection, replié jusqu'à ce qu'on le demande.
class CollectionRepliee extends StatefulWidget {
  const CollectionRepliee({super.key, required this.etat, required this.credites, required this.couleur});

  final EtatCollection etat;
  final Set<String> credites;
  final Color couleur;

  @override
  State<CollectionRepliee> createState() => _CollectionReplieeState();
}

class _CollectionReplieeState extends State<CollectionRepliee> {
  bool _ouverte = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextButton(
          onPressed: () => setState(() => _ouverte = !_ouverte),
          style: TextButton.styleFrom(foregroundColor: Palette.encre, minimumSize: const Size.fromHeight(48), padding: EdgeInsets.zero),
          child: Row(
            children: [
              const Expanded(child: Text('Détail de la collection', style: TextStyle(fontWeight: FontWeight.w800))),
              Icon(_ouverte ? Icons.expand_less : Icons.expand_more, semanticLabel: _ouverte ? 'déplié' : 'replié'),
            ],
          ),
        ),
        if (_ouverte) LigneCollection(etat: widget.etat, credites: widget.credites, couleur: widget.couleur),
        const SizedBox(height: 4),
      ],
    );
  }
}

/// Une saison hors vente : son nom, sa date de retour et, si elle a déjà
/// existé, un aperçu de ses avatars.
class CarteProchaineSaison extends StatelessWidget {
  const CarteProchaineSaison({super.key, required this.saison, required this.objets, required this.couleur, required this.maintenant});

  final Saison saison;
  final List<Objet> objets;
  final Color couleur;
  final DateTime maintenant;

  @override
  Widget build(BuildContext context) {
    final s = saison;
    final dejaSortie = !s.pasEncoreSortie(maintenant);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Palette.papierClair, border: Border.all(color: Palette.trait, width: 1.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.nom, style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.encre))),
              Icon(dejaSortie ? Icons.event_repeat : Icons.hourglass_empty, size: 18, color: Palette.encreDouce),
            ],
          ),
          Text(s.theme, style: const TextStyle(fontSize: 12, color: Palette.encreDouce)),
          const SizedBox(height: 6),
          Text(
            '${dejaSortie ? 'Revient' : 'Sort'} le ${dateLongue(s.prochainRetour(maintenant))} · en vente de ${plageMois(s.mois)} · ${objets.length} objet${objets.length > 1 ? 's' : ''}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Palette.encre),
          ),
          if (dejaSortie && objets.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final o in objets.where((o) => o.type == TypeObjet.avatar).take(8))
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Opacity(opacity: 0.55, child: ApercuObjet(objet: o, couleur: couleur, taille: 44)),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
