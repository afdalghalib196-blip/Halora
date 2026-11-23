import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'akun.dart';
import 'database_halora.dart';

class FormAkunPage extends StatefulWidget {
  const FormAkunPage({super.key, this.akun});

  final Akun? akun; // kosong = tambah akun, ada isi = edit akun

  @override
  State<FormAkunPage> createState() => _FormAkunPageState();
}

class _FormAkunPageState extends State<FormAkunPage> {
  static const _pilihanWarna = [
    Color(0xFF4FC3F7), // biru muda (bawaan)
    Color(0xFF1E88E5), // biru
    Color(0xFF43A047), // hijau
    Color(0xFFFFB300), // kuning
    Color(0xFFE53935), // merah
  ];

  final _db = DatabaseHalora.instance;
  late final TextEditingController _namaController;
  late final TextEditingController _saldoController;
  late String _jenis;
  late Color _warna;
  String? _pesanError;

  bool get _mengedit => widget.akun != null;

  @override
  void initState() {
    super.initState();
    final akun = widget.akun;
    _namaController = TextEditingController(text: akun?.nama ?? '');
    _saldoController =
        TextEditingController(text: akun == null ? '' : akun.saldo.toString());
    _jenis = akun?.jenis ?? 'E-wallet';
    _warna = akun?.warna ?? _pilihanWarna.first;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _saldoController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final nama = _namaController.text.trim();
    final saldo = int.tryParse(_saldoController.text.trim());

    if (nama.isEmpty) {
      setState(() => _pesanError = 'Nama akun wajib diisi');
      return;
    }
    if (saldo == null) {
      setState(() => _pesanError = 'Saldo wajib diisi dengan angka');
      return;
    }

    final akun = Akun(
      id: widget.akun?.id,
      nama: nama,
      jenis: _jenis,
      saldo: saldo,
      warna: _warna,
      diperbarui: DateTime.now(),
    );

    if (_mengedit) {
      await _db.ubah(akun);
    } else {
      await _db.tambah(akun);
    }

    if (!mounted) return;
    Navigator.pop(context, true); // true = ada perubahan
  }

  Future<void> _hapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus akun?'),
        content: Text('Akun ${widget.akun!.nama} akan dihapus dari Halora.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    await _db.hapus(widget.akun!.id!);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_mengedit ? 'Edit Akun' : 'Tambah Akun'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Nama'),
          const SizedBox(height: 8),
          TextField(
            controller: _namaController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'Masukkan nama akun...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Jenis'),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Bank', label: Text('Bank')),
              ButtonSegment(value: 'E-wallet', label: Text('E-wallet')),
            ],
            selected: {_jenis},
            onSelectionChanged: (pilihan) =>
                setState(() => _jenis = pilihan.first),
          ),
          const SizedBox(height: 24),
          const Text('Saldo'),
          const SizedBox(height: 8),
          TextField(
            controller: _saldoController,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            decoration: const InputDecoration(
              prefixText: 'Rp ',
              hintText: '0',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Warna'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            children: _pilihanWarna.map((warna) {
              final dipilih = warna == _warna;
              return GestureDetector(
                onTap: () => setState(() => _warna = warna),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: warna,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: dipilih ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (_pesanError != null) ...[
            const SizedBox(height: 16),
            Text(
              _pesanError!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _simpan,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Simpan'),
            ),
          ),
          if (_mengedit) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _hapus,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: const BorderSide(color: Colors.redAccent),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Hapus'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}