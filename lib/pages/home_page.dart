import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../providers/store_provider.dart';
import 'cart_page.dart';

const String kHeroBannerAsset = 'assets/resto/resto-malam.jpeg';
const String kCeritaRestoAsset = 'assets/resto/area-resto.jpeg';

const Map<String, String> kMenuAssetById = {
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

const Map<String, String> kMenuAssetByKeyword = {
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

class HomePage extends StatefulWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomePage({super.key, this.onNavigateTab});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _searchQuery = '';
  String _sortMode = 'rekomendasi'; // rekomendasi | termurah | termahal | nama
  bool _onlyTimeRecommendations = false;
  String? _activeCartMenuId;

  void _openCart(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CartPage(
          onBrowseMenu: () {
            Navigator.of(context).pop();
            widget.onNavigateTab?.call(1);
          },
          onOpenReservation: () {
            Navigator.of(context).pop();
            widget.onNavigateTab?.call(2);
          },
        ),
      ),
    );
  }

  void _onAddMenu(StoreProvider store, MenuItemModel item) {
    store.addToCart(item.id);
    setState(() {
      _activeCartMenuId = item.id;
    });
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
    for (final entry in kMenuAssetByKeyword.entries) {
      if (lowerName.contains(entry.key)) {
        return entry.value;
      }
    }

    final slugAsset = 'assets/menu/${_slugifyMenuName(item.name)}.jpg';
    if (kMenuAssetById.containsValue(slugAsset)) {
      return slugAsset;
    }

    final mapped = kMenuAssetById[item.id];
    if (mapped != null && mapped.isNotEmpty) {
      return mapped;
    }

    return slugAsset;
  }

  (String, String) _periodLabelAndRange(int hourWib) {
    if (hourWib >= 6 && hourWib < 11) {
      return ('Rekomendasi Pagi', '06.00–11.00');
    }
    if (hourWib >= 11 && hourWib < 14) {
      return ('Rekomendasi Siang', '11.00–14.00');
    }
    if (hourWib >= 14 && hourWib < 17) {
      return ('Rekomendasi Sore', '14.00–17.00');
    }
    return ('Rekomendasi Malam', '17.00–22.00');
  }

  List<MenuItemModel> _timeRecommendations(
    StoreProvider store,
    int hourWib,
  ) {
    final available = store.menu.where((m) => m.available).toList();
    if (available.isEmpty) return const [];

    List<String> preferredKeywords;
    if (hourWib >= 6 && hourWib < 11) {
      preferredKeywords = [
        'pisang goreng',
        'mendoan',
        'ayam goreng',
        'kopi',
        'tengkleng',
      ];
    } else if (hourWib >= 11 && hourWib < 14) {
      preferredKeywords = [
        'tengkleng',
        'tongseng',
        'ayam goreng',
        'oseng mercon',
        'es teh',
      ];
    } else if (hourWib >= 14 && hourWib < 17) {
      preferredKeywords = [
        'mendoan',
        'pisang goreng',
        'sate kelinci',
        'bakmi godhog',
        'wedang',
      ];
    } else {
      preferredKeywords = [
        'tongseng',
        'tengkleng',
        'oseng mercon',
        'nasi goreng',
        'bakmi godhog',
      ];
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
      if (picked.length >= 6) break;
      if (!picked.any((p) => p.id == item.id)) {
        picked.add(item);
      }
    }
    return picked.take(6).toList();
  }

  List<MenuItemModel> _sortedRegularMenu(
    StoreProvider store,
    int hourWib,
    List<MenuItemModel> timeRecs,
  ) {
    final q = _searchQuery.trim().toLowerCase();
    final recIds = timeRecs.map((e) => e.id).toSet();

    final items = store.menu.where((m) {
      if (!m.available) return false;
      if (_onlyTimeRecommendations && !recIds.contains(m.id)) return false;
      if (q.isEmpty) return true;
      return m.name.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q) ||
          m.desc.toLowerCase().contains(q);
    }).toList();

    int priorityScore(MenuItemModel item) {
      final n = item.name.toLowerCase();
      if (hourWib >= 6 && hourWib < 11) {
        return n.contains('pisang goreng') ? 0 : (item.bestSeller ? 1 : 2);
      }
      if (hourWib >= 11 && hourWib < 14) {
        return n.contains('tengkleng') ? 0 : (item.bestSeller ? 1 : 2);
      }
      if (hourWib >= 14 && hourWib < 17) {
        return n.contains('mendoan') ? 0 : (item.bestSeller ? 1 : 2);
      }
      return n.contains('tongseng') ? 0 : (item.bestSeller ? 1 : 2);
    }

    items.sort((a, b) {
      switch (_sortMode) {
        case 'termurah':
          return a.price.compareTo(b.price);
        case 'termahal':
          return b.price.compareTo(a.price);
        case 'nama':
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case 'rekomendasi':
        default:
          final pa = priorityScore(a);
          final pb = priorityScore(b);
          if (pa != pb) return pa.compareTo(pb);
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
    });

    return items;
  }

  Widget _buildPhoto(
    String path, {
    double? height,
    double? width,
    BoxFit fit = BoxFit.cover,
  }) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: Image.asset(
        path,
        width: width ?? double.infinity,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          height: height ?? 160,
          width: width ?? double.infinity,
          color: const Color(0xFFE8F2EC),
          alignment: Alignment.center,
          child: const Icon(
            Icons.restaurant_menu,
            size: 36,
            color: Color(0xFF14452F),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomCartBar(BuildContext context, StoreProvider store) {
    final cartEntries = store.cartItems;
    if (cartEntries.isEmpty) {
      return const SizedBox.shrink();
    }

    final distinctItemCount = cartEntries.length;
    var activeIdx = cartEntries.indexWhere((e) => e.item.id == _activeCartMenuId);
    if (activeIdx < 0) activeIdx = cartEntries.length - 1;

    final target = cartEntries[activeIdx];

    void stepFocus(int delta) {
      final nextIdx =
          (activeIdx + delta + cartEntries.length) % cartEntries.length;
      setState(() {
        _activeCartMenuId = cartEntries[nextIdx].item.id;
      });
    }

    return Positioned(
      left: 14,
      right: 14,
      bottom: 12,
      child: Material(
        elevation: 5,
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFF14452F),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 9,
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => _openCart(context),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F),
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
                      Text(
                        'Total ${store.formatRp(store.cartQuote.total)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 11,
                          color: Color(0xFFC2DDD0),
                        ),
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

  Widget _buildFlashSaleCard(
    BuildContext context,
    StoreProvider store,
    MenuItemModel item,
  ) {
    final qty = _qtyInCart(store, item.id);

    return Container(
      width: 172,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2EBE5)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              _buildPhoto(_resolveMenuAsset(item), height: 116),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.bestSeller ? 'TOP PICK' : 'PILIHAN',
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 10.5,
                      color: Color(0xFF5A7869),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF142D21),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          store.formatRp(item.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFD32F2F),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      if (qty <= 0)
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _onAddMenu(store, item),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFF14452F),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 16,
                              color: Colors.white,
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
                                if (next <= 0 &&
                                    _activeCartMenuId == item.id) {
                                  setState(() => _activeCartMenuId = null);
                                }
                              },
                              child: Container(
                                width: 22,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F5F2),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: const Color(0xFF14452F),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.remove,
                                  size: 13,
                                  color: Color(0xFF14452F),
                                ),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 5),
                              child: Text(
                                '$qty',
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF142D21),
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                store.setCartQty(item.id, qty + 1);
                                setState(() => _activeCartMenuId = item.id);
                              },
                              child: Container(
                                width: 22,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF14452F),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.add,
                                  size: 13,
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
          ),
        ],
      ),
    );
  }

  Widget _buildRegularListTile(
    BuildContext context,
    StoreProvider store,
    MenuItemModel item,
  ) {
    final qty = _qtyInCart(store, item.id);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2EBE5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: _buildPhoto(
              _resolveMenuAsset(item),
              height: 88,
              width: 88,
            ),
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
                          color: Color(0xFF142D21),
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
                            color: Color(0xFFD32F2F),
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
                    color: Color(0xFF4B6B5B),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      store.formatRp(item.price),
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF14452F),
                      ),
                    ),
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
                              if (next <= 0 &&
                                  _activeCartMenuId == item.id) {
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
                                color: Color(0xFF142D21),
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

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final nowWib = DateTime.now().toUtc().add(const Duration(hours: 7));
    final period = _periodLabelAndRange(nowWib.hour);
    final flashItems = _timeRecommendations(store, nowWib.hour);
    final regularItems = _sortedRegularMenu(store, nowWib.hour, flashItems);

    return Container(
      color: const Color(0xFFF6F7F4),
      child: Stack(
        children: [
          ListView(
            padding:
                EdgeInsets.only(bottom: store.cartItems.isNotEmpty ? 76 : 28),
            children: [
              // 1. Full banner: foto resto malam memenuhi seluruh area banner
              SizedBox(
                width: double.infinity,
                height: 240,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildPhoto(
                      kHeroBannerAsset,
                      width: double.infinity,
                      height: 240,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      color: const Color(0xFF0A2418).withValues(alpha: 0.45),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD32F2F),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'WAROENG SR · REMOAH, BATURRADEN',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.7,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Masakan Jawa & Yogyakarta Sejak 2015',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              height: 1.2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Buka ${store.settings.openHour}–${store.settings.closeHour} WIB · 100% Halal',
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 12,
                              color: Color(0xFFC2DDD0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar & sorting ala katalog makanan
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (val) => setState(() => _searchQuery = val),
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 13.5,
                        color: Color(0xFF142D21),
                      ),
                      decoration: InputDecoration(
                        hintText: 'Mau maem apa hari ini, Dulur?',
                        hintStyle: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 12.5,
                          color: Color(0xFF6B8578),
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Color(0xFF14452F),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE2EBE5)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: Color(0xFFE2EBE5)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final opt in [
                            ('rekomendasi', 'Rekomendasi'),
                            ('termurah', 'Harga Terendah'),
                            ('termahal', 'Harga Tertinggi'),
                            ('nama', 'A–Z'),
                          ]) ...[
                            ChoiceChip(
                              label: Text(
                                opt.$2,
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _sortMode == opt.$1
                                      ? Colors.white
                                      : const Color(0xFF14452F),
                                ),
                              ),
                              selected: _sortMode == opt.$1,
                              selectedColor: const Color(0xFF14452F),
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Color(0xFFDCE6E0)),
                              onSelected: (_) =>
                                  setState(() => _sortMode = opt.$1),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Banner / Card Rekomendasi waktu (hilang saat filter "Lihat semua" aktif)
              if (!_onlyTimeRecommendations) ...[
                const SizedBox(height: 20),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.fromLTRB(14, 14, 0, 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFFFCC80)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.bolt,
                                        size: 18,
                                        color: Color(0xFFD32F2F),
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          period.$1,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontFamily: 'Georgia',
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF142D21),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Masakan sesuai jam WIB · ${period.$2}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 11.5,
                                      color: Color(0xFF5D4037),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _onlyTimeRecommendations = true;
                                });
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Lihat semua →',
                                softWrap: false,
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFD32F2F),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 214,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(right: 14),
                          itemCount: flashItems.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (_, idx) => _buildFlashSaleCard(
                            context,
                            store,
                            flashItems[idx],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // 3. Daftar menu (saat "Lihat semua" aktif, tampil hanya filter rekomendasi waktu)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _onlyTimeRecommendations
                              ? period.$1.toUpperCase()
                              : 'DAFTAR MENU',
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.9,
                            color: Color(0xFFD32F2F),
                          ),
                        ),
                        if (_onlyTimeRecommendations)
                          InkWell(
                            onTap: () => setState(
                              () => _onlyTimeRecommendations = false,
                            ),
                            child: const Text(
                              'Balik ke menu awal',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF14452F),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _onlyTimeRecommendations
                          ? period.$1
                          : 'Semua Menu Pilihan',
                      style: const TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF14452F),
                      ),
                    ),
                    if (_onlyTimeRecommendations) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFCC80)),
                        ),
                        child: Text(
                          'Menampilkan ${regularItems.length} menu pilihan ${period.$1}.',
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 12,
                            color: Color(0xFF5D4037),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (regularItems.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE2EBE5)),
                        ),
                        child: const Text(
                          'Menu tidak ditemukan untuk kata kunci tersebut.',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 13,
                            color: Color(0xFF4B6B5B),
                          ),
                        ),
                      )
                    else
                      for (var i = 0; i < regularItems.length; i++) ...[
                        _buildRegularListTile(context, store, regularItems[i]),
                        if (i < regularItems.length - 1)
                          const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // 4. Dipertahankan di home page: Cerita Kami saja
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFFE2EBE5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: _buildPhoto(kCeritaRestoAsset, height: 190),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'CERITA KAMI',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                          color: Color(0xFFD32F2F),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Dari Purwokerto Utara ke Rempoah',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF14452F),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Berdiri sejak 2015 di Jl. KS. Tubun No. 2B, Purwokerto Utara, kini Waroeng SR berdiri di Jl. Raya Baturraden, Rempoah — tetap menjaga resep tengkleng Mbah Sum, ibu pendiri dari Yogyakarta.',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 12.5,
                          height: 1.5,
                          color: Color(0xFF4B6B5B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 16,
                            color: Color(0xFF2E7D32),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Setiap hari ${store.settings.openHour}–${store.settings.closeHour} WIB',
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 12.5,
                              color: Color(0xFF142D21),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: Color(0xFF2E7D32),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Jl. Raya Baturraden, Rempoah, Banyumas · WA 0812-2920-1970',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 12.5,
                                color: Color(0xFF142D21),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed: () => widget.onNavigateTab?.call(3),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF14452F),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          side: const BorderSide(color: Color(0xFFDCE6E0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Baca Cerita Lengkap',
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