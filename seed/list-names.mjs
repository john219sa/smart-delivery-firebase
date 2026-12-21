import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { readFileSync } from 'node:fs';

const key = JSON.parse(readFileSync(new URL('./serviceAccountKey.json', import.meta.url)));
initializeApp({ credential: cert(key) });
const db = getFirestore();

const slug = (s) =>
  String(s ?? '').toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_+|_+$/g, '');

console.log('--- categories ---');
for (const d of (await db.collection('categories').get()).docs) {
  console.log(slug(d.data().nameEn), '<-', d.data().nameAr);
}
console.log('--- restaurants ---');
for (const d of (await db.collection('restaurants').get()).docs) {
  console.log(slug(d.data().name), '<-', d.data().name);
}
console.log('--- dishes ---');
for (const d of (await db.collectionGroup('menuItems').get()).docs) {
  console.log(slug(d.data().name), '<-', d.data().name);
}