import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/core/router/app_router.dart';
import 'package:smart_delivery/core/theme/app_theme.dart';
import 'package:smart_delivery/firebase_options.dart';
import 'package:smart_delivery/core/utils/app_scroll_behavior.dart';

// مفتاح reCAPTCHA v3 للويب (الـ site key). مطلوب بس لما ننشر نسخة الويب (release).
// أثناء التطوير بنستخدم WebDebugProvider ومش محتاجينه.
const _recaptchaSiteKey = 'REPLACE_WITH_RECAPTCHA_V3_SITE_KEY';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // لازم بعد initializeApp وقبل أي استخدام لخدمة Firebase AI Logic
  await FirebaseAppCheck.instance.activate(
    providerWeb: kDebugMode
        ? WebDebugProvider()
        : ReCaptchaV3Provider(_recaptchaSiteKey),
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleDeviceCheckProvider(),
  );

  runApp(const ProviderScope(child: WasletApp()));
}

class WasletApp extends ConsumerWidget {
  const WasletApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'وصلت',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      scrollBehavior: const AppScrollBehavior(),
      routerConfig: router,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
