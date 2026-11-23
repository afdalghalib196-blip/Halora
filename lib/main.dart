import 'package:material_ui/material_ui.dart';

import 'akun.dart';
import 'database_halora.dart';
import 'form_akun_page.dart';
import 'gerbang_kunci.dart';
import 'pengaturan_page.dart';

void main() {
  runApp(const HaloraApp());
}

class HaloraApp extends StatelessWidget {
  const HaloraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Halora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.lightBlue,
        useMaterial3: true,
      ),
      builder: (context, child) => GerbangKunci(child: child!),
      home: const BerandaPage(),
    );
  }
}

// Mengubah 1250000 menjadi "Rp 1.250.000"
String formatRupiah(int angka) {
  final teks = angka.toString();
  final hasil = StringBuffer();
  for (var i = 0; i < teks.length; i++) {
    final sisa = teks.length - i;
    hasil.write(teks[i]);
    if (sisa > 1 && sisa % 3 == 1) hasil.write('.');
  }
  return 'Rp $hasil';
}

class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final _controller = PageController(viewportFraction: 0.85);
  final _db = DatabaseHalora.instance;
  List<Akun> _daftarAkun = [];
  int _halaman = 0;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    final data = await _db.semuaAkun();
    if (!mounted) return;
    setState(() {
      _daftarAkun = data;
      if (_halaman >= data.length) {
        _halaman = data.isEmpty ? 0 : data.length - 1;
      }
    });
  }

  // Membuka form: tanpa akun = tambah, dengan akun = edit
  Future<void> _bukaForm([Akun? akun]) async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FormAkunPage(akun: akun)),
    );
    if (berubah == true) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    final total =
        _daftarAkun.fold<int>(0, (jumlah, akun) => jumlah + akun.saldo);
    final tema = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PengaturanPage()),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('Total Saldo', style: tema.titleMedium),
            const SizedBox(height: 8),
            Text(
              formatRupiah(total),
              style: tema.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            if (_daftarAkun.isEmpty)
              const SizedBox(
                height: 200,
                child: Center(
                  child: Text(
                    'Belum ada akun.\nKetuk + untuk menambah.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else ...[
              SizedBox(
                height: 200,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _daftarAkun.length,
                  onPageChanged: (index) => setState(() => _halaman = index),
                  itemBuilder: (context, index) => KartuAkun(
                    akun: _daftarAkun[index],
                    onTap: () => _bukaForm(_daftarAkun[index]),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_daftarAkun.length, (index) {
                  final aktif = index == _halaman;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: aktif ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: aktif ? Colors.lightBlueAccent : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
            const Spacer(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class KartuAkun extends StatelessWidget {
  const KartuAkun({super.key, required this.akun, required this.onTap});

  final Akun akun;
  final VoidCallback onTap;

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _tanggal(DateTime t) => '${t.day} ${_bulan[t.month - 1]} ${t.year}';

  @override
  Widget build(BuildContext context) {
    final terang =
        ThemeData.estimateBrightnessForColor(akun.warna) == Brightness.light;
    final warnaTeks = terang ? Colors.black87 : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: akun.warna,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                akun.nama,
                style: TextStyle(
                    color: warnaTeks,
                    fontSize: 20,
                    fontWeight: FontWeight.w600),
              ),
              Text(
                formatRupiah(akun.saldo),
                style: TextStyle(
                    color: warnaTeks,
                    fontSize: 28,
                    fontWeight: FontWeight.bold),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(akun.jenis, style: TextStyle(color: warnaTeks)),
                  Text(
                    'Diperbarui ${_tanggal(akun.diperbarui)}',
                    style: TextStyle(
                      color: warnaTeks.withValues(alpha: 0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}