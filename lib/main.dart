import 'package:flutter/material.dart';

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
      home: const BerandaPage(),
    );
  }
}

// Data satu akun
class Akun {
  const Akun({
    required this.nama,
    required this.jenis,
    required this.saldo,
    required this.warna,
  });

  final String nama;
  final String jenis;
  final int saldo;
  final Color warna;
}

// Data palsu untuk uji tampilan
const daftarAkun = [
  Akun(nama: 'GoPay', jenis: 'E-wallet', saldo: 150000, warna: Color(0xFF4FC3F7)),
  Akun(nama: 'Bank contoh', jenis: 'Bank', saldo: 1250000, warna: Color(0xFF1E88E5)),
  Akun(nama: 'E-wallet contoh', jenis: 'E-wallet', saldo: 500000, warna: Color(0xFF43A047)),
];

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
  int _halaman = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = daftarAkun.fold<int>(0, (jumlah, akun) => jumlah + akun.saldo);
    final tema = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),
            Text('Total Saldo', style: tema.titleMedium),
            const SizedBox(height: 8),
            Text(
              formatRupiah(total),
              style: tema.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 200,
              child: PageView.builder(
                controller: _controller,
                itemCount: daftarAkun.length,
                onPageChanged: (index) => setState(() => _halaman = index),
                itemBuilder: (context, index) =>
                    KartuAkun(akun: daftarAkun[index]),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(daftarAkun.length, (index) {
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
            const Spacer(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {}, // belum berfungsi, diisi di Tahap 3
        child: const Icon(Icons.add),
      ),
    );
  }
}

class KartuAkun extends StatelessWidget {
  const KartuAkun({super.key, required this.akun});

  final Akun akun;

  @override
  Widget build(BuildContext context) {
    // Warna kartu terang -> teks gelap, supaya tetap terbaca
    final terang =
        ThemeData.estimateBrightnessForColor(akun.warna) == Brightness.light;
    final warnaTeks = terang ? Colors.black87 : Colors.white;

    return Padding(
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
                  color: warnaTeks, fontSize: 20, fontWeight: FontWeight.w600),
            ),
            Text(
              formatRupiah(akun.saldo),
              style: TextStyle(
                  color: warnaTeks, fontSize: 28, fontWeight: FontWeight.bold),
            ),
            Text(akun.jenis, style: TextStyle(color: warnaTeks)),
          ],
        ),
      ),
    );
  }
}