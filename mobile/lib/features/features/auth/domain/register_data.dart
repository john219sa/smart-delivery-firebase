import 'package:smart_delivery/features/auth/domain/app_user.dart';

// Data collected on the sign-up screen, sent after phone verification
class RegisterData {
  const RegisterData({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.role,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
  final UserRole role;
}