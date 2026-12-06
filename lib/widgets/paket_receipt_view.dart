import 'package:flutter/material.dart';

class SubmittedPaketData {
  final String code;
  final String modeLabel;
  final String customerName;
  final String phone;
  final String scheduleLabel;
  final String deliveryOrTableInfo;
  final List<(String label, String price)> lines;
  final int total;
  final String paymentMethod;
  final bool isPaid;
  final String note;

  SubmittedPaketData({
    String? code,
    required this.modeLabel,
    required this.customerName,
    required this.phone,
    required this.scheduleLabel,
    required this.deliveryOrTableInfo,
    required this.lines,
    required this.total,
    required this.paymentMethod,
    this.isPaid = false,
    this.note = '',
  }) : code = _normalizePaketCode(code);

  String get normalizedCode => _normalizePaketCode(code);

  static String _normalizePaketCode(String? rawCode) {
    final cleaned = (rawCode ?? '').trim().toUpperCase();
    if (cleaned.isEmpty) {
      return PaketReceiptView.generatePaketCode();
    }
    if (cleaned.startsWith('PKT-')) {
      return cleaned;
    }
    if (cleaned.startsWith('WSR-')) {
      return 'PKT-${cleaned.substring(4)}';
    }
    return 'PKT-$cleaned';
  }
}

class PaketReceiptView extends StatelessWidget {
  final SubmittedPaketData data;
  final String Function(int amount) formatRp;
  final VoidCallback? onCheckStatus;
  final VoidCallback onOpenWhatsApp;
  final VoidCallback onBackToPaket;

  const PaketReceiptView({
    super.key,
    required this.data,
    required this.formatRp,
    this.onCheckStatus,
    required this.onOpenWhatsApp,
    required this.onBackToPaket,
  });

  static String generatePaketCode({DateTime? now}) {
    final t = now ?? DateTime.now();
    final y = t.year.toString().padLeft(4, '0');
    final m = t.month.toString().padLeft(2, '0');
    final d = t.day.toString().padLeft(2, '0');
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    final ss = t.second.toString().padLeft(2, '0');
    final ms = (t.millisecond % 100).toString().padLeft(2, '0');
    return 'PKT-$y$m$d-$hh$mm$ss$ms';
  }

  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _forestBtn = Color(0xFF437044);
  static const Color _accentRed = Color(0xFFD32F2F);
  static const Color _inkDark = Color(0xFF142D21);
  static const Color _inkMuted = Color(0xFF5A7567);
  static const Color _borderWarm = Color(0xFFE2EBE5);
  static const Color _summaryBg = Color(0xFFF3F8F5);
  static const Color _infoBg = Color(0xFFF1F7F3);

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'sans-serif',
                fontSize: 13.5,
                color: Color(0xFF6B8377),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'sans-serif',
                fontSize: bold ? 15 : 14,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                color: _inkDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayCode = data.normalizedCode;

    return Container(
      color: _bgPaper,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _borderWarm),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF4E7D4E),
                      width: 2.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 36,
                    color: Color(0xFF4E7D4E),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Pesanan Paket Sudah\nTerkirim',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  '#$displayCode',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _accentRed,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _summaryBg,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _summaryRow('Tipe', 'Paket · ${data.modeLabel}'),
                      _summaryRow('Pemesan', data.customerName),
                      _summaryRow('WhatsApp', data.phone),
                      _summaryRow('Jadwal', data.scheduleLabel),
                      _summaryRow('Detail', data.deliveryOrTableInfo),
                      const Divider(height: 18, color: Color(0xFFD8E6DD)),
                      for (final line in data.lines)
                        _summaryRow(line.$1, line.$2),
                      const Divider(height: 18, color: Color(0xFFD8E6DD)),
                      _summaryRow(
                        'Total',
                        formatRp(data.total),
                        bold: true,
                      ),
                      _summaryRow('Metode Bayar', data.paymentMethod),
                      _summaryRow(
                        'Status Bayar',
                        data.isPaid ? 'Lunas' : 'Belum Bayar / Menunggu',
                      ),
                      _summaryRow(
                        'Catatan',
                        data.note.trim().isEmpty ? '-' : data.note.trim(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: _infoBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFDCE9E1)),
                  ),
                  child: const Text(
                    'Simpan kode pesanan ini dan tunggu konfirmasi lanjut dari admin lewat WhatsApp.',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 13.5,
                      height: 1.45,
                      color: _inkMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 240,
                  child: FilledButton(
                    onPressed: () {
                      onBackToPaket();
                      if (onCheckStatus != null) {
                        onCheckStatus!();
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Kode pesanan $displayCode: Menunggu konfirmasi.',
                            ),
                          ),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _forestBtn,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cek Status Pesanan',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 255,
                  child: OutlinedButton(
                    onPressed: onOpenWhatsApp,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _inkDark,
                      side: const BorderSide(color: Color(0xFFE0E8E3)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Hubungi Lewat WhatsApp',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: onBackToPaket,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _inkDark,
                    side: const BorderSide(color: Color(0xFFE0E8E3)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Paket',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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