// Accueil : les trois blocs À faire / Fait / À venir (§ 33), leurs listes et,
// dessous, les tâches pièce par pièce.
// Sans Firebase : tout arrive en paramètres.

import 'dart:async';

import 'package:flutter/material.dart';

import 'donnees.dart';
import 'jeu.dart';
import 'palette.dart';
import 'widgets_fiche.dart';

// ------------------------------------------------------------ classement

/// Réalisation du jour de chaque tâche faite aujourd'hui. `realisations` est
/// triée de la plus récente à la plus ancienne : la première trouvée gagne.
Map<String, Map<String, dynamic>> faitesAujourdhui(List<Map<String, dynamic>> realisations) {
  final aujourdhui = dateAujourdhui();
  final faites = <String, Map<String, dynamic>>{};
  for (final r in realisations) {
    if (r['dateRealisation'] == aujourdhui) faites.putIfAbsent(r['tacheId'] as String, () => r);
  }
  return faites;
}

typedef ClassementTaches = ({
  List<Map<String, dynamic>> aFaire,
  List<Map<String, dynamic>> fait,
  List<Map<String, dynamic>> aVenir,
  Map<String, Map<String, dynamic>> faitesDuJour,
  int enRetard,
});

/// Range chaque tâche dans un seul des trois blocs et trie les listes. Une
/// coche encore annulable (`enAttente`) compte déjà comme faite.
ClassementTaches classerTaches(
  List<Map<String, dynamic>> taches, {
  required List<Map<String, dynamic>> realisations,
  required Set<String> enAttente,
  required String Function(Map<String, dynamic>) nomPiece,
}) {
  final faitesDuJour = faitesAujourdhui(realisations);
  final aFaire = <Map<String, dynamic>>[];
  final fait = <Map<String, dynamic>>[];
  final aVenir = <Map<String, dynamic>>[];

  for (final t in taches) {
    final id = t['id'] as String;
    if (enAttente.contains(id) || faitesDuJour.containsKey(id)) {
      fait.add(t);
    } else if (statutTache(t) == 'avenir') {
      aVenir.add(t);
    } else {
      aFaire.add(t);
    }
  }

  int rang(Map<String, dynamic> t) => switch (statutTache(t)) {
        'retard' => 0,
        'aujourdhui' => 1,
        _ => 2,
      };

  // Départage final par pièce puis par nom : le tri de Dart n'est pas
  // stable, sans ça les lignes changent d'ordre à chaque mise à jour et
  // "sautent" sous le doigt au moment de cocher.
  int parPieceEtNom(Map<String, dynamic> a, Map<String, dynamic> b) {
    final p = nomPiece(a).compareTo(nomPiece(b));
    if (p != 0) return p;
    return (a['nom'] as String).compareTo(b['nom'] as String);
  }

  aFaire.sort((a, b) {
    final r = rang(a).compareTo(rang(b));
    if (r != 0) return r;
    final e = ((a['prochaineEcheance'] as String?) ?? '').compareTo((b['prochaineEcheance'] as String?) ?? '');
    return e != 0 ? e : parPieceEtNom(a, b);
  });
  aVenir.sort((a, b) {
    final e = (a['prochaineEcheance'] as String).compareTo(b['prochaineEcheance'] as String);
    return e != 0 ? e : parPieceEtNom(a, b);
  });
  fait.sort(parPieceEtNom);

  return (
    aFaire: aFaire,
    fait: fait,
    aVenir: aVenir,
    faitesDuJour: faitesDuJour,
    enRetard: aFaire.where((t) => statutTache(t) == 'retard').length,
  );
}

typedef TachesPiece = ({
  String id,
  String nom,
  String emoji,
  List<Map<String, dynamic>> taches,
  int aFaire,
  int enRetard,
});

/// Les mêmes tâches rangées par pièce, dans l'ordre de `pieces`. Dans une
/// pièce : « faire la pièce », puis en retard, aujourd'hui ou jamais faites, à venir, puis faites
/// aujourd'hui. Une pièce sans tâche n'apparaît pas ; une tâche sans pièce
/// connue va dans « Autres », en dernier.
List<TachesPiece> rangerParPiece(ClassementTaches c, List<Map<String, dynamic>> pieces) {
  final connues = {for (final p in pieces) p['id'] as String};
  final resultat = <TachesPiece>[];

  void ajouter(String id, String nom, String emoji, bool Function(Object?) ici) {
    List<Map<String, dynamic>> filtrer(List<Map<String, dynamic>> l) => l.where((t) => ici(t['pieceId'])).toList();
    final aFaire = filtrer(c.aFaire);
    final rangees = [...aFaire, ...filtrer(c.aVenir), ...filtrer(c.fait)];
    // « Faire la pièce » est toujours la première ligne de sa pièce (§ 35).
    final taches = [...rangees.where((t) => t['type'] == 'piece'), ...rangees.where((t) => t['type'] != 'piece')];
    if (taches.isEmpty) return;
    resultat.add((id: id, nom: nom, emoji: emoji, taches: taches, aFaire: aFaire.length, enRetard: aFaire.where((t) => statutTache(t) == 'retard').length));
  }

  for (final p in pieces) {
    ajouter(p['id'] as String, p['nom'] as String, (p['emoji'] as String?) ?? '', (id) => id == p['id']);
  }
  ajouter('', 'Autres', '', (id) => !connues.contains(id));
  return resultat;
}

// ------------------------------------------------- « Fait » avec annulation

/// Le "Fait" est différé de quelques secondes pour permettre l'annulation
/// sans jamais écrire puis effacer (décision du 2026-09-08, § 15 point 4).
class FaitsEnAttente {
  FaitsEnAttente({required this.surChangement});

  static const delai = Duration(seconds: 5);

  /// Appelé quand une coche est posée, annulée ou enregistrée.
  final VoidCallback surChangement;

  final Map<String, ({VoidCallback forcer, VoidCallback annuler})> _attentes = {};

  Set<String> get ids => _attentes.keys.toSet();

  bool contient(String tacheId) => _attentes.containsKey(tacheId);

  /// Déjà faite aujourd'hui, coche annulable comprise : pas de second
  /// « Fait » le même jour (D16).
  bool dejaFaite(String tacheId, List<Map<String, dynamic>> realisations) =>
      contient(tacheId) || faitesAujourdhui(realisations).containsKey(tacheId);

  /// Pose une coche qui sera enregistrée à la fin du délai. Renvoie false,
  /// sans rien faire, si la tâche est déjà faite aujourd'hui.
  bool cocher(String tacheId, {required List<Map<String, dynamic>> realisations, required VoidCallback enregistrer}) =>
      cocherEnsemble([tacheId], realisations: realisations, enregistrer: enregistrer);

  /// Même chose pour plusieurs tâches validées d'un coup (« faire la pièce ») :
  /// un seul délai, un seul enregistrement, et annuler l'une annule tout.
  bool cocherEnsemble(List<String> tacheIds, {required List<Map<String, dynamic>> realisations, required VoidCallback enregistrer}) {
    if (tacheIds.any((id) => dejaFaite(id, realisations))) return false;
    late final Timer minuteur;
    var fini = false;

    bool terminer() {
      if (fini) return false;
      fini = true;
      minuteur.cancel();
      tacheIds.forEach(_attentes.remove);
      return true;
    }

    void valider() {
      if (!terminer()) return;
      surChangement();
      enregistrer();
    }

    void annuler() {
      if (terminer()) surChangement();
    }

    minuteur = Timer(delai, valider);
    for (final id in tacheIds) {
      _attentes[id] = (forcer: valider, annuler: annuler);
    }
    surChangement();
    return true;
  }

  void annuler(String tacheId) => _attentes[tacheId]?.annuler();

  /// Enregistre tout de suite ce qui attend (on quitte l'écran).
  void toutEnregistrer() {
    // Copie de la liste : chaque enregistrement retire son entrée.
    for (final a in _attentes.values.toList()) {
      a.forcer();
    }
  }
}

// ----------------------------------------------------------------- écran

enum BlocAccueil { aFaire, fait, aVenir }

/// Les trois cases côte à côte, la liste de la case ouverte (une seule à la
/// fois) puis les pièces, dépliables séparément. Rien n'est ouvert à
/// l'ouverture de l'écran.
class VueAccueil extends StatefulWidget {
  const VueAccueil({
    super.key,
    required this.classement,
    required this.pieces,
    required this.enAttente,
    required this.nomPiece,
    required this.prenomMembre,
    required this.surFait,
    required this.surFiche,
    this.surModifier,
    this.membres = const {},
    this.monId,
  });

  /// Membres actuels de la maison et moi : pour dire à qui est le tour.
  final Set<String> membres;
  final String? monId;

  final ClassementTaches classement;
  final List<Map<String, dynamic>> pieces;
  final FaitsEnAttente enAttente;
  final String Function(Map<String, dynamic>) nomPiece;
  final String? Function(String?) prenomMembre;
  final ValueChanged<Map<String, dynamic>> surFait;
  final ValueChanged<Map<String, dynamic>> surFiche;

  /// Appui long sur une tâche : ouvre sa modification.
  final ValueChanged<Map<String, dynamic>>? surModifier;

  @override
  State<VueAccueil> createState() => _VueAccueilState();
}

class _VueAccueilState extends State<VueAccueil> {
  BlocAccueil? _ouvert;
  final Set<String> _depliees = {};

  @override
  Widget build(BuildContext context) {
    final c = widget.classement;
    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
      children: [
        BlocsAccueil(
          aFaire: c.aFaire.length,
          enRetard: c.enRetard,
          fait: c.fait.length,
          aVenir: c.aVenir.length,
          ouvert: _ouvert,
          surChoix: (bloc) => setState(() => _ouvert = _ouvert == bloc ? null : bloc),
        ),
        const SizedBox(height: 8),
        ...switch (_ouvert) {
          null => const <Widget>[],
          BlocAccueil.aFaire => _liste(c.aFaire, 'Rien à faire pour l\'instant. 🎉', _ligneAFaire),
          BlocAccueil.fait => _liste(c.fait, 'Rien de coché aujourd\'hui.', _ligneFait),
          BlocAccueil.aVenir => _liste(c.aVenir, 'Rien de prévu.', _ligneAVenir),
        },
        const Divider(color: Palette.encre, thickness: 2, height: 24),
        for (final piece in rangerParPiece(c, widget.pieces)) _piece(piece),
      ],
    );
  }

  List<Widget> _liste(List<Map<String, dynamic>> taches, String vide, Widget Function(Map<String, dynamic>) ligne) {
    if (taches.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(vide, style: const TextStyle(color: Palette.encreDouce)),
        ),
      ];
    }
    return taches.map(ligne).toList();
  }

  Widget _piece(TachesPiece piece) {
    final depliee = _depliees.contains(piece.id);
    return CadrePiece(
      piece: piece,
      depliee: depliee,
      surBascule: () => setState(() => depliee ? _depliees.remove(piece.id) : _depliees.add(piece.id)),
      membres: widget.membres,
      prenomMembre: widget.prenomMembre,
      contenu: [for (final t in piece.taches) _ligneDePiece(t)],
    );
  }

  Widget _ligneDePiece(Map<String, dynamic> t) {
    final id = t['id'] as String;
    if (widget.enAttente.contient(id) || widget.classement.faitesDuJour.containsKey(id)) {
      return _ligneFait(t, dansPiece: true);
    }
    return statutTache(t) == 'avenir' ? _ligneAVenir(t, dansPiece: true) : _ligneAFaire(t, dansPiece: true);
  }

  /// Sous-titre d'une ligne : l'état, suivi de la pièce hors de la vue par
  /// pièce (où elle est déjà écrite au-dessus).
  String _sousTitre(String etat, Map<String, dynamic> t, bool dansPiece) =>
      [etat, if (!dansPiece) widget.nomPiece(t)].where((x) => x.isNotEmpty).join(' · ');

  EtatTache _etat(Map<String, dynamic> t, bool dansPiece) =>
      etatTache(t, faitesDuJour: widget.classement.faitesDuJour, prenomMembre: widget.prenomMembre, dansPiece: dansPiece);

  Widget _ligneAFaire(Map<String, dynamic> t, {bool dansPiece = false}) {
    final etat = _etat(t, dansPiece);
    return _ligne(t, sousTitre: _sousTitre(etat.texte, t, dansPiece), couleurSousTitre: etat.couleur, caseAppuyee: true, bouton: _bouton('FAIT', () => widget.surFait(t)));
  }

  Widget _ligneFait(Map<String, dynamic> t, {bool dansPiece = false}) {
    final id = t['id'] as String;
    if (widget.enAttente.contient(id)) {
      // La ligne « faire la pièce » ne rapporte pas d'XP à elle seule.
      final gain = t['type'] == 'piece' ? '' : ' · +${xpPourTache(t)} XP';
      return _ligne(t, sousTitre: 'Fait$gain · annulable quelques secondes', bouton: _bouton('ANNULER', () => widget.enAttente.annuler(id)));
    }
    final etat = _etat(t, dansPiece);
    return _ligne(t, sousTitre: _sousTitre(etat.texte, t, dansPiece), couleurSousTitre: etat.couleur);
  }

  Widget _ligneAVenir(Map<String, dynamic> t, {bool dansPiece = false}) {
    // Toujours cochable, même en avance (D7, règle héritée de la V1).
    return _ligne(t, sousTitre: _sousTitre(_etat(t, dansPiece).texte, t, dansPiece), bouton: _bouton('FAIT', () => widget.surFait(t)));
  }

  Widget _ligne(Map<String, dynamic> t, {required String sousTitre, Color couleurSousTitre = Palette.encreDouce, bool caseAppuyee = false, Widget? bouton}) {
    // Pendant le délai d'annulation, le tour n'a pas encore changé : on se tait.
    final responsable = widget.enAttente.contient(t['id'] as String) ? null : responsablePiece(t, widget.membres);
    return LigneTache(
      tache: t,
      sousTitre: [
        if (responsable != null) libelleTour(responsable, widget.monId, widget.prenomMembre),
        if (sousTitre.isNotEmpty) sousTitre,
      ].join(' · '),
      couleurSousTitre: couleurSousTitre,
      caseAppuyee: caseAppuyee,
      bouton: bouton,
      onTap: () => widget.surFiche(t),
      onLongPress: widget.surModifier == null ? null : () => widget.surModifier!(t),
    );
  }

  Widget _bouton(String texte, VoidCallback surAppui) {
    return OutlinedButton(
      onPressed: surAppui,
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.encre,
        side: const BorderSide(color: Palette.encre, width: 1.5),
        shape: const RoundedRectangleBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: Text(texte, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

/// Le cadre d'une pièce (accueil et « Gérer la maison ») : en-tête (emoji, nom
/// et résumé) et, dépliée, son [contenu]. Bord rouge s'il y a du retard, vert
/// s'il n'y a rien à faire, neutre si la pièce n'a aucune tâche.
class CadrePiece extends StatelessWidget {
  const CadrePiece({
    super.key,
    required this.piece,
    required this.depliee,
    required this.surBascule,
    required this.membres,
    required this.prenomMembre,
    required this.contenu,
  });

  final TachesPiece piece;
  final bool depliee;
  final VoidCallback surBascule;
  final Set<String> membres;
  final String? Function(String?) prenomMembre;
  final List<Widget> contenu;

  @override
  Widget build(BuildContext context) {
    String? responsable;
    for (final t in piece.taches) {
      responsable ??= responsablePiece(t, membres);
    }
    final prenom = responsable == null ? null : prenomMembre(responsable);
    final vide = piece.taches.isEmpty;
    final couleurBord = vide ? Palette.trait : (piece.enRetard > 0 ? Palette.rouge : (piece.aFaire == 0 ? Palette.vert : Palette.encre));
    final epais = couleurBord == Palette.rouge || couleurBord == Palette.vert;
    return Container(
      key: ValueKey('cadre-piece-${piece.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(border: Border.all(color: couleurBord, width: epais ? 2.5 : 1)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: depliee,
            child: InkWell(
              key: ValueKey('piece-${piece.id}'),
              onTap: surBascule,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    // Un dessin devant le nom : il ne grossit pas avec la police.
                    Text(emojiDePiece(piece.nom, piece.emoji), textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(piece.nom, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Palette.encre)),
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              text: vide ? 'Aucune tâche' : (piece.aFaire == 0 ? 'Rien à faire' : '${piece.aFaire} à faire'),
                              children: [
                                if (piece.enRetard > 0) ...[
                                  const TextSpan(text: ' · '),
                                  TextSpan(text: '${piece.enRetard} en retard', style: const TextStyle(color: Palette.rouge)),
                                ],
                                if (prenom != null) TextSpan(text: ' · Tour de $prenom'),
                              ],
                            ),
                            style: const TextStyle(fontSize: 12, color: Palette.encreDouce),
                          ),
                        ],
                      ),
                    ),
                    Icon(depliee ? Icons.expand_less : Icons.expand_more, color: Palette.encreDouce),
                  ],
                ),
              ),
            ),
          ),
          if (depliee) ...contenu,
        ],
      ),
    );
  }
}

typedef EtatTache = ({String texte, Color couleur});

/// L'état écrit sous une tâche (accueil et « Gérer la maison »). [dansPiece] :
/// vue par pièce, où une tâche jamais faite ou faite le dit.
EtatTache etatTache(
  Map<String, dynamic> t, {
  required Map<String, Map<String, dynamic>> faitesDuJour,
  required String? Function(String?) prenomMembre,
  bool dansPiece = true,
}) {
  final faite = faitesDuJour[t['id']];
  if (faite != null) {
    final par = prenomMembre(faite['realiseParId'] as String?);
    return (texte: par != null ? 'Fait par $par' : (dansPiece ? 'Fait' : ''), couleur: Palette.vert);
  }
  switch (statutTache(t)) {
    case 'retard':
      final jours = joursEntre(t['prochaineEcheance'] as String, dateAujourdhui());
      return (texte: 'En retard de $jours j', couleur: Palette.rouge);
    case 'aujourdhui':
      return (texte: 'Aujourd\'hui', couleur: Palette.encreDouce);
    case 'avenir':
      final jours = joursEntre(dateAujourdhui(), t['prochaineEcheance'] as String);
      return (texte: jours == 1 ? 'Demain' : 'Dans $jours j', couleur: Palette.encreDouce);
    default:
      return (texte: dansPiece ? 'Jamais faite' : '', couleur: Palette.encreDouce);
  }
}

/// « Votre tour » pour la personne responsable, « Tour de … » pour les autres.
String libelleTour(String responsable, String? monId, String? Function(String?) prenomMembre) =>
    responsable == monId ? 'Votre tour' : 'Tour de ${prenomMembre(responsable) ?? ''}';

/// Dans la fiche de « faire la pièce » : à qui est le tour et, s'il y a
/// quelqu'un d'autre à choisir, « Changer cette semaine » ([surChanger]).
class TourFiche extends StatelessWidget {
  const TourFiche({super.key, required this.libelle, this.surChanger});

  final String libelle;
  final VoidCallback? surChanger;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(libelle, style: const TextStyle(fontWeight: FontWeight.w900, color: Palette.encre)),
            if (surChanger != null) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: surChanger,
                style: boutonSecondaire(),
                child: const Text('CHANGER CETTE SEMAINE', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ],
          ],
        ),
      );
}

/// Petite fenêtre : qui fait la pièce à la place, cette fois seulement. Rend
/// l'identifiant choisi, ou null si on referme.
Future<String?> choisirRemplacant(BuildContext context, {required List<Map<String, dynamic>> membres, required String monId}) {
  return showDialog<String>(
    context: context,
    builder: (contexte) => AlertDialog(
      scrollable: true,
      backgroundColor: Palette.papier,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      title: const Text('Changer cette semaine', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Palette.encre)),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Qui s\'en charge cette fois ? Le tour reprend ensuite.', style: TextStyle(color: Palette.encreDouce)),
          const SizedBox(height: 12),
          for (final m in membres)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                key: ValueKey('remplacant-${m['id']}'),
                onPressed: () => Navigator.of(contexte).pop(m['id'] as String),
                style: boutonSecondaire(),
                child: Text(m['id'] == monId ? '${m['prenom']} (vous)' : '${m['prenom']}', textAlign: TextAlign.center),
              ),
            ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(contexte).pop(), child: const Text('Annuler', style: TextStyle(color: Palette.encreDouce))),
      ],
    ),
  );
}

/// Nombre de jours de [de] à [a] (dates « AAAA-MM-JJ »).
int joursEntre(String de, String a) {
  DateTime lire(String s) {
    final x = s.split('-').map(int.parse).toList();
    // UTC : un passage à l'heure d'été ne doit pas fausser le décompte.
    return DateTime.utc(x[0], x[1], x[2]);
  }

  return lire(a).difference(lire(de)).inDays;
}

/// Les trois cases de même largeur : nombre bien visible et libellé. La case
/// ouverte est pleine, les autres seulement entourées.
class BlocsAccueil extends StatelessWidget {
  const BlocsAccueil({
    super.key,
    required this.aFaire,
    required this.enRetard,
    required this.fait,
    required this.aVenir,
    required this.ouvert,
    required this.surChoix,
  });

  final int aFaire;
  final int enRetard;
  final int fait;
  final int aVenir;
  final BlocAccueil? ouvert;
  final ValueChanged<BlocAccueil> surChoix;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _case(BlocAccueil.aFaire, 'À faire', aFaire, enRetard > 0 ? Palette.rouge : Palette.encre, detail: enRetard > 0 ? '$enRetard en retard' : null),
          const SizedBox(width: 8),
          _case(BlocAccueil.fait, 'Fait', fait, Palette.vert),
          const SizedBox(width: 8),
          _case(BlocAccueil.aVenir, 'À venir', aVenir, Palette.encreDouce),
        ],
      ),
    );
  }

  Widget _case(BlocAccueil bloc, String libelle, int nombre, Color couleur, {String? detail}) {
    final choisie = ouvert == bloc;
    final texte = choisie ? Palette.papier : couleur;
    return Expanded(
      child: Semantics(
        button: true,
        selected: choisie,
        child: Material(
          key: ValueKey(bloc),
          color: choisie ? couleur : Palette.papierClair,
          child: InkWell(
            onTap: () => surChoix(bloc),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              decoration: BoxDecoration(border: Border.all(color: couleur, width: 2)),
              child: Column(
                children: [
                  // Un grand nombre rétrécit au lieu de passer à la ligne.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('$nombre', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: texte)),
                  ),
                  Text(libelle, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: texte)),
                  if (detail != null) Text(detail, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: texte)),
                  const Spacer(),
                  Icon(choisie ? Icons.expand_less : Icons.expand_more, color: texte, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Une tâche dans une liste : emoji, nom, sous-titre et son bouton (une coche
/// verte quand il n'y en a pas). À grande police, le bouton passe dessous.
class LigneTache extends StatelessWidget {
  const LigneTache({
    super.key,
    required this.tache,
    required this.sousTitre,
    required this.onTap,
    this.onLongPress,
    this.couleurSousTitre = Palette.encreDouce,
    this.caseAppuyee = false,
    this.bouton,
    this.detail,
    this.fin,
  });

  final Map<String, dynamic> tache;
  final String sousTitre;
  final Color couleurSousTitre;
  final bool caseAppuyee;
  final Widget? bouton;

  /// Seconde ligne, discrète, sous le sous-titre.
  final String? detail;

  /// Remplace le bouton et la coche en bout de ligne.
  final Widget? fin;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final grande = grandePolice(context);
    const coche = Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Icon(Icons.check, color: Palette.vert),
    );
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Palette.papierClair,
                border: Border.all(color: caseAppuyee ? Palette.encre : Palette.trait, width: caseAppuyee ? 2.5 : 1),
              ),
              // L'emoji est un dessin dans une case fixe : il ne grossit pas.
              child: Text((tache['emoji'] as String?) ?? emojiParDefaut, textScaler: TextScaler.noScaling, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tache['nom'] as String, style: const TextStyle(fontWeight: FontWeight.w600, color: Palette.encre)),
                  if (sousTitre.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(sousTitre, style: TextStyle(fontSize: 12, color: couleurSousTitre)),
                    ),
                  if (detail != null) Text(detail!, style: const TextStyle(fontSize: 11, color: Palette.encreDouce)),
                  if (grande && bouton != null) Padding(padding: const EdgeInsets.only(top: 6), child: bouton),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (fin != null) fin! else if (bouton == null) coche else if (!grande) bouton!,
          ],
        ),
      ),
    );
  }
}
