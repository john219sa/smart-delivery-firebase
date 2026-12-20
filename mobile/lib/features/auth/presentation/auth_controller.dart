import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_delivery/features/auth/data/auth_repository.dart';
import 'package:smart_delivery/features/auth/domain/app_user.dart';
import 'package:smart_delivery/features/auth/domain/register_data.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthState {
  const AuthState({
    required this.status,
    this.user,
    this.onboardingSeen = false,
  });

  final AuthStatus status;
  final AppUser? user;
  final bool onboardingSeen;

  AuthState copyWith({bool? onboardingSeen}) => AuthState(
    status: status,
    user: user,
    onboardingSeen: onboardingSeen ?? this.onboardingSeen,
  );
}

class AuthController extends Notifier<AuthState> {
  static const _onboardingKey = 'onboarding_seen';

  @override
  AuthState build() {
    Future.microtask(_restoreSession);
    return const AuthState(status: AuthStatus.unknown);
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(_onboardingKey) ?? false;
    final splashDelay = Future<void>.delayed(
      const Duration(milliseconds: 1800),
    );

    AppUser? user;
    final repository = ref.read(authRepositoryProvider);
    try {
      user = await repository.me();
    } catch (_) {
      await repository.logout();
    }

    await splashDelay;
    state = user == null
        ? AuthState(status: AuthStatus.unauthenticated, onboardingSeen: seen)
        : AuthState(
            status: AuthStatus.authenticated,
            user: user,
            onboardingSeen: seen,
          );
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
    state = state.copyWith(onboardingSeen: true);
  }

  Future<void> login({required String email, required String password}) async {
    final user = await ref
        .read(authRepositoryProvider)
        .login(email: email, password: password);
    state = AuthState(
      status: AuthStatus.authenticated,
      user: user,
      onboardingSeen: state.onboardingSeen,
    );
  }

  Future<void> startRegistration(RegisterData data) =>
      ref.read(authRepositoryProvider).startRegistration(data);

  Future<void> resendVerification() =>
      ref.read(authRepositoryProvider).resendVerification();

  Future<void> finishRegistration(RegisterData data) async {
    final user = await ref
        .read(authRepositoryProvider)
        .finishRegistration(data);
    state = AuthState(
      status: AuthStatus.authenticated,
      user: user,
      onboardingSeen: state.onboardingSeen,
    );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = AuthState(
      status: AuthStatus.unauthenticated,
      onboardingSeen: state.onboardingSeen,
    );
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
