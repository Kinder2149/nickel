// NICKEL — logique pure de la notification « un membre a fait une tâche »
// (D14, PROJET_CONTEXTE.md § 33). Sans accès à Firebase : testée par
// `npm test` (test/logique.test.js).

/** La date du jour du foyer, « AAAA-MM-JJ », à l'heure de France (pas UTC :
 * une coche à 0 h 30 en France compte pour le nouveau jour). */
function dateFrance(instant = new Date()) {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Europe/Paris',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(instant);
}

/** « Sam a fait 3 tâches aujourd'hui, dernière : Aspirateur ». */
function texteNotification(prenom, nombre, derniereTache) {
  const taches = nombre > 1 ? 'tâches' : 'tâche';
  return `${prenom} a fait ${nombre} ${taches} aujourd'hui, dernière : ${derniereTache}`;
}

/** La ligne « Faire la pièce » (§ 35) : ni annoncée, ni comptée comme une
 * tâche. Même règle que `estLignePiece` dans l'application. */
function estLignePiece(realisation) {
  return realisation.type === 'piece';
}

/** Nombre de tâches faites aujourd'hui par l'auteur, parmi les réalisations
 * du jour de la maison (la coche qui déclenche l'envoi en fait partie). */
function compterDuJour(realisationsDuJour, auteurId) {
  return realisationsDuJour.filter((r) => r.realiseParId === auteurId && !estLignePiece(r)).length;
}

/** Trie les téléphones inscrits pour cette maison :
 * - l'auteur de la coche n'est jamais prévenu ;
 * - un téléphone dont le profil n'est plus membre (parti, retiré, ou
 *   identifiant changé après une réinstallation) n'est pas prévenu, et la
 *   maison est retirée de sa liste. */
function trierAppareils(appareils, membresIds, auteurId) {
  const destinataires = [];
  const horsMaison = [];
  for (const appareil of appareils) {
    if (appareil.id === auteurId) continue;
    if (!membresIds.has(appareil.id)) {
      horsMaison.push(appareil.id);
      continue;
    }
    if (typeof appareil.jeton === 'string' && appareil.jeton) destinataires.push(appareil);
  }
  return { destinataires, horsMaison };
}

/** Le message envoyé à un téléphone. L'étiquette (tag) est la même pour une
 * maison et un auteur : chaque nouvelle coche remplace la notification
 * précédente au lieu d'en empiler une de plus. */
function construireMessage(jeton, { maisonId, maisonNom, auteurId, texte }) {
  return {
    token: jeton,
    notification: { title: maisonNom || 'Nickel', body: texte },
    android: {
      priority: 'high',
      notification: {
        tag: `${maisonId}-${auteurId}`,
        channelId: 'nickel-membres',
      },
    },
  };
}

const CODES_JETON_MORT = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
]);

/** Les téléphones dont le jeton n'est plus valable (application
 * désinstallée, données effacées) : leur inscription est supprimée. */
function appareilsAJetonMort(destinataires, reponses) {
  const morts = [];
  reponses.forEach((reponse, i) => {
    if (!reponse.success && reponse.error && CODES_JETON_MORT.has(reponse.error.code)) {
      morts.push(destinataires[i].id);
    }
  });
  return morts;
}

module.exports = {
  dateFrance,
  texteNotification,
  estLignePiece,
  compterDuJour,
  trierAppareils,
  construireMessage,
  appareilsAJetonMort,
};
