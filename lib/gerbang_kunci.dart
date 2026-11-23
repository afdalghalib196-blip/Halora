import 'package:material_ui/material_ui.dart';

import 'layar_pin.dart';
import 'pin_storage.dart';

enum _Status { memuat, buatPin, terkunci, terbuka }

class GerbangKunci extends StatefulWidget {
  const GerbangKunci({super.key, required this.child});

  final Widget child;

  @override
  State<GerbangKunci> createState() => _GerbangKunciState();
}

class _GerbangKunciState extends State<GerbangKunci>
    with WidgetsBindingObserver {
  _Status _status = _Status.memuat;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cekAwal();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _cekAwal() async {
    final ada = await PinStorage.instance.sudahAdaPin();
    if (!mounted) return;
    setState(() => _status = ada ? _Status.terkunci : _Status.buatPin);
  }

  // Aplikasi dikunci lagi saat dikirim ke latar belakang
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && _status == _Status.terbuka) {
      setState(() => _status = _Status.terkunci);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_status == _Status.memuat)
          const Positioned.fill(child: ColoredBox(color: Colors.black))
        else if (_status != _Status.terbuka)
          Positioned.fill(
            child: LayarPin(
              key: ValueKey(_status),
              membuatPin: _status == _Status.buatPin,
              onBerhasil: () => setState(() => _status = _Status.terbuka),
            ),
          ),
      ],
    );
  }
}