import { initializeApp, cert } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { readFileSync } from 'node:fs';
import { categoriesData, restaurantsData } from './data.mjs';

const key = JSON.parse(readFileSync(new URL('./serviceAccountKey.json', import.meta.url)));
initializeApp({ credential: cert(key) });

const auth = getAuth();
const db = getFirestore();
const now = () => FieldValue.serverTimestamp();

const PASSWORD = 'Test1234';
const allDays = [0, 1, 2, 3, 4, 5, 6];

async function ensureUser({ email, fullName, phone, role, referralCode }) {
  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch {
    user = await auth.createUser({
      email,
      password: PASSWORD,
      displayName: fullName,
      emailVerified: true,
    });
  }
  await db.doc(`users/${user.uid}`).set(
    {
      role,
      fullName,
      email,
      phone,
      language: 'ar',
      referralCode,
      avatarUrl: null,
      isActive: true,
      walletBalance: 0,
      loyaltyPoints: 0,
      createdAt: now(),
    },
    { merge: true },
  );
  return user.uid;
}

async function main() {
  await ensureUser({ email: 'admin@waslet.app', fullName: 'Waslet Admin', phone: '+201000000100', role: 'ADMIN', referralCode: 'ADMIN001' });
  const ownerId = await ensureUser({ email: 'owner@waslet.app', fullName: 'Demo Restaurant Owner', phone: '+201000000200', role: 'RESTAURANT', referralCode: 'OWNER001' });
  const driverId = await ensureUser({ email: 'driver@waslet.app', fullName: 'Demo Driver', phone: '+201000000300', role: 'DRIVER', referralCode: 'DRIVER001' });
  await ensureUser({ email: 'customer1@example.com', fullName: 'Demo Customer', phone: '+201000000400', role: 'CUSTOMER', referralCode: 'CUST001' });

  await db.doc(`driverProfiles/${driverId}`).set({
    vehicleType: 'Motorcycle',
    plateNumber: 'ABC 1234',
    licenseUrl: 'seed',
    nationalIdUrl: 'seed',
    approvalStatus: 'APPROVED',
    isOnline: false,
    lat: null,
    lng: null,
    ratingAvg: 0,
  });

  const existing = await db.collection('categories').limit(1).get();
  if (!existing.empty) {
    console.log('Catalog already exists, skipped');
    return;
  }

  const categories = new Map();
  for (const c of categoriesData) {
    const ref = await db.collection('categories').add({ nameAr: c.nameAr, nameEn: c.nameEn, iconUrl: null });
    categories.set(c.nameEn, { id: ref.id, nameAr: c.nameAr, nameEn: c.nameEn });
  }

  for (const r of restaurantsData) {
    const cat = categories.get(r.category);
    const restRef = db.collection('restaurants').doc();
    await restRef.set({
      ownerId,
      categoryId: cat.id,
      categoryNameAr: cat.nameAr,
      categoryNameEn: cat.nameEn,
      name: r.name,
      description: r.description,
      logoUrl: null,
      coverUrl: null,
      approvalStatus: 'APPROVED',
      isOpen: true,
      ratingAvg: r.rating,
      lat: r.lat,
      lng: r.lng,
      deliveryFee: r.fee,
      workingHours: allDays.map((d) => ({ dayOfWeek: d, openTime: '10:00', closeTime: '23:59' })),
      createdAt: now(),
    });

    let sortOrder = 0;
    for (const s of r.sections) {
      const secRef = restRef.collection('menuSections').doc();
      await secRef.set({ name: s.name, sortOrder: sortOrder++ });
      for (const item of s.items) {
        await restRef.collection('menuItems').add({
          sectionId: secRef.id,
          name: item.name,
          description: item.description,
          price: item.price,
          imageUrl: null,
          isAvailable: true,
          extras: item.extras.map((e, i) => ({ id: String(i + 1), name: e.name, price: e.price })),
        });
      }
    }
  }

  await db.collection('coupons').add({ code: 'WELCOME10', discountType: 'PERCENT', discountValue: 10, minOrder: 50, expiresAt: null, isActive: true, restaurantId: null });
  await db.collection('coupons').add({ code: 'SAVE20', discountType: 'FIXED', discountValue: 20, minOrder: 150, expiresAt: null, isActive: true, restaurantId: null });
  await db.collection('banners').add({ title: 'Welcome to Waslet', imageUrl: null, isActive: true });
  await db.collection('banners').add({ title: 'Free delivery weekends', imageUrl: null, isActive: true });

  console.log('Seed completed');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});