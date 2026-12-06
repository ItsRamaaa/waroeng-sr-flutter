import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/store_models.dart';
import 'pages/cart_page.dart';
import 'pages/home_page.dart';
import 'pages/reservasi_page.dart';
import 'providers/store_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => StoreProvider(),
      child: const WaroengSrApp(),
    ),
  );
}

class WaroengSrApp extends StatelessWidget {
  const WaroengSrApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF14452F);
    const accentRed = Color(0xFFD32F2F);
    const surfaceBg = Color(0xFFF6F7F4);

    return MaterialApp(
      title: 'Waroeng SR · Sedoeloer Rejeki',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: surfaceBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          secondary: accentRed,
          surface: Colors.white,
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w700,
            color: primaryGreen,
          ),
          titleLarge: TextStyle(
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w700,
            color: primaryGreen,
          ),
          titleMedium: TextStyle(
            fontWeight: FontWeight.w700,
            color: Color(0xFF142D21),
          ),
          bodyMedium: TextStyle(
            color: Color(0xFF142D21),
          ),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE3EFE8),
          elevation: 2,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final active = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? primaryGreen : const Color(0xFF4B6B5B),
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final active = states.contains(WidgetState.selected);
            return IconThemeData(
              color: active ? primaryGreen : const Color(0xFF4B6B5B),
              size: 22,
            );
          }),
        ),
      ),
      home: const CustomerShell(),
    );
  }
}

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _navIndex = 0;

  static const _navLabels = [
    'Beranda',
    'Menu',
    'Paket Hantaran',
    'Pesan',
    'Reservasi',
    'Cerita',
    'Wisata',
    'Kontak',
  ];

  int _bottomIndexFromNav() {
    if (_navIndex == 1 || _navIndex == 2 || _navIndex == 3) return 1;
    if (_navIndex == 4) return 2;
    if (_navIndex == 7) return 3;
    return 0;
  }

  void _openCartPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CartPage(
          onBrowseMenu: () {
            Navigator.of(context).pop();
            setState(() => _navIndex = 1);
          },
          onOpenReservation: () {
            Navigator.of(context).pop();
            setState(() => _navIndex = 4);
          },
        ),
      ),
    );
  }

  Widget _buildBody(StoreProvider store) {
    switch (_navIndex) {
      case 0:
        return HomePage(
          onNavigateTab: (idx) {
            const mapFromHome = [0, 1, 4, 7];
            if (idx >= 0 && idx < mapFromHome.length) {
              setState(() => _navIndex = mapFromHome[idx]);
            }
          },
        );
      case 1:
        return _MenuBrowseView(
          store: store,
          title: 'Menu Waroeng SR',
          onOpenCart: _openCartPage,
        );
      case 2:
        return const _InfoPageCard(
          title: 'Paket Panggang & Hantaran',
          body:
              'Ayam, entok, dan bebek panggang kuali tradisional — tanpa santan, minyak, dan pengawet. Cocok untuk acara keluarga, aqiqah, arisan, dan oleh-oleh.\n\nHubungi WhatsApp 0812-2920-1970 untuk pemesanan paket.',
          assetPath: 'assets/foto/paket/hantaran.jpeg',
        );
      case 3:
        return _MenuBrowseView(
          store: store,
          title: 'Pesan Menu',
          onOpenCart: _openCartPage,
        );
      case 4:
        return ReservasiPage(
          onCheckStatus: () => setState(() => _navIndex = 7),
        );
      case 5:
        return const _InfoPageCard(
          title: 'Cerita Waroeng SR',
          body:
              'Berdiri sejak 2015 di Jl. KS. Tubun No. 2B, Purwokerto Utara, dan kini berada di Jl. Raya Baturraden, Rempoah, Banyumas — tetap menjaga resep tengkleng dan masakan Jawa dari dapur Mbah Sum.',
          assetPath: 'assets/foto/resto/area-resto.jpeg',
        );
      case 6:
        return const _InfoPageCard(
          title: 'Wisata Sekitar',
          body:
              'Lokasi Waroeng SR di Jl. Raya Baturraden, Rempoah, Banyumas berada di jalur wisata menuju kawasan Baturraden sehingga pas untuk makan siang maupun makan malam keluarga.',
          assetPath: 'assets/foto/wisata/wisata.jpeg',
        );
      default:
        return const _ContactLocationView();
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final distinctItemCount = store.cartItems.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Waroeng SR · ${_navLabels[_navIndex]}'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              tooltip: 'Keranjang Pesanan',
              onPressed: _openCartPage,
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                  if (distinctItemCount > 0)
                    Positioned(
                      top: -5,
                      right: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD32F2F),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$distinctItemCount',
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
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
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Navigasi',
                      style: TextStyle(
                        fontFamily: 'Georgia',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF14452F),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: _navLabels.length,
                    itemBuilder: (_, i) {
                      final active = _navIndex == i;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFFE8F5E9)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          dense: true,
                          title: Text(
                            _navLabels[i],
                            style: TextStyle(
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                              color: active
                                  ? const Color(0xFF14452F)
                                  : const Color(0xFF142D21),
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            if (i == 3) {
                              _openCartPage();
                            } else {
                              setState(() => _navIndex = i);
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
                const Divider(),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Pesan lewat GoFood'),
                ),
                const SizedBox(height: 6),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Pesan lewat GrabFood'),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Buka 09.00–20.00 WIB',
                  style: TextStyle(fontSize: 12, color: Color(0xFF4B6B5B)),
                ),
                const SizedBox(height: 4),
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _navIndex = 7);
                  },
                  child: const Text(
                    'Lacak Pesanan →',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF14452F),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(store),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomIndexFromNav(),
        onDestinationSelected: (btnIdx) {
          const mapIdx = [0, 1, 4, 7];
          setState(() => _navIndex = mapIdx[btnIdx]);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu_outlined),
            selectedIcon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_seat_outlined),
            selectedIcon: Icon(Icons.event_seat),
            label: 'Reservasi',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Kontak',
          ),
        ],
      ),
    );
  }
}

class _MenuBrowseView extends StatefulWidget {
  final StoreProvider store;
  final String title;
  final VoidCallback onOpenCart;

  const _MenuBrowseView({
    required this.store,
    required this.title,
    required this.onOpenCart,
  });

  @override
  State<_MenuBrowseView> createState() => _MenuBrowseViewState();
}

class _MenuBrowseViewState extends State<_MenuBrowseView> {
  String _query = '';
  String _selectedCategory = 'Semua';
  String? _activeCartMenuId;

  int _qtyInCart(StoreProvider store, String menuId) {
    for (final entry in store.cartItems) {
      if (entry.item.id == menuId) return entry.qty;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final cartEntries = store.cartItems;
    final distinctItemCount = cartEntries.length;

    final cats = <String>{
      'Semua',
      for (final m in store.menu) m.category,
    }.toList();

    final filtered = store.menu.where((m) {
      final matchCat =
          _selectedCategory == 'Semua' || m.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchQuery = q.isEmpty ||
          m.name.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q);
      return matchCat && matchQuery;
    }).toList();

    ({MenuItemModel item, int qty})? target;
    var activeIdx = -1;
    if (cartEntries.isNotEmpty) {
      activeIdx = cartEntries.indexWhere((e) => e.item.id == _activeCartMenuId);
      if (activeIdx < 0) activeIdx = cartEntries.length - 1;
      target = cartEntries[activeIdx];
    }

    void stepFocus(int delta) {
      if (cartEntries.length <= 1 || activeIdx < 0) return;
      final nextIdx =
          (activeIdx + delta + cartEntries.length) % cartEntries.length;
      setState(() {
        _activeCartMenuId = cartEntries[nextIdx].item.id;
      });
    }

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            cartEntries.isNotEmpty ? 76 : 24,
          ),
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Cari menu Waroeng SR...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cats.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final c = cats[idx];
                  return ChoiceChip(
                    label: Text(c),
                    selected: _selectedCategory == c,
                    onSelected: (_) => setState(() => _selectedCategory = c),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('Menu tidak ditemukan.')),
              )
            else
              ...filtered.map((m) {
                final qty = _qtyInCart(store, m.id);
                return Card(
                  color: Colors.white,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      m.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(m.category),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          store.formatRp(m.price),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF14452F),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (qty <= 0)
                          IconButton(
                            tooltip: 'Tambah ke keranjang',
                            onPressed: () {
                              store.addToCart(m.id);
                              setState(() => _activeCartMenuId = m.id);
                            },
                            icon: const Icon(
                              Icons.add_circle,
                              color: Color(0xFF2E7D32),
                            ),
                          )
                        else
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () {
                                  final next = qty - 1;
                                  store.setCartQty(m.id, next);
                                  if (next <= 0 &&
                                      _activeCartMenuId == m.id) {
                                    setState(() => _activeCartMenuId = null);
                                  }
                                },
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F5F2),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: const Color(0xFF2E7D32),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.remove,
                                    size: 13,
                                    color: Color(0xFF2E7D32),
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  '$qty',
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  store.setCartQty(m.id, qty + 1);
                                  setState(() => _activeCartMenuId = m.id);
                                },
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2E7D32),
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
                  ),
                );
              }),
          ],
        ),
        if (target != null)
          Positioned(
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
                      onTap: widget.onOpenCart,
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
                      InkWell(
                        onTap: () => stepFocus(-1),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 24,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.chevron_left,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: widget.onOpenCart,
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
                      InkWell(
                        onTap: () => stepFocus(1),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          width: 24,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Icon(
                            Icons.chevron_right,
                            size: 17,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _InfoPageCard extends StatelessWidget {
  final String title;
  final String body;
  final String assetPath;

  const _InfoPageCard({
    required this.title,
    required this.body,
    required this.assetPath,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Colors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                assetPath,
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 190,
                  color: const Color(0xFFE8F5E9),
                  alignment: Alignment.center,
                  child: const Icon(Icons.storefront, size: 48),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(body, style: const TextStyle(height: 1.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactLocationView extends StatelessWidget {
  const _ContactLocationView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.location_on, color: Color(0xFF14452F)),
            title: Text(
              'Waroeng SR · Sedoeloer Rejeki',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'Jl. Raya Baturraden, Rempoah, Banyumas\nLokasi awal (2015): Jl. KS. Tubun No. 2B, Purwokerto Utara',
            ),
          ),
        ),
        SizedBox(height: 8),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.phone, color: Color(0xFF14452F)),
            title: Text('WhatsApp'),
            subtitle: Text('0812-2920-1970'),
          ),
        ),
        SizedBox(height: 8),
        Card(
          color: Colors.white,
          child: ListTile(
            leading: Icon(Icons.map, color: Color(0xFF14452F)),
            title: Text('Koordinat & Peta'),
            subtitle: Text(
              '-7.364206840327409, 109.2389047695279\nhttps://maps.app.goo.gl/QLWqxFYCDgnXBW7r8',
            ),
          ),
        ),
      ],
    );
  }
}