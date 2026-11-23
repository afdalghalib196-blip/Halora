import 'package:material_ui/material_ui.dart';

class Akun {
  const Akun({
    this.id,
    required this.nama,
    required this.jenis,
    required this.saldo,
    required this.warna,
    required this.diperbarui,
  });

  final int? id; // diisi database otomatis
  final String nama;
  final String jenis; // 'Bank' atau 'E-wallet'
  final int saldo;
  final Color warna;
  final DateTime diperbarui;

  Map<String, Object?> toMap() => {
        'id': id,
        'nama': nama,
        'jenis': jenis,
        'saldo': saldo,
        'warna': warna.toARGB32(),
        'diperbarui': diperbarui.millisecondsSinceEpoch,
      };

  factory Akun.fromMap(Map<String, Object?> map) => Akun(
        id: map['id'] as int,
        nama: map['nama'] as String,
        jenis: map['jenis'] as String,
        saldo: map['saldo'] as int,
        warna: Color(map['warna'] as int),
        diperbarui:
            DateTime.fromMillisecondsSinceEpoch(map['diperbarui'] as int),
      );
}