import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'pages/cart_page.dart';
import 'pages/cerita_page.dart';
import 'pages/home_page.dart';
import 'pages/kontak_page.dart';
import 'pages/lacak_pesanan_page.dart';
import 'pages/menu_page.dart';
import 'pages/paket_page.dart';
import 'pages/pesan_paket_page.dart';
import 'pages/reservasi_page.dart';
import 'pages/wisata_page.dart';
import 'providers/store_provider.dart';
import 'widgets/paket_receipt_view.dart';
import 'widgets/reservasi_receipt_view.dart';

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
    const inkDark = Color(0xFF142D21);

    return MaterialApp(
      title: 'Waroeng SR · Sedoeloer Rejeki',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Georgia',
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
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w700,
            color: inkDark,
          ),
          bodyLarge: TextStyle(
            fontFamily: 'Georgia',
            color: inkDark,
          ),
          bodyMedium: TextStyle(
            fontFamily: 'Georgia',
            color: inkDark,
          ),
          labelLarge: TextStyle(
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w700,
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
              fontFamily: 'Georgia',
              fontSize: 11.5,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _navIndex = 0;

  final List<TrackedReceiptInput> _allSubmittedReceipts = [];
  String? _latestReceiptCode;

  static const _navLabels = [
    'Beranda',
    'Menu',
    'Paket Hantaran',
    'Pesanan',
    'Reservasi',
    'Lacak Pesanan',
    'Cerita',
    'Wisata',
    'Kontak',
  ];

  int _bottomIndexFromNav() {
    if (_navIndex == 1 || _navIndex == 2 || _navIndex == 3) return 1;
    if (_navIndex == 4) return 2;
    if (_navIndex == 8) return 3;
    return 0;
  }

  void _openLacakNav({bool openDrawer = false}) {
    setState(() => _navIndex = 5);
    if (openDrawer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _scaffoldKey.currentState?.openDrawer();
      });
    }
  }

  void _addReceipt(TrackedReceiptInput receipt) {
    final cleanCode = receipt.code.trim().toUpperCase();
    if (cleanCode.isEmpty) return;

    setState(() {
      _latestReceiptCode = cleanCode;
      _allSubmittedReceipts.removeWhere(
        (item) => item.code.trim().toUpperCase() == cleanCode,
      );
      _allSubmittedReceipts.insert(0, receipt);
    });
  }

  void _handleReservationSubmitted(SubmittedReservationData data) {
    final cleanCode = data.code.trim().toUpperCase();
    if (cleanCode.isEmpty) return;

    final noteSuffix =
        data.note.trim().isEmpty ? '' : ' · Catatan: ${data.note.trim()}';

    final reservationReceipt = TrackedReceiptInput(
      code: cleanCode,
      category: 'reservasi',
      customerName: data.name,
      phone: data.phone,
      subtitle: 'Reservasi Meja · ${data.people} orang$noteSuffix',
      requestedTime: '${data.date} · ${data.time} WIB',
      confirmedTime: 'Menunggu konfirmasi admin',
      lines: [
        ('Meja Reservasi (${data.people} orang)', 'Gratis boking'),
      ],
      total: 0,
      paymentMethod: 'Bayar di resto',
      isPaid: false,
      helperNote:
          'Datang sesuai jadwal; sebutkan kode reservasi ke tim Waroeng SR.',
    );

    _addReceipt(reservationReceipt);
  }

  void _handlePaketSubmitted(SubmittedPaketData paket) {
    final cleanCode = paket.code.trim().toUpperCase();
    if (cleanCode.isEmpty) return;

    _addReceipt(
      TrackedReceiptInput(
        code: cleanCode,
        category: 'hantaran',
        customerName: paket.customerName,
        phone: paket.phone,
        subtitle: paket.deliveryOrTableInfo,
        requestedTime: paket.scheduleLabel,
        confirmedTime: 'Menunggu konfirmasi admin',
        lines: paket.lines,
        total: paket.total,
        paymentMethod: paket.paymentMethod,
        isPaid: paket.isPaid,
        helperNote: paket.note.trim().isEmpty
            ? 'Simpan kode pesanan untuk cek status.'
            : paket.note.trim(),
      ),
    );
  }

  TrackedReceiptInput? get _activeReceiptForLacak {
    return _allSubmittedReceipts.isNotEmpty
        ? _allSubmittedReceipts.first
        : null;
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
          onCheckOrderStatus: () {
            Navigator.of(context).pop();
            _openLacakNav(openDrawer: false);
          },
        ),
      ),
    );
  }

  void _openPesanPaketPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Waroeng SR · Pesan Paket')),
          body: PesanPaketPage(
            onBackToPaket: () => Navigator.of(context).pop(),
            onPaketSubmitted: _handlePaketSubmitted,
            onOrderSuccess: () {
              Navigator.of(context).pop();
              _openLacakNav(openDrawer: false);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_navIndex) {
      case 0:
        return HomePage(
          onNavigateTab: (idx) {
            if (idx == 0) {
              setState(() => _navIndex = 0);
            } else if (idx == 1) {
              setState(() => _navIndex = 1);
            } else if (idx == 2) {
              setState(() => _navIndex = 4);
            } else if (idx == 3) {
              setState(() => _navIndex = 6);
            } else if (idx == 4) {
              setState(() => _navIndex = 8);
            }
          },
          onCheckOrderStatus: () => _openLacakNav(openDrawer: false),
        );
      case 1:
        return MenuPage(
          title: 'Menu Waroeng SR',
          onOpenPaketHantaran: () => setState(() => _navIndex = 2),
          onOpenReservation: () => setState(() => _navIndex = 4),
          onCheckOrderStatus: () => _openLacakNav(openDrawer: false),
        );
      case 2:
        return PaketPage(
          onBackToMenu: () => setState(() => _navIndex = 1),
          onOpenPesanPaket: _openPesanPaketPage,
        );
      case 3:
        return MenuPage(
          title: 'Pesanan Menu',
          onOpenPaketHantaran: () => setState(() => _navIndex = 2),
          onOpenReservation: () => setState(() => _navIndex = 4),
          onCheckOrderStatus: () => _openLacakNav(openDrawer: false),
        );
      case 4:
        return ReservasiPage(
          onReservationSubmitted: _handleReservationSubmitted,
          onCheckStatus: () => _openLacakNav(openDrawer: false),
        );
      case 5:
        return LacakPesananPage(
          initialCode: _latestReceiptCode,
          submittedReceipt: _activeReceiptForLacak,
          submittedReceipts:
              List<TrackedReceiptInput>.from(_allSubmittedReceipts),
          onBackToMenu: () => setState(() => _navIndex = 1),
        );
      case 6:
        return const CeritaPage();
      case 7:
        return const WisataPage();
      default:
        return const KontakPage();
    }
  }

  Widget _buildPartnerButton(String label, VoidCallback onTap) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: const Color(0xFFFAFBF9),
          foregroundColor: const Color(0xFF142D21),
          side: const BorderSide(color: Color(0xFFD6E0DA)),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 14),
          shape: const StadiumBorder(),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final distinctItemCount = store.cartItems.length;

    return Scaffold(
      key: _scaffoldKey,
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
                        fontSize: 20,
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
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: ListTile(
                          dense: true,
                          tileColor: active
                              ? const Color(0xFFE8F5E9)
                              : Colors.transparent,
                          hoverColor: active
                              ? const Color(0xFFE8F5E9)
                              : Colors.transparent,
                          splashColor: const Color(0xFFE8F5E9),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          title: Text(
                            _navLabels[i],
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 14,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w400,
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
                _buildPartnerButton(
                  'Pesan lewat GoFood',
                  () => Navigator.pop(context),
                ),
                const SizedBox(height: 8),
                _buildPartnerButton(
                  'Pesan lewat GrabFood',
                  () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _bottomIndexFromNav(),
        onDestinationSelected: (btnIdx) {
          const mapIdx = [0, 1, 4, 8];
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