import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_delivery/features/assistant/data/assistant_service.dart';
import 'package:smart_delivery/features/customer/application/customer_providers.dart';

/// جلسة مساعد جديدة كل ما شاشة الشات تتفتح (بتجيب المنيو الحالي)،
/// وبتتقفل لما الشات يتقفل.
final assistantServiceProvider = Provider.autoDispose<AssistantService>(
  (ref) => AssistantService(ref.watch(customerRepositoryProvider)),
);
