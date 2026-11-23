import 'package:material_ui/material_ui.dart';

import 'biometrik.dart';
import 'pin_storage.dart';

class LayarPin extends StatefulWidget {
  const LayarPin({
    super.key,
    required this.membuatPin,
    required this.onBerhasil,
    this.onBatal,
  });

  final bool membuatPin; // true = buat PIN baru, false = masukkan PIN
  final VoidCallback onBerhasil;
  final VoidCallback? onBatal; // jika ada, tombol Batal ditampilkan

  @override
  State<LayarPin> createState() => _LayarPinState();
}

class _LayarPinState extends State<LayarPin> {
  static const _panjangPin = 6;

  final _penyimpanan = PinStorage.instance;
  String _input = '';
  String? _pinPertama; // dipakai saat membuat PIN (tahap "ulangi")
  String? _pesan;
  bool _sibuk = false;
  bool _biometrikAktif = false;

  @override
  void initState() {
    super.initState();
    if (!widget.membuatPin) _siapkanBiometrik();
  }

  Future<void> _siapkanBiometrik() async {
    final aktif = await _penyimpanan.biometrikAktif();
    if (!aktif || !await Biometrik.tersedia()) return;
    if (!mounted) return;
    setState(() => _biometrikAktif = true);
    await _masukDenganBiometrik();
  }

  Future<void> _masukDenganBiometrik() async {
    if (_sibuk) return;
    _sibuk = true;
    final berhasil = await Biometrik.otentikasi('Buka Halora');
    _sibuk = false;
    if (!mounted) return;
    if (berhasil) widget.onBerhasil();
  }

  String get _judul {
    if (!widget.membuatPin) return 'Masukkan PIN';
    return _pinPertama == null ? 'Buat PIN Halora' : 'Ulangi PIN';
  }

  void _tekanAngka(String angka) {
    if (_sibuk || _input.length >= _panjangPin) return;
    setState(() {
      _input += angka;
      _pesan = null;
    });
    if (_input.length == _panjangPin) _proses();
  }

  void _hapusSatu() {
    if (_sibuk || _input.isEmpty) return;
    setState(() => _input = _input.substring(0, _input.length - 1));
  }

  Future<void> _proses() async {
    _sibuk = true;
    final pin = _input;

    if (widget.membuatPin) {
      if (_pinPertama == null) {
        setState(() {
          _pinPertama = pin;
          _input = '';
        });
      } else if (_pinPertama == pin) {
        await _penyimpanan.simpanPin(pin);
        if (!mounted) return;
        widget.onBerhasil();
        return;
      } else {
        setState(() {
          _pinPertama = null;
          _input = '';
          _pesan = 'PIN tidak sama. Ulangi dari awal.';
        });
      }
    } else {
      final benar = await _penyimpanan.cocok(pin);
      if (!mounted) return;
      if (benar) {
        widget.onBerhasil();
        return;
      }
      setState(() {
        _input = '';
        _pesan = 'PIN salah. Coba lagi.';
      });
    }
    _sibuk = false;
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            if (widget.onBatal != null)
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: TextButton(
                    onPressed: widget.onBatal,
                    child: const Text('Batal'),
                  ),
                ),
              ),
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_judul, style: tema.textTheme.headlineSmall),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_panjangPin, (i) {
                        final terisi = i < _input.length;
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: terisi
                                ? Colors.lightBlueAccent
                                : Colors.transparent,
                            border: Border.all(
                                color: Colors.lightBlueAccent, width: 2),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 24,
                      child: Text(
                        _pesan ?? '',
                        style: TextStyle(color: tema.colorScheme.error),
                      ),
                    ),
                    const SizedBox(height: 16),
                    for (final baris in const [
                      ['1', '2', '3'],
                      ['4', '5', '6'],
                      ['7', '8', '9'],
                    ])
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [for (final a in baris) _tombolAngka(a)],
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_biometrikAktif)
                          _tombol(const Icon(Icons.fingerprint, size: 32),
                              _masukDenganBiometrik)
                        else
                          const SizedBox(width: 88, height: 88),
                        _tombolAngka('0'),
                        _tombol(
                            const Icon(Icons.backspace_outlined), _hapusSatu),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tombolAngka(String angka) => _tombol(
        Text(angka, style: const TextStyle(fontSize: 28)),
        () => _tekanAngka(angka),
      );

  Widget _tombol(Widget isi, VoidCallback aksi) => SizedBox(
        width: 88,
        height: 88,
        child: Center(
          child: SizedBox(
            width: 72,
            height: 72,
            child: TextButton(
              onPressed: aksi,
              style: TextButton.styleFrom(
                shape: const CircleBorder(),
                foregroundColor: Colors.white,
              ),
              child: isi,
            ),
          ),
        ),
      );
}