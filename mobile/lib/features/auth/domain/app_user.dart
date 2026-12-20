enum UserRole {
  customer,
  restaurant,
  driver,
  admin;

  static UserRole fromApi(String value) => switch (value) {
        'RESTAURANT' => UserRole.restaurant,
        'DRIVER' => UserRole.driver,
        'ADMIN' => UserRole.admin,
        _ => UserRole.customer,
      };

  String get apiValue => name.toUpperCase();

  String get homePath => '/$name';

  String get label => switch (this) {
        UserRole.customer => 'عميل',
        UserRole.restaurant => 'مطعم',
        UserRole.driver => 'سائق',
        UserRole.admin => 'أدمن',
      };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.role,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.language,
    required this.referralCode,
    this.avatarUrl,
  });

  final String id;
  final UserRole role;
  final String fullName;
  final String email;
  final String phone;
  final String language;
  final String referralCode;
  final String? avatarUrl;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String,
        role: UserRole.fromApi(json['role'] as String),
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        phone: json['phone'] as String,
        language: (json['language'] as String?) ?? 'ar',
        referralCode: (json['referralCode'] as String?) ?? '',
        avatarUrl: json['avatarUrl'] as String?,
      );
}