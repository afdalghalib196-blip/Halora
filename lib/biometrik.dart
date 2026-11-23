import 'package:local_auth/local_auth.dart';

class Biometrik {
  static final _auth = LocalAuthentication();

  // True jika perangkat punya biometrik yang sudah didaftarkan
  static Future<bool> tersedia() async {
    try {
      if (!await _auth.canCheckBiometrics) return false;
      return (await _auth.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> otentikasi(String alasan) async {
    try {
      return await _auth.authenticate(
        localizedReason: alasan,
        biometricOnly: true,
      );
    } catch (_) {
      return false;
    }
  }
}