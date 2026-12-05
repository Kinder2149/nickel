// L'écran à cocher de « Faire la pièce » (§ 35) : les tâches ordinaires de la
// pièce en trois groupes. Sans Firebase : tout arrive en paramètres.

import 'package:flutter/material.dart';

import 'donnees.dart';
import 'palette.dart';
import 'widgets_accueil.dart';

/// Ouvre l'écran à cocher puis, s'il est validé, pose une validation annulable
/// quelques secondes. [enregistrer] reçoit les identifiants des tâches cochées
/// à la fin du délai. [taches] et [realisations] sont relues au retour : un
/// autre membre a pu agir pendant que l'écran était ouvert.
Future<void> faireLaPiece(
  BuildContext context, {
  required Map<String, dynamic> piece,
  required String nomPiece,
  required String monPrenom,
  required List<Map<String, dynamic>> Function() taches,
  required List<Map<String, dynamic>> Function() realisations,
  required String? Function(String?) prenomMembre,
  required FaitsEnAttente enAttente,
  required void Function(List<String> cochees) enregistrer,
}) async {
  final pieceId = piece['id'] as String;
  if (enAttente.dejaFaite(pieceId, realisations())) return;

  final choisies = await Navigator.of(context).push<Set<String>>(
    MaterialPageRoute(
      builder: (_) => EcranPiece(
        titre: piece['nom'] as String,
        nomPiece: nomPiece,
        classement: classerTaches(
          [
            for (final t in taches())
              if (t['pieceId'] == piece['pieceId'] && t['type'] != 'piece') t,
          ],
          realisations: realisations(),
          enAttente: enAttente.ids,
          nomPiece: (_) => nomPiece,
        ),
        // Une coche encore annulable est forcément la sienne.
        prenom: (id, faites) => enAttente.contient(id) ? monPrenom : prenomMembre(faites[id]?['realiseParId'] as String?),
      ),
    ),
  );
  if (choisies == null || !context.mounted) return;

  final messages = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  final cochees = [
    for (final id in choisies)
      if (!enAttente.dejaFaite(id, realisations())) id,
  ];
  final posee = cochees.isNotEmpty &&
      enAttente.cocherEnsemble([pieceId, ...cochees], realisations: realisations(), enregistrer: () => enregistrer(cochees));
  if (!posee) {
    messages.showSnackBar(const SnackBar(content: Text('Déjà fait aujourd\'hui : rien n\'a été enregistré.')));
    return;
  }
  final nombre = cochees.length == 1 ? '1 tâche cochée' : '${cochees.length} tâches cochées';
  messages.showSnackBar(SnackBar(
    content: Text('« ${piece['nom']} » : $nombre'),
    duration: FaitsEnAttente.delai,
    persist: false,
    action: SnackBarAction(label: 'ANNULER', onPressed: () => enAttente.annuler(pieceId)),
  ));
}

/// Rien n'est coché à l'ouverture. « VALIDER » rend les identifiants cochés ;
/// il reste inactif tant qu'aucune case ne l'est.
class EcranPiece extends StatefulWidget {
  const EcranPiece({super.key, required this.titre, required this.nomPiece, required this.classement, required this.prenom});

  final String titre;
  final String nomPiece;

  /// Les tâches ordinaires de la pièce.
  final ClassementTaches classement;

  /// Prénom de qui a fait une tâche déjà faite aujourd'hui.
  final String? Function(String id, Map<String, Map<String, dynamic>> faitesDuJour) prenom;

  @override
  State<EcranPiece> createState() => _EcranPieceState();
}

class _EcranPieceState extends State<EcranPiece> {
  final Set<String> _cochees = {};

  @override
  Widget build(BuildContext context) {
    final c = widget.classement;
    final sansTache = c.aFaire.isEmpty && c.aVenir.isEmpty && c.fait.isEmpty;
    final rienACocher = c.aFaire.isEmpty && c.aVenir.isEmpty;
    return Scaffold(
      backgroundColor: Palette.papier,
      appBar: AppBar(backgroundColor: Palette.papier, foregroundColor: Palette.encre, elevation: 0),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
                children: [
                  Text(widget.titre, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Palette.encre)),
                  const SizedBox(height: 2),
                  if (widget.nomPiece.isNotEmpty) Text(widget.nomPiece, style: const TextStyle(color: Palette.encreDouce)),
                  const SizedBox(height: 8),
                  if (sansTache)
                    const Text(
                      'Cette pièce n\'a pas encore d\'autre tâche à cocher. Ajoutez-en depuis l\'onglet « Maison » → Gérer la maison.',
                      style: TextStyle(color: Palette.encre),
                    )
                  else ...[
                    ..._groupe('À FAIRE', c.aFaire, _caseACocher),
                    ..._groupe('À VENIR', c.aVenir, _caseACocher),
                    ..._groupe('DÉJÀ FAITES AUJOURD\'HUI', c.fait, _faite),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_cochees.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        rienACocher ? 'Rien à cocher pour l\'instant.' : 'Cochez au moins une tâche.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: Palette.encreDouce),
                      ),
                    ),
                  ElevatedButton(
                    onPressed: _cochees.isEmpty ? null : () => Navigator.of(context).pop({..._cochees}),
                    style: boutonPrincipal(),
                    child: const Text('VALIDER', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _groupe(String titre, List<Map<String, dynamic>> taches, Widget Function(Map<String, dynamic>) ligne) => [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(titre, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Palette.encreFaible)),
        ),
        if (taches.isEmpty) const Text('Aucune', style: TextStyle(color: Palette.encreDouce)),
        for (final t in taches) ligne(t),
      ];

  String _nom(Map<String, dynamic> t) => '${(t['emoji'] as String?) ?? emojiParDefaut}  ${t['nom']}';

  Widget _caseACocher(Map<String, dynamic> t) {
    final id = t['id'] as String;
    final statut = statutTache(t);
    var etat = 'Jamais faite';
    var couleur = Palette.encreDouce;
    if (statut == 'retard') {
      etat = 'En retard de ${joursEntre(t['prochaineEcheance'] as String, dateAujourdhui())} j';
      couleur = Palette.rouge;
    } else if (statut == 'aujourdhui') {
      etat = 'Aujourd\'hui';
    } else if (statut == 'avenir') {
      final jours = joursEntre(dateAujourdhui(), t['prochaineEcheance'] as String);
      etat = jours == 1 ? 'Demain' : 'Dans $jours j';
    }
    return CheckboxListTile(
      key: ValueKey('cocher-$id'),
      value: _cochees.contains(id),
      onChanged: (coche) => setState(() => coche! ? _cochees.add(id) : _cochees.remove(id)),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      activeColor: Palette.encre,
      title: Text(_nom(t), style: const TextStyle(fontWeight: FontWeight.w600, color: Palette.encre)),
      subtitle: Text(etat, style: TextStyle(fontSize: 12, color: couleur)),
    );
  }

  Widget _faite(Map<String, dynamic> t) {
    final par = widget.prenom(t['id'] as String, widget.classement.faitesDuJour);
    return ListTile(
      key: ValueKey('faite-${t['id']}'),
      enabled: false,
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.check, color: Palette.encreFaible),
      title: Text(_nom(t), style: const TextStyle(color: Palette.encreFaible)),
      subtitle: Text(par == null ? 'Fait' : 'Fait par $par', style: const TextStyle(fontSize: 12, color: Palette.encreFaible)),
    );
  }
}
