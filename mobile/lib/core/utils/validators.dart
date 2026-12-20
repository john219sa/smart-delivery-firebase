class Validators {
  Validators._();

  static String? name(String? v) =>
      (v == null || v.trim().length < 3) ? 'الاسم لازم يكون 3 حروف على الأقل' : null;

  static String? email(String? v) {
    final value = v?.trim() ?? '';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'اكتب إيميل صحيح';
  }

  static String? phone(String? v) {
    final ok = RegExp(r'^\+?[0-9]{10,15}$').hasMatch(v?.trim() ?? '');
    return ok ? null : 'اكتب رقم موبايل صحيح (أرقام بس)';
  }

  static String? password(String? v) {
    final value = v ?? '';
    if (value.length < 8) return 'كلمة السر 8 حروف على الأقل';
    if (!RegExp(r'[A-Za-z]').hasMatch(value)) return 'لازم تحتوي على حرف إنجليزي';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'لازم تحتوي على رقم';
    return null;
  }

  static String? required(String? v) =>
      (v == null || v.isEmpty) ? 'الحقل ده مطلوب' : null;
}