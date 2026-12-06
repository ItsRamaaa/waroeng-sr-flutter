import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';

class _PaketTempatItem {
  final String label;
  final int price;

  const _PaketTempatItem({required this.label, required this.price});
}

class _PaketHantaranRow {
  final String ekor;
  final int ons;
  final int kg;

  const _PaketHantaranRow({
    required this.ekor,
    required this.ons,
    required this.kg,
  });
}

const String _kHantaranAsset = 'assets/paket/hantaran.jpeg';
const String _kAnekaLaukAsset = 'assets/paket/aneka-lauk.jpeg';
const String _kFallbackWa = '0812-2920-1970';

const List<_PaketTempatItem> _kPaketTempat = [
  _PaketTempatItem(label: '7–9 ons', price: 125000),
  _PaketTempatItem(label: '1–1,2 kg', price: 150000),
];

const List<_PaketHantaranRow> _kPaketHantaran = [
  _PaketHantaranRow(ekor: '1 ekor', ons: 85000, kg: 115000),
  _PaketHantaranRow(ekor: '2 ekor', ons: 160000, kg: 220000),
  _PaketHantaranRow(ekor: '3 ekor', ons: 225000, kg: 315000),
];

class PaketPage extends StatelessWidget {
  final VoidCallback? onOpenPesanPaket;
  final VoidCallback? onBackToMenu;

  const PaketPage({
    super.key,
    this.onOpenPesanPaket,
    this.onBackToMenu,
  });

  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _darkForest = Color(0xFF0A2418);
  static const Color _accentRed = Color(0xFFD32F2F);
  static const Color _goldText = Color(0xFFFFD54F);
  static const Color _inkDark = Color(0xFF142D21);
  static const Color _inkMuted = Color(0xFF4B6B5B);
  static const Color _borderWarm = Color(0xFFE2EBE5);

  String _normalizeWaNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '6281229201970';
    if (digits.startsWith('0')) return '62${digits.substring(1)}';
    return digits;
  }

  Future<void> _openWhatsApp(String rawWa) async {
    final phone = _normalizeWaNumber(rawWa);
    const message =
        'Halo Waroeng SR, saya ingin tanya info Paket Panggang & Hantaran (pre-order H-1).';
    final uri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  Widget _buildPriceText(
    String formatted, {
    double fontSize = 18,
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

  Widget _buildGalleryImage(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.asset(
        path,
        width: double.infinity,
        height: 185,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 185,
          width: double.infinity,
          color: const Color(0xFFE8F2EC),
          alignment: Alignment.center,
          child: const Icon(
            Icons.restaurant,
            size: 36,
            color: _deepForest,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final waNumber = store.settings.wa.trim().isNotEmpty
        ? store.settings.wa
        : _kFallbackWa;

    return Container(
      color: _bgPaper,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_deepForest, _darkForest],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (onBackToMenu != null) ...[
                  InkWell(
                    onTap: onBackToMenu,
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back,
                            size: 16,
                            color: Color(0xFFC2DDD0),
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Kembali ke Menu',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFC2DDD0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const Text(
                  'PAKET PANGGANG & HANTARAN',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                    color: _goldText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Panggang Kuali Tradisional',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tanpa santan, minyak, dan pengawet. 100% halal. Menerima pesanan aqiqah, arisan, dan silaturahmi keluarga. Pre-order paling lambat H-1.',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    height: 1.45,
                    color: Color(0xFFC2DDD0),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Column(
              children: [
                _buildGalleryImage(_kHantaranAsset),
                const SizedBox(height: 12),
                _buildGalleryImage(_kAnekaLaukAsset),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Paket Makan di Tempat (4 orang)',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: _inkDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Termasuk nasi dan es teh. Pilih satu jenis unggas: ayam, entok, atau bebek.',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    height: 1.4,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < _kPaketTempat.length; i++) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _borderWarm),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _kPaketTempat[i].label,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _deepForest,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              '1 paket untuk 4 orang',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12,
                                color: _inkMuted,
                              ),
                            ),
                          ],
                        ),
                        _buildPriceText(
                          store.formatRp(_kPaketTempat[i].price),
                          fontSize: 19,
                        ),
                      ],
                    ),
                  ),
                  if (i < _kPaketTempat.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Paket Hantaran dan Oleh-oleh',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: _inkDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Harga sama untuk campuran jenis. Bonus kemasan untuk 3 ekor.',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12.5,
                    height: 1.4,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _borderWarm),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Table(
                    columnWidths: const {
                      0: FlexColumnWidth(1.1),
                      1: FlexColumnWidth(1.3),
                      2: FlexColumnWidth(1.3),
                    },
                    border: const TableBorder(
                      horizontalInside: BorderSide(color: _borderWarm),
                    ),
                    children: [
                      const TableRow(
                        decoration: BoxDecoration(color: Color(0xFFF2FBF5)),
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            child: Text(
                              'Jumlah',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _deepForest,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 11,
                            ),
                            child: Text(
                              '7–9 ons',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _deepForest,
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 11,
                            ),
                            child: Text(
                              '1–1,2 kg',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _deepForest,
                              ),
                            ),
                          ),
                        ],
                      ),
                      for (final row in _kPaketHantaran)
                        TableRow(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              child: Text(
                                row.ekor,
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: _inkDark,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                              child: _buildPriceText(
                                store.formatRp(row.ons),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _inkDark,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 12,
                              ),
                              child: _buildPriceText(
                                store.formatRp(row.kg),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: _inkDark,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderWarm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cara Memesan Paket',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: _deepForest,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pesan lewat aplikasi (pre-order H-1) atau tanya dulu lewat WhatsApp.',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12.5,
                      height: 1.4,
                      color: _inkMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: onOpenPesanPaket,
                      style: FilledButton.styleFrom(
                        backgroundColor: _accentRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Pesan Paket Sekarang',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => _openWhatsApp(waNumber),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _deepForest,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFFDCE6E0)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Tanya Lewat WhatsApp',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}