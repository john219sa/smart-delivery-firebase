import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.code});

  final String message;
  final String? code;

  static const _arabicMessages = {
    'INVALID_CREDENTIALS': 'الإيميل أو كلمة السر غير صحيحة',
    'USER_EXISTS': 'الإيميل أو رقم الموبايل مسجّل قبل كده',
    'ACCOUNT_SUSPENDED': 'الحساب ده موقوف، تواصل مع الدعم',
    'INVALID_REFERRAL': 'كود الدعوة غير صحيح',
    'RATE_LIMITED': 'محاولات كتير، استنى شوية وحاول تاني',
    'VALIDATION_ERROR': 'البيانات المدخلة غير صحيحة، راجعها وحاول تاني',
  };

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;

    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] is String) {
        final code = data['code'] as String?;
        return ApiException(
          _arabicMessages[code] ?? data['message'] as String,
          code: code,
        );
      }
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.connectionError:
          return ApiException(
            'تعذّر الاتصال بالسيرفر، اتأكد إنه شغال وحاول تاني',
            code: 'NETWORK',
          );
        default:
          break;
      }
    }
    return ApiException('حصل خطأ غير متوقع، حاول تاني', code: 'UNKNOWN');
  }

  @override
  String toString() => message;
}