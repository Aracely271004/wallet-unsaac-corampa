// Reto 1 (Sesión 9): pruebas automáticas de firestore.rules.
//
// Corren contra el emulador de Firestore, nunca contra producción: el
// proyecto «demo-…» no existe en la nube y el emulador lo trata como local.
//
// Instalar las dependencias (una vez):
//   cd firestore-tests; npm install; cd ..
// Desde la raíz del repositorio (emulador en el puerto 8085, ver firebase.json):
//   firebase emulators:exec --only firestore --project demo-wallet-unsaac "node --test firestore-tests/rules.test.mjs"
import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  Timestamp,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';

const ALICE = 'alice';
const BOB = 'bob';
const TX = (uid, id = 'tx-1') => `users/${uid}/transactions/${id}`;

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-wallet-unsaac',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

after(async () => {
  await env?.cleanup();
});

beforeEach(async () => {
  await env.clearFirestore();
});

/** Firestore de un usuario con sesión. */
const db = (uid) => env.authenticatedContext(uid).firestore();

/** Movimiento como lo escribe la app (Sesión 5, Reto 3). */
const validTx = (uid) => ({
  title: 'Almuerzo',
  category: 'Alimentación',
  amount: 12.5,
  type: 'expense',
  date: Timestamp.fromDate(new Date('2026-12-07T12:00:00Z')),
  createdBy: uid,
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
});

/** Siembra un movimiento sin pasar por las reglas. */
async function seed(uid, id = 'tx-1') {
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), TX(uid, id)), {
      title: 'Sueldo',
      category: 'Ingreso extra',
      amount: 400,
      type: 'income',
      date: Timestamp.now(),
      createdBy: uid,
      createdAt: Timestamp.now(),
      updatedAt: Timestamp.now(),
    });
  });
}

// ---------- Lectura ----------

test('la dueña lee sus movimientos', async () => {
  await seed(ALICE);
  await assertSucceeds(getDoc(doc(db(ALICE), TX(ALICE))));
});

test('otro usuario no lee movimientos ajenos', async () => {
  await seed(ALICE);
  await assertFails(getDoc(doc(db(BOB), TX(ALICE))));
});

test('sin sesión no se lee nada', async () => {
  await seed(ALICE);
  const anonymous = env.unauthenticatedContext().firestore();
  await assertFails(getDoc(doc(anonymous, TX(ALICE))));
});

// ---------- Alta ----------

test('crea un movimiento válido', async () => {
  await assertSucceeds(setDoc(doc(db(ALICE), TX(ALICE, 'tx-2')), validTx(ALICE)));
});

test('no escribe en la ruta de otro usuario', async () => {
  await assertFails(setDoc(doc(db(BOB), TX(ALICE, 'tx-2')), validTx(BOB)));
});

test('rechaza un tipo desconocido', async () => {
  await assertFails(
    setDoc(doc(db(ALICE), TX(ALICE, 'tx-2')), { ...validTx(ALICE), type: 'otro' }),
  );
});

test('rechaza un monto que no es positivo', async () => {
  await assertFails(
    setDoc(doc(db(ALICE), TX(ALICE, 'tx-2')), { ...validTx(ALICE), amount: -5 }),
  );
});

test('rechaza campos que no están en el modelo', async () => {
  await assertFails(
    setDoc(doc(db(ALICE), TX(ALICE, 'tx-2')), { ...validTx(ALICE), admin: true }),
  );
});

test('rechaza una autoría falsificada', async () => {
  await assertFails(
    setDoc(doc(db(ALICE), TX(ALICE, 'tx-2')), { ...validTx(ALICE), createdBy: BOB }),
  );
});

// ---------- Actualización ----------

test('el borrado lógico es una actualización válida', async () => {
  await seed(ALICE);
  await assertSucceeds(
    updateDoc(doc(db(ALICE), TX(ALICE)), {
      deletedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }),
  );
});

test('una actualización no puede cambiar la autoría', async () => {
  await seed(ALICE);
  await assertFails(
    updateDoc(doc(db(ALICE), TX(ALICE)), {
      createdBy: BOB,
      updatedAt: serverTimestamp(),
    }),
  );
});

// ---------- Documento del usuario (hallazgo S-1) ----------

test('no se escribe el documento del usuario', async () => {
  await assertFails(setDoc(doc(db(ALICE), `users/${ALICE}`), { plan: 'premium' }));
});
