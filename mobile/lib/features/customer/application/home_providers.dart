import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BannerModel {
  const BannerModel({
    required this.id,
    required this.title,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String imageUrl;
}

class HomeDish {
  const HomeDish({
    required this.id,
    required this.restaurantId,
    required this.restaurantName,
    required this.name,
    required this.price,
    required this.ratingAvg,
    this.categoryEn,
    this.imageUrl,
  });

  final String id;
  final String restaurantId;
  final String restaurantName;
  final String name;
  final double price;
  final double ratingAvg;
  final String? categoryEn;
  final String? imageUrl;
}

/// البانرات الفعّالة اللي ليها صورة (لو مفيش، الرئيسية بتعرض كارت العرض الافتراضي)
final bannersProvider = FutureProvider<List<BannerModel>>((ref) async {
  final snap = await FirebaseFirestore.instance
      .collection('banners')
      .where('isActive', isEqualTo: true)
      .get();

  final list = <BannerModel>[];
  for (final d in snap.docs) {
    final data = d.data();
    final url = data['imageUrl'];
    if (url is! String || url.isEmpty) continue;
    list.add(
      BannerModel(id: d.id, title: '${data['title'] ?? ''}', imageUrl: url),
    );
  }
  return list;
});

/// كل الأطباق المتاحة من المطاعم المعتمدة والمفتوحة، مرتبة بتقييم المطعم
final homeDishesProvider = FutureProvider<List<HomeDish>>((ref) async {
  final db = FirebaseFirestore.instance;
  final results = await Future.wait([
    db
        .collection('restaurants')
        .where('approvalStatus', isEqualTo: 'APPROVED')
        .get(),
    db.collectionGroup('menuItems').get(),
  ]);

  final restaurants = {for (final d in results[0].docs) d.id: d.data()};
  final all = <HomeDish>[];

  for (final d in results[1].docs) {
    final data = d.data();
    final restId = d.reference.parent.parent?.id;
    final rest = restId == null ? null : restaurants[restId];
    if (rest == null) continue;
    if (rest['isOpen'] != true) continue;
    if (data['isAvailable'] == false) continue;

    all.add(
      HomeDish(
        id: d.id,
        restaurantId: restId!,
        restaurantName: '${rest['name'] ?? ''}',
        name: '${data['name'] ?? ''}',
        price: (data['price'] as num?)?.toDouble() ?? 0,
        ratingAvg: (rest['ratingAvg'] as num?)?.toDouble() ?? 0,
        categoryEn: rest['categoryNameEn'] as String?,
        imageUrl: data['imageUrl'] as String?,
      ),
    );
  }

  all.sort((a, b) {
    final c = b.ratingAvg.compareTo(a.ratingAvg);
    return c != 0 ? c : a.name.compareTo(b.name);
  });
  return all;
});

/// أشهر 7 أطباق: من أعلى المطاعم تقييماً (بحد أقصى 3 أطباق من كل مطعم)
final popularDishesProvider = FutureProvider<List<HomeDish>>((ref) async {
  const perRestaurant = 3;
  const limit = 7;

  final all = await ref.watch(homeDishesProvider.future);
  final perCount = <String, int>{};
  final picked = <HomeDish>[];
  for (final dish in all) {
    final c = perCount[dish.restaurantId] ?? 0;
    if (c >= perRestaurant) continue;
    perCount[dish.restaurantId] = c + 1;
    picked.add(dish);
    if (picked.length >= limit) break;
  }
  return picked;
});

/// قسم "كل الأطباق" (بحد أقصى 24)
final allDishesProvider = FutureProvider<List<HomeDish>>((ref) async {
  final all = await ref.watch(homeDishesProvider.future);
  return all.take(24).toList();
});
