import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'donnees.dart';
import 'palette.dart';
import 'widgets_accueil.dart';

/// Écran "Pièces et tâches" — équivalent Flutter de `afficherEcranGestion`
/// (public/v2/js/app.js) : créer/renommer/supprimer une pièce, créer/
/// modifier/supprimer une tâche (avec sélecteur d'emoji), et la tâche « faire
/// la pièce » (une seule par pièce, § 35). L'export de
/// structure en .json (fonctionnalité secondaire de la V2) n'est pas repris
/// ici, laissé pour les finitions (étape 7) si besoin.
class EcranGestion extends StatefulWidget {
  const EcranGestion({super.key, required this.maisonId, this.fluxPieces, this.fluxTaches, this.fluxMembres, this.fluxRealisations, this.ecriturePiece});

  final String maisonId;

  /// Remplacent la lecture en ligne dans les tests d'écran.
  final Stream<List<Map<String, dynamic>>>? fluxPieces;
  final Stream<List<Map<String, dynamic>>>? fluxTaches;
  final Stream<List<Map<String, dynamic>>>? fluxMembres;
  final Stream<List<Map<String, dynamic>>>? fluxRealisations;

  /// Remplace l'écriture d'une pièce modifiée dans les tests d'écran.
  final Future<void> Function(String id, String nom, String emoji)? ecriturePiece;

  @override
  State<EcranGestion> createState() => _EcranGestionState();
}

class _EcranGestionState extends State<EcranGestion> {
  List<Map<String, dynamic>> _pieces = [];
  List<Map<String, dynamic>> _taches = [];
  // Tant que les tâches ne sont pas arrivées, on ignore si une pièce a déjà
  // son « faire la pièce » : on ne le propose pas.
  bool _tachesRecues = false;
  StreamSubscription? _subPieces;
  StreamSubscription? _subTaches;
  // Membres et réalisations : pour le même résumé que sur l'accueil.
  List<Map<String, dynamic>> _membres = [];
  List<Map<String, dynamic>> _realisations = [];
  StreamSubscription? _subMembres;
  StreamSubscription? _subRealisations;
  final Set<String> _depliees = {};
  final _controleurNomPiece = TextEditingController();
  String _emojiNouvellePiece = emojiPieceParDefaut;
  String? _erreurPiece;
  // Tâches dont les boutons d'actions sont déroulés.
  final Set<String> _deroules = {};

  void _basculer(String id) => setState(() => _deroules.contains(id) ? _deroules.remove(id) : _deroules.add(id));

  /// Boutons d'actions d'une entrée : l'un sous l'autre et espacés (jamais de
  /// mot coupé, même en très grande police), pour ne pas confondre « Modifier » et « Supprimer ».
  Widget _actions({required String libelleModifier, required VoidCallback onModifier, required VoidCallback onSupprimer}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
            OutlinedButton(
              onPressed: onModifier,
              style: boutonSecondaire().copyWith(minimumSize: const WidgetStatePropertyAll(Size.fromHeight(44))),
              child: Text(libelleModifier, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
            ),
          const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onSupprimer,
              style: boutonSecondaire().copyWith(
                minimumSize: const WidgetStatePropertyAll(Size.fromHeight(44)),
                foregroundColor: const WidgetStatePropertyAll(Palette.rouge),
              ),
              child: const Text('SUPPRIMER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1)),
            ),
        ],
      ),
    );
  }

  /// Rangée d'emoji à choisir (un seul choisi, entouré en gras).
  Widget _selecteurEmoji(List<String> liste, String choisi, ValueChanged<String> surChoix) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: liste.map((e) {
        final actif = e == choisi;
        return GestureDetector(
          onTap: () => surChoix(e),
          child: Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.papierClair,
              border: Border.all(color: actif ? Palette.encre : Palette.trait, width: actif ? 2.5 : 1.5),
            ),
            child: Text(e, style: const TextStyle(fontSize: 18)),
          ),
        );
      }).toList(),
    );
  }

  @override
  void initState() {
    super.initState();
    _subPieces = (widget.fluxPieces ?? ecouterPieces(widget.maisonId)).listen((p) {
      if (mounted) setState(() => _pieces = p);
    });
    _subTaches = (widget.fluxTaches ?? ecouterTaches(widget.maisonId)).listen((t) {
      if (mounted) {
        setState(() {
          _taches = t;
          _tachesRecues = true;
        });
      }
    });
    _subMembres = (widget.fluxMembres ?? ecouterMembres(widget.maisonId)).listen((m) {
      if (mounted) setState(() => _membres = m);
    });
    _subRealisations = (widget.fluxRealisations ?? ecouterRealisations(widget.maisonId)).listen((r) {
      if (mounted) setState(() => _realisations = r);
    });
  }

  @override
  void dispose() {
    _subPieces?.cancel();
    _subTaches?.cancel();
    _subMembres?.cancel();
    _subRealisations?.cancel();
    _controleurNomPiece.dispose();
    super.dispose();
  }

  Future<void> _ajouterPiece() async {
    final nom = _controleurNomPiece.text.trim();
    if (nom.isEmpty) {
      setState(() => _erreurPiece = "Écrivez le nom de la pièce avant d'appuyer sur + (ex. : Cuisine, Salle de bain).");
      return;
    }
    setState(() => _erreurPiece = null);
    try {
      await ecrire(creerPiece(widget.maisonId, nom, emoji: _emojiNouvellePiece));
      _controleurNomPiece.clear();
      if (mounted) signalerSucces(context, 'Pièce « $nom » ajoutée. Ajoutez-y des tâches avec « + AJOUTER UNE TÂCHE ».');
    } on TimeoutException catch (e) {
      _controleurNomPiece.clear();
      if (mounted) signalerErreur(context, e);
    } catch (e) {
      if (mounted) signalerErreur(context, e);
    }
  }

  Future<void> _modifierPiece(Map<String, dynamic> piece) async {
    final controleur = TextEditingController(text: piece['nom'] as String);
    final enregistre = (piece['emoji'] as String?) ?? '';
    // Null tant qu'on n'a pas touché aux icônes : celle affichée sur la pièce
    // (déduite du nom saisi au besoin) est entourée, sans être écrite.
    String? choisi;
    String? erreur;
    final resultat = await showDialog<({String nom, String emoji})>(
      context: context,
      builder: (contexte) => StatefulBuilder(
        builder: (contexte, setStateDialogue) => AlertDialog(
          title: const Text('Modifier la pièce'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controleur,
                  autofocus: true,
                  onChanged: (_) => setStateDialogue(() => erreur = null),
                  decoration: decorationChamp('ex. : Cuisine', erreur: erreur),
                ),
                const SizedBox(height: 14),
                const Text('Emoji', style: TextStyle(fontWeight: FontWeight.w600, color: Palette.encreDouce)),
                const SizedBox(height: 8),
                Builder(builder: (_) {
                  final entoure = choisi ?? emojiDePiece(controleur.text.trim(), enregistre);
                  return _selecteurEmoji(
                    [...emojiPieces, if (!emojiPieces.contains(entoure)) entoure],
                    entoure,
                    (e) => setStateDialogue(() => choisi = e),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(contexte), child: const Text('Annuler')),
            TextButton(
              onPressed: () {
                final nom = controleur.text.trim();
                if (nom.isEmpty) {
                  setStateDialogue(() => erreur = 'Le nom ne peut pas être vide.');
                  return;
                }
                // Retoucher l'icône déjà entourée n'est pas un changement.
                final change = choisi != null && choisi != emojiDePiece(nom, enregistre);
                Navigator.pop(contexte, (nom: nom, emoji: change ? choisi! : enregistre));
              },
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
    if (resultat == null) return;
    if (resultat.nom == piece['nom'] && resultat.emoji == enregistre) return;
    try {
      final id = piece['id'] as String;
      await ecrire(widget.ecriturePiece?.call(id, resultat.nom, resultat.emoji) ?? modifierPiece(widget.maisonId, id, resultat.nom, emoji: resultat.emoji));
      if (mounted) signalerSucces(context, 'Pièce « ${resultat.nom} » modifiée.');
    } catch (e) {
      if (mounted) signalerErreur(context, e);
    }
  }

  Future<void> _supprimerPiece(Map<String, dynamic> piece) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: const Text('Supprimer cette pièce ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexte, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(contexte, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirme != true) return;
    try {
      await ecrire(supprimerPiece(widget.maisonId, piece['id'] as String));
      if (mounted) signalerSucces(context, 'Pièce « ${piece['nom']} » supprimée.');
    } catch (e) {
      if (mounted) signalerErreur(context, e);
    }
  }

  Future<void> _supprimerTache(Map<String, dynamic> tache) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexte) => AlertDialog(
        title: const Text('Supprimer cette tâche ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(contexte, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(contexte, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirme != true) return;
    try {
      await ecrire(supprimerTache(widget.maisonId, tache['id'] as String));
      if (mounted) signalerSucces(context, 'Tâche « ${tache['nom']} » supprimée. Son historique est conservé.');
    } catch (e) {
      if (mounted) signalerErreur(context, e);
    }
  }

  Future<void> _ouvrirFormulaireTache(String pieceId, {Map<String, dynamic>? tacheExistante, bool fairePiece = false}) =>
      ouvrirFormulaireTache(context, widget.maisonId, pieceId, tacheExistante: tacheExistante, fairePiece: fairePiece);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Palette.papier,
        foregroundColor: Palette.encre,
        elevation: 0,
        title: const Text('Pièces et tâches', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
        children: [
          libelleChamp('Nouvelle pièce', obligatoire: true),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _controleurNomPiece,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) {
                    if (_erreurPiece != null) setState(() => _erreurPiece = null);
                  },
                  onSubmitted: (_) => _ajouterPiece(),
                  decoration: decorationChamp('ex. : Cuisine', aide: 'Écrivez le nom, puis appuyez sur +.', erreur: _erreurPiece),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _ajouterPiece,
                tooltip: 'Ajouter la pièce',
                style: IconButton.styleFrom(backgroundColor: Palette.encre, shape: const RoundedRectangleBorder(), minimumSize: const Size(52, 52)),
                icon: const Icon(Icons.add, color: Palette.papier),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _selecteurEmoji(emojiPieces, _emojiNouvellePiece, (e) => setState(() => _emojiNouvellePiece = e)),
          const SizedBox(height: 20),
          if (_pieces.isEmpty)
            const Text(
              "Aucune pièce pour l'instant. Commencez par créer une pièce : les tâches se rangent ensuite dedans.",
              style: TextStyle(color: Palette.encreDouce),
            ),
          ..._cartes(),
        ],
      ),
    );
  }

  /// Les pièces rangées et résumées comme sur l'accueil ; ici les pièces vides
  /// restent visibles.
  List<Widget> _cartes() {
    final noms = {for (final p in _pieces) p['id']: p['nom'] as String};
    final classement = classerTaches(_taches, realisations: _realisations, enAttente: const {}, nomPiece: (t) => noms[t['pieceId']] ?? '');
    final rangees = {for (final r in rangerParPiece(classement, _pieces)) r.id: r};
    final autres = rangees[''];
    return [
      for (final p in _pieces)
        _cartePiece(
          rangees[p['id']] ?? (id: p['id'] as String, nom: p['nom'] as String, emoji: (p['emoji'] as String?) ?? '', taches: const [], aFaire: 0, enRetard: 0),
          p,
        ),
      if (autres != null) _cartePiece(autres, null),
    ];
  }

  /// [piece] est null pour « Autres » : pas d'action sur une pièce inconnue.
  Widget _cartePiece(TachesPiece rangee, Map<String, dynamic>? piece) {
    final id = rangee.id;
    final depliee = _depliees.contains(id);
    return CadrePiece(
      piece: rangee,
      depliee: depliee,
      surBascule: () => setState(() => depliee ? _depliees.remove(id) : _depliees.add(id)),
      membres: {for (final m in _membres) m['id'] as String},
      prenomMembre: (uid) {
        for (final m in _membres) {
          if (m['id'] == uid) return m['prenom'] as String;
        }
        return null;
      },
      contenu: [
        if (piece != null)
          _actions(
            libelleModifier: 'MODIFIER',
            onModifier: () => _modifierPiece(piece),
            onSupprimer: () => _supprimerPiece(piece),
          ),
        for (final tache in rangee.taches) _ligneTache(tache),
        if (piece != null) ...[
          const SizedBox(height: 4),
          if (_tachesRecues && !rangee.taches.any((t) => t['type'] == 'piece')) ...[
            OutlinedButton(
              key: ValueKey('faire-piece-$id'),
              onPressed: () => _ouvrirFormulaireTache(id, fairePiece: true),
              style: boutonSecondaire().copyWith(minimumSize: const WidgetStatePropertyAll(Size.fromHeight(44))),
              child: const Text('+ FAIRE LA PIÈCE', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1)),
            ),
            const SizedBox(height: 8),
          ],
          OutlinedButton(
            onPressed: () => _ouvrirFormulaireTache(id),
            style: boutonSecondaire().copyWith(minimumSize: const WidgetStatePropertyAll(Size.fromHeight(44))),
            child: const Text('+ AJOUTER UNE TÂCHE', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1)),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _ligneTache(Map<String, dynamic> tache) {
    final sousTitre = [
      'Tous les ${tache['frequenceJours']} j',
      if ((tache['produit'] as String?)?.isNotEmpty ?? false) tache['produit'] as String,
    ].join(' · ');
    final astuce = tache['astuce'] as String?;

    final ouvert = _deroules.contains(tache['id']);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _basculer(tache['id'] as String),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Palette.papierClair, border: Border.all(color: Palette.trait)),
                  child: Text((tache['emoji'] as String?) ?? emojiParDefaut, style: const TextStyle(fontSize: 18)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tache['nom'] as String, style: const TextStyle(fontWeight: FontWeight.w600, color: Palette.encre)),
                      Text(sousTitre, style: const TextStyle(fontSize: 11, color: Palette.encreDouce)),
                      if (astuce != null && astuce.isNotEmpty)
                        Text(astuce, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Palette.encreFaible)),
                    ],
                  ),
                ),
                Icon(ouvert ? Icons.expand_less : Icons.expand_more, color: Palette.encreDouce),
              ],
            ),
          ),
          if (ouvert)
            _actions(
              libelleModifier: 'MODIFIER',
              onModifier: () => _ouvrirFormulaireTache(tache['pieceId'] as String, tacheExistante: tache),
              onSupprimer: () => _supprimerTache(tache),
            ),
        ],
      ),
    );
  }
}

/// Ouvre la feuille de création / modification d'une tâche (depuis cet écran
/// ou par appui long sur l'accueil). Affiche le message de succès à la fermeture.
/// [fairePiece] : créer le « faire la pièce » ; à la modification, c'est la
/// tâche elle-même qui le dit.
Future<void> ouvrirFormulaireTache(BuildContext context, String maisonId, String pieceId, {Map<String, dynamic>? tacheExistante, bool fairePiece = false}) async {
  // La feuille renvoie le message à afficher une fois fermée (succès ou
  // « hors connexion »), null si l'utilisateur l'a refermée sans enregistrer.
  final resultat = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Palette.papier,
    builder: (contexte) => FormulaireTache(maisonId: maisonId, pieceId: pieceId, tacheExistante: tacheExistante, fairePiece: fairePiece),
  );
  if (resultat != null && context.mounted) signalerSucces(context, resultat);
}

/// Formulaire (dans une feuille modale) pour créer ou modifier une tâche :
/// nom, fréquence, produit, astuce, sélecteur d'emoji. Pour « faire la
/// pièce » : nom, fréquence et responsable en option (§ 35, D17).
class FormulaireTache extends StatefulWidget {
  const FormulaireTache({super.key, required this.maisonId, required this.pieceId, this.tacheExistante, this.fairePiece = false, this.fluxMembres, this.ecriture});

  final String maisonId;
  final String pieceId;
  final Map<String, dynamic>? tacheExistante;
  final bool fairePiece;

  /// Remplacent la lecture et l'écriture en ligne dans les tests d'écran.
  final Stream<List<Map<String, dynamic>>>? fluxMembres;
  final Future<void> Function(String nom, int frequence, ChoixTour? choixTour)? ecriture;

  @override
  State<FormulaireTache> createState() => FormulaireTacheState();
}

class FormulaireTacheState extends State<FormulaireTache> {
  late final bool _estPiece = widget.tacheExistante != null ? widget.tacheExistante!['type'] == 'piece' : widget.fairePiece;
  late final List<String> _ancienTour = ((widget.tacheExistante?['tour'] as List?) ?? const []).whereType<String>().toList();
  late final List<String> _participants = [..._ancienTour];
  late bool _designer = _ancienTour.isNotEmpty;
  // Null tant que la liste des membres n'est pas arrivée.
  List<Map<String, dynamic>>? _membres;
  StreamSubscription? _subMembres;
  String? _erreurParticipants;
  late final _nom = TextEditingController(text: widget.tacheExistante?['nom'] as String? ?? (_estPiece ? 'Faire la pièce' : ''));
  late final _frequence = TextEditingController(
    text: widget.tacheExistante != null ? '${widget.tacheExistante!['frequenceJours']}' : '',
  );
  late final _produit = TextEditingController(text: widget.tacheExistante?['produit'] as String? ?? '');
  late final _astuce = TextEditingController(text: widget.tacheExistante?['astuce'] as String? ?? '');
  late final _ustensile = TextEditingController(text: widget.tacheExistante?['ustensile'] as String? ?? '');
  late final _aEviter = TextEditingController(text: widget.tacheExistante?['aEviter'] as String? ?? '');
  late String _emoji = widget.tacheExistante?['emoji'] as String? ?? emojiParDefaut;
  String? _erreurNom;
  String? _erreurFrequence;
  // Message au-dessus du bouton : champs à corriger ou échec d'enregistrement.
  String? _erreurGlobale;
  bool _enCours = false;

  @override
  void initState() {
    super.initState();
    if (_estPiece) {
      _subMembres = (widget.fluxMembres ?? ecouterMembres(widget.maisonId)).listen((m) {
        if (mounted) setState(() => _membres = m);
      });
    }
  }

  Set<String> get _idsMembres => {for (final m in _membres ?? const <Map<String, dynamic>>[]) m['id'] as String};

  /// Participants encore membres de la maison, dans l'ordre choisi.
  List<String> get _participantsPresents => _participants.where(_idsMembres.contains).toList();

  /// Réglage du tour à écrire, null si rien ne change (ou tâche ordinaire) :
  /// on ne réécrit pas un tour auquel on n'a pas touché.
  ChoixTour? _choixTour() {
    if (!_estPiece) return null;
    final tour = _designer ? _participantsPresents : <String>[];
    if (widget.tacheExistante == null) return (tour: tour, tourDe: tour.isEmpty ? null : tour.first, oublierRemplacant: true);
    if (listEquals(tour, _ancienTour)) return null;
    return choixTourModifie(
      ancienTour: _ancienTour,
      ancienTourDe: widget.tacheExistante!['tourDe'] as String?,
      nouveauTour: tour,
      membres: _idsMembres,
    );
  }

  @override
  void dispose() {
    _subMembres?.cancel();
    _nom.dispose();
    _frequence.dispose();
    _produit.dispose();
    _astuce.dispose();
    _ustensile.dispose();
    _aEviter.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final nom = _nom.text.trim();
    final texteFrequence = _frequence.text.trim();
    final frequence = int.tryParse(texteFrequence);
    final erreurNom = nom.isEmpty ? "Donnez un nom à la tâche (ex. : Nettoyer l'évier)." : null;
    final String? erreurFrequence;
    if (texteFrequence.isEmpty) {
      erreurFrequence = 'Indiquez tous les combien de jours revient la tâche (ex. : 7 pour chaque semaine).';
    } else if (frequence == null) {
      erreurFrequence = 'Entrez un nombre de jours, en chiffres uniquement (ex. : 7).';
    } else if (frequence < 1) {
      erreurFrequence = 'Au minimum 1 jour (1 = tous les jours).';
    } else if (frequence > 365) {
      erreurFrequence = 'Au maximum 365 jours (une fois par an).';
    } else {
      erreurFrequence = null;
    }
    String? erreurParticipants;
    if (_estPiece && _designer) {
      if (_membres == null) {
        erreurParticipants = "La liste des membres n'est pas encore arrivée. Patientez un instant puis réessayez.";
      } else if (_participantsPresents.isEmpty) {
        erreurParticipants = 'Choisissez au moins un participant, ou éteignez « Désigner un responsable ».';
      }
    }
    if (erreurNom != null || erreurFrequence != null || erreurParticipants != null) {
      final aVerifier = [if (erreurNom != null) 'le nom', if (erreurFrequence != null) 'la fréquence', if (erreurParticipants != null) 'les participants'];
      setState(() {
        _erreurNom = erreurNom;
        _erreurFrequence = erreurFrequence;
        _erreurParticipants = erreurParticipants;
        _erreurGlobale = "Impossible d'enregistrer : vérifiez ${aVerifier.join(' et ')} (en rouge plus haut).";
      });
      return;
    }

    setState(() {
      _enCours = true;
      _erreurGlobale = null;
    });
    final creation = widget.tacheExistante == null;
    try {
      await ecrire(_ecrireTache(nom, frequence!));
    } on TimeoutException {
      if (mounted) Navigator.pop(context, messageHorsConnexion);
      return;
    } catch (e) {
      if (mounted) {
        setState(() {
          _enCours = false;
          _erreurGlobale = 'Enregistrement impossible. ${texteErreur(e)}';
        });
      }
      return;
    }
    if (mounted) Navigator.pop(context, creation ? 'Tâche « $nom » ajoutée.' : 'Tâche « $nom » modifiée.');
  }

  Future<void> _ecrireTache(String nom, int frequence) async {
    final choixTour = _choixTour();
    if (widget.ecriture != null) {
      await widget.ecriture!(nom, frequence, choixTour);
    } else if (widget.tacheExistante == null) {
      await creerTache(
        widget.maisonId,
        nom: nom,
        pieceId: widget.pieceId,
        frequenceJours: frequence,
        produit: _produit.text.trim(),
        astuce: _astuce.text.trim(),
        emoji: _emoji,
        ustensile: _ustensile.text.trim(),
        aEviter: _aEviter.text.trim(),
        tourPiece: choixTour?.tour,
      );
    } else {
      await modifierTache(
        widget.maisonId,
        widget.tacheExistante!['id'] as String,
        nom: nom,
        frequenceJours: frequence,
        produit: _produit.text.trim(),
        astuce: _astuce.text.trim(),
        emoji: _emoji,
        ustensile: _ustensile.text.trim(),
        aEviter: _aEviter.text.trim(),
        choixTour: choixTour,
      );
    }
  }

  /// Formulaire « faire la pièce » : indice, aide et erreur passent à la
  /// ligne autant qu'il faut (police au maximum).
  InputDecoration _sansCoupure(InputDecoration decoration) =>
      _estPiece ? decoration.copyWith(hintMaxLines: 4, helperMaxLines: 10, errorMaxLines: 10) : decoration;

  /// Option « désigner un responsable » : participants et ordre du tour.
  List<Widget> _responsable() {
    final presents = _participantsPresents;
    final prenoms = {for (final m in _membres ?? const <Map<String, dynamic>>[]) m['id'] as String: (m['prenom'] as String?) ?? ''};
    // Les participants d'abord, dans leur ordre, puis les autres membres.
    final ids = [...presents, ...prenoms.keys.where((id) => !presents.contains(id))];

    void effacerErreurs() {
      _erreurParticipants = null;
      _erreurGlobale = null;
    }

    // Les participants partis sont oubliés au premier changement.
    void ordonner(List<String> nouvelOrdre) => setState(() {
          _participants
            ..clear()
            ..addAll(nouvelOrdre);
          effacerErreurs();
        });
    void deplacer(int rang, int pas) {
      final copie = [...presents];
      copie.insert(rang + pas, copie.removeAt(rang));
      ordonner(copie);
    }

    return [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: _designer,
        onChanged: (v) => setState(() {
          _designer = v;
          effacerErreurs();
        }),
        activeThumbColor: Palette.encre,
        title: const Text('Désigner un responsable', style: TextStyle(fontWeight: FontWeight.w600, color: Palette.encreDouce)),
        subtitle: const Text('Chacun son tour.', style: TextStyle(fontSize: 12, color: Palette.encreFaible)),
      ),
      if (_designer) ...[
        const Text('Cochez les participants. Le premier de la liste commence.', style: TextStyle(fontSize: 12, color: Palette.encreFaible)),
        if (_membres == null)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Chargement des membres…', style: TextStyle(color: Palette.encreFaible)),
          ),
        for (var i = 0; i < ids.length; i++) ...[
          CheckboxListTile(
            key: ValueKey('participant-${ids[i]}'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: Palette.encre,
            value: i < presents.length,
            onChanged: (v) => ordonner(v == true ? [...presents, ids[i]] : presents.where((p) => p != ids[i]).toList()),
            title: Text(prenoms[ids[i]]!, style: const TextStyle(color: Palette.encre)),
          ),
          // Rang et flèches sous le prénom : rien n'est serré sur un petit écran.
          if (i < presents.length)
            Row(
              children: [
                Expanded(
                  child: Text(i == 0 ? '1er · commence' : '${i + 1}e', style: const TextStyle(fontSize: 12, color: Palette.encreDouce)),
                ),
                if (presents.length > 1) ...[
                  IconButton(
                    key: ValueKey('monter-${ids[i]}'),
                    tooltip: 'Monter ${prenoms[ids[i]]}',
                    onPressed: i == 0 ? null : () => deplacer(i, -1),
                    icon: const Icon(Icons.arrow_upward),
                  ),
                  IconButton(
                    key: ValueKey('descendre-${ids[i]}'),
                    tooltip: 'Descendre ${prenoms[ids[i]]}',
                    onPressed: i == presents.length - 1 ? null : () => deplacer(i, 1),
                    icon: const Icon(Icons.arrow_downward),
                  ),
                ],
              ],
            ),
        ],
        if (_erreurParticipants != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_erreurParticipants!, style: const TextStyle(color: Palette.rouge, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 20, 22, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.tacheExistante != null ? 'Modifier la tâche' : (_estPiece ? 'Faire la pièce' : 'Ajouter une tâche'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Palette.encre),
            ),
            const SizedBox(height: 4),
            Text(
              _estPiece
                  ? 'Une seule tâche pour toute la pièce. Le nom et la fréquence sont obligatoires.'
                  : 'Seuls le nom et la fréquence sont obligatoires. Le reste aide les autres membres à bien faire la tâche.',
              style: const TextStyle(fontSize: 12, color: Palette.encreFaible),
            ),
            const SizedBox(height: 16),
            libelleChamp('Nom', obligatoire: true),
            const SizedBox(height: 4),
            TextField(
              controller: _nom,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_erreurNom != null) setState(() => _erreurNom = null);
              },
              decoration: _sansCoupure(decorationChamp(_estPiece ? 'ex. : Faire la cuisine' : "ex. : Nettoyer l'évier", erreur: _erreurNom)),
            ),
            const SizedBox(height: 12),
            libelleChamp('Fréquence (en jours)', obligatoire: true),
            const SizedBox(height: 4),
            TextField(
              controller: _frequence,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) {
                if (_erreurFrequence != null) setState(() => _erreurFrequence = null);
              },
              decoration: _sansCoupure(decorationChamp(
                'ex. : 7',
                aide: 'Tous les combien de jours ? 1 = chaque jour, 7 = chaque semaine, 30 = chaque mois.',
                erreur: _erreurFrequence,
              )),
            ),
            const SizedBox(height: 12),
            if (_estPiece) ..._responsable() else ...[
              libelleChamp('Produit'),
              const SizedBox(height: 4),
              TextField(controller: _produit, decoration: decorationChamp('ex. : Liquide vaisselle')),
              const SizedBox(height: 12),
              libelleChamp('Ustensile'),
              const SizedBox(height: 4),
              TextField(controller: _ustensile, decoration: decorationChamp('ex. : Microfibre')),
              const SizedBox(height: 12),
              libelleChamp('Astuce'),
              const SizedBox(height: 4),
              TextField(controller: _astuce, minLines: 1, maxLines: 6, decoration: decorationChamp('ex. : Rincer et sécher')),
              const SizedBox(height: 12),
              libelleChamp('À éviter'),
              const SizedBox(height: 4),
              TextField(controller: _aEviter, minLines: 1, maxLines: 3, decoration: decorationChamp('ex. : Javel')),
              const SizedBox(height: 12),
              const Text('Pictogramme', style: TextStyle(fontWeight: FontWeight.w600, color: Palette.encreDouce)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: emojiTaches.map((e) {
                  final choisi = e == _emoji;
                  return GestureDetector(
                    onTap: () => setState(() => _emoji = e),
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Palette.papierClair,
                        border: Border.all(color: choisi ? Palette.encre : Palette.trait, width: choisi ? 2.5 : 1.5),
                      ),
                      child: Text(e, style: const TextStyle(fontSize: 18)),
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 20),
            if (_erreurGlobale != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(border: Border.all(color: Palette.rouge, width: 2)),
                child: Text(_erreurGlobale!, style: const TextStyle(color: Palette.rouge, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 10),
            ],
            ElevatedButton(
              onPressed: _enCours ? null : _enregistrer,
              style: boutonPrincipal(),
              child: _enCours
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Palette.papier))
                  : const Text('ENREGISTRER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
            ),
          ],
        ),
      ),
    );
  }
}
