import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalogue.dart';
import 'catalogue_distant.dart';
import 'donnees.dart';
import 'ecran_boutique.dart';
import 'ecran_guide.dart';
import 'collections.dart';
import 'jeu.dart';
import 'widgets_collections.dart';
import 'widgets_fiche.dart';
import 'widgets_objet.dart';
import 'palette.dart';
import 'stockage_local.dart';

/// Pastille d'un membre : son avatar si il en a choisi un, sinon son
/// initiale sur sa couleur.
class PastilleMembre extends StatelessWidget {
  const PastilleMembre({super.key, required this.membre, this.taille = 36});

  final Map<String, dynamic>? membre;
  final double taille;

  @override
  Widget build(BuildContext context) {
    // Se redessine quand le catalogue distant arrive (un avatar à image).
    return ValueListenableBuilder<List<Objet>>(
      valueListenable: objetsDistants,
      builder: (context, objets, enfant) {
        final avatar = avatarPourId(membre?['avatar'] as String?);
        final couleur = membre != null ? hexVersCouleur(membre!['couleur'] as String) : Palette.encreFaible;
        final prenom = (membre?['prenom'] as String?) ?? '?';
        final initiale = Text(prenom.substring(0, 1).toUpperCase(),
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: taille * 0.4));
        return Semantics(
          image: true,
          label: 'Avatar de $prenom : ${avatar.nom}',
          child: ExcludeSemantics(child: Container(
          width: taille,
          height: taille,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: couleur, shape: BoxShape.circle),
          child: avatar.image != null
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: avatar.image!,
                    width: taille,
                    height: taille,
                    fit: BoxFit.cover,
                    errorWidget: (contexte, url, erreur) => initiale,
                    placeholder: (contexte, url) => initiale,
                  ),
                )
              : avatar.icone != null
                  ? Icon(avatar.icone, color: Colors.white, size: taille * 0.55)
                  : initiale,
        )),
        );
      },
    );
  }
}

/// Barre d'XP vers le niveau suivant.
class BarreXp extends StatelessWidget {
  const BarreXp({super.key, required this.xp, this.echelle = 50, this.couleur = Palette.vert});

  final int xp;
  final int echelle;
  final Color couleur;

  @override
  Widget build(BuildContext context) {
    final p = progressionNiveau(xp, echelle: echelle);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          semanticsLabel: 'Progression vers le niveau suivant',
          semanticsValue: '${p.dansNiveau} sur ${p.pourSuivant} points d\'expérience',
          value: p.pourSuivant == 0 ? 0 : p.dansNiveau / p.pourSuivant,
          minHeight: 10,
          color: couleur,
          backgroundColor: Palette.trait,
        ),
        const SizedBox(height: 4),
        Text('${p.dansNiveau} / ${p.pourSuivant} XP vers le niveau suivant',
            style: const TextStyle(fontSize: 12, color: Palette.encreDouce)),
      ],
    );
  }
}

/// Fiche personnage d'un membre, visible par toute la maison. Le sien est
/// modifiable (nom, avatar, couverture, trois badges).
class EcranFiche extends StatefulWidget {
  const EcranFiche({super.key, required this.maisonId, required this.profil, required this.membreId, this.enOnglet = false});

  final String maisonId;
  final Profil profil;
  final String membreId;

  /// Vrai pour l'onglet « Mon profil » du menu du bas.
  final bool enOnglet;

  @override
  State<EcranFiche> createState() => _EcranFicheState();
}

class _EcranFicheState extends State<EcranFiche> {
  List<Map<String, dynamic>> _membres = [];
  List<Map<String, dynamic>> _taches = [];
  List<Map<String, dynamic>> _realisations = [];
  final _abonnements = <StreamSubscription>[];

  // L'onglet « Mon profil » s'ouvre avant l'arrivée du catalogue de la
  // boutique : on se redessine quand il arrive.
  final _catalogue = Listenable.merge([objetsDistants, saisonsDistantes, idsRetires]);

  void _redessiner() => setState(() {});

  @override
  void initState() {
    super.initState();
    _catalogue.addListener(_redessiner);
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
    _catalogue.removeListener(_redessiner);
    for (final a in _abonnements) {
      a.cancel();
    }
    super.dispose();
  }

  bool get _estMoi => widget.membreId == widget.profil.id;

  @override
  Widget build(BuildContext context) {
    final membre = _membres.where((m) => m['id'] == widget.membreId).firstOrNull;
    if (membre == null) {
      return Scaffold(
        appBar: AppBar(automaticallyImplyLeading: !widget.enOnglet, backgroundColor: Palette.papier, foregroundColor: Palette.encre, elevation: 0),
        body: const Center(child: CircularProgressIndicator(color: Palette.encre)),
      );
    }

    final stats = calculerStats(widget.membreId, _realisations, _taches);
    final contexte = contexteMaison(_membres, _realisations, _taches);
    final debloques = succesDebloques(stats, contexte);
    final badges = badgesAffiches(membre['badges'] as List?, debloques);
    final solde = soldeBulles(bullesGagnees(stats, debloques), membre['achats'] as List?, bonus: (membre['bullesBonus'] as int?) ?? 0);
    final objectifId = membre['favori'] as String?;
    final objectif = objectifId == null ? null : tousLesObjets.where((o) => o.id == objectifId).firstOrNull;

    return Scaffold(
      appBar: barreFiche(
        context,
        titre: _estMoi ? 'Mon profil' : membre['prenom'] as String,
        enOnglet: widget.enOnglet,
        onAide: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EcranGuide())),
      ),
      body: CorpsFiche(
        membre: membre,
        stats: stats,
        estMoi: _estMoi,
        solde: solde,
        objectif: objectif,
        badges: [for (var i = 0; i < 3; i++) i < badges.length ? succes.firstWhere((s) => s.id == badges[i]) : null],
        sections: [..._sectionCollections(membre), ..._sectionSucces(stats, contexte, debloques)],
        onMarche: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => EcranBoutique(maisonId: widget.maisonId, profil: widget.profil)),
        ),
        onModifier: () => _modifier(membre, stats, debloques),
      ),
    );
  }

  /// Les collections de saison du joueur (une carte par saison déjà sortie).
  List<Widget> _sectionCollections(Map<String, dynamic> membre) {
    final collections = toutesLesCollections(membre['achats'] as List?, DateTime.now());
    if (collections.isEmpty) return const [];
    final credites = ((membre['collections'] as List?) ?? const []).whereType<String>().toSet();
    return [
      const Padding(
        padding: EdgeInsets.only(top: 16, bottom: 8),
        child: Text('COLLECTIONS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Palette.encreFaible)),
      ),
      for (final c in collections) LigneCollection(etat: c, credites: credites, couleur: hexVersCouleur(membre['couleur'] as String)),
    ];
  }

  /// « Prochains objectifs » (les plus proches), puis les succès débloqués,
  /// puis le reste à découvrir.
  List<Widget> _sectionSucces(StatsMembre stats, ContexteMaison contexte, Set<String> debloques) {
    double avancement(Succes s) => (s.valeur(stats, contexte) / s.objectif).clamp(0, 1).toDouble();
    final aDebloquer = succes.where((s) => !debloques.contains(s.id)).toList()
      ..sort((a, b) => avancement(b).compareTo(avancement(a)));
    final prochains = aDebloquer.take(3).toList();
    final reste = aDebloquer.skip(3).toList();
    final obtenus = succes.where((s) => debloques.contains(s.id)).toList();

    Widget titre(String t) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Palette.encreFaible)),
        );

    return [
      titre('SUCCÈS · ${debloques.length} / ${succes.length}'),
      if (prochains.isNotEmpty) ...[
        titre('PROCHAINS OBJECTIFS'),
        for (final s in prochains) _ligneSucces(s, stats, contexte, false),
      ],
      if (obtenus.isNotEmpty) ...[
        titre('DÉBLOQUÉS'),
        for (final s in obtenus) _ligneSucces(s, stats, contexte, true),
      ],
      if (reste.isNotEmpty) ...[
        titre('À DÉCOUVRIR'),
        for (final s in reste) _ligneSucces(s, stats, contexte, false),
      ],
    ];
  }

  Widget _ligneSucces(Succes s, StatsMembre stats, ContexteMaison contexte, bool debloque) =>
      LigneSucces(succes: s, valeur: s.valeur(stats, contexte).clamp(0, s.objectif), debloque: debloque);

  Future<void> _modifier(Map<String, dynamic> membre, StatsMembre stats, Set<String> debloques) async {
    final enregistre = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.papier,
      builder: (_) => EditeurProfil(
        maisonId: widget.maisonId,
        profil: widget.profil,
        membre: membre,
        debloques: debloques,
      ),
    );
    if (enregistre == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil enregistré. Le nouveau nom s\'affichera partout au prochain démarrage.')),
      );
    }
  }
}

/// Contenu de la fiche (sans lecture de données). Sur la sienne, les blocs
/// « Marché » et « Personnaliser » viennent en premier.
class CorpsFiche extends StatelessWidget {
  const CorpsFiche({
    super.key,
    required this.membre,
    required this.stats,
    required this.estMoi,
    required this.solde,
    required this.badges,
    required this.onMarche,
    required this.onModifier,
    this.objectif,
    this.sections = const [],
  });

  final Map<String, dynamic> membre;
  final StatsMembre stats;
  final bool estMoi;
  final int solde;
  final Objet? objectif;

  /// Toujours 3 entrées ; null = emplacement vide.
  final List<Succes?> badges;

  /// Collections et succès, sous les statistiques.
  final List<Widget> sections;
  final VoidCallback onMarche;
  final VoidCallback onModifier;

  @override
  Widget build(BuildContext context) {
    final objectif = this.objectif;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        if (estMoi)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 4, 22, 14),
            child: BlocsProfil(solde: solde, onMarche: onMarche, onPersonnaliser: onModifier),
          ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 130,
              decoration: decorationCouverture(couverturePourId(membre['couverture'] as String?)),
            ),
            Positioned(
              left: 22,
              bottom: -36,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(color: Palette.papier, shape: BoxShape.circle),
                child: PastilleMembre(membre: membre, taille: 80),
              ),
            ),
          ],
        ),
        const SizedBox(height: 46),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(membre['prenom'] as String,
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Palette.encre)),
              Text('Niveau ${stats.niveau} · ${titreNiveau(stats.niveau)} · ${stats.xp} XP',
                  style: const TextStyle(color: Palette.encreDouce, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              BarreXp(xp: stats.xp),
              if (estMoi && objectif != null && !((membre['achats'] as List?) ?? const []).contains(objectif.id)) ...[
                const SizedBox(height: 12),
                BarreObjectif(objet: objectif, solde: solde, couleur: hexVersCouleur(membre['couleur'] as String), maintenant: DateTime.now()),
              ],
              const SizedBox(height: 20),
              RangeeBadges(badges: badges),
              const SizedBox(height: 20),
              StatsFiche(taches: stats.taches, semaine: stats.semaine, serie: stats.serie, meilleureSerie: stats.meilleureSerie),
              const SizedBox(height: 24),
              ...sections,
              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fenêtre « Mon profil » (nom, avatar, couverture, badges).
class EditeurProfil extends StatefulWidget {
  const EditeurProfil({
    super.key,
    required this.maisonId,
    required this.profil,
    required this.membre,
    required this.debloques,
  });

  final String maisonId;
  final Profil profil;
  final Map<String, dynamic> membre;
  final Set<String> debloques;

  @override
  State<EditeurProfil> createState() => EditeurProfilState();
}

class EditeurProfilState extends State<EditeurProfil> {
  late final _nom = TextEditingController(text: widget.membre['prenom'] as String);
  late String _avatar = avatarPourId(widget.membre['avatar'] as String?).id;
  late String _couverture = couverturePourId(widget.membre['couverture'] as String?).id;
  late List<String> _badges = badgesAffiches(widget.membre['badges'] as List?, widget.debloques);
  bool _enCours = false;
  String? _erreur;

  @override
  void dispose() {
    _nom.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final nom = _nom.text.trim();
    if (nom.isEmpty) {
      setState(() => _erreur = 'Écrivez un nom : c\'est lui que les autres membres verront.');
      return;
    }
    setState(() {
      _enCours = true;
      _erreur = null;
    });
    try {
      try {
        await ecrire(modifierProfil(widget.maisonId, widget.profil.id,
            prenom: nom, avatar: _avatar, couverture: _couverture, badges: _badges));
      } on TimeoutException {
        // Hors connexion : gardé sur le téléphone, envoyé au retour du réseau.
      }
      final prefs = await SharedPreferences.getInstance();
      await enregistrerProfilLocal(prefs, Profil(id: widget.profil.id, prenom: nom, couleur: widget.profil.couleur));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _enCours = false;
        _erreur = 'Profil non enregistré. ${texteErreur(e)}';
      });
    }
  }

  void _basculerBadge(String id) {
    setState(() {
      if (_badges.contains(id)) {
        _badges = [..._badges]..remove(id);
      } else if (_badges.length < 3) {
        _badges = [..._badges, id];
      }
    });
  }

  Widget _titre(String texte) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(texte, style: const TextStyle(fontWeight: FontWeight.w600, color: Palette.encreDouce)),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 20, 22, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Mon profil', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Palette.encre)),
            if (_erreur != null) ...[
              const SizedBox(height: 10),
              Text(_erreur!, style: const TextStyle(color: Palette.rouge)),
            ],
            _titre('Nom'),
            TextField(controller: _nom, maxLength: 20, decoration: decorationChamp('Votre prénom')),
            _titre('Avatar'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in objetsPossedes(TypeObjet.avatar, widget.membre['achats'] as List?, widget.debloques, collections: widget.membre['collections'] as List?))
                  _case(
                    choisi: a.id == _avatar,
                    onTap: () => setState(() => _avatar = a.id),
                    enfant: PastilleMembre(membre: {...widget.membre, 'avatar': a.id}, taille: 34),
                  ),
              ],
            ),
            _titre('Couverture'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in objetsPossedes(TypeObjet.couverture, widget.membre['achats'] as List?, widget.debloques, collections: widget.membre['collections'] as List?))
                  _case(
                    choisi: c.id == _couverture,
                    largeur: 72,
                    remplie: true,
                    onTap: () => setState(() => _couverture = c.id),
                    enfant: Container(decoration: decorationCouverture(c)),
                  ),
              ],
            ),
            _titre('Trois badges (${_badges.length} / 3) — à choisir parmi vos succès'),
            if (widget.debloques.isEmpty)
              const Text('Aucun succès débloqué pour l\'instant : cochez une tâche !',
                  style: TextStyle(color: Palette.encreFaible, fontSize: 12))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in succes.where((s) => widget.debloques.contains(s.id)))
                    _case(
                      choisi: _badges.contains(s.id),
                      onTap: () => _basculerBadge(s.id),
                      enfant: Icon(s.icone, size: 24, color: s.rarete.couleur),
                    ),
                ],
              ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _enCours ? null : _enregistrer,
              style: boutonPrincipal(),
              child: const Text('ENREGISTRER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _case({
    required bool choisi,
    required VoidCallback onTap,
    required Widget enfant,
    double largeur = 46,
    // Vrai pour un contenu sans taille propre (couverture) : il remplit la case.
    bool remplie = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: largeur,
        height: remplie ? 46 : null,
        // Taille minimale 46 : la case grandit si son contenu grandit.
        constraints: const BoxConstraints(minHeight: 46),
        alignment: remplie ? null : Alignment.center,
        decoration: BoxDecoration(
          color: Palette.papierClair,
          border: Border.all(color: choisi ? Palette.encre : Palette.trait, width: choisi ? 2.5 : 1.5),
        ),
        child: enfant,
      ),
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
