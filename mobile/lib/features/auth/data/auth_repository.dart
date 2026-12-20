import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/network/api_exception.dart';
import 'package:smart_delivery/features/auth/domain/app_user.dart';
import 'package:smart_delivery/features/auth/domain/register_data.dart';

class AuthRepository {
  AuthRepository(this._auth, this._db);

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user!;
      if (!user.emailVerified) {
        await user.sendEmailVerification();
        await _auth.signOut();
        throw ApiException(
          'أكّد بريدك الإلكتروني الأول، بعتنالك رابط جديد',
          code: 'EMAIL_NOT_VERIFIED',
        );
      }
      return await me();
    } catch (e) {
      throw _map(e);
    }
  }

  /// الخطوة 1 من التسجيل: إنشاء الحساب وإرسال رابط التأكيد
  Future<void> startRegistration(RegisterData data) async {
    try {
      User user;
      try {
        final cred = await _auth.createUserWithEmailAndPassword(
          email: data.email.trim(),
          password: data.password,
        );
        user = cred.user!;
        await user.updateDisplayName(data.fullName);
      } on FirebaseAuthException catch (e) {
        if (e.code != 'email-already-in-use') rethrow;
        // الحساب اتعمل قبل كده ومتأكدش، نحاول ندخل بيه
        try {
          final cred = await _auth.signInWithEmailAndPassword(
            email: data.email.trim(),
            password: data.password,
          );
          user = cred.user!;
        } on FirebaseAuthException {
          throw ApiException(
            'الإيميل أو رقم الموبايل مسجّل قبل كده',
            code: 'USER_EXISTS',
          );
        }
        if (user.emailVerified) {
          await _auth.signOut();
          throw ApiException(
            'الإيميل أو رقم الموبايل مسجّل قبل كده',
            code: 'USER_EXISTS',
          );
        }
      }
      await user.sendEmailVerification();
    } catch (e) {
      throw _map(e);
    }
  }

  Future<void> resendVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw ApiException('ابدأ التسجيل من الأول', code: 'UNAUTHENTICATED');
      }
      await user.sendEmailVerification();
    } catch (e) {
      throw _map(e);
    }
  }

  /// الخطوة 2: بعد ما المستخدم يضغط الرابط، نتأكد وننشئ بياناته
  Future<AppUser> finishRegistration(RegisterData data) async {
    try {
      final current = _auth.currentUser;
      if (current == null) {
        throw ApiException('ابدأ التسجيل من الأول', code: 'UNAUTHENTICATED');
      }
      await current.reload();
      final user = _auth.currentUser!;
      if (!user.emailVerified) {
        throw ApiException(
          'لسه ما أكدتش البريد، افتح الرابط اللي وصلك وحاول تاني',
          code: 'EMAIL_NOT_VERIFIED',
        );
      }
      await user.getIdToken(true);

      final doc = _db.doc('users/${user.uid}');
      final snap = await doc.get();
      if (!snap.exists) {
        await doc.set({
          'role': data.role.apiValue,
          'fullName': data.fullName,
          'email': data.email.trim(),
          'phone': data.phone,
          'language': 'ar',
          'referralCode': user.uid.substring(0, 8).toUpperCase(),
          'avatarUrl': null,
          'isActive': true,
          'walletBalance': 0,
          'loyaltyPoints': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return await me();
    } catch (e) {
      throw _map(e);
    }
  }

  Future<AppUser> me() async {
    try {
      // بيستنى Firebase يستعيد الجلسة (مهم على الويب)
      final user = await _auth.authStateChanges().first;
      if (user == null) {
        throw ApiException('مفيش مستخدم مسجّل', code: 'UNAUTHENTICATED');
      }
      final snap = await _db.doc('users/${user.uid}').get();
      if (!snap.exists) {
        throw ApiException('بيانات الحساب مش موجودة', code: 'NO_PROFILE');
      }
      final data = snap.data()!;
      if (data['isActive'] == false) {
        await _auth.signOut();
        throw ApiException(
          'الحساب ده موقوف، تواصل مع الدعم',
          code: 'ACCOUNT_SUSPENDED',
        );
      }
      return AppUser.fromJson({...data, 'id': user.uid});
    } catch (e) {
      throw _map(e);
    }
  }

  Future<void> logout() => _auth.signOut();

  ApiException _map(Object e) {
    if (e is ApiException) return e;
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return ApiException(
            'الإيميل أو كلمة السر غير صحيحة',
            code: 'INVALID_CREDENTIALS',
          );
        case 'invalid-email':
          return ApiException('الإيميل مكتوب غلط', code: 'VALIDATION_ERROR');
        case 'email-already-in-use':
          return ApiException(
            'الإيميل أو رقم الموبايل مسجّل قبل كده',
            code: 'USER_EXISTS',
          );
        case 'weak-password':
          return ApiException(
            'كلمة السر ضعيفة، استخدم 6 حروف على الأقل',
            code: 'VALIDATION_ERROR',
          );
        case 'too-many-requests':
          return ApiException(
            'محاولات كتير، استنى شوية وحاول تاني',
            code: 'RATE_LIMITED',
          );
        case 'user-disabled':
          return ApiException(
            'الحساب ده موقوف، تواصل مع الدعم',
            code: 'ACCOUNT_SUSPENDED',
          );
        case 'network-request-failed':
          return ApiException(
            'مفيش اتصال بالإنترنت، حاول تاني',
            code: 'NETWORK',
          );
      }
    }
    if (e is FirebaseException && e.code == 'permission-denied') {
      return ApiException('مفيش صلاحية للعملية دي', code: 'PERMISSION_DENIED');
    }
    return ApiException('حصل خطأ غير متوقع، حاول تاني', code: 'UNKNOWN');
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(FirebaseAuth.instance, FirebaseFirestore.instance),
);
