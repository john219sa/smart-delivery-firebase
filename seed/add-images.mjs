import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore } from 'firebase-admin/firestore';
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { extname, basename } from 'node:path';

const key = JSON.parse(readFileSync(new URL('./serviceAccountKey.json', import.meta.url)));
initializeApp({ credential: cert(key) });
const db = getFirestore();

const ROOT = new URL('../mobile/assets/images/', import.meta.url);
const EXT = new Set(['.jpg', '.jpeg', '.png', '.webp']);

const slug = (s) =>
  String(s ?? '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '_')
    .replace(/^_+|_+$/g, '');

// بيرجّع Map: اسم-الملف-بدون-امتداد -> 'asset:assets/images/<folder>/<file>'
function scan(folder) {
  const map = new Map();
  const dir = new URL(`${folder}/`, ROOT);
  if (!existsSync(dir)) return map;
  for (const f of readdirSync(dir)) {
    if (!EXT.has(extname(f).toLowerCase())) continue;
    map.set(slug(basename(f, extname(f))), `asset:assets/images/${folder}/${f}`);
  }
  return map;
}

const catImgs = scan('categories');
const restImgs = scan('restaurants');
const dishImgs = scan('dishes');
const bannerImgs = scan('banners');

let updated = 0;

// التصنيفات
const catImageBySlug = new Map();
for (const d of (await db.collection('categories').get()).docs) {
  const k = slug(d.data().nameEn);
  const img = catImgs.get(k);
  if (!img) continue;
  catImageBySlug.set(k, img);
  if (d.data().imageUrl !== img) {
    await d.ref.update({ imageUrl: img });
    updated++;
  }
}

// المطاعم
const restCategorySlug = new Map();
for (const d of (await db.collection('restaurants').get()).docs) {
  const data = d.data();
  restCategorySlug.set(d.id, slug(data.categoryNameEn));
  const img = restImgs.get(slug(data.name));
  if (img && data.coverUrl !== img) {
    await d.ref.update({ coverUrl: img });
    updated++;
  }
}

// الوجبات: صورتها لو موجودة، وإلا صورة التصنيف
for (const d of (await db.collectionGroup('menuItems').get()).docs) {
  const data = d.data();
  const restId = d.ref.parent.parent.id;
  const own = dishImgs.get(slug(data.name));
  const fallback = catImageBySlug.get(restCategorySlug.get(restId));
  const img = own ?? data.imageUrl ?? fallback;
  if (img && data.imageUrl !== img) {
    await d.ref.update({ imageUrl: img });
    updated++;
  }
}

// البانرات: كل صورة في فولدر banners بتبقى بانر
for (const [name, img] of bannerImgs) {
  await db.collection('banners').doc(name).set(
    { title: name.replace(/_/g, ' '), imageUrl: img, isActive: true },
    { merge: true },
  );
  updated++;
}

console.log(`Done, ${updated} updates`);