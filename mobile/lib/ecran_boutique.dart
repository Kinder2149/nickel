import 'dart:async';

import 'package:flutter/material.dart';

import 'catalogue.dart';
import 'catalogue_distant.dart';
import 'collections.dart';
import 'donnees.dart';
import 'jeu.dart';
import 'palette.dart';
import 'quetes.dart';
import 'rayons_marche.dart';
import 'widgets_marche.dart';
import 'widgets_objet.dart';


/// Le marché : la vitrine de la saison en cours, le bandeau des Bulles et
/// quatre rayons (Saison, Avatars, Couvertures, Bientôt) — voir
/// widgets_marche.dart et rayons_marche.dart.
/// Les objets déjà possédés restent à vous pour toujours, saison finie ou non.
class EcranBoutique extends StatefulWidget {
  const EcranBoutique({super.key, required this.maisonId, required this.profil});

  final String maisonId;
  final Profil profil;

  @override
  State<EcranBoutique> createState() => _EcranBoutiqueState();
}

class _EcranBoutiqueState extends State<EcranBoutique> {
  List<Map<String, dynamic>> _membres = [];
  List<Map<String, dynamic>> _taches = [];
  List<Map<String, dynamic>> _realisations = [];
  final _abonnements = <StreamSubscription>[];
  bool _occupe = false;
  bool _rattrapageFait = false;

  @override
  void initState() {
    super.initState();
    _abonnements.add(ecouterMembres(widget.maisonId).listen((m) {
      if (mounted) setState(() => _membres = m);
    }));
    _abonnements.add(ecouterTaches(widget.maisonId).listen((t) {
      if (mounted) setState(() => _taches = t);
    }));
    _abonnements.add(ecouterToutesRealisations(widget.maisonId).listen((r) {
      if (mounted) setState(() => _realisations = r);
    }));
  }

  @override
  void dispose() {
    for (final a in _abonnements) {
      a.cancel();
    }
    super.dispose();
  }

  Map<String, dynamic>? get _moi => _membres.where((m) => m['id'] == widget.profil.id).firstOrNull;

  void _message(String texte, {bool erreur = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte), backgroundColor: erreur ? Palette.rouge : null));
  }

  Future<void> _acheter(Objet o, int solde) async {
    if (_occupe) return;
    final maintenant = DateTime.now();
    if (!estEnVente(o, maintenant)) {
      _message('« ${o.nom} » n\'est plus en vente.', erreur: true);
      return;
    }
    if (solde < o.prix) {
      _message('Il vous manque ${o.prix - solde} Bulles.', erreur: true);
      return;
    }
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        backgroundColor: Palette.papier,
        shape: const RoundedRectangleBorder(),
        title: Text('Acheter « ${o.nom} » ?', style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.encre)),
        content: Text('${o.prix} Bulles. Il vous en restera ${solde - o.prix}.', style: const TextStyle(color: Palette.encreDouce)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexte, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(contexte, true), child: const Text('Acheter', style: TextStyle(color: Palette.encre, fontWeight: FontWeight.bold))),
        ],
      ),
    );
    if (confirme != true || !mounted) return;
    setState(() => _occupe = true);
    try {
      await acheterObjet(widget.maisonId, widget.profil.id, o.id);
      final achatsApres = [...((_moi?['achats'] as List?) ?? const []), o.id];
      final gain = await _crediterPaliers(achatsApres);
      _message(gain > 0
          ? '« ${o.nom} » est à vous pour toujours. Collection : +$gain Bulles !'
          : '« ${o.nom} » est à vous pour toujours. Touchez ÉQUIPER pour le porter.');
    } catch (e) {
      _message('Achat non effectué, aucune Bulle dépensée. ${texteErreur(e)}', erreur: true);
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  /// Paie les paliers de collection atteints et pas encore crédités.
  /// Renvoie le total de Bulles versées.
  Future<int> _crediterPaliers(List<dynamic> achats) async {
    final dus = paliersACrediter(achats, _moi?['collections'] as List?, DateTime.now());
    if (dus.isEmpty) return 0;
    try {
      final credites = await crediterCollections(widget.maisonId, widget.profil.id, {for (final p in dus) p.cle: p.recompense});
      return dus.where((p) => credites.contains(p.cle)).fold<int>(0, (a, p) => a + p.recompense);
    } catch (_) {
      return 0;
    }
  }

  /// Une fois à l'ouverture : rattrape les paliers atteints avant leur mise en service.
  Future<void> _rattraper() async {
    if (_rattrapageFait) return;
    _rattrapageFait = true;
    final gain = await _crediterPaliers(((_moi?['achats'] as List?) ?? const []));
    if (gain > 0) _message('Collections : +$gain Bulles pour les paliers déjà atteints !');
  }

  Future<void> _equiper(Objet o) async {
    try {
      await equiperObjet(widget.maisonId, widget.profil.id, o.type == TypeObjet.avatar ? 'avatar' : 'couverture', o.id);
      _message('« ${o.nom} » équipé.');
    } catch (e) {
      _message('« ${o.nom} » n\'a pas pu être équipé. ${texteErreur(e)}', erreur: true);
    }
  }

  Future<void> _basculerFavori(Objet o) async {
    final estFavori = _moi?['favori'] == o.id;
    try {
      await definirFavori(widget.maisonId, widget.profil.id, estFavori ? null : o.id);
      _message(estFavori ? '« ${o.nom} » n\'est plus votre objectif.' : '« ${o.nom} » est maintenant votre objectif.');
    } catch (e) {
      _message('L\'objectif n\'a pas pu être changé. ${texteErreur(e)}', erreur: true);
    }
  }

  Future<void> _recupererCadeau(Saison s) async {
    try {
      final ok = await reclamerDotationSaison(widget.maisonId, widget.profil.id, s.cleDotation(DateTime.now()), dotationSaison);
      _message(ok ? '+$dotationSaison Bulles : cadeau de la saison « ${s.nom} » !' : 'Cadeau déjà récupéré.');
    } catch (e) {
      _message('Le cadeau n\'a pas pu être récupéré, réessayez plus tard. ${texteErreur(e)}', erreur: true);
    }
  }

  // ------------------------------------------------------------- affichage

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([objetsDistants, saisonsDistantes, idsRetires]),
      builder: (context, enfant) => _page(),
    );
  }

  Widget _page() {
    final maintenant = DateTime.now();
    final moi = _moi;
    final stats = calculerStats(widget.profil.id, _realisations, _taches);
    final contexte = contexteMaison(_membres, _realisations, _taches);
    final debloques = succesDebloques(stats, contexte);
    final achats = moi?['achats'] as List?;
    final solde = soldeBulles(bullesGagnees(stats, debloques), achats, bonus: (moi?['bullesBonus'] as int?) ?? 0);
    final collectionsMembre = moi?['collections'] as List?;
    final possedes = {
      for (final o in [
        ...objetsPossedes(TypeObjet.avatar, achats, debloques, collections: collectionsMembre),
        ...objetsPossedes(TypeObjet.couverture, achats, debloques, collections: collectionsMembre),
      ])
        o.id,
    };
    if (moi != null && !_rattrapageFait && saisonsDistantes.value.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _rattraper());
    }
    final equipes = {(moi?['avatar'] as String?) ?? 'initiale', (moi?['couverture'] as String?) ?? 'encre'};

    final repartition = repartirMarche(
      objets: tousLesObjets,
      saisons: saisonsDistantes.value,
      retires: idsRetires.value,
      possedes: possedes,
      maintenant: maintenant,
    );
    final saison = repartition.saisonsEnCours.isEmpty ? null : repartition.saisonsEnCours.first;
    final achatsIds = (achats ?? const []).whereType<String>().toSet();
    final lundi = lundiDe(dateAujourdhui());
    final joursSemaine = ((moi?['joursConnexion'] as List?) ?? const []).whereType<String>().where((j) => j.compareTo(lundi) >= 0).toSet().length;
    final favoriId = moi?['favori'] as String?;
    final favori = favoriId == null ? null : tousLesObjets.where((o) => o.id == favoriId).firstOrNull;
    final favoriPossede = favori != null && achatsIds.contains(favori.id);

    Widget carte(Objet o) {
      final etat = etatObjet(o,
          possedes: possedes,
          equipeId: equipes.contains(o.id) ? o.id : null,
          solde: solde,
          maintenant: maintenant);
      final bouton = _bouton(o, etat, solde, maintenant);
      return CarteObjet(
        objet: o,
        couleur: widget.profil.couleur,
        bouton: bouton,
        estompe: etat == EtatObjet.equipe,
        onTap: () => _ouvrirFiche(o, etat, solde, maintenant),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.papier,
        foregroundColor: Palette.encre,
        elevation: 0,
        title: const Text('Marché', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: CorpsMarche(
        repartition: repartition,
        collections: [for (final s in repartition.saisonsEnCours) etatCollection(s, achatsIds)],
        credites: (collectionsMembre ?? const []).whereType<String>().toSet(),
        couleur: widget.profil.couleur,
        solde: solde,
        joursSemaine: joursSemaine,
        maintenant: maintenant,
        carte: carte,
        cadeauPris: saison == null || moi == null ? null : ((moi['dotations'] as List?) ?? const []).contains(saison.cleDotation(maintenant)),
        onRecuperer: () {
          if (saison != null) _recupererCadeau(saison);
        },
        objectif: favoriPossede ? null : favori,
        objetsParSaison: {for (final s in repartition.prochaines) s.id: tousLesObjets.where((o) => o.saison == s.id).toList()},
      ),
    );
  }

  Widget _bouton(Objet o, EtatObjet etat, int solde, DateTime maintenant, {bool ferme = false, BuildContext? contexte}) {
    void apres(VoidCallback action) {
      if (ferme && contexte != null) Navigator.pop(contexte);
      action();
    }

    return BoutonObjet(
      objet: o,
      etat: etat,
      solde: solde,
      maintenant: maintenant,
      nomSucces: o.succesRequis == null ? null : succes.where((s) => s.id == o.succesRequis).map((s) => s.nom).firstOrNull,
      onAcheter: () => apres(() => _acheter(o, solde)),
      onEquiper: () => apres(() => _equiper(o)),
    );
  }

  void _ouvrirFiche(Objet o, EtatObjet etat, int solde, DateTime maintenant) {
    final s = saisonPour(o.saison);
    final String comment;
    if (o.collectionRequise != null) {
      final nomSaison = saisonPour(o.collectionRequise)?.nom ?? 'la saison';
      comment = 'Cet objet ne s\'achète pas : il est offert à qui complète la collection « $nomSaison » (tous ses objets achetables).';
    } else if (o.succesRequis != null) {
      final nom = succes.where((x) => x.id == o.succesRequis).map((x) => x.nom).firstOrNull ?? o.succesRequis;
      comment = 'Cet objet ne s\'achète pas : il se gagne en débloquant le succès « $nom ».';
    } else if (s != null) {
      comment = 'Collection « ${s.nom} ». En vente de ${plageMois(s.mois)}, chaque année. ${o.prix} Bulles.';
    } else if (o.prix > 0) {
      comment = 'Marché permanent : toujours en vente. ${o.prix} Bulles.';
    } else {
      comment = 'Objet gratuit.';
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Palette.papier,
      builder: (contexte) => FicheObjet(
        objet: o,
        couleur: widget.profil.couleur,
        commentObtenir: comment,
        bouton: _bouton(o, etat, solde, maintenant, ferme: true, contexte: contexte),
        actionSecondaire: (etat == EtatObjet.possede || etat == EtatObjet.equipe)
            ? null
            : TextButton.icon(
                onPressed: () {
                  Navigator.pop(contexte);
                  _basculerFavori(o);
                },
                icon: Icon(_moi?['favori'] == o.id ? Icons.star : Icons.star_border, color: Palette.encre),
                label: Text(_moi?['favori'] == o.id ? 'Retirer de mes objectifs' : 'En faire mon objectif',
                    style: const TextStyle(color: Palette.encre, fontWeight: FontWeight.w700)),
              ),
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
