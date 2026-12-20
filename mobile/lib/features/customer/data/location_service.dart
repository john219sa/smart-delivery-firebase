import 'package:geolocator/geolocator.dart';

class LocationException implements Exception {
  const LocationException(this.message);
  final String message;
  @override
  String toString() => message;
}

typedef LatLng = ({double lat, double lng});

class LocationService {
  /// بيطلب الإذن لو لازم، ويرجّع الموقع الحالي.
  /// بيرمي LocationException برسالة عربي واضحة لو فشل.
  Future<LatLng> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        'خدمة الموقع (GPS) مقفولة، افتحها وجرب تاني',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException('محتاجين إذن الموقع عشان نحدد مكانك');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'إذن الموقع مرفوض نهائياً، فعّله من إعدادات الجهاز أو المتصفح',
      );
    }

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude);
    } catch (_) {
      throw const LocationException('معرفناش نحدد موقعك، جرب تاني');
    }
  }
}
