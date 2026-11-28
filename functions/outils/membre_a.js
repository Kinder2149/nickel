// NICKEL — « membre A » scripté, pour essayer la notification « un membre a
// fait une tâche » (D14) avec UN SEUL téléphone (ou émulateur) B.
// Outil d'essai : ne fait pas partie de l'application.
//
// Il agit sur la VRAIE base, comme l'application : connexion anonyme, et
// uniquement dans une maison jetable qu'il crée lui-même (nom commençant par
// « ESSAI NOTIF »). Il refuse de toucher à toute autre maison.
//
//   cd functions
//   node outils/membre_a.js preparer            -> crée la maison jetable, affiche son code
//   node outils/membre_a.js cocher CODE [n] [s] -> rejoint en « Testeur A », coche n tâches (1 par défaut),
//                                                  s secondes entre deux coches (20 par défaut)
//   node outils/membre_a.js nettoyer CODE       -> supprime la maison jetable et tout son contenu
//
// Chaque lancement est un nouvel appareil anonyme (nouvel identifiant).

const { initializeApp } = require('firebase/app');
const { getAuth, signInAnonymously } = require('firebase/auth');
const {
  getFirestore, collection, doc, getDocs, query, where, limit, writeBatch, setDoc, getDoc, deleteDoc,
} = require('firebase/firestore');
const { dateFrance } = require('../logique');

// Configuration web publique de l'application (la même que public/v2/js/donnees.js).
const app = initializeApp({
  apiKey: 'AIzaSyBGgYQLGKDTAw65TUhHDFjySCMg9oBvEcE',
  authDomain: 'nickel-menage-57692.firebaseapp.com',
  projectId: 'nickel-menage-57692',
  appId: '1:888256690555:web:ae6ce6f0d1688e512665de',
});
const db = getFirestore(app);
const PREFIXE = 'ESSAI NOTIF';
const attendre = (s) => new Promise((r) => setTimeout(r, s * 1000));

async function connecter() {
  return (await signInAnonymously(getAuth(app))).user.uid;
}

async function maisonParCode(code) {
  const res = await getDocs(query(collection(db, 'maisons'), where('codeInvitation', '==', code.toUpperCase()), limit(1)));
  if (res.empty) throw new Error(`Aucune maison avec le code ${code}`);
  const m = res.docs[0];
  if (!String(m.get('nom') || '').startsWith(PREFIXE)) throw new Error(`Refus : « ${m.get('nom')} » n'est pas une maison jetable d'essai.`);
  return m;
}

async function rejoindre(m, uid, prenom) {
  const fiche = doc(db, 'maisons', m.id, 'membres', uid);
  if (!(await getDoc(fiche)).exists()) {
    await setDoc(fiche, { prenom, couleur: '#3b6ea8', rejointLe: new Date().toISOString() });
  }
}

async function preparer() {
  const uid = await connecter();
  const code = Array.from({ length: 6 }, () => 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'[Math.floor(Math.random() * 32)]).join('');
  const maison = doc(collection(db, 'maisons'));
  const lot = writeBatch(db);
  lot.set(maison, { nom: `${PREFIXE} (jetable)`, codeInvitation: code, creeLe: new Date().toISOString() });
  lot.set(doc(db, 'maisons', maison.id, 'membres', uid), { prenom: 'Préparateur', couleur: '#888888', rejointLe: new Date().toISOString() });
  await lot.commit();
  const piece = doc(collection(db, 'maisons', maison.id, 'pieces'));
  const lot2 = writeBatch(db);
  lot2.set(piece, { nom: 'Cuisine', creeLe: new Date().toISOString() });
  for (const nom of ['Vaisselle', 'Plan de travail', 'Poubelle', 'Évier']) {
    lot2.set(doc(collection(db, 'maisons', maison.id, 'taches')), {
      nom, pieceId: piece.id, frequenceJours: 1, produit: '', astuce: '', emoji: '🧹',
      ustensile: '', aEviter: '', fiabilite: '', dureeMinutes: null, prochaineEcheance: null,
    });
  }
  await lot2.commit();
  console.log(`Maison jetable créée : ${maison.id}\nCODE D'INVITATION : ${code}`);
}

async function cocher(code, nombre = 1, pause = 20) {
  const uid = await connecter();
  const m = await maisonParCode(code);
  await rejoindre(m, uid, 'Testeur A');
  const taches = (await getDocs(collection(db, 'maisons', m.id, 'taches'))).docs;
  const jour = dateFrance();
  for (let i = 0; i < nombre; i++) {
    const t = taches[i % taches.length];
    const lot = writeBatch(db);
    lot.set(doc(collection(db, 'maisons', m.id, 'realisations')), {
      tacheId: t.id, realiseParId: uid, dateRealisation: jour, xp: 10, enregistreLe: new Date().toISOString(),
    });
    lot.update(t.ref, { prochaineEcheance: jour });
    await lot.commit();
    console.log(`${new Date().toLocaleTimeString('fr-FR')} : Testeur A a coché « ${t.get('nom')} » (${i + 1}/${nombre})`);
    if (i < nombre - 1) await attendre(pause);
  }
}

async function nettoyer(code) {
  const uid = await connecter();
  const m = await maisonParCode(code);
  await rejoindre(m, uid, 'Nettoyeur');
  for (const nom of ['realisations', 'taches', 'pieces', 'membres']) {
    const docs = (await getDocs(collection(db, 'maisons', m.id, nom))).docs.filter((d) => !(nom === 'membres' && d.id === uid));
    for (const d of docs) await deleteDoc(d.ref);
  }
  await deleteDoc(m.ref);
  await deleteDoc(doc(db, 'maisons', m.id, 'membres', uid));
  const reste = await getDoc(m.ref);
  console.log(reste.exists() ? 'ATTENTION : la maison existe encore' : `Maison ${m.id} supprimée avec tout son contenu.`);
}

const [action, code, n, s] = process.argv.slice(2);
const actions = {
  preparer: () => preparer(),
  cocher: () => cocher(code, Number(n || 1), Number(s || 20)),
  nettoyer: () => nettoyer(code),
};
if (!actions[action]) {
  console.log('Usage : node outils/membre_a.js preparer | cocher CODE [n] [secondes] | nettoyer CODE');
  process.exit(1);
}
actions[action]().then(() => process.exit(0), (e) => { console.error('ERREUR :', e.message); process.exit(1); });
