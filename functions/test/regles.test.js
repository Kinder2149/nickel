// Tests des règles d'accès des jetons de notification (collection
// `appareils`), sur l'émulateur Firestore local (jamais la vraie base).
// Lancer : cd functions && npm run test:regles
// (Java 11+ nécessaire : par exemple JAVA_HOME = le « jbr » d'Android Studio.)
const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { initializeTestEnvironment, assertFails, assertSucceeds } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDoc, deleteDoc, updateDoc } = require('firebase/firestore');

let env;

test.before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-nickel',
    firestore: { rules: fs.readFileSync(path.join(__dirname, '..', '..', 'firestore.rules'), 'utf8') },
  });
});
test.after(async () => { await env.cleanup(); });
test.beforeEach(async () => { await env.clearFirestore(); });

const jeton = { jeton: 'abc', maisons: ['M1'], majLe: '2026-11-28T10:00:00' };

test('chacun écrit son propre jeton', async () => {
  const a = env.authenticatedContext('A').firestore();
  await assertSucceeds(setDoc(doc(a, 'appareils/A'), jeton));
  await assertSucceeds(updateDoc(doc(a, 'appareils/A'), { maisons: ['M1', 'M2'] }));
  await assertSucceeds(deleteDoc(doc(a, 'appareils/A')));
});

test("personne n'écrit ni n'efface le jeton d'un autre", async () => {
  await env.withSecurityRulesDisabled(async (ctx) => { await setDoc(doc(ctx.firestore(), 'appareils/A'), jeton); });
  const b = env.authenticatedContext('B').firestore();
  await assertFails(setDoc(doc(b, 'appareils/A'), jeton));
  await assertFails(deleteDoc(doc(b, 'appareils/A')));
  const anonyme = env.unauthenticatedContext().firestore();
  await assertFails(setDoc(doc(anonyme, 'appareils/A'), jeton));
});

test('personne ne lit un jeton, pas même son propriétaire', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => { await setDoc(doc(ctx.firestore(), 'appareils/A'), jeton); });
  await assertFails(getDoc(doc(env.authenticatedContext('A').firestore(), 'appareils/A')));
  await assertFails(getDoc(doc(env.authenticatedContext('B').firestore(), 'appareils/A')));
});

test('contenu limité : champs connus seulement, jeton texte non vide', async () => {
  const a = env.authenticatedContext('A').firestore();
  await assertFails(setDoc(doc(a, 'appareils/A'), { ...jeton, autre: 1 }));
  await assertFails(setDoc(doc(a, 'appareils/A'), { ...jeton, jeton: '' }));
  await assertFails(setDoc(doc(a, 'appareils/A'), { ...jeton, maisons: 'M1' }));
});

test('les règles existantes ne bougent pas (réalisation au nom de soi seulement)', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'maisons/M1'), { nom: 'Test' });
    await setDoc(doc(ctx.firestore(), 'maisons/M1/membres/A'), { prenom: 'A' });
  });
  const a = env.authenticatedContext('A').firestore();
  await assertSucceeds(setDoc(doc(a, 'maisons/M1/realisations/r1'), { realiseParId: 'A', tacheId: 't' }));
  await assertFails(setDoc(doc(a, 'maisons/M1/realisations/r2'), { realiseParId: 'B', tacheId: 't' }));
  await assertFails(getDoc(doc(env.authenticatedContext('Z').firestore(), 'maisons/M1/realisations/r1')));
});
