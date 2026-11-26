import 'package:geolocator/geolocator.dart';

/// A problem the user can fix (GPS off, permission refused...).
class LocationException implements Exception {
  const LocationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Thin wrapper over `geolocator` with Arabic, user-facing errors.
abstract final class LocationService {
  static Future<Position> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        'خدمة الموقع (GPS) متوقفة. فعّلها من إعدادات الجهاز ثم حاول مرة أخرى',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException('لم يتم السماح للتطبيق بالوصول إلى موقعك');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'إذن الموقع محظور. فعّله من إعدادات التطبيق ثم حاول مرة أخرى',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }
}
