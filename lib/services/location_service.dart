import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:logger/logger.dart';

final logger = Logger();

/// Kullanıcının mevcut konumunu alır.
///
/// Adımlar:
/// 1. Konum servislerinin açık olup olmadığını kontrol eder.
/// 2. Konum iznini kontrol eder ve gerekirse ister.
/// 3. İzin verildiyse yüksek doğrulukta konum alır.
/// 4. Her adımda hata veya durumları loglar.
Future<Position?> getCurrentLocation() async {
  // 1️⃣ Konum servisinin açık olup olmadığını kontrol et
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    logger.e('Konum servisleri kapalı. Lütfen açın.');
    return null;
  }

  // 2️⃣ Konum iznini kontrol et
  PermissionStatus permissionStatus = await Permission.location.status;

  if (permissionStatus.isDenied) {
    permissionStatus = await Permission.location.request();
    if (permissionStatus.isDenied) {
      logger.e('Konum izni reddedildi.');
      return null;
    }
  }

  if (permissionStatus.isPermanentlyDenied) {
    logger.e('Konum izni kalıcı olarak reddedildi. Uygulama ayarlarına gidin.');
    // Kullanıcıyı uygulama ayarlarına yönlendir
    await openAppSettings();
    return null;
  }

  // 3️⃣ Konumu al
  try {
    // Yeni önerilen LocationSettings kullanımı
    LocationSettings locationSettings = const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );

    Position position = await Geolocator.getCurrentPosition(
      locationSettings: locationSettings,
    );

    logger.i(
      'Konum alındı: Lat=${position.latitude}, Lon=${position.longitude}',
    );
    return position;
  } catch (e) {
    logger.e('Konum alınırken hata oluştu: $e');
    return null;
  }
}
