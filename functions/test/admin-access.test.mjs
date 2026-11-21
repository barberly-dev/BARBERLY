import { readFile } from 'node:fs/promises';
import { test, before, after, beforeEach } from 'node:test';
import { fileURLToPath } from 'node:url';
import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { collection, doc, getDoc, getDocs, setDoc, updateDoc } from 'firebase/firestore';

const projectId = 'demo-barberly-rules';
const rulesPath = fileURLToPath(new URL('../../firebase/firestore.rules', import.meta.url));
let env;

before(async () => {
  const rules = await readFile(rulesPath, 'utf8');
  env = await initializeTestEnvironment({ projectId, firestore: { rules } });
});
after(async () => env?.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'admins/owner'), { role: 'owner' });
    await setDoc(doc(db, 'profiles/customer'), { uid: 'customer', role: 'customer' });
    await setDoc(doc(db, 'shops/shop-a'), { ownerId: 'barber', name: 'Shop A' });
    await setDoc(doc(db, 'shops/shop-a/reservations/r1'), { shopId: 'shop-a', status: 'waiting' });
  });
});
const signed = (uid) => env.authenticatedContext(uid, {
  email: uid + '@example.com', email_verified: true,
}).firestore();

test('provisioned owner can read platform-wide profiles, shops and reservations', async () => {
  const db = signed('owner');
  await assertSucceeds(getDocs(collection(db, 'profiles')));
  await assertSucceeds(getDocs(collection(db, 'shops')));
  await assertSucceeds(getDocs(collection(db, 'shops/shop-a/reservations')));
  await assertSucceeds(getDoc(doc(db, 'profiles/customer')));
});

test('admin record with a non-owner role does not grant platform access', async () => {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'admins/limited'), { role: 'staff' });
  });
  await assertFails(getDocs(collection(signed('limited'), 'profiles')));
});

test('ordinary users cannot read platform-wide data', async () => {
  const db = signed('customer');
  await assertFails(getDocs(collection(db, 'profiles')));
  await assertFails(getDocs(collection(db, 'shops')));
  await assertFails(getDoc(doc(db, 'shops/shop-a')));
});

test('admin access remains read-only and cannot be self-granted', async () => {
  const admin = signed('owner');
  const user = signed('customer');
  await assertFails(updateDoc(doc(admin, 'shops/shop-a'), { status: 'closed' }));
  await assertFails(updateDoc(doc(admin, 'profiles/customer'), { role: 'barber' }));
  await assertFails(setDoc(doc(user, 'admins/customer'), { role: 'owner' }));
});
