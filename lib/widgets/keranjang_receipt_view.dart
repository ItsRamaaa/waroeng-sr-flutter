import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';

class SubmittedCartReceipt {
  final String orderNo;
  final String typeLabel;
  final bool isTakeaway;
  final String customerName;
  final String customerPhone;
  final String timeLabel;
  final int? people;
  final String? tableNo;
  final String? kitchenNote;
  final List<(String title, String price)> lines;
  final int total;
  final String paymentMethodLabel;
  final bool isQris;

  const SubmittedCartReceipt({
    required this.orderNo,
    required this.typeLabel,
    required this.isTakeaway,
    required this.customerName,
    required this.customerPhone,
    required this.timeLabel,
    this.people,
    this.tableNo,
    this.kitchenNote,
    required this.lines,
    required this.total,
    required this.paymentMethodLabel,
    required this.isQris,
  });
}

class KeranjangReceiptView extends StatelessWidget {
  final StoreProvider store;
  final SubmittedCartReceipt receipt;
  final VoidCallback? onBrowseMenu;
  final VoidCallback? onCheckOrderStatus;
  final void Function(String msg, {bool isError})? onNotify;

  const KeranjangReceiptView({
    super.key,
    required this.store,
    required this.receipt,
    this.onBrowseMenu,
    this.onCheckOrderStatus,
    this.onNotify,
  });

  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _cardSurface = Color(0xFFFFFFFF);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _forestBtn = Color(0xFF437044);
  static const Color _warmTerracotta = Color(0xFFD32F2F);
  static const Color _summaryBg = Color(0xFFF3F8F5);
  static const Color _infoBg = Color(0xFFF1F7F3);
  static const Color _borderWarm = Color(0xFFE2EBE5);
  static const Color _inkDark = Color(0xFF142D21);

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

  Future<void> _openWhatsApp(BuildContext context, String waNum) async {
    final cleanWa = _normalizeWaNumber(waNum);
    final text = Uri.encodeComponent(
      'Halo Waroeng SR, saya sudah mengirim pesanan #${receipt.orderNo} atas nama ${receipt.customerName} (${receipt.customerPhone}, ${receipt.typeLabel}).',
    );
    final uri = Uri.parse('https://wa.me/$cleanWa?text=$text');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      if (onNotify != null) {
        onNotify!('Nomor WhatsApp Waroeng SR: $waNum');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: _deepForest,
            content: Text(
              'Nomor WhatsApp Waroeng SR: $waNum',
              style: const TextStyle(fontFamily: 'Georgia', color: Colors.white),
            ),
          ),
        );
      }
    }
  }

  Widget _receiptRow(String label, String value, {bool bold = false}) {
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
                fontSize: bold ? 15.5 : 14,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                color: _inkDark,
                fontFeatures: bold ? const [FontFeature.tabularFigures()] : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final waNum =
        store.settings.wa.isNotEmpty ? store.settings.wa : '0812-2920-1970';
    final cleanTableNo = receipt.tableNo?.trim();
    final cleanNote = receipt.kitchenNote?.trim();

    return Scaffold(
      backgroundColor: _bgPaper,
      appBar: AppBar(
        backgroundColor: _deepForest,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Keranjang · Waroeng SR',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Jl. Raya Baturraden, Rempoah',
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 11,
                color: Color(0xFFC2DDD0),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
            decoration: BoxDecoration(
              color: _cardSurface,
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
                  'Pesanan Anda Sudah\nTerkirim',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: _deepForest,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  '#${receipt.orderNo}',
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: _warmTerracotta,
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
                      _receiptRow('Tipe', receipt.typeLabel),
                      _receiptRow('Pemesan', receipt.customerName),
                      _receiptRow(
                        'No. WhatsApp',
                        receipt.customerPhone.isEmpty
                            ? '-'
                            : receipt.customerPhone,
                      ),
                      _receiptRow(
                        receipt.isTakeaway
                            ? 'Jam ambil (usulan)'
                            : 'Jam datang (usulan)',
                        receipt.timeLabel,
                      ),
                      if (!receipt.isTakeaway) ...[
                        _receiptRow(
                          'Jumlah orang',
                          '${receipt.people ?? 1} orang',
                        ),
                        if (cleanTableNo != null && cleanTableNo.isNotEmpty)
                          _receiptRow('No. Meja', cleanTableNo),
                      ],
                      if (cleanNote != null && cleanNote.isNotEmpty)
                        _receiptRow('Catatan dapur', cleanNote),
                      const SizedBox(height: 4),
                      for (final line in receipt.lines)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  line.$1,
                                  style: const TextStyle(
                                    fontFamily: 'sans-serif',
                                    fontSize: 14,
                                    color: _inkDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                line.$2,
                                style: const TextStyle(
                                  fontFamily: 'sans-serif',
                                  fontSize: 14,
                                  color: _inkDark,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 18, color: Color(0xFFD8E6DD)),
                      _receiptRow(
                        'Total',
                        store.formatRp(receipt.total),
                        bold: true,
                      ),
                      _receiptRow('Metode bayar', receipt.paymentMethodLabel),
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
                    'Tolong di-screenshot atau simpan nomor pesanan ini agar tidak lupa saat cek status maupun saat menunjukkannya (serta bukti bayar QRIS bila ada) ke kasir.',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 13.5,
                      height: 1.45,
                      color: Color(0xFF5A7567),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 240,
                  child: FilledButton(
                    onPressed: () {
                      final checkCb = onCheckOrderStatus;
                      Navigator.of(context).pop();
                      if (checkCb != null) {
                        checkCb();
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
                    onPressed: () => _openWhatsApp(context, waNum),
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
                  onPressed: () {
                    final browseCb = onBrowseMenu;
                    Navigator.of(context).pop();
                    if (browseCb != null) {
                      browseCb();
                    }
                  },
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
                    'Kembali ke Menu',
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