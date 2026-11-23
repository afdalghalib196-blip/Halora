import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinStorage {
  PinStorage._();
  static final PinStorage instance = PinStorage._();

  static const _kunciPin = 'halora_pin';
  static const _kunciBiometrik = 'halora_biometrik';
  final _storage = const FlutterSecureStorage();

  Future<bool> sudahAdaPin() async {
    try {
      return (await _storage.read(key: _kunciPin)) != null;
    } catch (_) {
      // Data tersimpan tidak terbaca (misalnya setelah pasang ulang aplikasi).
      await _storage.deleteAll();
      return false;
    }
  }

  Future<void> simpanPin(String pin) =>
      _storage.write(key: _kunciPin, value: pin);

  Future<bool> cocok(String pin) async =>
      (await _storage.read(key: _kunciPin)) == pin;

  Future<bool> biometrikAktif() async =>
      (await _storage.read(key: _kunciBiometrik)) == 'ya';

  Future<void> aturBiometrik(bool aktif) =>
      _storage.write(key: _kunciBiometrik, value: aktif ? 'ya' : 'tidak');
}