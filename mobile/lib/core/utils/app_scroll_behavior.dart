import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/widgets.dart';

/// بيخلي السحب الأفقي يشتغل بالماوس على الويب، مش باللمس بس
class AppScrollBehavior extends ScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.trackpad,
  };
}
