import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';

class KontakPage extends StatefulWidget {
  const KontakPage({super.key});

  @override
  State<KontakPage> createState() => _KontakPageState();
}

class _KontakPageState extends State<KontakPage> {
  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _darkForest = Color(0xFF0A2418);
  static const Color _forestSoft = Color(0xFF2E7D32);
  static const Color _forestBtn = Color(0xFF437044);
  static const Color _goldAccent = Color(0xFFFFD54F);
  static const Color _accentRed = Color(0xFFD32F2F);
  static const Color _inkDark = Color(0xFF142D21);
  static const Color _inkMuted = Color(0xFF4B6B5B);
  static const Color _borderWarm = Color(0xFFE1EAE4);

  static const LatLng _waroengLatLng =
      LatLng(-7.364206840327409, 109.2389047695279);
  static const String _mapsUrl =
      'https://www.google.com/maps/place/WAROENG+SR+SEDOELOER+REJEKI/@-7.3705908,109.2359551,2911m/data=!3m1!1e3!4m6!3m5!1s0x2e655f002d1016d3:0x6cb0603336922ce!8m2!3d-7.3646028!4d109.2388822!16s%2Fg%2F11mrn8ntvw';

  final MapController _mapController = MapController();
  int _tileIndex = 0;

  static const List<String> _tileUrls = [
    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    'https://a.tile.openstreetmap.org/{z}/{x}/{y}.png',
    'https://b.tile.openstreetmap.org/{z}/{x}/{y}.png',
  ];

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

  Future<void> _launchExternalUrl(
    String rawUrl, {
    String? fallbackMessage,
  }) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) {
      if (fallbackMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMessage)),
        );
      }
      return;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null) {
      if (fallbackMessage != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(fallbackMessage)),
        );
      }
      return;
    }

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(fallbackMessage ?? 'Tidak bisa membuka tautan.')),
      );
    }
  }

  Future<void> _openWhatsApp(String waSetting) async {
    final cleanWa = _normalizeWa(waSetting);
    final text = Uri.encodeComponent(
      'Halo Waroeng SR, saya ingin bertanya informasi dan kunjungan.',
    );
    await _launchExternalUrl(
      'https://wa.me/$cleanWa?text=$text',
      fallbackMessage:
          'Nomor WhatsApp Waroeng SR: ${waSetting.isEmpty ? '0812-2920-1970' : waSetting}',
    );
  }

  void _cycleTileServer() {
    setState(() {
      _tileIndex = (_tileIndex + 1) % _tileUrls.length;
    });
  }

  void _resetCamera() {
    _mapController.move(_waroengLatLng, 16.0);
  }

  Widget _buildMapCard() {
    return Container(
      padding: const EdgeInsets.all(14),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: 340,
          width: double.infinity,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _waroengLatLng,
                  initialZoom: 16.0,
                  interactionOptions: InteractionOptions(
                    flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: _tileUrls[_tileIndex],
                    userAgentPackageName: 'waroeng_sr_flutter',
                    errorTileCallback: (_, __, ___) {},
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _waroengLatLng,
                        width: 220,
                        height: 76,
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          onTap: () => _launchExternalUrl(_mapsUrl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_pin,
                                color: _accentRed,
                                size: 38,
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.95),
                                  borderRadius: BorderRadius.circular(6),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.14),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: const Text(
                                  'WAROENG SR SEDOELOER REJEKI',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'sans-serif',
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: _accentRed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: 10,
                left: 10,
                child: Material(
                  color: Colors.white,
                  elevation: 3,
                  borderRadius: BorderRadius.circular(4),
                  child: InkWell(
                    onTap: () => _launchExternalUrl(_mapsUrl),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'Buka di Maps',
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A73E8),
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.open_in_new,
                            size: 15,
                            color: Color(0xFF1A73E8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 26,
                left: 10,
                child: GestureDetector(
                  onTap: _cycleTileServer,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF7B9A77),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.layers_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 26,
                right: 10,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 3,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _resetCamera,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.fullscreen,
                        size: 22,
                        color: Color(0xFF5F6368),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.white.withValues(alpha: 0.88),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Geser & cubit peta',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 10,
                          color: Color(0xFF3C4043),
                        ),
                      ),
                      Text(
                        'Jl. Raya Baturraden, Rempoah',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 10,
                          color: Color(0xFF3C4043),
                        ),
                      ),
                      Text(
                        'Banyumas',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 10,
                          color: Color(0xFF3C4043),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPartnerTile({
    required String label,
    required String url,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFFFAFBF9),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _borderWarm),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _launchExternalUrl(
            url,
            fallbackMessage: 'Tautan $label belum diatur.',
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _inkDark,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: _forestSoft,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final settings = store.settings;
    final waRaw = settings.wa.isNotEmpty ? settings.wa : '0812-2920-1970';
    final openHour = settings.openHour.isNotEmpty ? settings.openHour : '09.00';
    final closeHour =
        settings.closeHour.isNotEmpty ? settings.closeHour : '21.00';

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
                  'KUNJUNGI KAMI',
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
                  'Kontak dan Lokasi',
                  style: TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.15,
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
                _buildMapCard(),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _borderWarm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: _forestSoft,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Lokasi Sekarang',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: _deepForest,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Jl. Raya Baturraden, Rempoah, Banyumas',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 14,
                          color: _inkMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: const [
                          Icon(
                            Icons.access_time_outlined,
                            size: 20,
                            color: _forestSoft,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Lokasi Awal (2015)',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: _deepForest,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Jl. KS. Tubun No. 2B, Purwokerto Utara',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 14,
                          color: _inkMuted,
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _launchExternalUrl(_mapsUrl),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF1F4231),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.near_me_outlined, size: 18),
                          label: const Text(
                            'Petunjuk Arah',
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _openWhatsApp(waRaw),
                          style: FilledButton.styleFrom(
                            backgroundColor: _forestBtn,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.phone_outlined, size: 18),
                          label: Text(
                            'WhatsApp $waRaw',
                            style: const TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _borderWarm),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jam & Media Sosial',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: _deepForest,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Setiap hari $openHour–$closeHour WIB',
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 14,
                          color: _inkMuted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => _launchExternalUrl(
                            'https://instagram.com',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _inkDark,
                            side: const BorderSide(color: _borderWarm),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Instagram @waroengsr',
                            style: TextStyle(
                              fontFamily: 'sans-serif',
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Pesan antar lewat:',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: _inkMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildPartnerTile(
                        label: 'GoFood',
                        url: settings.gofood,
                      ),
                      _buildPartnerTile(
                        label: 'GrabFood',
                        url: settings.grabfood,
                      ),
                    ],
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