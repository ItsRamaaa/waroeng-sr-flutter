import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';
import '../widgets/paket_receipt_view.dart';

const String _kQrisAsset = 'assets/qris/qris.jpeg';

const List<String> _kJenisUnggas = ['Ayam', 'Entok', 'Bebek'];

const List<(String label, int price)> _kUkuranTempat = [
  ('7–9 ons', 125000),
  ('1–1,2 kg', 150000),
];

const List<(String ekor, int ons, int kg)> _kPaketHantaran = [
  ('1 ekor', 85000, 115000),
  ('2 ekor', 160000, 220000),
  ('3 ekor', 225000, 315000),
];

const List<String> _kDaftarKurir = [
  'Go Send',
  'GrabExpress',
  'Kurir Toko / Internal',
];

class PesanPaketPage extends StatefulWidget {
  final VoidCallback? onBackToPaket;
  final VoidCallback? onOrderSuccess;
  final ValueChanged<SubmittedPaketData>? onPaketSubmitted;

  const PesanPaketPage({
    super.key,
    this.onBackToPaket,
    this.onOrderSuccess,
    this.onPaketSubmitted,
  });

  @override
  State<PesanPaketPage> createState() => _PesanPaketPageState();
}

class _PesanPaketPageState extends State<PesanPaketPage> {
  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _accentRed = Color(0xFFD32F2F);
  static const Color _inkDark = Color(0xFF142D21);
  static const Color _inkMuted = Color(0xFF4B6B5B);
  static const Color _borderWarm = Color(0xFFE2EBE5);
  static const Color _warnBg = Color(0xFFFFF8DC);
  static const Color _warnBorder = Color(0xFFF1E3A1);
  static const Color _warnInk = Color(0xFF5D4B16);

  String _mode = 'tempat'; // 'tempat' atau 'hantaran'

  // Mode Makan di Tempat
  String _unggas = 'Entok';
  int _ukuranTempatIdx = 1; // 0: 7-9 ons, 1: 1-1,2 kg
  int _jumlahPaket = 1;
  int _jumlahOrang = 4;
  bool _sekalianReservasi = false;

  // Mode Hantaran
  int _hantaranUkuran = 0; // 0: 7-9 ons, 1: 1-1,2 kg
  int _hantaranRowIdx = 0; // 0: 1 ekor, 1: 2 ekor, 2: 3 ekor
  int _jumlahAyam = 1;
  int _jumlahEntok = 0;
  int _jumlahBebek = 0;
  String _metodePenerimaan = 'ambil'; // 'ambil' atau 'kurir'
  String _kurirDipilih = _kDaftarKurir.first;

  DateTime? _tanggal;
  TimeOfDay? _jamKedatangan;

  // Error per field
  String? _komposisiError;
  String? _tanggalError;
  String? _jamError;
  String? _alamatError;
  String? _namaError;
  String? _waError;
  String? _buktiError;

  final _namaController = TextEditingController();
  final _waController = TextEditingController();
  final _alamatController = TextEditingController();
  final _catatanController = TextEditingController();
  final _jumlahPaketController = TextEditingController(text: '1');
  final _jumlahOrangController = TextEditingController(text: '4');
  final _ayamController = TextEditingController(text: '1');
  final _entokController = TextEditingController(text: '0');
  final _bebekController = TextEditingController(text: '0');

  String _metodeBayar = 'kasir'; // 'kasir' atau 'qris'
  String? _buktiFileName;
  String? _formError;
  SubmittedPaketData? _submittedPaket;

  @override
  void dispose() {
    _namaController.dispose();
    _waController.dispose();
    _alamatController.dispose();
    _catatanController.dispose();
    _jumlahPaketController.dispose();
    _jumlahOrangController.dispose();
    _ayamController.dispose();
    _entokController.dispose();
    _bebekController.dispose();
    super.dispose();
  }

  void _clearFieldErrors() {
    _komposisiError = null;
    _tanggalError = null;
    _jamError = null;
    _alamatError = null;
    _namaError = null;
    _waError = null;
    _buktiError = null;
    _formError = null;
  }

  bool _isJamDalamBuka(TimeOfDay t) {
    final totalMinutes = t.hour * 60 + t.minute;
    const minMinutes = 9 * 60; // 09.00
    const maxMinutes = 20 * 60; // 20.00
    return totalMinutes >= minMinutes && totalMinutes <= maxMinutes;
  }

  int get _targetEkor {
    switch (_hantaranRowIdx) {
      case 1:
        return 2;
      case 2:
        return 3;
      default:
        return 1;
    }
  }

  int get _totalKomposisi => _jumlahAyam + _jumlahEntok + _jumlahBebek;

  bool get _komposisiValid => _totalKomposisi == _targetEkor;

  int get _unitPrice {
    if (_mode == 'tempat') {
      return _kUkuranTempat[_ukuranTempatIdx].$2;
    }
    final row = _kPaketHantaran[_hantaranRowIdx];
    return _hantaranUkuran == 0 ? row.$2 : row.$3;
  }

  int get _totalPrice {
    if (_mode == 'tempat') {
      return _unitPrice * _jumlahPaket;
    }
    return _unitPrice;
  }

  String get _komposisiText {
    final parts = <String>[];
    if (_jumlahAyam > 0) parts.add('Ayam $_jumlahAyam');
    if (_jumlahEntok > 0) parts.add('Entok $_jumlahEntok');
    if (_jumlahBebek > 0) parts.add('Bebek $_jumlahBebek');
    if (parts.isEmpty) return 'Belum diatur';
    return parts.join(', ');
  }

  String get _ringkasanLabel {
    if (_mode == 'tempat') {
      final u = _kUkuranTempat[_ukuranTempatIdx].$1;
      return '$_unggas $u ×$_jumlahPaket';
    }
    final row = _kPaketHantaran[_hantaranRowIdx];
    final u = _hantaranUkuran == 0 ? '7–9 ons' : '1–1,2 kg';
    return 'Hantaran ${row.$1} ($u) · $_komposisiText';
  }

  String _formatDateId(DateTime? d) {
    if (d == null) return 'dd/mm/tttt';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  String _formatTimeId(TimeOfDay? t) {
    if (t == null) return '--.--';
    final hh = t.hour.toString().padLeft(2, '0');
    final min = t.minute.toString().padLeft(2, '0');
    return '$hh.$min';
  }

  String _normalizeWaNumber(String rawWa) {
    var digits = rawWa.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '6281229201970';
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (!digits.startsWith('62')) {
      digits = '62$digits';
    }
    return digits;
  }

  Future<void> _openWhatsApp(String waNum, SubmittedPaketData paket) async {
    final cleanWa = _normalizeWaNumber(waNum);
    final message =
        'Halo Waroeng SR, saya sudah memesan paket #${paket.code} (${paket.modeLabel}) atas nama ${paket.customerName} (${paket.scheduleLabel}).';
    final uri = Uri.parse(
      'https://wa.me/$cleanWa?text=${Uri.encodeComponent(message)}',
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka WhatsApp: $waNum')),
      );
    }
  }

  Future<void> _pickTanggal() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null && mounted) {
      setState(() {
        _tanggal = picked;
        _tanggalError = null;
        _formError = null;
      });
    }
  }

  Future<void> _pickJam() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _jamKedatangan ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked != null && mounted) {
      setState(() {
        _jamKedatangan = picked;
        if (!_isJamDalamBuka(picked)) {
          _jamError = 'Jam harus dalam jam buka 09.00–20.00.';
        } else {
          _jamError = null;
          _formError = null;
        }
      });
    }
  }

  Future<void> _pickBuktiFile() async {
    final files = await FilePicker.pickFiles(
      type: FileType.image,
    );
    if (files.isNotEmpty && mounted) {
      setState(() {
        _buktiFileName = files.first.name;
        _buktiError = null;
        _formError = null;
      });
    }
  }

  void _setFieldError(String? fieldMsg) {
    setState(() {
      _formError = fieldMsg;
    });
  }

  void _kirimPesanan() {
    _clearFieldErrors();

    final alamat = _alamatController.text.trim();
    final nama = _namaController.text.trim();
    final wa = _waController.text.trim();
    final catatan = _catatanController.text.trim();

    if (_mode == 'hantaran' && !_komposisiValid) {
      final msg =
          'Total komposisi ($_totalKomposisi) harus sama dengan jumlah ekor ($_targetEkor).';
      _komposisiError = msg;
      _setFieldError(msg);
      return;
    }

    if (_tanggal == null) {
      const msg = 'Silakan isi tanggal terlebih dahulu.';
      _tanggalError = msg;
      _setFieldError(msg);
      return;
    }

    if (_jamKedatangan == null) {
      const msg = 'Silakan isi jam terlebih dahulu.';
      _jamError = msg;
      _setFieldError(msg);
      return;
    }

    if (!_isJamDalamBuka(_jamKedatangan!)) {
      const msg = 'Jam harus dalam jam buka 09.00–20.00.';
      _jamError = msg;
      _setFieldError(msg);
      return;
    }

    if (_mode == 'hantaran' &&
        _metodePenerimaan == 'kurir' &&
        alamat.isEmpty) {
      const msg = 'Silakan isi alamat lengkap terlebih dahulu.';
      _alamatError = msg;
      _setFieldError(msg);
      return;
    }

    if (nama.isEmpty) {
      const msg = 'Silakan isi nama pemesan terlebih dahulu.';
      _namaError = msg;
      _setFieldError(msg);
      return;
    }

    if (wa.isEmpty) {
      const msg = 'Silakan isi nomor WhatsApp terlebih dahulu.';
      _waError = msg;
      _setFieldError(msg);
      return;
    }

    final qrisWajibUploadSekarang =
        !(_mode == 'hantaran' && _metodePenerimaan == 'kurir');
    if (_metodeBayar == 'qris' &&
        qrisWajibUploadSekarang &&
        (_buktiFileName == null || _buktiFileName!.isEmpty)) {
      const msg = 'Silakan unggah bukti pembayaran terlebih dahulu.';
      _buktiError = msg;
      _setFieldError(msg);
      return;
    }

    final isHantaran = _mode == 'hantaran';
    final isKurir = isHantaran && _metodePenerimaan == 'kurir';
    final code = isHantaran
        ? 'PKT-${DateTime.now().millisecondsSinceEpoch % 100000}'
        : 'WSR-${DateTime.now().millisecondsSinceEpoch % 10000}';

    final store = context.read<StoreProvider>();
    final lines = <(String label, String price)>[
      (_ringkasanLabel, store.formatRp(_totalPrice)),
    ];
    if (isKurir) {
      lines.add(('Ongkir ($_kurirDipilih)', 'Dikonfirmasi admin'));
    }

    final paymentMethodLabel = isHantaran
        ? (isKurir
            ? 'QRIS (setelah konfirmasi ongkir)'
            : 'QRIS${_buktiFileName != null ? ' · Bukti: $_buktiFileName' : ''}')
        : (_metodeBayar == 'qris'
            ? 'QRIS${_buktiFileName != null ? ' · Bukti: $_buktiFileName' : ''}'
            : 'Kasir setelah makan');

    final scheduleLabel =
        '${_formatDateId(_tanggal)} · ${_formatTimeId(_jamKedatangan)} WIB';

    final deliveryOrTableInfo = isHantaran
        ? (isKurir
            ? 'Kurir: $_kurirDipilih · $alamat'
            : 'Ambil di resto (Rempoah)')
        : 'Makan di tempat · $_jumlahOrang orang${_sekalianReservasi ? ' · Sekalian reservasi meja' : ''}';

    final paketData = SubmittedPaketData(
      code: code,
      modeLabel: isHantaran ? 'Hantaran' : 'Makan di Tempat',
      customerName: nama,
      phone: wa,
      scheduleLabel: scheduleLabel,
      deliveryOrTableInfo: deliveryOrTableInfo,
      lines: lines,
      total: _totalPrice,
      paymentMethod: paymentMethodLabel,
      isPaid: _metodeBayar == 'qris' &&
          !isKurir &&
          (_buktiFileName != null && _buktiFileName!.isNotEmpty),
      note: catatan,
    );

    setState(() {
      _submittedPaket = paketData;
    });

    widget.onPaketSubmitted?.call(paketData);
  }

  Widget _buildFieldErrorText(String? error) {
    if (error == null || error.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        error,
        style: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: _accentRed,
        ),
      ),
    );
  }

  Widget _buildPriceText(
    String formatted, {
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w800,
    Color color = _deepForest,
  }) {
    return Text(
      formatted,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: -0.2,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  InputDecoration _inputDeco({
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 13,
        color: Color(0xFF7B9387),
      ),
      filled: true,
      fillColor: const Color(0xFFFAFBF9),
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderWarm),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _borderWarm),
      ),
    );
  }

  Widget _buildChoicePill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? _deepForest : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? _deepForest : const Color(0xFFD6E0DA),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : _inkDark,
          ),
        ),
      ),
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required ValueChanged<int> onChanged,
    String hint = '0',
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: _inkDark,
      ),
      decoration: _inputDeco(hint: hint),
      onChanged: (raw) {
        final trimmed = raw.trim();
        if (trimmed.isEmpty) {
          onChanged(0);
          return;
        }
        final parsed = int.tryParse(trimmed);
        if (parsed != null && parsed >= 0) {
          onChanged(parsed);
        }
      },
    );
  }

  Widget _buildInfoBanner(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _warnBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _warnBorder),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 12.5,
          height: 1.45,
          color: _warnInk,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final waNum =
        store.settings.wa.isNotEmpty ? store.settings.wa : '0812-2920-1970';

    if (_submittedPaket != null) {
      final paket = _submittedPaket!;
      return PaketReceiptView(
        data: paket,
        formatRp: store.formatRp,
        onCheckStatus: widget.onOrderSuccess,
        onOpenWhatsApp: () => _openWhatsApp(waNum, paket),
        onBackToPaket: () {
          setState(() {
            _submittedPaket = null;
            _buktiFileName = null;
            _clearFieldErrors();
          });
        },
      );
    }

    final hasBukti = _buktiFileName != null && _buktiFileName!.isNotEmpty;
    final isHantaranKurir =
        _mode == 'hantaran' && _metodePenerimaan == 'kurir';

    return Container(
      color: _bgPaper,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          if (widget.onBackToPaket != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: widget.onBackToPaket,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back, size: 16, color: _deepForest),
                      SizedBox(width: 6),
                      Text(
                        'Kembali ke Paket Panggang & Hantaran',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _deepForest,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
          const Text(
            'Pesan Paket',
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: _deepForest,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildChoicePill(
                label: 'Makan di Tempat',
                selected: _mode == 'tempat',
                onTap: () => setState(() {
                  _mode = 'tempat';
                  _clearFieldErrors();
                }),
              ),
              const SizedBox(width: 8),
              _buildChoicePill(
                label: 'Hantaran',
                selected: _mode == 'hantaran',
                onTap: () => setState(() {
                  _mode = 'hantaran';
                  _clearFieldErrors();
                }),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _borderWarm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih Paket',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                  ),
                ),
                const SizedBox(height: 12),

                if (_mode == 'tempat') ...[
                  const Text(
                    'Jenis Unggas (pilih satu)',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final u in _kJenisUnggas)
                        _buildChoicePill(
                          label: u,
                          selected: _unggas == u,
                          onTap: () => setState(() => _unggas = u),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ukuran',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _kUkuranTempat.length; i++)
                        _buildChoicePill(
                          label:
                              '${_kUkuranTempat[i].$1} — ${store.formatRp(_kUkuranTempat[i].$2)}',
                          selected: _ukuranTempatIdx == i,
                          onTap: () => setState(() => _ukuranTempatIdx = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jumlah Paket (1 paket untuk 4 orang)',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _inkMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildNumberField(
                    controller: _jumlahPaketController,
                    hint: '1',
                    onChanged: (v) {
                      final paket = v < 1 ? 1 : v;
                      final orang = paket * 4;
                      setState(() {
                        _jumlahPaket = paket;
                        _jumlahOrang = orang;
                        _jumlahOrangController.text = '$orang';
                      });
                    },
                  ),
                ] else ...[
                  const Text(
                    'Berat',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildChoicePill(
                        label: '7–9 ons',
                        selected: _hantaranUkuran == 0,
                        onTap: () => setState(() => _hantaranUkuran = 0),
                      ),
                      _buildChoicePill(
                        label: '1–1,2 kg',
                        selected: _hantaranUkuran == 1,
                        onTap: () => setState(() => _hantaranUkuran = 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jumlah Ekor',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _inkMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _kPaketHantaran.length; i++)
                        _buildChoicePill(
                          label: _kPaketHantaran[i].$1,
                          selected: _hantaranRowIdx == i,
                          onTap: () => setState(() {
                            _hantaranRowIdx = i;
                            _komposisiError = null;
                            _formError = null;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ayam',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _inkMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _buildNumberField(
                              controller: _ayamController,
                              hint: '0',
                              onChanged: (v) => setState(() {
                                _jumlahAyam = v;
                                _komposisiError = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Entok',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _inkMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _buildNumberField(
                              controller: _entokController,
                              hint: '0',
                              onChanged: (v) => setState(() {
                                _jumlahEntok = v;
                                _komposisiError = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bebek',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _inkMuted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            _buildNumberField(
                              controller: _bebekController,
                              hint: '0',
                              onChanged: (v) => setState(() {
                                _jumlahBebek = v;
                                _komposisiError = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_komposisiError != null) ...[
                    const SizedBox(height: 10),
                    _buildInfoBanner(_komposisiError!),
                  ] else if (!_komposisiValid) ...[
                    const SizedBox(height: 10),
                    _buildInfoBanner(
                      'Total komposisi ($_totalKomposisi) harus sama dengan jumlah ekor ($_targetEkor).',
                    ),
                  ],
                ],

                const SizedBox(height: 20),
                Text(
                  _mode == 'tempat' ? 'Kedatangan' : 'Waktu & Penerimaan',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _mode == 'hantaran'
                      ? 'Tanggal (pre-order paling lambat H–1)'
                      : 'Tanggal',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickTanggal,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: _inputDeco(
                      hint: '',
                      suffixIcon: const Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(
                      _formatDateId(_tanggal),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13.5,
                        color: _tanggal == null
                            ? const Color(0xFF7B9387)
                            : _inkDark,
                      ),
                    ),
                  ),
                ),
                _buildFieldErrorText(_tanggalError),

                const SizedBox(height: 12),
                Text(
                  _mode == 'hantaran' ? 'Jam' : 'Jam Kedatangan',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickJam,
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: _inputDeco(
                      hint: '',
                      suffixIcon: const Icon(Icons.access_time),
                    ),
                    child: Text(
                      _formatTimeId(_jamKedatangan),
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13.5,
                        color: _jamKedatangan == null
                            ? const Color(0xFF7B9387)
                            : _inkDark,
                      ),
                    ),
                  ),
                ),
                _buildFieldErrorText(_jamError),

                if (_mode == 'tempat') ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Jumlah Orang',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _inkMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildNumberField(
                    controller: _jumlahOrangController,
                    hint: '4',
                    onChanged: (v) => setState(() => _jumlahOrang = v),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => setState(
                      () => _sekalianReservasi = !_sekalianReservasi,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _sekalianReservasi,
                            activeColor: _deepForest,
                            onChanged: (v) => setState(
                              () => _sekalianReservasi = v ?? false,
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'Sekalian reservasi meja',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13.5,
                                color: _inkDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildChoicePill(
                        label: 'Ambil di resto',
                        selected: _metodePenerimaan == 'ambil',
                        onTap: () => setState(() {
                          _metodePenerimaan = 'ambil';
                          _alamatError = null;
                          _formError = null;
                        }),
                      ),
                      const SizedBox(width: 8),
                      _buildChoicePill(
                        label: 'Kirim lewat kurir',
                        selected: _metodePenerimaan == 'kurir',
                        onTap: () => setState(() {
                          _metodePenerimaan = 'kurir';
                          _formError = null;
                        }),
                      ),
                    ],
                  ),
                  if (_metodePenerimaan == 'kurir') ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Kurir',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _inkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _kurirDipilih,
                      decoration: _inputDeco(hint: ''),
                      items: [
                        for (final k in _kDaftarKurir)
                          DropdownMenuItem(
                            value: k,
                            child: Text(
                              k,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13.5,
                                color: _inkDark,
                              ),
                            ),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _kurirDipilih = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Alamat Lengkap',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: _inkMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _alamatController,
                      decoration: _inputDeco(hint: 'Jalan, nomor, kota'),
                      onChanged: (_) {
                        if (_alamatError != null) {
                          setState(() {
                            _alamatError = null;
                            _formError = null;
                          });
                        }
                      },
                    ),
                    _buildFieldErrorText(_alamatError),
                    const SizedBox(height: 10),
                    _buildInfoBanner(
                      'Ongkir ditanggung pembeli. Admin menghitung ongkir dan mengonfirmasi total lewat WhatsApp sebelum pembayaran.',
                    ),
                  ],
                ],

                const SizedBox(height: 12),
                const Text(
                  'Nama Pemesan',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _namaController,
                  decoration: _inputDeco(hint: 'Nama pemesan'),
                  onChanged: (_) {
                    if (_namaError != null) {
                      setState(() {
                        _namaError = null;
                        _formError = null;
                      });
                    }
                  },
                ),
                _buildFieldErrorText(_namaError),

                const SizedBox(height: 12),
                const Text(
                  'Nomor WhatsApp',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _waController,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDeco(hint: '08xx'),
                  onChanged: (_) {
                    if (_waError != null) {
                      setState(() {
                        _waError = null;
                        _formError = null;
                      });
                    }
                  },
                ),
                _buildFieldErrorText(_waError),

                const SizedBox(height: 12),
                const Text(
                  'Catatan (opsional)',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: _inputDeco(hint: 'Contoh: pedas sedang'),
                ),

                const SizedBox(height: 18),
                Text(
                  _mode == 'hantaran'
                      ? 'Pembayaran (QRIS)'
                      : 'Metode Pembayaran',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                  ),
                ),
                const SizedBox(height: 8),

                if (_mode == 'tempat') ...[
                  RadioListTile<String>(
                    value: 'kasir',
                    groupValue: _metodeBayar,
                    activeColor: _deepForest,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Kasir setelah makan',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13.5,
                        color: _inkDark,
                      ),
                    ),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _metodeBayar = v;
                          _buktiError = null;
                          _formError = null;
                        });
                      }
                    },
                  ),
                  RadioListTile<String>(
                    value: 'qris',
                    groupValue: _metodeBayar,
                    activeColor: _deepForest,
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'QRIS (bayar sekarang & unggah bukti)',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13.5,
                        color: _inkDark,
                      ),
                    ),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _metodeBayar = v;
                          _formError = null;
                        });
                      }
                    },
                  ),
                ],

                if (isHantaranKurir) ...[
                  const SizedBox(height: 4),
                  _buildInfoBanner(
                    'Karena dikirim kurir, QRIS dibayar setelah admin mengonfirmasi ongkir. Unggah bukti di halaman Status Pesanan.',
                  ),
                ] else if (_mode == 'hantaran' || _metodeBayar == 'qris') ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F7F2),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFD7E8DD)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              _kQrisAsset,
                              width: 210,
                              height: 290,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                width: 210,
                                height: 220,
                                color: Colors.white,
                                alignment: Alignment.center,
                                child: const Text(
                                  'QRIS Waroeng SR\n(assets/qris/qris.jpeg)',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 12,
                                    color: _inkMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Scan QRIS ini',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _inkDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Text(
                              'Bayar tepat sebesar: ',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13,
                                color: _inkMuted,
                              ),
                            ),
                            Flexible(
                              child: _buildPriceText(
                                store.formatRp(_totalPrice),
                                fontSize: 14,
                                color: _inkDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Unggah bukti pembayaran (wajib)',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: _inkDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            FilledButton(
                              onPressed: _pickBuktiFile,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF1D4632),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Pilih File',
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                hasBukti
                                    ? _buktiFileName!
                                    : 'Tidak ada file yang dipilih',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 12.5,
                                  color: _inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        _buildFieldErrorText(_buktiError),
                        if (!hasBukti && _buktiError == null) ...[
                          const SizedBox(height: 8),
                          const Text(
                            'Pesanan belum bisa dikirim sebelum bukti bayar diunggah.',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 12.5,
                              color: _accentRed,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _borderWarm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        _ringkasanLabel,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 13.5,
                          color: _inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildPriceText(
                      '${store.formatRp(_unitPrice)} / ${_mode == 'tempat' ? 'paket' : 'pesanan'}',
                      fontSize: 13.5,
                      color: _inkDark,
                    ),
                  ],
                ),
                const Divider(height: 22, color: _borderWarm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _inkDark,
                      ),
                    ),
                    _buildPriceText(
                      store.formatRp(_totalPrice),
                      fontSize: 20,
                      color: _deepForest,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _mode == 'tempat'
                      ? 'Termasuk nasi dan es teh untuk $_jumlahOrang orang.'
                      : 'Pre-order hantaran paling lambat H-1.',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12,
                    color: _inkMuted,
                  ),
                ),
                if (_formError != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _formError!,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _accentRed,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _kirimPesanan,
                    style: FilledButton.styleFrom(
                      backgroundColor: _accentRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Kirim Pesanan',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}