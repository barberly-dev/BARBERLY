import { readFile } from 'node:fs/promises';
import { test, before, after, beforeEach } from 'node:test';
import { fileURLToPath } from 'node:url';
import {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} from '@firebase/rules-unit-testing';
import {
  collection,
  doc,
  getDoc,
  getDocs,
  setDoc,
  updateDoc,
  serverTimestamp,
} from 'firebase/firestore';

const projectId = 'demo-barberly-rules';
const rulesPath = fileURLToPath(new URL('../../firebase/firestore.rules', import.meta.url));
let testEnv;

before(async () => {
  const rules = await readFile(rulesPath, 'utf8');
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: { rules },
  });
});

after(async () => {
  await testEnv?.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'shops/shop-a'), { ownerId: 'barber-1', name: 'Shop A' });
    await setDoc(doc(db, 'shops/shop-a/members/barber-1'), { uid: 'barber-1', role: 'owner' });
    await setDoc(doc(db, 'shops/shop-a/members/customer-1'), { uid: 'customer-1', role: 'customer' });
    await setDoc(doc(db, 'shops/shop-a/reservations/res-customer-1'), {
      shopId: 'shop-a', customerId: 'customer-1', status: 'waiting',
    });
    await setDoc(doc(db, 'shops/shop-a/reservations/res-customer-2'), {
      shopId: 'shop-a', customerId: 'customer-2', status: 'waiting',
    });
    await setDoc(doc(db, 'activeReservations/customer-1'), {
      shopId: 'shop-a', reservationId: 'res-customer-1', customerId: 'customer-1',
    });
    await setDoc(doc(db, 'invitations/private-token'), { shopId: 'shop-a', used: false });
  });
});

function signedIn(uid) {
  return testEnv.authenticatedContext(uid, {
    email: `${uid}@example.com`,
    email_verified: true,
  }).firestore();
}

function signedInUnverified(uid) {
  return testEnv.authenticatedContext(uid, {
    email: `${uid}@example.com`,
    email_verified: false,
  }).firestore();
}

function profile(uid, phoneNumber = '+213551234567') {
  return {
    uid,
    displayName: 'Test User',
    email: `${uid}@example.com`,
    phoneNumber,
    role: 'customer',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  };
}

test('a user can create and update only their own limited profile fields', async () => {
  const alice = signedIn('alice');
  await assertSucceeds(setDoc(doc(alice, 'profiles/alice'), profile('alice')));
  await assertSucceeds(updateDoc(doc(alice, 'profiles/alice'), {
    displayName: 'Alice Updated',
    updatedAt: serverTimestamp(),
  }));
  await assertFails(setDoc(doc(alice, 'profiles/bob'), profile('bob')));
  await assertFails(updateDoc(doc(alice, 'profiles/alice'), { role: 'barber' }));
  await assertFails(getDoc(doc(alice, 'profiles/bob')));
  const unverified = signedInUnverified('unverified');
  await assertFails(setDoc(doc(unverified, 'profiles/unverified'), profile('unverified')));
});

test('shop documents are readable only by current members', async () => {
  await assertSucceeds(getDoc(doc(signedIn('customer-1'), 'shops/shop-a')));
  await assertFails(getDoc(doc(signedIn('outsider'), 'shops/shop-a')));
  await assertFails(getDocs(collection(signedIn('outsider'), 'shops')));
});

test('customers can read only their own reservation; only staff can list the queue', async () => {
  const customer = signedIn('customer-1');
  const barber = signedIn('barber-1');
  await assertSucceeds(getDoc(doc(customer, 'shops/shop-a/reservations/res-customer-1')));
  await assertFails(getDoc(doc(customer, 'shops/shop-a/reservations/res-customer-2')));
  await assertFails(getDocs(collection(customer, 'shops/shop-a/reservations')));
  await assertSucceeds(getDocs(collection(barber, 'shops/shop-a/reservations')));
});

test('clients cannot mutate trusted shop, membership, reservation or queue records', async () => {
  const customer = signedIn('customer-1');
  const barber = signedIn('barber-1');

  await assertFails(updateDoc(doc(customer, 'shops/shop-a'), { status: 'closed' }));
  await assertFails(setDoc(doc(customer, 'shops/shop-a/members/forged-owner'), {
    uid: 'forged-owner',
    role: 'owner',
  }));
  await assertFails(updateDoc(
    doc(customer, 'shops/shop-a/reservations/res-customer-1'),
    { status: 'completed' },
  ));
  await assertFails(setDoc(doc(barber, 'shops/shop-a/reservations/forged'), {
    shopId: 'shop-a',
    customerId: 'barber-1',
    status: 'waiting',
  }));
  await assertFails(setDoc(doc(customer, 'activeReservations/customer-1'), {
    shopId: 'shop-a',
    reservationId: 'forged',
    customerId: 'customer-1',
  }));
});

test('active reservation reads and private invitations remain protected', async () => {
  await assertSucceeds(getDoc(doc(signedIn('customer-1'), 'activeReservations/customer-1')));
  await assertFails(getDoc(doc(signedIn('outsider'), 'activeReservations/customer-1')));
  await assertSucceeds(getDoc(doc(signedIn('barber-1'), 'activeReservations/customer-1')));
  await assertFails(getDoc(doc(signedIn('customer-1'), 'invitations/private-token')));
  await assertFails(setDoc(doc(signedIn('customer-1'), 'invitations/forged'), { shopId: 'shop-a' }));
});
