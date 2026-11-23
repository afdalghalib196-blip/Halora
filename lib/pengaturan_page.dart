import 'package:material_ui/material_ui.dart';

import 'biometrik.dart';
import 'layar_pin.dart';
import 'pin_storage.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _penyimpanan = PinStorage.instance;
  bool _biometrikAktif = false;
  bool _biometrikTersedia = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final aktif = await _penyimpanan.biometrikAktif();
    final tersedia = await Biometrik.tersedia();
    if (!mounted) return;
    setState(() {
      _biometrikAktif = aktif && tersedia;
      _biometrikTersedia = tersedia;
    });
  }

  Future<void> _ubahBiometrik(bool nilai) async {
    if (nilai) {
      // Minta konfirmasi sidik jari dulu sebelum diaktifkan
      final berhasil =
          await Biometrik.otentikasi('Aktifkan biometrik untuk Halora');
      if (!berhasil) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Biometrik tidak diaktifkan')),
        );
        return;
      }
    }
    await _penyimpanan.aturBiometrik(nilai);
    if (!mounted) return;
    setState(() => _biometrikAktif = nilai);
  }

  Future<void> _ubahPin() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => LayarPin(
          membuatPin: true,
          onBerhasil: () => Navigator.pop(context, true),
          onBatal: () => Navigator.pop(context, false),
        ),
      ),
    );
    if (berhasil == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN berhasil diubah')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Ubah PIN'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _ubahPin,
            ),
          ),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: const Text('Aktifkan Biometrik'),
              subtitle: _biometrikTersedia
                  ? null
                  : const Text('Belum ada biometrik terdaftar di perangkat'),
              value: _biometrikAktif,
              onChanged: _biometrikTersedia ? _ubahBiometrik : null,
            ),
          ),
        ],
      ),
    );
  }
}