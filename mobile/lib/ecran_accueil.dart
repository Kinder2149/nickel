import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'donnees.dart';
import 'ecran_gestion.dart';
import 'ecran_historique.dart';
import 'ecran_piece.dart';
import 'jeu.dart';
import 'ecran_parametres.dart';
import 'navigation.dart';
import 'palette.dart';
import 'stockage_local.dart';
import 'widgets_accueil.dart';

/// Accueil = la seule page des tâches (retour de Kinder du 2026-09-10,
/// § 19) : trois blocs À faire / Fait / À venir sur une ligne (§ 33), "Fait"
/// en un geste depuis leurs listes, fiche détail au toucher. Dessous, les
/// tâches pièce par pièce. L'ancien écran "À faire" séparé faisait doublon et
/// a été supprimé. Une tâche jamais faite compte comme "à faire" ; seule la
/// vue par pièce écrit "Jamais faite".
class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key, required this.profil, required this.maisonId});

  final Profil profil;
  final String maisonId;

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  Map<String, dynamic>? _maison;
  Object? _erreur;

  List<Map<String, dynamic>>? _taches;
  List<Map<String, dynamic>> _pieces = [];
  // Sans elles, toutes les tâches passeraient un instant dans « Autres ».
  bool _piecesRecues = false;
  List<Map<String, dynamic>> _membres = [];
  List<Map<String, dynamic>> _realisations = [];
  final List<StreamSubscription> _abonnements = [];

  // Coches encore annulables (voir `FaitsEnAttente`).
  late final FaitsEnAttente _enAttente = FaitsEnAttente(surChangement: () {
    if (mounted && !_enFermeture) setState(() {});
  });
  bool _enFermeture = false;

  @override
  void initState() {
    super.initState();
    _chargerOuSignaler();
  }

  /// `_charger` sans jamais laisser l'écran tourner sans fin : un échec de
  /// lecture s'affiche avec un bouton « Réessayer ».
  void _chargerOuSignaler() {
    _charger().catchError((Object e) {
      if (mounted) setState(() => _erreur = e);
    });
  }

  Future<void> _charger() async {
    final maison = await chargerMaison(widget.maisonId);
    final mesMaisons = maison == null ? const [] : await chargerMesMaisons([widget.maisonId], widget.profil.id);
    if (!mounted) return;
    if (maison == null || mesMaisons.isEmpty) {
      // Maison supprimée par un autre membre, ou on en a été retiré : on
      // l'oublie et on passe à la maison suivante de l'appareil, s'il y en a.
      final prefs = await SharedPreferences.getInstance();
      await retirerMaisonLocale(prefs, widget.maisonId);
      if (!mounted) return;
      await ouvrirMaisonCourante(context, widget.profil);
      return;
    }
    setState(() => _maison = maison);

    void surErreur(Object e) {
      if (mounted) setState(() => _erreur = e);
    }

    _abonnements.addAll([
      ecouterTaches(widget.maisonId).listen((t) {
        if (mounted) setState(() => _taches = t);
      }, onError: surErreur),
      ecouterPieces(widget.maisonId).listen((p) {
        if (mounted) {
          setState(() {
            _pieces = p;
            _piecesRecues = true;
          });
        }
      }, onError: surErreur),
      ecouterMembres(widget.maisonId).listen((m) {
        if (mounted) setState(() => _membres = m);
      }, onError: surErreur),
      ecouterRealisations(widget.maisonId).listen((r) {
        if (mounted) setState(() => _realisations = r);
      }, onError: surErreur),
    ]);
  }

  @override
  void dispose() {
    // Un "Fait" en attente doit tout de même s'enregistrer si on quitte
    // l'écran avant la fin du délai — sinon un geste réel se perdrait.
    _enFermeture = true;
    _enAttente.toutEnregistrer();
    for (final a in _abonnements) {
      a.cancel();
    }
    super.dispose();
  }

  void _signaler(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Palette.rouge),
    );
  }

  void _cocher(Map<String, dynamic> tache) {
    // « Faire la pièce » : on choisit d'abord ce qui a été fait (§ 35).
    if (tache['type'] == 'piece') {
      _fairePiece(tache);
      return;
    }
    final tacheId = tache['id'] as String;
    final aujourdhui = dateAujourdhui();
    final prochaineEcheance = ajouterJours(aujourdhui, tache['frequenceJours'] as int);

    final posee = _enAttente.cocher(tacheId, realisations: _realisations, enregistrer: () {
      enregistrerRealisation(widget.maisonId, tacheId, widget.profil.id, aujourdhui, prochaineEcheance, xp: xpPourTache(tache)).catchError((Object e) {
        if (mounted && !_enFermeture) _signaler('« ${tache['nom']} » n\'a pas pu être enregistrée comme faite. ${texteErreur(e)}');
      });
    });
    if (!posee) return;

    // La case "Fait" n'est pas forcément ouverte : l'annulation doit rester
    // à portée de pouce, où qu'on soit.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('« ${tache['nom']} » faite'),
        duration: FaitsEnAttente.delai,
        persist: false,
        action: SnackBarAction(label: 'ANNULER', onPressed: () => _enAttente.annuler(tacheId)),
      ));
  }

  void _fairePiece(Map<String, dynamic> piece) {
    final pieceId = piece['id'] as String;
    faireLaPiece(
      context,
      piece: piece,
      nomPiece: _nomPiece(piece),
      monPrenom: _prenomMembre(widget.profil.id) ?? widget.profil.prenom,
      taches: () => _taches ?? const [],
      realisations: () => _realisations,
      prenomMembre: _prenomMembre,
      enAttente: _enAttente,
      enregistrer: (cochees) {
        void echec(String raison) {
          if (mounted && !_enFermeture) _signaler('« ${piece['nom']} » n\'a pas pu être enregistrée comme faite. $raison');
        }

        // Relu à la fin du délai : le tour a pu changer, et une tâche
        // supprimée entre-temps ferait refuser tout le lot.
        final actuelles = {for (final t in _taches ?? const <Map<String, dynamic>>[]) t['id'] as String: t};
        final pieceActuelle = actuelles[pieceId];
        final restantes = [for (final id in cochees) ?actuelles[id]];
        if (pieceActuelle == null || restantes.isEmpty) {
          echec('Elle a été modifiée entre-temps.');
          return;
        }
        enregistrerPiece(
          widget.maisonId,
          ecrituresPiece(
            piece: pieceActuelle,
            cochees: restantes,
            taches: actuelles.values,
            membres: _idsMembres,
            profilId: widget.profil.id,
            dateISO: dateAujourdhui(),
            enregistreLe: DateTime.now().toIso8601String(),
          ),
        ).catchError((Object e) => echec(texteErreur(e)));
      },
    );
  }

  /// « Changer cette semaine » : quelqu'un d'autre fait la pièce, une fois.
  Future<void> _changerRemplacant(Map<String, dynamic> piece) async {
    final pieceId = piece['id'] as String;
    final actuel = responsablePiece(piece, _idsMembres);
    final choisi = await choisirRemplacant(
      context,
      membres: [for (final m in _membres) if (m['id'] != actuel) m],
      monId: widget.profil.id,
    );
    if (choisi == null || !mounted) return;
    // Relue au retour : la tâche ou les membres ont pu changer entre-temps.
    Map<String, dynamic>? champs;
    for (final t in _taches ?? const <Map<String, dynamic>>[]) {
      if (t['id'] == pieceId) champs = champsRemplacement(t, _idsMembres, choisi);
    }
    if (champs == null) {
      _signaler('Rien n\'a été changé : la tâche ou les membres ont été modifiés entre-temps.');
      return;
    }
    try {
      await ecrire(enregistrerRemplacement(widget.maisonId, pieceId, champs));
    } catch (e) {
      if (mounted) signalerErreur(context, e);
    }
  }

  void _ouvrirParametres() {
    final maison = _maison!;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EcranParametres(
          profil: widget.profil,
          maisonId: widget.maisonId,
          maisonNom: maison['nom'] as String,
          codeInvitation: maison['codeInvitation'] as String,
        ),
      ),
    );
  }

  void _ouvrirGestion() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EcranGestion(maisonId: widget.maisonId, monId: widget.profil.id)),
    );
  }

  // ------------------------------------------------------------ calculs

  String _nomPiece(Map<String, dynamic> t) {
    for (final p in _pieces) {
      if (p['id'] == t['pieceId']) return p['nom'] as String;
    }
    return '';
  }

  Set<String> get _idsMembres => {for (final m in _membres) m['id'] as String};

  String? _prenomMembre(String? id) {
    for (final m in _membres) {
      if (m['id'] == id) return m['prenom'] as String;
    }
    return null;
  }

  /// Dernière réalisation connue d'une tâche (les 100 plus récentes de la
  /// maison sont écoutées, triées de la plus récente à la plus ancienne).
  Map<String, dynamic>? _derniereRealisation(String tacheId) {
    for (final r in _realisations) {
      if (r['tacheId'] == tacheId) return r;
    }
    return null;
  }

  String _dateCourte(String iso) {
    final x = iso.split('-');
    final annee = DateTime.now().year.toString() == x[0] ? '' : '/${x[0]}';
    return '${x[2]}/${x[1]}$annee';
  }

  // -------------------------------------------------------------- écran

  @override
  Widget build(BuildContext context) {
    if (_maison == null) {
      if (_erreur != null) return Scaffold(body: SafeArea(child: _contenu()));
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: Palette.encre)));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EnTeteAccueil(prenom: widget.profil.prenom, surGerer: _ouvrirGestion, surParametres: _ouvrirParametres),
            Container(
              margin: const EdgeInsets.fromLTRB(22, 4, 22, 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              color: Palette.encre,
              child: Text(
                _maison!['nom'] as String,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Palette.papier),
              ),
            ),
            Expanded(child: _contenu()),
          ],
        ),
      ),
    );
  }

  Widget _contenu() {
    if (_erreur != null) {
      return Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Impossible d\'afficher les tâches', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Palette.encre)),
            const SizedBox(height: 8),
            Text(texteErreur(_erreur!), style: const TextStyle(color: Palette.rouge)),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                for (final a in _abonnements) {
                  a.cancel();
                }
                _abonnements.clear();
                setState(() => _erreur = null);
                _chargerOuSignaler();
              },
              style: boutonSecondaire(),
              child: const Text('RÉESSAYER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ],
        ),
      );
    }
    final taches = _taches;
    if (taches == null || !_piecesRecues) {
      return const Center(child: CircularProgressIndicator(color: Palette.encre));
    }
    if (taches.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(22),
        child: Text(
          'Aucune tâche pour l\'instant. Ajoutez-en depuis l\'onglet « Maison » → Gérer la maison.',
          style: TextStyle(color: Palette.encreDouce),
        ),
      );
    }

    return VueAccueil(
      classement: classerTaches(taches, realisations: _realisations, enAttente: _enAttente.ids, nomPiece: _nomPiece),
      pieces: _pieces,
      enAttente: _enAttente,
      nomPiece: _nomPiece,
      prenomMembre: _prenomMembre,
      membres: _idsMembres,
      monId: widget.profil.id,
      surFait: _cocher,
      surFiche: _ouvrirFiche,
      surModifier: (t) => ouvrirFormulaireTache(context, widget.maisonId, t['pieceId'] as String? ?? '', tacheExistante: t),
    );
  }

  // -------------------------------------------------------- fiche tâche

  void _ouvrirFiche(Map<String, dynamic> t) {
    final id = t['id'] as String;
    final frequence = t['frequenceJours'] as int;
    final echeance = t['prochaineEcheance'] as String?;
    final produit = (t['produit'] as String?) ?? '';
    final astuce = (t['astuce'] as String?) ?? '';
    final ustensile = (t['ustensile'] as String?) ?? '';
    final aEviter = (t['aEviter'] as String?) ?? '';
    final duree = t['dureeMinutes'] as int?;
    final reserves = t['fiabilite'] == 'limites';
    final derniere = _derniereRealisation(id);
    final dateDerniere = (derniere?['dateRealisation'] as String?) ?? (echeance != null ? ajouterJours(echeance, -frequence) : null);
    final parDerniere = _prenomMembre(derniere?['realiseParId'] as String?);
    final dejaFaite = _enAttente.dejaFaite(id, _realisations);
    final duJour = faitesAujourdhui(_realisations)[id];
    final responsable = responsablePiece(t, _idsMembres);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Palette.papier,
      builder: (contexte) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Palette.papierClair, border: Border.all(color: Palette.encre, width: 2)),
                    child: Text((t['emoji'] as String?) ?? emojiParDefaut, style: const TextStyle(fontSize: 28)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t['nom'] as String, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Palette.encre)),
                        const SizedBox(height: 2),
                        Text(_nomPiece(t), style: const TextStyle(color: Palette.encreDouce)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _info('Fréquence', 'Tous les $frequence j'),
              _info(
                'Dernière fois',
                dateDerniere == null ? 'Jamais' : '${_dateCourte(dateDerniere)}${parDerniere != null ? ' par $parDerniere' : ''}',
              ),
              _info('Prochaine fois', echeance == null ? 'Dès que possible' : _dateCourte(echeance)),
              if (responsable != null)
                TourFiche(
                  libelle: libelleTour(responsable, widget.profil.id, _prenomMembre),
                  // Pas pendant le délai d'annulation : le tour va changer.
                  surChanger: _enAttente.contient(id) || _membres.length < 2
                      ? null
                      : () {
                          Navigator.pop(contexte);
                          _changerRemplacant(t);
                        },
                ),
              if (duree != null) _info('Durée', '$duree min'),
              if (produit.isNotEmpty) _encart('Produit', produit),
              if (ustensile.isNotEmpty) _encart('Ustensile', ustensile),
              if (astuce.isNotEmpty) _encart('Astuce', astuce),
              if (aEviter.isNotEmpty) _encart('À éviter', aEviter),
              if (reserves)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text('Méthode à nuancer : son efficacité dépend de votre matériel.',
                      style: TextStyle(color: Palette.encreFaible, fontSize: 12)),
                ),
              if (produit.isEmpty && astuce.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text(
                    'Pas de produit ni d\'astuce renseignés. Modifiables par un appui long sur la tâche.',
                    style: TextStyle(color: Palette.encreFaible, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              if (!dejaFaite)
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(contexte);
                    _cocher(t);
                  },
                  style: boutonPrincipal(),
                  child: const Text('C\'EST FAIT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                )
              else ...[
                const Text('✓ Déjà faite aujourd\'hui', textAlign: TextAlign.center, style: TextStyle(color: Palette.vert, fontWeight: FontWeight.w600)),
                // Revenir sur une tâche cochée par erreur, sans passer par
                // l'Historique (retour de Kinder du 2026-09-10, § 19).
                if (duJour != null && !_enAttente.contient(id))
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(contexte);
                      try {
                        await supprimerRealisation(widget.maisonId, duJour['id'] as String, id);
                      } catch (e) {
                        if (mounted) _signaler('La tâche n\'a pas pu être remise à faire. ${texteErreur(e)}');
                      }
                    },
                    child: const Text('Finalement pas faite — annuler', style: TextStyle(color: Palette.encreDouce)),
                  ),
              ],
              HistoriqueTache(maisonId: widget.maisonId, tacheId: id, frequenceJours: frequence, membres: _membres),
            ],
          ),
        ),
      ),
    );
  }

  Widget _info(String libelle, String valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(libelle, style: const TextStyle(color: Palette.encreDouce))),
          Expanded(child: Text(valeur, style: const TextStyle(fontWeight: FontWeight.w600, color: Palette.encre))),
        ],
      ),
    );
  }

  Widget _encart(String libelle, String texte) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Palette.papierClair, border: Border.all(color: Palette.trait)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(libelle.toUpperCase(), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Palette.encreFaible)),
          const SizedBox(height: 4),
          Text(texte, style: const TextStyle(color: Palette.encre)),
        ],
      ),
    );
  }
}

/// Haut de l'onglet « Maison » : le bonjour et les deux accès. Les boutons
/// passent à la ligne quand la place manque (grande police, petit écran).
class EnTeteAccueil extends StatelessWidget {
  const EnTeteAccueil({super.key, required this.prenom, required this.surGerer, required this.surParametres});

  final String prenom;
  final VoidCallback surGerer;
  final VoidCallback surParametres;

  Widget _acces(IconData icone, String libelle, VoidCallback action) => TextButton.icon(
        onPressed: action,
        icon: Icon(icone, size: 16, color: Palette.encreDouce),
        label: Text(libelle, style: const TextStyle(color: Palette.encreDouce)),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 12, 0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Bonjour $prenom',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2.5, color: Palette.encreFaible),
          ),
          Wrap(
            children: [
              _acces(Icons.home_work_outlined, 'Gérer la maison', surGerer),
              _acces(Icons.settings_outlined, 'Paramètres', surParametres),
            ],
          ),
        ],
      ),
    );
  }
}
