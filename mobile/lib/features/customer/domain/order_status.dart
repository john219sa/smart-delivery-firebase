import 'package:material_ui/material_ui.dart';
import 'package:smart_delivery/core/theme/app_colors.dart';

const orderSteps = [
  'PENDING',
  'ACCEPTED',
  'PREPARING',
  'READY',
  'PICKED_UP',
  'ON_THE_WAY',
  'DELIVERED',
];

String statusLabel(String s) => switch (s) {
      'PENDING' => 'في انتظار المطعم',
      'ACCEPTED' => 'المطعم قبل طلبك',
      'PREPARING' => 'جاري تحضير طلبك',
      'READY' => 'طلبك جاهز للاستلام',
      'PICKED_UP' => 'السائق استلم طلبك',
      'ON_THE_WAY' => 'طلبك في الطريق إليك',
      'DELIVERED' => 'تم توصيل طلبك',
      'CANCELLED' => 'تم إلغاء الطلب',
      'REJECTED' => 'المطعم اعتذر عن الطلب',
      _ => s,
    };

String stepTitle(String s) => switch (s) {
      'PENDING' => 'تم إرسال الطلب',
      'ACCEPTED' => 'المطعم قبل الطلب',
      'PREPARING' => 'قيد التحضير',
      'READY' => 'جاهز للاستلام',
      'PICKED_UP' => 'السائق استلم الطلب',
      'ON_THE_WAY' => 'في الطريق إليك',
      'DELIVERED' => 'تم التوصيل',
      _ => s,
    };

IconData statusIcon(String s) => switch (s) {
      'PENDING' => Icons.hourglass_top_rounded,
      'ACCEPTED' => Icons.thumb_up_alt_rounded,
      'PREPARING' => Icons.soup_kitchen_rounded,
      'READY' => Icons.takeout_dining_rounded,
      'PICKED_UP' => Icons.shopping_bag_rounded,
      'ON_THE_WAY' => Icons.two_wheeler_rounded,
      'DELIVERED' => Icons.check_circle_rounded,
      'CANCELLED' || 'REJECTED' => Icons.cancel_rounded,
      _ => Icons.receipt_long_rounded,
    };

Color statusColor(String s) => switch (s) {
      'DELIVERED' => AppColors.success,
      'CANCELLED' || 'REJECTED' => AppColors.error,
      _ => AppColors.primary,
    };

bool isFinalStatus(String s) => s == 'DELIVERED' || s == 'CANCELLED' || s == 'REJECTED';