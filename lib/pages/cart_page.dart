import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/store_models.dart';
import '../providers/store_provider.dart';

const Map<String, String> _kCartAssetByKeyword = {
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

class CartPage extends StatefulWidget {
  final VoidCallback? onBrowseMenu;
  final VoidCallback? onOpenReservation;

  const CartPage({
    super.key,
    this.onBrowseMenu,
    this.onOpenReservation,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color _bgPaper = Color(0xFFFBF8F1);
  static const Color _cardSurface = Color(0xFFFFFFFF);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _warmTerracotta = Color(0xFFB83227);
  static const Color _creamTint = Color(0xFFF3ECE0);
  static const Color _borderWarm = Color(0xFFE5DEC9);
  static const Color _inkDark = Color(0xFF1D241F);
  static const Color _inkMuted = Color(0xFF5D6B62);

  OrderType _orderType = OrderType.makanTempat;
  PayMethod _payment = PayMethod.kasir;
  bool _pickupAsap = true;
  String _time = '';
  int _people = 2;
  String _tableNo = '';
  String _note = '';
  bool _qrisProofConfirmed = false;

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _timeCtrl = TextEditingController();
  final _peopleCtrl = TextEditingController(text: '2');
  final _tableCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = context.read<StoreProvider>().settings;
      setState(() {
        _orderType =
            s.acceptDinein ? OrderType.makanTempat : OrderType.bawaPulang;
      });
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _timeCtrl.dispose();
    _peopleCtrl.dispose();
    _tableCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String _resolveMenuAsset(MenuItemModel item) {
    final lowerName = item.name.toLowerCase().trim();
    for (final entry in _kCartAssetByKeyword.entries) {
      if (lowerName.contains(entry.key)) return entry.value;
    }
    final slug = lowerName
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return 'assets/menu/$slug.jpg';
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isError ? _warmTerracotta : _deepForest,
        content: Text(
          msg,
          style: const TextStyle(fontFamily: 'Georgia', color: Colors.white),
        ),
      ),
    );
  }

  InputDecoration _styledInput({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'Georgia',
        fontSize: 12.5,
        color: Color(0xFF8B968E),
      ),
      prefixIcon: icon == null ? null : Icon(icon, size: 18, color: _inkMuted),
      filled: true,
      fillColor: _bgPaper,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderWarm),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderWarm),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _deepForest, width: 1.5),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Georgia',
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: _inkDark,
        ),
      ),
    );
  }

  void _submitOrder(StoreProvider store) {
    final items = store.cartItems;
    if (items.isEmpty) {
      _snack('Keranjang masih kosong.', isError: true);
      return;
    }

    final name = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    if (name.isEmpty || phone.isEmpty) {
      _snack('Isi nama dan nomor WhatsApp.', isError: true);
      return;
    }

    if (_payment == PayMethod.qris && !_qrisProofConfirmed) {
      _snack('Konfirmasi bukti bayar QRIS terlebih dahulu.', isError: true);
      return;
    }

    final res = store.placeOrder(
      PlaceOrderParams(
        type: _orderType,
        items: [
          for (final entry in items)
            CartEntry(menuId: entry.item.id, qty: entry.qty),
        ],
        payment: _payment,
        name: name,
        phone: phone,
        pickupAsap: _orderType == OrderType.bawaPulang ? _pickupAsap : false,
        pickupTime: _time,
        people: _orderType == OrderType.makanTempat ? _people : null,
        tableNo: _tableNo.trim(),
        note: _note.trim(),
        proof: _payment == PayMethod.qris && _qrisProofConfirmed
            ? 'qris_confirmed'
            : null,
      ),
    );

    if (!res.ok || res.data == null) {
      _snack(res.error ?? 'Gagal mengirim pesanan.', isError: true);
      return;
    }

    final order = res.data!;
    _nameCtrl.clear();
    _phoneCtrl.clear();
    _timeCtrl.clear();
    _tableCtrl.clear();
    _noteCtrl.clear();
    setState(() {
      _time = '';
      _tableNo = '';
      _note = '';
      _qrisProofConfirmed = false;
    });

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _cardSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Pesanan #${store.orderNo(order)} Terkirim!',
          style: const TextStyle(
            fontFamily: 'Georgia',
            fontWeight: FontWeight.w700,
            color: _deepForest,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pemesan: ${order.name} (${order.phone})',
              style: const TextStyle(fontFamily: 'Georgia', fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'Tipe: ${_orderType == OrderType.makanTempat ? 'Makan di Tempat' : 'Bawa Pulang'} · ${order.pickupTime}',
              style: const TextStyle(fontFamily: 'Georgia', fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              'Pembayaran: ${_payment == PayMethod.qris ? 'QRIS' : 'Bayar di Kasir'}',
              style: const TextStyle(fontFamily: 'Georgia', fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              'Total: ${store.formatRp(order.total)}',
              style: const TextStyle(
                fontFamily: 'Georgia',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _warmTerracotta,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(backgroundColor: _deepForest),
            child: const Text(
              'Selesai',
              style: TextStyle(fontFamily: 'Georgia'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final items = store.cartItems;
    final quote = store.cartQuote;
    final settings = store.settings;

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
                color: Color(0xFFC8DFD2),
              ),
            ),
          ],
        ),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () {
                store.clearCart();
                _snack('Keranjang dikosongkan');
              },
              child: const Text(
                'Kosongkan',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFFFCDD2),
                ),
              ),
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _cardSurface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderWarm),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        size: 44,
                        color: _warmTerracotta,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Belum ada menu di daftar pesanan.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 13.5,
                          color: _inkMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          if (widget.onBrowseMenu != null) {
                            widget.onBrowseMenu!();
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _deepForest,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Pilih Menu Waroeng SR',
                          style: TextStyle(
                            fontFamily: 'Georgia',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : Column(
              children: [
                // Strip catatan dapur bernuansa hangat (bukan banner hijau penuh ala GoFood)
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                  decoration: const BoxDecoration(
                    color: _creamTint,
                    border: Border(bottom: BorderSide(color: _borderWarm)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department_outlined,
                        size: 17,
                        color: _warmTerracotta,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          (quote.promo != null && quote.discount > 0)
                              ? 'Potongan ${store.formatRp(quote.discount)} aktif (${quote.promo!.name})'
                              : 'Buka ${settings.openHour}–${settings.closeHour} WIB · Resep dapur Mbah Sum · Halal',
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _inkDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                    children: [
                      // 1. Segmented bar tipe layanan (langsung kelihatan & bisa diklik)
                      if (settings.acceptTakeaway && settings.acceptDinein)
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: _cardSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _borderWarm),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _segmentTab(
                                  label: 'Makan di Tempat',
                                  icon: Icons.restaurant,
                                  selected: _orderType == OrderType.makanTempat,
                                  onTap: () => setState(
                                    () => _orderType = OrderType.makanTempat,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _segmentTab(
                                  label: 'Bawa Pulang',
                                  icon: Icons.takeout_dining_outlined,
                                  selected: _orderType == OrderType.bawaPulang,
                                  onTap: () => setState(
                                    () => _orderType = OrderType.bawaPulang,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 12),

                      // 2. Card Daftar Item ala bon warung dengan tombol + menu di header
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _cardSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _borderWarm),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Pesanan (${items.length} item)',
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: _deepForest,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    if (widget.onBrowseMenu != null) {
                                      widget.onBrowseMenu!();
                                    } else {
                                      Navigator.of(context).pop();
                                    }
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _bgPaper,
                                      borderRadius: BorderRadius.circular(8),
                                      border:
                                          Border.all(color: _warmTerracotta),
                                    ),
                                    child: const Text(
                                      '+ Menu lain',
                                      style: TextStyle(
                                        fontFamily: 'Georgia',
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: _warmTerracotta,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            for (var i = 0; i < items.length; i++) ...[
                              if (i > 0)
                                const Divider(height: 20, color: _borderWarm),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.asset(
                                      _resolveMenuAsset(items[i].item),
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 64,
                                        height: 64,
                                        color: _creamTint,
                                        child: const Icon(
                                          Icons.restaurant_menu,
                                          color: _deepForest,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          items[i].item.name,
                                          style: const TextStyle(
                                            fontFamily: 'Georgia',
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: _inkDark,
                                          ),
                                        ),
                                        Text(
                                          items[i].item.category,
                                          style: const TextStyle(
                                            fontFamily: 'Georgia',
                                            fontSize: 11,
                                            color: _inkMuted,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              store.formatRp(
                                                items[i].item.price *
                                                    items[i].qty,
                                              ),
                                              style: const TextStyle(
                                                fontFamily: 'Georgia',
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: _warmTerracotta,
                                              ),
                                            ),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _qtySquareBtn(
                                                  icon: Icons.remove,
                                                  onTap: () => store.setCartQty(
                                                    items[i].item.id,
                                                    items[i].qty - 1,
                                                  ),
                                                ),
                                                Padding(
                                                  padding: const EdgeInsets
                                                      .symmetric(horizontal: 9),
                                                  child: Text(
                                                    '${items[i].qty}',
                                                    style: const TextStyle(
                                                      fontFamily: 'Georgia',
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                _qtySquareBtn(
                                                  icon: Icons.add,
                                                  onTap: () => store.setCartQty(
                                                    items[i].item.id,
                                                    items[i].qty + 1,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                InkWell(
                                                  onTap: () => store.setCartQty(
                                                    items[i].item.id,
                                                    0,
                                                  ),
                                                  child: const Icon(
                                                    Icons.delete_outline,
                                                    size: 18,
                                                    color: _warmTerracotta,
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
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 3. Detail Pemesan
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: _cardSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _borderWarm),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Data Pemesan',
                              style: TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: _deepForest,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _fieldLabel('Nama Pemesan'),
                            TextField(
                              controller: _nameCtrl,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13,
                                color: _inkDark,
                              ),
                              decoration: _styledInput(
                                hint: 'Masukkan nama lengkap',
                                icon: Icons.person_outline,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _fieldLabel('Nomor WhatsApp'),
                            TextField(
                              controller: _phoneCtrl,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13,
                                color: _inkDark,
                              ),
                              decoration: _styledInput(
                                hint: 'Contoh: 081229201970',
                                icon: Icons.phone_outlined,
                              ),
                            ),
                            if (_orderType == OrderType.makanTempat) ...[
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fieldLabel('Jam Datang'),
                                        TextField(
                                          controller: _timeCtrl,
                                          onChanged: (v) =>
                                              setState(() => _time = v),
                                          style: const TextStyle(
                                            fontFamily: 'Georgia',
                                            fontSize: 13,
                                            color: _inkDark,
                                          ),
                                          decoration: _styledInput(
                                            hint: '18:30',
                                            icon: Icons.schedule,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fieldLabel('Jumlah Orang'),
                                        TextField(
                                          controller: _peopleCtrl,
                                          keyboardType: TextInputType.number,
                                          onChanged: (v) => setState(
                                            () =>
                                                _people = int.tryParse(v) ?? 1,
                                          ),
                                          style: const TextStyle(
                                            fontFamily: 'Georgia',
                                            fontSize: 13,
                                            color: _inkDark,
                                          ),
                                          decoration: _styledInput(
                                            hint: '2',
                                            icon: Icons.groups_outlined,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _fieldLabel('Nomor Meja (opsional)'),
                              TextField(
                                controller: _tableCtrl,
                                onChanged: (v) =>
                                    setState(() => _tableNo = v),
                                style: const TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 13,
                                  color: _inkDark,
                                ),
                                decoration: _styledInput(
                                  hint: 'Contoh: 7',
                                  icon: Icons.table_restaurant_outlined,
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: _bgPaper,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: _borderWarm),
                                ),
                                child: SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: _pickupAsap,
                                  activeColor: _deepForest,
                                  onChanged: (v) =>
                                      setState(() => _pickupAsap = v),
                                  title: Text(
                                    'Ambil secepatnya (~${settings.minDelay} menit)',
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              if (!_pickupAsap) ...[
                                const SizedBox(height: 12),
                                _fieldLabel('Jam Ambil (HH:MM)'),
                                TextField(
                                  controller: _timeCtrl,
                                  onChanged: (v) =>
                                      setState(() => _time = v),
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 13,
                                    color: _inkDark,
                                  ),
                                  decoration: _styledInput(
                                    hint: '17:30',
                                    icon: Icons.schedule,
                                  ),
                                ),
                              ],
                            ],
                            const SizedBox(height: 12),
                            _fieldLabel('Catatan Dapur (opsional)'),
                            TextField(
                              controller: _noteCtrl,
                              onChanged: (v) => setState(() => _note = v),
                              style: const TextStyle(
                                fontFamily: 'Georgia',
                                fontSize: 13,
                                color: _inkDark,
                              ),
                              decoration: _styledInput(
                                hint: 'Contoh: sambal dipisah, tidak pedas',
                                icon: Icons.edit_note,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // 4. Rincian Pembayaran
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _cardSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _borderWarm),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Subtotal',
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 13,
                                    color: _inkMuted,
                                  ),
                                ),
                                Text(
                                  store.formatRp(quote.subtotal),
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: _inkDark,
                                  ),
                                ),
                              ],
                            ),
                            if (quote.discount > 0 && quote.promo != null) ...[
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    quote.promo!.name,
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 12,
                                      color: _warmTerracotta,
                                    ),
                                  ),
                                  Text(
                                    '-${store.formatRp(quote.discount)}',
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _warmTerracotta,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const Divider(height: 18, color: _borderWarm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Bayar',
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: _deepForest,
                                  ),
                                ),
                                Text(
                                  store.formatRp(quote.total),
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: _deepForest,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      if (_payment == PayMethod.qris) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: _cardSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _borderWarm),
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.asset(
                                  settings.qris,
                                  height: 180,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Text(
                                      'QRIS Waroeng SR',
                                      style: TextStyle(fontFamily: 'Georgia'),
                                    ),
                                  ),
                                ),
                              ),
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                value: _qrisProofConfirmed,
                                activeColor: _deepForest,
                                onChanged: (v) => setState(
                                  () => _qrisProofConfirmed = v ?? false,
                                ),
                                title: const Text(
                                  'Saya sudah membayar via QRIS & siap konfirmasi bukti bayar',
                                  style: TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Bottom bar bergaya struk/kasir Waroeng SR
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  decoration: const BoxDecoration(
                    color: _cardSurface,
                    border: Border(top: BorderSide(color: _borderWarm)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _payOptionTile(
                                selected: _payment == PayMethod.kasir,
                                icon: Icons.storefront_outlined,
                                title: 'Bayar Kasir',
                                onTap: () => setState(() {
                                  _payment = PayMethod.kasir;
                                  _qrisProofConfirmed = false;
                                }),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _payOptionTile(
                                selected: _payment == PayMethod.qris,
                                icon: Icons.qr_code_2,
                                title: 'QRIS',
                                onTap: () => setState(() {
                                  _payment = PayMethod.qris;
                                }),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: (_payment == PayMethod.qris &&
                                    !_qrisProofConfirmed)
                                ? null
                                : () => _submitOrder(store),
                            style: FilledButton.styleFrom(
                              backgroundColor: _deepForest,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  (_payment == PayMethod.qris &&
                                          !_qrisProofConfirmed)
                                      ? 'Konfirmasi QRIS Dulu'
                                      : 'Kirim Pesanan',
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  store.formatRp(quote.total),
                                  style: const TextStyle(
                                    fontFamily: 'Georgia',
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w900,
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
              ],
            ),
    );
  }

  Widget _segmentTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? _deepForest : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? Colors.white : _inkMuted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : _inkDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qtySquareBtn({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: _bgPaper,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: _borderWarm),
        ),
        child: Icon(icon, size: 14, color: _deepForest),
      ),
    );
  }

  Widget _payOptionTile({
    required bool selected,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? _creamTint : _bgPaper,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _deepForest : _borderWarm,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? _deepForest : _inkMuted,
            ),
            const SizedBox(width: 7),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Georgia',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? _deepForest : _inkDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}