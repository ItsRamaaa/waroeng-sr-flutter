import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';

class _PaketWisataItem {
  final String name;
  final String durasi;
  final int price;
  final String assetPath;

  const _PaketWisataItem({
    required this.name,
    required this.durasi,
    required this.price,
    required this.assetPath,
  });
}

class WisataPage extends StatelessWidget {
  const WisataPage({super.key});

  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _darkForest = Color(0xFF0A2418);
  static const Color _forestBtn = Color(0xFF437044);
  static const Color _goldAccent = Color(0xFFFFD54F);
  static const Color _mintTint = Color(0xFFC2DDD0);
  static const Color _accentRed = Color(0xFFD32F2F);
  static const Color _inkDark = Color(0xFF142D21);
  static const Color _inkMuted = Color(0xFF4B6B5B);
  static const Color _borderWarm = Color(0xFFE1EAE4);

  static const List<_PaketWisataItem> _paketList = [
    _PaketWisataItem(
      name: 'Fun Short',
      durasi: '1 JAM',
      price: 400000,
      assetPath: 'assets/wisata/fun-short.jpg',
    ),
    _PaketWisataItem(
      name: 'Safari / Medium',
      durasi: '2 JAM',
      price: 600000,
      assetPath: 'assets/wisata/safari.jpg',
    ),
    _PaketWisataItem(
      name: 'Fun Long',
      durasi: '3 JAM',
      price: 850000,
      assetPath: 'assets/wisata/fun-long.jpg',
    ),
  ];

  String _formatRpFallback(int amount) {
    final neg = amount < 0;
    final digits = amount.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buf.write('.');
      }
      buf.write(digits[i]);
    }
    return '${neg ? '-' : ''}Rp ${buf.toString()}';
  }

  String _rp(StoreProvider store, int amount) {
    try {
      return store.formatRp(amount);
    } catch (_) {
      return _formatRpFallback(amount);
    }
  }

  String _normalizeWa(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '6281229201970';
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (!digits.startsWith('62')) {
      digits = '62$digits';
    }
    return digits;
  }

  Future<void> _openWhatsApp(
    BuildContext context,
    String waSetting,
    String paketName,
  ) async {
    final cleanWa = _normalizeWa(waSetting);
    final text = Uri.encodeComponent(
      'Halo Waroeng SR, saya mau tanya ketersediaan paket Wisata Off Road Baturraden ($paketName).',
    );
    final uri = Uri.parse('https://wa.me/$cleanWa?text=$text');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nomor WhatsApp Waroeng SR: $waSetting')),
      );
    }
  }

  Widget _buildImageBox(String assetPath, double height, {double radius = 20}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        assetPath,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: height,
          width: double.infinity,
          color: const Color(0xFFE8F5E9),
          alignment: Alignment.center,
          child: const Icon(
            Icons.terrain_outlined,
            size: 40,
            color: _deepForest,
          ),
        ),
      ),
    );
  }

  Widget _buildPaketCard(
    BuildContext context,
    StoreProvider store,
    _PaketWisataItem item,
    String waSetting,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _borderWarm),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageBox(item.assetPath, 168, radius: 18),
          const SizedBox(height: 14),
          Text(
            item.durasi,
            style: const TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: _inkMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.name,
            style: const TextStyle(
              fontFamily: 'Georgia',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: _deepForest,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _rp(store, item.price),
            style: const TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: _accentRed,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Maksimal 3 orang per jeep',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 12.5,
              color: _inkMuted,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _openWhatsApp(context, waSetting, item.name),
              style: FilledButton.styleFrom(
                backgroundColor: _forestBtn,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Tanya Lewat WhatsApp',
                style: TextStyle(
                  fontFamily: 'sans-serif',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final waNum =
        store.settings.wa.isNotEmpty ? store.settings.wa : '0812-2920-1970';

    return Container(
      color: _bgPaper,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_deepForest, _darkForest],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'WISATA SEKITAR',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.6,
                    color: _goldAccent,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Wisata Off Road Baturraden',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Jelajahi perbukitan Baturraden dengan jeep off road, lalu beristirahat menikmati tengkleng di Waroeng SR. Maksimal 3 orang per jeep.',
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 13.5,
                    height: 1.55,
                    color: _mintTint,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildImageBox('assets/resto/area-resto.jpeg', 210, radius: 24),
                const SizedBox(height: 20),
                for (final item in _paketList)
                  _buildPaketCard(context, store, item, waNum),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F8F4),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFDDEAE2)),
                  ),
                  child: const Text(
                    'Paket wisata diselenggarakan mitra (Amanah Property Purwokerto). Perlu konfirmasi ketersediaan mitra sebelum kunjungan.',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 13,
                      height: 1.5,
                      color: _inkDark,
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