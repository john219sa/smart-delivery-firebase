import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_delivery/core/widgets/role_shell.dart';
import 'package:smart_delivery/features/auth/domain/register_data.dart';
import 'package:smart_delivery/features/auth/presentation/auth_controller.dart';
import 'package:smart_delivery/features/auth/presentation/login_screen.dart';
import 'package:smart_delivery/features/auth/presentation/verify_email_screen.dart';
import 'package:smart_delivery/features/auth/presentation/register_screen.dart';
import 'package:smart_delivery/features/customer/presentation/cart_screen.dart';
import 'package:smart_delivery/features/customer/presentation/checkout_screen.dart';
import 'package:smart_delivery/features/customer/presentation/customer_shell.dart';
import 'package:smart_delivery/features/customer/presentation/favorites_screen.dart';
import 'package:smart_delivery/features/customer/presentation/home_screen.dart';
import 'package:smart_delivery/features/customer/presentation/order_tracking_screen.dart';
import 'package:smart_delivery/features/customer/presentation/orders_screen.dart';
import 'package:smart_delivery/features/customer/presentation/profile_screen.dart';
import 'package:smart_delivery/features/customer/presentation/restaurant_screen.dart';
import 'package:smart_delivery/features/onboarding/onboarding_screen.dart';
import 'package:smart_delivery/features/partner/presentation/driver/driver_earnings_screen.dart';
import 'package:smart_delivery/features/partner/presentation/driver/driver_gate.dart';
import 'package:smart_delivery/features/partner/presentation/driver/driver_home_screen.dart';
import 'package:smart_delivery/features/partner/presentation/driver/driver_profile_screen.dart';
import 'package:smart_delivery/features/partner/presentation/restaurant/restaurant_dashboard_screen.dart';
import 'package:smart_delivery/features/partner/presentation/restaurant/restaurant_gate.dart';
import 'package:smart_delivery/features/partner/presentation/restaurant/restaurant_menu_screen.dart';
import 'package:smart_delivery/features/partner/presentation/restaurant/restaurant_orders_screen.dart';
import 'package:smart_delivery/features/splash/splash_screen.dart';
import 'package:smart_delivery/features/admin/presentation/admin_applications_screen.dart';
import 'package:smart_delivery/features/admin/presentation/admin_categories_screen.dart';
import 'package:smart_delivery/features/admin/presentation/admin_coupons_screen.dart';
import 'package:smart_delivery/features/admin/presentation/admin_dashboard_screen.dart';
import 'package:smart_delivery/features/admin/presentation/admin_more_screen.dart';
import 'package:smart_delivery/features/admin/presentation/admin_tickets_screen.dart';
import 'package:smart_delivery/features/admin/presentation/admin_users_screen.dart';
import 'package:smart_delivery/features/customer/presentation/addresses_screen.dart';

const _restaurantTabs = [
  RoleTab(Icons.receipt_long_rounded, 'الطلبات'),
  RoleTab(Icons.restaurant_menu_rounded, 'المنيو'),
  RoleTab(Icons.dashboard_rounded, 'لوحتي'),
];

const _driverTabs = [
  RoleTab(Icons.two_wheeler_rounded, 'الطلبات'),
  RoleTab(Icons.payments_rounded, 'الأرباح'),
  RoleTab(Icons.person_rounded, 'حسابي'),
];

const _adminTabs = [
  RoleTab(Icons.dashboard_rounded, 'الرئيسية'),
  RoleTab(Icons.verified_user_rounded, 'الموافقات'),
  RoleTab(Icons.people_alt_rounded, 'المستخدمين'),
  RoleTab(Icons.grid_view_rounded, 'المزيد'),
];

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run the redirect whenever the login state changes
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(authControllerProvider, (previous, next) => refresh.value++);

  String? redirect(BuildContext context, GoRouterState state) {
    final auth = ref.read(authControllerProvider);
    final location = state.matchedLocation;

    if (auth.status == AuthStatus.unknown) {
      return location == '/splash' ? null : '/splash';
    }

    if (auth.status == AuthStatus.authenticated) {
      final home = auth.user!.role.homePath;
      return location.startsWith(home) ? null : home;
    }

    // Not logged in
    if (location == '/splash') {
      return auth.onboardingSeen ? '/login' : '/onboarding';
    }
    const publicRoutes = ['/onboarding', '/login', '/register', '/otp'];
    return publicRoutes.contains(location) ? null : '/login';
  }

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: redirect,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final data = state.extra as RegisterData?;
          return data == null
              ? const LoginScreen()
              : VerifyEmailScreen(data: data);
        },
      ),

      // ---------------- Customer ----------------
      GoRoute(
        path: '/customer',
        redirect: (context, state) => '/customer/home',
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            CustomerShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/favorites',
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/orders',
                builder: (context, state) => const OrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customer/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/customer/restaurant/:id',
        builder: (context, state) =>
            RestaurantScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/customer/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/customer/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/customer/addresses',
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        path: '/customer/order/:id',
        builder: (context, state) =>
            OrderTrackingScreen(id: state.pathParameters['id']!),
      ),

      // ---------------- Restaurant ----------------
      GoRoute(
        path: '/restaurant',
        redirect: (context, state) => '/restaurant/orders',
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => RestaurantGate(
          child: RoleShell(navigationShell: shell, tabs: _restaurantTabs),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/restaurant/orders',
                builder: (context, state) => const RestaurantOrdersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/restaurant/menu',
                builder: (context, state) => const RestaurantMenuScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/restaurant/dashboard',
                builder: (context, state) => const RestaurantDashboardScreen(),
              ),
            ],
          ),
        ],
      ),

      // ---------------- Driver ----------------
      GoRoute(path: '/driver', redirect: (context, state) => '/driver/home'),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => DriverGate(
          child: RoleShell(navigationShell: shell, tabs: _driverTabs),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/driver/home',
                builder: (context, state) => const DriverHomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/driver/earnings',
                builder: (context, state) => const DriverEarningsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/driver/profile',
                builder: (context, state) => const DriverProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // ---------------- Admin ----------------
      GoRoute(path: '/admin', redirect: (context, state) => '/admin/dashboard'),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) =>
            RoleShell(navigationShell: shell, tabs: _adminTabs),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/dashboard',
                builder: (context, state) => const AdminDashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/applications',
                builder: (context, state) => const AdminApplicationsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/users',
                builder: (context, state) => const AdminUsersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/admin/more',
                builder: (context, state) => const AdminMoreScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/admin/categories',
        builder: (context, state) => const AdminCategoriesScreen(),
      ),
      GoRoute(
        path: '/admin/coupons',
        builder: (context, state) => const AdminCouponsScreen(),
      ),
      GoRoute(
        path: '/admin/tickets',
        builder: (context, state) => const AdminTicketsScreen(),
      ),
    ],
  );
});
