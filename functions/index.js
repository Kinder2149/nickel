// NICKEL — programme côté serveur (premier du projet, D14, § 33).
//
// Une seule fonction : à chaque nouvelle Réalisation (une tâche cochée),
// prévenir les autres membres de la maison qui ont allumé « Quand un membre
// fait une tâche » sur leur téléphone. Le téléphone de l'auteur n'est
// jamais prévenu.
//
// Coûts maîtrisés : une seule région (europe-west1, à côté de la base
// eur3), au plus 2 instances, mémoire minimale ; si personne n'a allumé
// l'interrupteur dans la maison, la fonction s'arrête après une seule
// lecture.

const { setGlobalOptions } = require('firebase-functions/v2');
const { onDocumentCreated } = require('firebase-functions/v2/firestore');
const logger = require('firebase-functions/logger');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

const L = require('./logique');

setGlobalOptions({ region: 'europe-west1', maxInstances: 2, memory: '256MiB' });
initializeApp();

exports.prevenirMembres = onDocumentCreated(
  'maisons/{maisonId}/realisations/{realisationId}',
  async (event) => {
    const realisation = event.data && event.data.data();
    if (!realisation || !realisation.realiseParId) return;
    // La ligne « Faire la pièce » n'est pas annoncée : les coches du même lot
    // déclenchent chacune leur propre appel.
    if (L.estLignePiece(realisation)) return;
    const { maisonId } = event.params;
    const auteurId = realisation.realiseParId;
    const db = getFirestore();
    const maisonRef = db.collection('maisons').doc(maisonId);

    // 1. Qui, dans cette maison, veut être prévenu ? (cas le plus courant :
    // personne, on s'arrête là.)
    const inscrits = await db.collection('appareils').where('maisons', 'array-contains', maisonId).get();
    const appareils = inscrits.docs
      .map((d) => ({ id: d.id, jeton: d.get('jeton') }))
      .filter((a) => a.id !== auteurId);
    if (appareils.length === 0) return;

    // 2. Membres actuels, nom de la maison, tâche cochée, coches du jour.
    const jour = L.dateFrance();
    const [membres, maison, tache, duJour] = await Promise.all([
      maisonRef.collection('membres').get(),
      maisonRef.get(),
      maisonRef.collection('taches').doc(String(realisation.tacheId || '-')).get(),
      maisonRef.collection('realisations').where('dateRealisation', '==', jour).get(),
    ]);
    const membresIds = new Set(membres.docs.map((d) => d.id));
    const auteur = membres.docs.find((d) => d.id === auteurId);
    if (!auteur) return;

    const { destinataires, horsMaison } = L.trierAppareils(appareils, membresIds, auteurId);

    // Ménage : ce téléphone n'est plus membre de cette maison.
    await Promise.all(horsMaison.map((id) =>
      db.collection('appareils').doc(id).update({ maisons: FieldValue.arrayRemove(maisonId) }).catch(() => {}),
    ));
    if (destinataires.length === 0) return;

    const nombre = Math.max(1, L.compterDuJour(duJour.docs.map((d) => d.data()), auteurId));
    const texte = L.texteNotification(auteur.get('prenom') || 'Quelqu\'un', nombre, (tache.exists && tache.get('nom')) || 'une tâche');
    const messages = destinataires.map((a) => L.construireMessage(a.jeton, {
      maisonId,
      maisonNom: maison.exists ? maison.get('nom') : '',
      auteurId,
      texte,
    }));

    const resultat = await getMessaging().sendEach(messages);

    // Ménage : jetons devenus invalides (application désinstallée…).
    const morts = L.appareilsAJetonMort(destinataires, resultat.responses);
    await Promise.all(morts.map((id) => db.collection('appareils').doc(id).delete().catch(() => {})));

    logger.info('prevenirMembres', {
      maisonId,
      envoyes: resultat.successCount,
      echecs: resultat.failureCount,
      jetonsSupprimes: morts.length,
      horsMaison: horsMaison.length,
    });
  },
);
