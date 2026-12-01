// Tests de la logique de la notification « un membre a fait une tâche ».
// Lancer : cd functions && npm test
const test = require('node:test');
const assert = require('node:assert/strict');
const L = require('../logique');

test('date du foyer en France, pas en UTC', () => {
  // 23 h 30 UTC le 28/11 = 0 h 30 le 29/11 à Paris (hiver, UTC+1).
  assert.equal(L.dateFrance(new Date('2026-11-28T23:30:00Z')), '2026-11-29');
  // 22 h 30 UTC le 30/06 = 0 h 30 le 01/07 à Paris (été, UTC+2).
  assert.equal(L.dateFrance(new Date('2026-06-30T22:30:00Z')), '2026-07-01');
  assert.equal(L.dateFrance(new Date('2026-11-28T10:00:00Z')), '2026-11-28');
});

test('texte : singulier, pluriel, dernière tâche', () => {
  assert.equal(L.texteNotification('Sam', 1, 'Aspirateur'), "Sam a fait 1 tâche aujourd'hui, dernière : Aspirateur");
  assert.equal(L.texteNotification('Yo', 3, 'Vaisselle'), "Yo a fait 3 tâches aujourd'hui, dernière : Vaisselle");
});

test('N = les tâches du jour de l\'auteur seulement', () => {
  const duJour = [
    { realiseParId: 'A' }, { realiseParId: 'B' }, { realiseParId: 'A' }, { realiseParId: 'A' },
  ];
  assert.equal(L.compterDuJour(duJour, 'A'), 3);
  assert.equal(L.compterDuJour(duJour, 'B'), 1);
});

test('la ligne « pièce » n\'est ni annoncée ni comptée', () => {
  const lot = [
    { realiseParId: 'A', tacheId: 'evier' },
    { realiseParId: 'A', tacheId: 'sol' },
    { realiseParId: 'A', tacheId: 'cuisine', type: 'piece' },
  ];
  // index.js s'arrête sur cette ligne : elle n'est donc jamais la « dernière ».
  assert.deepEqual(lot.filter((r) => !L.estLignePiece(r)).map((r) => r.tacheId), ['evier', 'sol']);
  assert.equal(L.compterDuJour(lot, 'A'), 2);
});

test("l'auteur n'est jamais prévenu ; un non-membre est retiré", () => {
  const appareils = [
    { id: 'A', jeton: 'jA' }, // l'auteur
    { id: 'B', jeton: 'jB' },
    { id: 'C', jeton: 'jC' }, // n'est plus membre
    { id: 'D', jeton: '' }, // pas de jeton
  ];
  const { destinataires, horsMaison } = L.trierAppareils(appareils, new Set(['A', 'B', 'D']), 'A');
  assert.deepEqual(destinataires.map((a) => a.id), ['B']);
  assert.deepEqual(horsMaison, ['C']);
});

test('une notification par auteur et par maison : même étiquette, remplacée', () => {
  const m1 = L.construireMessage('jB', { maisonId: 'M', maisonNom: 'Chez nous', auteurId: 'A', texte: 't1' });
  const m2 = L.construireMessage('jB', { maisonId: 'M', maisonNom: 'Chez nous', auteurId: 'A', texte: 't2' });
  const autre = L.construireMessage('jB', { maisonId: 'M', maisonNom: 'Chez nous', auteurId: 'Z', texte: 't3' });
  assert.equal(m1.android.notification.tag, m2.android.notification.tag);
  assert.notEqual(m1.android.notification.tag, autre.android.notification.tag);
  assert.equal(m1.notification.title, 'Chez nous');
  assert.equal(m2.notification.body, 't2');
  assert.equal(m1.android.notification.channelId, 'nickel-membres');
  assert.equal(m1.token, 'jB');
});

test('jetons morts repérés, autres erreurs ignorées', () => {
  const dest = [{ id: 'B' }, { id: 'C' }, { id: 'D' }];
  const reponses = [
    { success: true },
    { success: false, error: { code: 'messaging/registration-token-not-registered' } },
    { success: false, error: { code: 'messaging/internal-error' } },
  ];
  assert.deepEqual(L.appareilsAJetonMort(dest, reponses), ['C']);
});
