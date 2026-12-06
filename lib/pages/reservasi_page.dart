import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';
import '../widgets/reservasi_receipt_view.dart';

class ReservasiPage extends StatefulWidget {
  final VoidCallback? onCheckStatus;
  final ValueChanged<SubmittedReservationData>? onReservationSubmitted;

  const ReservasiPage({
    super.key,
    this.onCheckStatus,
    this.onReservationSubmitted,
  });

  @override
  State<ReservasiPage> createState() => _ReservasiPageState();
}

class _ReservasiPageState extends State<ReservasiPage> {
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _accentRed = Color(0xFFD32F2F);

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _peopleCtrl = TextEditingController(text: '2');
  final _noteCtrl = TextEditingController();

  SubmittedReservationData? _submittedData;

  // Error per field
  String? _nameError;
  String? _phoneError;
  String? _dateError;
  String? _timeError;
  String? _peopleError;

  static const _quickPeople = [2, 4, 6, 8];
  static const _steps = [
    'Ajukan reservasi lewat formulir ini.',
    'Admin memeriksa dan mengonfirmasi lewat WhatsApp.',
    'Datang sesuai jadwal; meja disiapkan tim kami.',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    _peopleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _clearFieldErrors() {
    _nameError = null;
    _phoneError = null;
    _dateError = null;
    _timeError = null;
    _peopleError = null;
  }

  bool _isJamDalamBuka(TimeOfDay t) {
    final totalMinutes = t.hour * 60 + t.minute;
    const minMinutes = 9 * 60; // 09.00
    const maxMinutes = 20 * 60; // 20.00
    return totalMinutes >= minMinutes && totalMinutes <= maxMinutes;
  }

  bool _isJamTextValid(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    final match = RegExp(r'^(\d{1,2})[:.](\d{2})$').firstMatch(trimmed);
    if (match == null) return false;
    final hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null) return false;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return false;
    return _isJamDalamBuka(TimeOfDay(hour: hour, minute: minute));
  }

  String _wibToday() {
    final nowWib = DateTime.now().toUtc().add(const Duration(hours: 7));
    final mm = nowWib.month.toString().padLeft(2, '0');
    final dd = nowWib.day.toString().padLeft(2, '0');
    return '${nowWib.year}-$mm-$dd';
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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

  Future<void> _openWhatsApp(
    String waNum, {
    SubmittedReservationData? res,
  }) async {
    final cleanWa = _normalizeWaNumber(waNum);
    final message = res != null
        ? 'Halo Waroeng SR, saya sudah mengajukan reservasi #${res.code} atas nama ${res.name} (${res.date}, ${res.time}, ${res.people} orang).'
        : 'Halo Waroeng SR, saya mau tanya soal reservasi meja.';
    final uri = Uri.parse(
      'https://wa.me/$cleanWa?text=${Uri.encodeComponent(message)}',
    );

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      _snack('Gagal membuka WhatsApp: $waNum');
    }
  }

  Future<void> _pickDate() async {
    final todayStr = _wibToday();
    final minDate = DateTime.tryParse(todayStr) ?? DateTime.now();
    final initial = DateTime.tryParse(_dateCtrl.text.trim()) ?? minDate;
    final safeInitial = initial.isBefore(minDate) ? minDate : initial;

    final picked = await showDatePicker(
      context: context,
      initialDate: safeInitial,
      firstDate: minDate,
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked != null) {
      final mm = picked.month.toString().padLeft(2, '0');
      final dd = picked.day.toString().padLeft(2, '0');
      setState(() {
        _dateCtrl.text = '${picked.year}-$mm-$dd';
        _dateError = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final parts = _timeCtrl.text.trim().split(RegExp(r'[:.]'));
    final initHour = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 12 : 12;
    final initMin = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: initHour.clamp(0, 23),
        minute: initMin.clamp(0, 59),
      ),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final min = picked.minute.toString().padLeft(2, '0');
      setState(() {
        _timeCtrl.text = '$hh:$min';
        if (!_isJamDalamBuka(picked)) {
          _timeError = 'Jam harus dalam jam buka 09.00–20.00.';
        } else {
          _timeError = null;
        }
      });
    }
  }

  void _submit() {
    _clearFieldErrors();

    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final date = _dateCtrl.text.trim();
    final time = _timeCtrl.text.trim();
    final people = int.tryParse(_peopleCtrl.text.trim()) ?? 0;
    final note = _noteCtrl.text.trim();

    if (name.isEmpty) {
      setState(() => _nameError = 'Silakan isi nama terlebih dahulu.');
      return;
    }

    if (phone.isEmpty) {
      setState(() => _phoneError = 'Silakan isi nomor WhatsApp terlebih dahulu.');
      return;
    }

    if (date.isEmpty) {
      setState(() => _dateError = 'Silakan pilih tanggal terlebih dahulu.');
      return;
    }

    if (time.isEmpty) {
      setState(() => _timeError = 'Silakan pilih waktu terlebih dahulu.');
      return;
    }

    if (!_isJamTextValid(time)) {
      setState(() => _timeError = 'Jam harus dalam jam buka 09.00–20.00.');
      return;
    }

    if (people < 1) {
      setState(() => _peopleError = 'Jumlah orang minimal 1.');
      return;
    }

    final code =
        'RSV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final submitted = SubmittedReservationData(
      code: code,
      name: name,
      phone: phone,
      date: date,
      time: time,
      people: people,
      note: note,
    );

    setState(() {
      _submittedData = submitted;
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _dateCtrl.clear();
      _timeCtrl.clear();
      _peopleCtrl.text = '2';
      _noteCtrl.clear();
      _clearFieldErrors();
    });

    widget.onReservationSubmitted?.call(submitted);
  }

  Widget _fieldError(String? error) {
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

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _deepForest,
        ),
      ),
    );
  }

  InputDecoration _deco({String? hint, IconData? icon}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 13,
        color: Color(0xFF93A89E),
      ),
      prefixIcon: icon != null
          ? Icon(icon, size: 18, color: const Color(0xFF2E7D32))
          : null,
      filled: true,
      fillColor: const Color(0xFFFAFBF9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE6E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFDCE6E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _deepForest, width: 1.8),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE3ECE7)),
      ),
      child: child,
    );
  }

  Widget _stepBadge(int number) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: _deepForest,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$number',
          textScaler: TextScaler.noScaling,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final waNum =
        store.settings.wa.isNotEmpty ? store.settings.wa : '0812-2920-1970';

    if (_submittedData != null) {
      final resData = _submittedData!;
      return ReservasiReceiptView(
        data: resData,
        onCheckStatus: widget.onCheckStatus,
        onOpenWhatsApp: () => _openWhatsApp(waNum, res: resData),
        onBackToReservation: () => setState(() => _submittedData = null),
      );
    }

    final currentPeople = int.tryParse(_peopleCtrl.text.trim());

    return Container(
      color: const Color(0xFFF3F6F4),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 26),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_deepForest, Color(0xFF1F5C41)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'RESERVASI ',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: Color(0xFFFFE082),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Reservasi Meja',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Boking meja lebih nyaman',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    color: Color(0xFFD5E8DE),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _label('Nama'),
                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(fontFamily: 'Georgia', fontSize: 14),
                  decoration: _deco(
                    hint: 'Nama pemesan',
                    icon: Icons.person_outline,
                  ),
                  onChanged: (_) {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                _fieldError(_nameError),
                const SizedBox(height: 14),
                _label('Nomor WhatsApp'),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontFamily: 'Georgia', fontSize: 14),
                  decoration: _deco(
                    hint: '08xx',
                    icon: Icons.phone_outlined,
                  ),
                  onChanged: (_) {
                    if (_phoneError != null) setState(() => _phoneError = null);
                  },
                ),
                _fieldError(_phoneError),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Tanggal'),
                          TextField(
                            controller: _dateCtrl,
                            readOnly: true,
                            onTap: _pickDate,
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 13.5,
                            ),
                            decoration: _deco(
                              hint: 'dd/mm/tttt',
                              icon: Icons.calendar_today_outlined,
                            ),
                          ),
                          _fieldError(_dateError),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _label('Waktu'),
                          TextField(
                            controller: _timeCtrl,
                            readOnly: true,
                            onTap: _pickTime,
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 13.5,
                            ),
                            decoration: _deco(
                              hint: '--.--',
                              icon: Icons.access_time,
                            ),
                          ),
                          _fieldError(_timeError),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _label('Jumlah Orang'),
                TextField(
                  controller: _peopleCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontFamily: 'Georgia', fontSize: 14),
                  onChanged: (_) => setState(() => _peopleError = null),
                  decoration: _deco(icon: Icons.groups_2_outlined),
                ),
                _fieldError(_peopleError),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < _quickPeople.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final q = _quickPeople[i];
                            final active = currentPeople == q;
                            return InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => setState(() {
                                _peopleCtrl.text = '$q';
                                _peopleError = null;
                              }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active
                                      ? _deepForest
                                      : const Color(0xFFF0F6F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: active
                                        ? _deepForest
                                        : const Color(0xFFD2E2D8),
                                  ),
                                ),
                                child: Text(
                                  '$q org',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: active
                                        ? Colors.white
                                        : _deepForest,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                _label('Catatan (opsional)'),
                TextField(
                  controller: _noteCtrl,
                  maxLines: 3,
                  style: const TextStyle(fontFamily: 'Georgia', fontSize: 13.5),
                  decoration: _deco(hint: 'Contoh: kursi bayi, area taman'),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: _accentRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Ajukan Reservasi',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF7F1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Wrap(
                    alignment: WrapAlignment.start,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      Text(
                        'Status awal reservasi Anda:',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 11,
                          color: Color(0xFF4B6B5B),
                        ),
                      ),
                      Text(
                        'Menunggu konfirmasi.',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _deepForest,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cara Kerja',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < _steps.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _stepBadge(i + 1),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _steps[i],
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13.5,
                            height: 1.45,
                            color: Color(0xFF4B6B5B),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (i < _steps.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Jam Buka',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Setiap hari 09.00–20.00 WIB',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 13.5,
                    color: Color(0xFF4B6B5B),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Jl. Raya Baturraden, Rempoah, Banyumas',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12,
                    color: Color(0xFF6B8578),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () => _openWhatsApp(waNum),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text(
                    'Tanya Lewat WhatsApp',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    if (widget.onCheckStatus != null) {
                      widget.onCheckStatus!();
                    } else {
                      _snack('Cek status reservasi dengan kode RSV-.');
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _deepForest,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: const BorderSide(color: Color(0xFFDCE6E0)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Cek Status Reservasi',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Center(
            child: Text(
              'Waroeng SR · Jl. Raya Baturraden, Rempoah, Banyumas\n© 2015–2026 Waroeng SR Sedoeloer Rejeki',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 11.5,
                height: 1.45,
                color: Color(0xFF6B8578),
              ),
            ),
          ),
        ],
      ),
    );
  }
}