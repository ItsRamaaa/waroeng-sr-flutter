import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../providers/store_provider.dart';
import 'cart_page.dart';

const String _kPaketHantaranAsset = 'assets/paket/hantaran.jpeg';

const Map<String, String> _kMenuAssetById = {
  'm1': 'assets/menu/tengkleng-kambing.jpg',
  'm2': 'assets/menu/tongseng-kambing.jpg',
  'm3': 'assets/menu/ayam-goreng-kampung.jpg',
  'm4': 'assets/menu/oseng-mercon.jpg',
  'm5': 'assets/menu/pisang-goreng.jpg',
  'm6': 'assets/menu/tempe-mendoan.jpg',
  'm7': 'assets/menu/gulai-sop-ikan-patin.jpg',
  'm8': 'assets/menu/nasi-goreng-kambing.jpg',
  'm9': 'assets/menu/sate-kelinci.jpg',
  'm10': 'assets/menu/bakmi-godhog-jogja.jpg',
  'm11': 'assets/menu/bakmi-goreng-jogja.jpg',
  'm12': 'assets/menu/oseng-kikil.jpg',
  'm13': 'assets/menu/bebek-goreng.jpg',
  'm14': 'assets/menu/es-teh-manis.jpg',
  'm15': 'assets/menu/kopi-tubruk.jpg',
  'm16': 'assets/menu/wedang-tape-ketan.jpg',
};

const Map<String, String> _kMenuAssetByKeyword = {
  'tengkleng': 'assets/menu/tengkleng-kambing.jpg',
  'tongseng': 'assets/menu/tongseng-kambing.jpg',
  'ayam goreng': 'assets/menu/ayam-goreng-kampung.jpg',
  'oseng mercon': 'assets/menu/oseng-mercon.jpg',
  'pisang goreng': 'assets/menu/pisang-goreng.jpg',
  'mendoan': 'assets/menu/tempe-mendoan.jpg',
  'tempe': 'assets/menu/tempe-mendoan.jpg',
  'patin': 'assets/menu/gulai-sop-ikan-patin.jpg',
  'nasi goreng': 'assets/menu/nasi-goreng-kambing.jpg',
  'sate kelinci': 'assets/menu/sate-kelinci.jpg',
  'kelinci': 'assets/menu/sate-kelinci.jpg',
  'bakmi godhog': 'assets/menu/bakmi-godhog-jogja.jpg',
  'bakmi goreng': 'assets/menu/bakmi-goreng-jogja.jpg',
  'kikil': 'assets/menu/oseng-kikil.jpg',
  'bebek': 'assets/menu/bebek-goreng.jpg',
  'es teh': 'assets/menu/es-teh-manis.jpg',
  'kopi': 'assets/menu/kopi-tubruk.jpg',
  'wedang': 'assets/menu/wedang-tape-ketan.jpg',
};

class MenuPage extends StatefulWidget {
  final String title;
  final VoidCallback? onOpenPaketHantaran;
  final VoidCallback? onOpenReservation;
  final VoidCallback? onCheckOrderStatus;

  const MenuPage({
    super.key,
    this.title = 'Menu Waroeng SR',
    this.onOpenPaketHantaran,
    this.onOpenReservation,
    this.onCheckOrderStatus,
  });

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _darkForest = Color(0xFF0A2418);
  static const Color _accentRed = Color(0xFFD32F2F);
  static const Color _goldText = Color(0xFFFFD54F);
  static const Color _inkDark = Color(0xFF142D21);
  static const Color _inkMuted = Color(0xFF4B6B5B);
  static const Color _borderWarm = Color(0xFFE2EBE5);

  String _filter = 'Semua';
  String _query = '';
  String? _activeCartMenuId;

  void _openCart(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CartPage(
          onBrowseMenu: () => Navigator.of(context).pop(),
          onOpenReservation: () {
            Navigator.of(context).pop();
            widget.onOpenReservation?.call();
          },
          onCheckOrderStatus: widget.onCheckOrderStatus,
        ),
      ),
    );
  }

  void _onAddMenu(StoreProvider store, MenuItemModel item) {
    store.addToCart(item.id);
    setState(() => _activeCartMenuId = item.id);
  }

  int _qtyInCart(StoreProvider store, String menuId) {
    for (final entry in store.cartItems) {
      if (entry.item.id == menuId) return entry.qty;
    }
    return 0;
  }

  String _slugifyMenuName(String name) {
    final lower = name.toLowerCase();
    final replaced = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final trimmed = replaced.replaceAll(RegExp(r'^-+|-+$'), '');
    return trimmed.isEmpty ? 'menu-item' : trimmed;
  }

  String _resolveMenuAsset(MenuItemModel item) {
    final lowerName = item.name.toLowerCase().trim();
    for (final entry in _kMenuAssetByKeyword.entries) {
      if (lowerName.contains(entry.key)) return entry.value;
    }
    final slugAsset = 'assets/menu/${_slugifyMenuName(item.name)}.jpg';
    if (_kMenuAssetById.containsValue(slugAsset)) return slugAsset;
    final mapped = _kMenuAssetById[item.id];
    if (mapped != null && mapped.isNotEmpty) return mapped;
    return slugAsset;
  }

  (String, String) _periodLabelAndRange(int hourWib) {
    if (hourWib >= 6 && hourWib < 11) return ('Pagi', '06.00–11.00');
    if (hourWib >= 11 && hourWib < 14) return ('Siang', '11.00–14.00');
    if (hourWib >= 14 && hourWib < 17) return ('Sore', '14.00–17.00');
    return ('Malam', '17.00–22.00');
  }

  List<MenuItemModel> _timeRecommendations(StoreProvider store, int hourWib) {
    final available = store.menu.where((m) => m.available).toList();
    if (available.isEmpty) return const [];

    List<String> preferredKeywords;
    if (hourWib >= 6 && hourWib < 11) {
      preferredKeywords = ['pisang goreng', 'mendoan', 'ayam goreng'];
    } else if (hourWib >= 11 && hourWib < 14) {
      preferredKeywords = ['tengkleng', 'tongseng', 'ayam goreng'];
    } else if (hourWib >= 14 && hourWib < 17) {
      preferredKeywords = ['mendoan', 'pisang goreng', 'sate kelinci'];
    } else {
      preferredKeywords = ['tongseng', 'tengkleng', 'oseng mercon'];
    }

    final picked = <MenuItemModel>[];
    for (final kw in preferredKeywords) {
      for (final item in available) {
        if (item.name.toLowerCase().contains(kw) &&
            !picked.any((p) => p.id == item.id)) {
          picked.add(item);
          break;
        }
      }
    }
    for (final item in available) {
      if (picked.length >= 3) break;
      if (!picked.any((p) => p.id == item.id)) picked.add(item);
    }
    return picked.take(3).toList();
  }

  Widget _buildPriceText(
    String formattedPrice, {
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.w800,
    Color color = _deepForest,
    String? fontFamily = 'monospace',
    double letterSpacing = -0.2,
    int maxLines = 1,
  }) {
    return Text(
      formattedPrice,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }

  Widget _buildPhoto(String path, {double height = 88, double width = 88}) {
    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: height,
          width: width,
          color: const Color(0xFFE8F2EC),
          alignment: Alignment.center,
          child: const Icon(
            Icons.restaurant_menu,
            size: 32,
            color: _deepForest,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuTile(StoreProvider store, MenuItemModel item) {
    final qty = _qtyInCart(store, item.id);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderWarm),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: _buildPhoto(_resolveMenuAsset(item)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: _inkDark,
                        ),
                      ),
                    ),
                    if (item.bestSeller)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'Best Seller',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _accentRed,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.category,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 11,
                    color: Color(0xFF2E7D32),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.desc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Georgia',
                    fontSize: 12,
                    height: 1.35,
                    color: _inkMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildPriceText(store.formatRp(item.price)),
                    if (qty <= 0)
                      FilledButton(
                        onPressed: () => _onAddMenu(store, item),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        child: const Text(
                          '+ Tambah',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () {
                              final next = qty - 1;
                              store.setCartQty(item.id, next);
                              if (next <= 0 && _activeCartMenuId == item.id) {
                                setState(() => _activeCartMenuId = null);
                              }
                            },
                            borderRadius: BorderRadius.circular(7),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F5F2),
                                borderRadius: BorderRadius.circular(7),
                                border: Border.all(
                                  color: const Color(0xFF2E7D32),
                                ),
                              ),
                              child: const Icon(
                                Icons.remove,
                                size: 14,
                                color: Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              '$qty',
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _inkDark,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              store.setCartQty(item.id, qty + 1);
                              setState(() => _activeCartMenuId = item.id);
                            },
                            borderRadius: BorderRadius.circular(7),
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E7D32),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: const Icon(
                                Icons.add,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCartBar(BuildContext context, StoreProvider store) {
    final cartEntries = store.cartItems;
    if (cartEntries.isEmpty) return const SizedBox.shrink();

    final distinctItemCount = cartEntries.length;
    var activeIdx = cartEntries.indexWhere((e) => e.item.id == _activeCartMenuId);
    if (activeIdx < 0) activeIdx = cartEntries.length - 1;
    final target = cartEntries[activeIdx];

    void stepFocus(int delta) {
      final nextIdx =
          (activeIdx + delta + cartEntries.length) % cartEntries.length;
      setState(() => _activeCartMenuId = cartEntries[nextIdx].item.id);
    }

    return Positioned(
      left: 14,
      right: 14,
      bottom: 12,
      child: Material(
        elevation: 5,
        borderRadius: BorderRadius.circular(16),
        color: _deepForest,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              InkWell(
                onTap: () => _openCart(context),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _accentRed,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$distinctItemCount item',
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              if (cartEntries.length > 1) ...[
                const SizedBox(width: 6),
                _focusNavBtn(
                  icon: Icons.chevron_left,
                  onTap: () => stepFocus(-1),
                ),
              ],
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => _openCart(context),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        target.item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      _buildPriceText(
                        'Total ${store.formatRp(store.cartQuote.total)}',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFC2DDD0),
                        fontFamily: 'monospace',
                        letterSpacing: -0.1,
                      ),
                    ],
                  ),
                ),
              ),
              if (cartEntries.length > 1) ...[
                const SizedBox(width: 6),
                _focusNavBtn(
                  icon: Icons.chevron_right,
                  onTap: () => stepFocus(1),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _focusNavBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 24,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 17, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final nowWib = DateTime.now().toUtc().add(const Duration(hours: 7));
    final period = _periodLabelAndRange(nowWib.hour);
    final recs = _timeRecommendations(store, nowWib.hour);

    final filters = <String>[
      'Semua',
      'Best Seller',
      ...{for (final m in store.menu) m.category},
      'Paket Hantaran',
    ];

    final q = _query.trim().toLowerCase();
    final items = store.menu.where((m) {
      if (!m.available) return false;
      if (_filter == 'Best Seller' && !m.bestSeller) return false;
      if (_filter != 'Semua' &&
          _filter != 'Best Seller' &&
          m.category != _filter) {
        return false;
      }
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.desc.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q);
    }).toList();

    return Container(
      color: _bgPaper,
      child: Stack(
        children: [
          ListView(
            padding:
                EdgeInsets.only(bottom: store.cartItems.isNotEmpty ? 80 : 28),
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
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
                    const Text(
                      'BUKU MENU',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: _goldText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _accentRed,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'REKOMENDASI ${period.$1.toUpperCase()}',
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  period.$2,
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 11.5,
                                    color: Color(0xFFD1E7DD),
                                  ),
                                ),
                                if (recs.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    recs.map((e) => e.name).join(' · '),
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 12,
                                      height: 1.35,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (val) => setState(() => _query = val),
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13.5,
                        color: _inkDark,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Cari menu…',
                        hintStyle: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 12.5,
                          color: Color(0xFF6B8578),
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: _inkMuted,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: _borderWarm),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: _borderWarm),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final f = filters[idx];
                          final selected = _filter == f;
                          return ChoiceChip(
                            label: Text(
                              f,
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected ? Colors.white : _deepForest,
                              ),
                            ),
                            selected: selected,
                            selectedColor: _deepForest,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFFDCE6E0)),
                            onSelected: (_) {
                              if (f == 'Paket Hantaran') {
                                widget.onOpenPaketHantaran?.call();
                              } else {
                                setState(() => _filter = f);
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: items.isEmpty
                    ? Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: _borderWarm),
                        ),
                        child: const Text(
                          'Tidak ada menu yang cocok dengan pencarian.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13,
                            color: _inkMuted,
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < items.length; i++) ...[
                            _buildMenuTile(store, items[i]),
                            if (i < items.length - 1)
                              const SizedBox(height: 10),
                          ],
                        ],
                      ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [Color(0xFF113825), Color(0xFF2E7D56)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          _kPaketHantaranAsset,
                          height: 130,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Mencari paket untuk keluarga atau oleh-oleh?',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ayam, entok, dan bebek panggang kuali tradisional, mulai Rp 85.000.',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 12.5,
                          color: Color(0xFFD1E7DD),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: widget.onOpenPaketHantaran,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _deepForest,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Lihat Paket Hantaran',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildBottomCartBar(context, store),
        ],
      ),
    );
  }
}