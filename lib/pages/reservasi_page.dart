import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/store_provider.dart';

class ReservasiPage extends StatefulWidget {
  final VoidCallback? onCheckStatus;

  const ReservasiPage({super.key, this.onCheckStatus});

  @override
  State<ReservasiPage> createState() => _ReservasiPageState();
}

class _ReservasiPageState extends State<ReservasiPage> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _peopleCtrl = TextEditingController(text: '2');
  final _noteCtrl = TextEditingController();

  String? _doneCode;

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

  String _wibToday() {
    final nowWib = DateTime.now().toUtc().add(const Duration(hours: 7));
    final mm = nowWib.month.toString().padLeft(2, '0');
    final dd = nowWib.day.toString().padLeft(2, '0');
    return '${nowWib.year}-$mm-$dd';
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
      setState(() => _dateCtrl.text = '${picked.year}-$mm-$dd');
    }
  }

  Future<void> _pickTime() async {
    final parts = _timeCtrl.text.trim().split(':');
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
      setState(() => _timeCtrl.text = '$hh:$min');
    }
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final date = _dateCtrl.text.trim();
    final time = _timeCtrl.text.trim();
    final people = int.tryParse(_peopleCtrl.text.trim()) ?? 0;

    if (name.isEmpty || phone.isEmpty || date.isEmpty || time.isEmpty) {
      _snack('Lengkapi nama, WhatsApp, tanggal, dan waktu.');
      return;
    }
    if (people < 1) {
      _snack('Jumlah orang minimal 1.');
      return;
    }

    final code =
        'RSV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    setState(() {
      _doneCode = code;
      _nameCtrl.clear();
      _phoneCtrl.clear();
      _dateCtrl.clear();
      _timeCtrl.clear();
      _peopleCtrl.text = '2';
      _noteCtrl.clear();
    });

    _snack('Reservasi $code terkirim!');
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
          color: Color(0xFF14452F),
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
        borderSide: const BorderSide(color: Color(0xFF14452F), width: 1.8),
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
        color: Color(0xFF14452F),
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
    final openHour = store.settings.openHour;
    final closeHour = store.settings.closeHour;
    final waNum =
        store.settings.wa.isNotEmpty ? store.settings.wa : '0812-2920-1970';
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
                colors: [Color(0xFF14452F), Color(0xFF1F5C41)],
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

          if (_doneCode != null) ...[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF2E7D32), width: 2),
              ),
              child: Column(
                children: [
                  const Text(
                    'Reservasi terkirim. Simpan kode ini untuk cek status:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 13,
                      color: Color(0xFF4B6B5B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    _doneCode!,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFD32F2F),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Status awal: Menunggu konfirmasi admin.',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12,
                      color: Color(0xFF4B6B5B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      if (widget.onCheckStatus != null) {
                        widget.onCheckStatus!();
                      } else {
                        _snack('Kode reservasi $_doneCode: Menunggu konfirmasi.');
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cek Status Reservasi',
                      style: TextStyle(fontFamily: 'Georgia'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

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
                ),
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
                ),
                const SizedBox(height: 14),

                Row(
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
                  onChanged: (_) => setState(() {}),
                  decoration: _deco(icon: Icons.groups_2_outlined),
                ),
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
                              onTap: () =>
                                  setState(() => _peopleCtrl.text = '$q'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 9,
                                ),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active
                                      ? const Color(0xFF14452F)
                                      : const Color(0xFFF0F6F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: active
                                        ? const Color(0xFF14452F)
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
                                        : const Color(0xFF14452F),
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

                _label('Catatan'),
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
                    backgroundColor: const Color(0xFFD32F2F),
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
                          color: Color(0xFF14452F),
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
                    color: Color(0xFF14452F),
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
                    color: Color(0xFF14452F),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Setiap hari $openHour–$closeHour WIB',
                  style: const TextStyle(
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
                  onPressed: () => _snack('WhatsApp Waroeng SR: $waNum'),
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
                    foregroundColor: const Color(0xFF14452F),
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