import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/store_models.dart';

class RecTimeSlot {
  final RecTime id;
  final String label;
  final String jam;

  const RecTimeSlot({required this.id, required this.label, required this.jam});
}

const kRecTimes = [
  RecTimeSlot(id: RecTime.pagi, label: 'Pagi', jam: '09.00-11.00'),
  RecTimeSlot(id: RecTime.siang, label: 'Siang', jam: '11.00-14.00'),
  RecTimeSlot(id: RecTime.sore, label: 'Sore', jam: '14.00-17.00'),
  RecTimeSlot(id: RecTime.malam, label: 'Malam', jam: '17.00-tutup'),
];

const kPackagePrices = {
  'tempat': {'ons': 125000, 'kg': 150000},
  'hantaran': {
    'ons': [85000, 160000, 225000],
    'kg': [115000, 220000, 315000],
  },
};

const kSeedCategories = [
  CategoryItem(id: 'c1', name: 'Kambing dan Kelinci'),
  CategoryItem(id: 'c2', name: 'Bakmi Asli Jogja'),
  CategoryItem(id: 'c3', name: 'Oseng-oseng'),
  CategoryItem(id: 'c4', name: 'Ikan'),
  CategoryItem(id: 'c5', name: 'Ayam dan Bebek'),
  CategoryItem(id: 'c6', name: 'Kopi dan Aneka Minuman'),
  CategoryItem(id: 'c7', name: 'Cemilan'),
];

const kSeedMenu = [
  MenuItemModel(id: 'm1', name: 'Tengkleng Kambing', category: 'Kambing dan Kelinci', desc: 'Khas Jogja, bumbu rempah tanpa santan', price: 40000, recTimes: [RecTime.siang], bestSeller: true),
  MenuItemModel(id: 'm2', name: 'Tongseng Kambing', category: 'Kambing dan Kelinci', desc: 'Olahan kambing berkuah gurih', price: 30000, recTimes: [RecTime.siang, RecTime.malam], bestSeller: true),
  MenuItemModel(id: 'm3', name: 'Gulai / Sop Ikan Patin', category: 'Ikan', desc: 'Kuah hangat, patin segar', price: 15000, recTimes: [RecTime.siang], bestSeller: true),
  MenuItemModel(id: 'm4', name: 'Nasi Goreng Kambing', category: 'Kambing dan Kelinci', desc: 'Nasi goreng khas waroeng', price: 25000, recTimes: [RecTime.malam]),
  MenuItemModel(id: 'm5', name: 'Sate Kelinci', category: 'Kambing dan Kelinci', desc: 'Sate kelinci bumbu kecap', price: 25000, recTimes: [RecTime.malam]),
  MenuItemModel(id: 'm6', name: 'Bakmi Godhog Jogja', category: 'Bakmi Asli Jogja', desc: 'Bakmi rebus kuah kaldu ayam kampung', price: 20000, recTimes: [RecTime.pagi, RecTime.malam]),
  MenuItemModel(id: 'm7', name: 'Bakmi Goreng Jogja', category: 'Bakmi Asli Jogja', desc: 'Bakmi goreng arang khas Jogja', price: 20000, recTimes: [RecTime.pagi]),
  MenuItemModel(id: 'm8', name: 'Oseng Mercon', category: 'Oseng-oseng', desc: 'Pedas menggigit khas Jogja', price: 25000, recTimes: [RecTime.sore]),
  MenuItemModel(id: 'm9', name: 'Oseng Kikil', category: 'Oseng-oseng', desc: 'Kikil empuk bumbu pedas manis', price: 20000, recTimes: [RecTime.siang]),
  MenuItemModel(id: 'm10', name: 'Ayam Goreng Kampung', category: 'Ayam dan Bebek', desc: 'Ayam kampung kremes renyah', price: 22000, recTimes: [RecTime.sore]),
  MenuItemModel(id: 'm11', name: 'Bebek Goreng', category: 'Ayam dan Bebek', desc: 'Bebek goreng, sambal korek', price: 35000, recTimes: [RecTime.malam]),
  MenuItemModel(id: 'm12', name: 'Es Teh Manis', category: 'Kopi dan Aneka Minuman', desc: 'Segar', price: 5000, recTimes: [RecTime.siang]),
  MenuItemModel(id: 'm13', name: 'Kopi Tubruk', category: 'Kopi dan Aneka Minuman', desc: 'Kopi hitam pekat', price: 6000, recTimes: [RecTime.pagi, RecTime.sore]),
  MenuItemModel(id: 'm14', name: 'Wedang Tape Ketan', category: 'Kopi dan Aneka Minuman', desc: 'Hangat, manis legit', price: 10000, recTimes: [RecTime.malam]),
  MenuItemModel(id: 'm15', name: 'Tempe Mendoan', category: 'Cemilan', desc: 'Mendoan hangat sambal kecap', price: 10000, recTimes: [RecTime.sore, RecTime.pagi]),
  MenuItemModel(id: 'm16', name: 'Pisang Goreng', category: 'Cemilan', desc: 'Pisang kepok goreng renyah', price: 10000, recTimes: [RecTime.sore]),
];

const kSeedPromos = [
  PromoItem(id: 'p1', name: 'Promo Makan Siang', kind: 'nominal', value: 5000, active: true, minBelanja: 50000, jamMulai: 11, jamSelesai: 14, tglMulai: '', tglSelesai: '', appliesTo: 'all', itemIds: [], quota: null, used: 0, createdAt: '2025-01-01T00:00:00Z'),
  PromoItem(id: 'p2', name: 'Diskon Kopi Sore', kind: 'persen', value: 10, active: true, minBelanja: 0, jamMulai: 14, jamSelesai: 17, tglMulai: '2026-12-01', tglSelesai: '2026-12-31', appliesTo: 'items', itemIds: ['m13'], quota: 100, used: 0, createdAt: '2025-01-02T00:00:00Z'),
  PromoItem(id: 'p3', name: 'Paket Hemat Keluarga', kind: 'nominal', value: 10000, active: false, minBelanja: 150000, jamMulai: 9, jamSelesai: 20, tglMulai: '', tglSelesai: '', appliesTo: 'all', itemIds: [], quota: null, used: 0, createdAt: '2025-01-03T00:00:00Z'),
];

const kSeedSettings = StoreSettings(
  qris: 'assets/images/qris/qris.jpeg',
  acceptTakeaway: true,
  acceptDinein: true,
  acceptDelivery: true,
  minDelay: 30,
  paketQuota: 10,
  preOrderDays: 1,
  gofood: 'https://gofood.co.id',
  grabfood: 'https://food.grab.com',
  openHour: '09.00',
  closeHour: '20.00',
  wa: '6281229201970',
  maxGuests: 30,
  holdMinutes: 30,
  requirePaidQris: true,
);

const kSeedRecs = {
  RecTime.pagi: ['m6', 'm7', 'm13', 'm15'],
  RecTime.siang: ['m1', 'm2', 'm3', 'm12'],
  RecTime.sore: ['m8', 'm10', 'm15', 'm16'],
  RecTime.malam: ['m11', 'm5', 'm4', 'm14'],
};

class StoreProvider extends ChangeNotifier {
  final Random _rng = Random();

  final List<CategoryItem> categories = List.of(kSeedCategories);
  final List<MenuItemModel> menu = List.of(kSeedMenu);
  final List<PromoItem> promos = List.of(kSeedPromos);
  final List<CartEntry> cart = [];
  final List<OrderRecord> orders = [];
  final List<ReservationRecord> reservations = [];
  StoreSettings settings = kSeedSettings;

  RecMode recMode = RecMode.manual;
  int recCount = 4;
  bool recHideUnavailable = true;
  final Map<RecTime, List<String>> recRules = {
    for (final e in kSeedRecs.entries) e.key: List.of(e.value),
  };

  DateTime _wibNow([DateTime? utc]) {
    final base = (utc ?? DateTime.now()).toUtc();
    return base.add(const Duration(hours: 7));
  }

  int get wibHour => _wibNow().hour;
  int get wibMinutes => _wibNow().hour * 60 + _wibNow().minute;

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  String get wibToday => _formatDate(_wibNow());

  String addDays(String isoDate, int days) {
    final parts = isoDate.split('-').map(int.parse).toList();
    final d = DateTime.utc(parts[0], parts[1], parts[2]).add(Duration(days: days));
    return _formatDate(d);
  }

  int toMin(String hhmm) {
    final clean = hhmm.replaceAll('.', ':').split(':');
    final h = int.tryParse(clean[0]) ?? 0;
    final m = clean.length > 1 ? (int.tryParse(clean[1]) ?? 0) : 0;
    return h * 60 + m;
  }

  RecTime slotOfHour(int h) {
    if (h < 11) return RecTime.pagi;
    if (h < 14) return RecTime.siang;
    if (h < 17) return RecTime.sore;
    return RecTime.malam;
  }

  RecTime get periodNow => slotOfHour(wibHour);

  String formatRp(int amount) {
    final neg = amount < 0 ? '-' : '';
    final digits = amount.abs().round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return '${neg}Rp ${buf.toString()}';
  }

  String orderNo(OrderRecord o) => 'WSR-${o.number}';

  String slugify(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');

  String menuPhoto(MenuItemModel m) => m.photo ?? 'assets/images/menu/${slugify(m.name)}.jpg';

  String? normalizePhone(String raw) {
    var d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('0')) {
      d = '62${d.substring(1)}';
    } else if (d.startsWith('8')) {
      d = '62$d';
    }
    return RegExp(r'^62\d{8,13}$').hasMatch(d) ? d : null;
  }

  MenuItemModel? menuById(String id) {
    for (final m in menu) {
      if (m.id == id) return m;
    }
    return null;
  }

  bool inOpenHours(String t) {
    final m = toMin(t);
    return m >= toMin(settings.openHour) && m <= toMin(settings.closeHour);
  }

  String _uid() => '${_rng.nextInt(900000) + 100000}_${DateTime.now().microsecondsSinceEpoch}';

  String _token() {
    const chars = 'abcdefghijkmnpqrstuvwxyz23456789';
    return List.generate(16, (_) => chars[_rng.nextInt(chars.length)]).join();
  }

  int _randomNo(Set<int> taken) {
    for (var i = 0; i < 300; i++) {
      final n = 1000 + _rng.nextInt(9000);
      if (!taken.contains(n)) return n;
    }
    var n = 10000 + _rng.nextInt(90000);
    while (taken.contains(n)) {
      n = 10000 + _rng.nextInt(90000);
    }
    return n;
  }

  void addToCart(String menuId, [int qty = 1]) {
    final idx = cart.indexWhere((i) => i.menuId == menuId);
    if (idx >= 0) {
      final nextQty = (cart[idx].qty + qty).clamp(1, 50);
      cart[idx] = cart[idx].copyWith(qty: nextQty);
    } else {
      cart.add(CartEntry(menuId: menuId, qty: qty.clamp(1, 50)));
    }
    notifyListeners();
  }

  void setCartQty(String menuId, int qty) {
    final idx = cart.indexWhere((i) => i.menuId == menuId);
    if (idx < 0) return;
    if (qty <= 0) {
      cart.removeAt(idx);
    } else {
      cart[idx] = cart[idx].copyWith(qty: qty.clamp(1, 50));
    }
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    notifyListeners();
  }

  List<({MenuItemModel item, int qty})> get cartItems {
    final out = <({MenuItemModel item, int qty})>[];
    for (final c in cart) {
      final m = menuById(c.menuId);
      if (m != null) out.add((item: m, qty: c.qty));
    }
    return out;
  }

  int get cartCount => cart.fold(0, (acc, i) => acc + i.qty);

  bool promoValidNow(PromoItem p) {
    final h = wibHour;
    final today = wibToday;
    final dateOk = (p.tglMulai.isEmpty || today.compareTo(p.tglMulai) >= 0) &&
        (p.tglSelesai.isEmpty || today.compareTo(p.tglSelesai) <= 0);
    final timeOk = h >= p.jamMulai && h < p.jamSelesai;
    final quotaOk = p.quota == null || p.used < p.quota!;
    return p.active && dateOk && timeOk && quotaOk;
  }

  PriceQuote quote(List<CartEntry> items) {
    final lines = <({MenuItemModel m, int qty})>[];
    for (final i in items) {
      final m = menuById(i.menuId);
      if (m != null) lines.add((m: m, qty: i.qty));
    }
    final subtotal = lines.fold(0, (acc, l) => acc + l.m.price * l.qty);
    PromoItem? bestPromo;
    var bestDiscount = 0;

    for (final p in promos) {
      if (!promoValidNow(p) || subtotal < p.minBelanja) continue;
      final base = p.appliesTo == 'all'
          ? subtotal
          : lines.where((l) => p.itemIds.contains(l.m.id)).fold(0, (acc, l) => acc + l.m.price * l.qty);
      if (base <= 0) continue;
      final rawDisc = p.kind == 'nominal' ? p.value : ((base * p.value) ~/ 100);
      final disc = rawDisc.clamp(0, base);
      if (bestPromo == null ||
          disc > bestDiscount ||
          (disc == bestDiscount && p.createdAt.compareTo(bestPromo.createdAt) < 0)) {
        bestPromo = p;
        bestDiscount = disc;
      }
    }

    return PriceQuote(
      subtotal: subtotal,
      discount: bestDiscount,
      promo: bestPromo,
      total: subtotal - bestDiscount,
    );
  }

  PriceQuote get cartQuote => quote(cart);

  List<PromoItem> get bannerPromos {
    final today = wibToday;
    return promos.where((p) {
      final dateOk = (p.tglMulai.isEmpty || today.compareTo(p.tglMulai) >= 0) &&
          (p.tglSelesai.isEmpty || today.compareTo(p.tglSelesai) <= 0);
      final quotaOk = p.quota == null || p.used < p.quota!;
      return p.active && dateOk && quotaOk;
    }).toList();
  }

  List<MenuItemModel> recommend(RecTime slot) {
    bool show(MenuItemModel x) => !recHideUnavailable || x.available;
    var manual = (recRules[slot] ?? const <String>[])
        .map(menuById)
        .whereType<MenuItemModel>()
        .where(show)
        .toList();
    if (manual.isEmpty) {
      manual = menu.where((x) => x.bestSeller && show(x)).toList();
    }

    final cutoff = DateTime.now().toUtc().subtract(const Duration(days: 28));
    final counts = <String, int>{};
    var totalQty = 0;
    for (final o in orders) {
      if (o.status == OrderStatus.dibatalkan) continue;
      final created = DateTime.tryParse(o.createdAt)?.toUtc();
      if (created == null || created.isBefore(cutoff)) continue;
      if (slotOfHour(_wibNow(created).hour) != slot) continue;
      for (final it in o.items) {
        if (menuById(it.menuId) != null) {
          counts[it.menuId] = (counts[it.menuId] ?? 0) + it.qty;
          totalQty += it.qty;
        }
      }
    }

    final auto = menu.where((x) => (counts[x.id] ?? 0) > 0 && show(x)).toList()
      ..sort((a, b) => (counts[b.id] ?? 0).compareTo(counts[a.id] ?? 0));

    final combined = switch (recMode) {
      RecMode.manual => manual,
      RecMode.otomatis => totalQty >= 5 ? auto : manual,
      RecMode.gabungan => [...manual, ...auto.where((x) => !manual.contains(x))],
    };

    return combined.take(recCount).toList();
  }

  ActionResult<OrderRecord> placeOrder(PlaceOrderParams o) {
    final isPkg = o.type == OrderType.paketTempat || o.type == OrderType.paketHantaran;
    final cleanName = o.name.trim();
    if (cleanName.length < 2 || cleanName.length > 80) {
      return ActionResult.failure('Nama harus 2 sampai 80 karakter.');
    }
    final phone = normalizePhone(o.phone);
    if (phone == null) {
      return ActionResult.failure('Nomor WhatsApp tidak valid (contoh: 081234567890).');
    }
    if (o.type == OrderType.bawaPulang && !settings.acceptTakeaway) {
      return ActionResult.failure('Pesanan bawa pulang sedang tidak diterima.');
    }
    if ((o.type == OrderType.makanTempat || o.type == OrderType.paketTempat) && !settings.acceptDinein) {
      return ActionResult.failure('Pesanan makan di tempat sedang tidak diterima.');
    }
    if (o.type == OrderType.paketHantaran && (o.pkg?.courier?.isNotEmpty ?? false) && !settings.acceptDelivery) {
      return ActionResult.failure('Pengiriman paket sedang tidak diterima.');
    }
    if ((o.note ?? '').length > 300) {
      return ActionResult.failure('Catatan maksimal 300 karakter.');
    }

    late final List<OrderLineItem> items;
    late final PriceQuote q;
    late final String pickupTime;

    if (!isPkg) {
      final list = o.items ?? const <CartEntry>[];
      if (list.isEmpty) return ActionResult.failure('Pesanan harus berisi minimal satu menu.');
      if (list.any((i) => i.qty < 1 || i.qty > 50)) {
        return ActionResult.failure('Jumlah tiap menu harus 1 sampai 50.');
      }
      final unavailableNames = <String>[];
      for (final i in list) {
        final m = menuById(i.menuId);
        if (m == null || !m.available) unavailableNames.add(m?.name ?? 'menu tidak dikenal');
      }
      if (unavailableNames.isNotEmpty) {
        return ActionResult.failure('Menu sedang habis: ${unavailableNames.join(', ')}');
      }
      items = list.map((i) {
        final m = menuById(i.menuId)!;
        return OrderLineItem(menuId: m.id, name: m.name, price: m.price, qty: i.qty);
      }).toList();
      q = quote(list);

      if (o.type == OrderType.bawaPulang) {
        if (o.pickupAsap) {
          pickupTime = 'Secepatnya (+- ${settings.minDelay} menit)';
        } else {
          final pt = o.pickupTime ?? '';
          if (pt.isEmpty) return ActionResult.failure('Pilih jam ambil.');
          if (toMin(pt) < wibMinutes + settings.minDelay) {
            return ActionResult.failure('Jam ambil minimal ${settings.minDelay} menit dari sekarang.');
          }
          if (!inOpenHours(pt)) {
            return ActionResult.failure('Jam ambil harus dalam jam buka ${settings.openHour} - ${settings.closeHour}.');
          }
          pickupTime = pt;
        }
      } else {
        final pt = o.pickupTime ?? '';
        if (pt.isEmpty) return ActionResult.failure('Isi jam kedatangan.');
        if (toMin(pt) < wibMinutes) {
          return ActionResult.failure('Jam kedatangan tidak boleh lebih awal dari jam sekarang.');
        }
        if (!inOpenHours(pt)) {
          return ActionResult.failure('Jam kedatangan harus dalam jam buka ${settings.openHour} - ${settings.closeHour}.');
        }
        if ((o.people ?? 0) < 1) return ActionResult.failure('Isi jumlah orang.');
        pickupTime = pt;
      }
    } else {
      final p = o.pkg;
      if (p == null) return ActionResult.failure('Data paket belum lengkap.');
      final minDate = addDays(wibToday, settings.preOrderDays);
      if (p.date.isEmpty || p.date.compareTo(minDate) < 0) {
        return ActionResult.failure('Pre-order paling cepat untuk tanggal $minDate.');
      }
      if (p.time.isEmpty) return ActionResult.failure('Isi jam.');
      if (!inOpenHours(p.time)) {
        return ActionResult.failure('Jam harus dalam jam buka ${settings.openHour} - ${settings.closeHour}.');
      }
      final usedQuota = orders
          .where((x) => x.date == p.date && x.status != OrderStatus.dibatalkan)
          .fold(0, (acc, x) => acc + (x.packageUnits ?? 0));
      if (usedQuota + p.units > settings.paketQuota) {
        final rem = max(0, settings.paketQuota - usedQuota);
        return ActionResult.failure('Kuota paket tanggal ${p.date} tersisa $rem.');
      }
      if ((p.courier?.isNotEmpty ?? false) && (p.address?.trim().isEmpty ?? true)) {
        return ActionResult.failure('Isi alamat lengkap pengiriman.');
      }
      items = [OrderLineItem(menuId: o.type.code, name: p.desc, price: p.price, qty: 1)];
      q = PriceQuote(subtotal: p.price, discount: 0, promo: null, total: p.price);
      pickupTime = p.time;
    }

    final status = (o.type == OrderType.paketHantaran && (o.pkg?.courier?.isNotEmpty ?? false))
        ? OrderStatus.konfirmasiOngkir
        : OrderStatus.menunggu;

    if (o.payment == PayMethod.qris && (o.proof == null || o.proof!.isEmpty) && status != OrderStatus.konfirmasiOngkir) {
      return ActionResult.failure('Unggah bukti bayar QRIS terlebih dahulu sebelum mengirim pesanan.');
    }

    final payStatus = (o.payment == PayMethod.qris && (o.proof?.isNotEmpty ?? false))
        ? PayStatus.verifikasi
        : PayStatus.belum;

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final orderId = _uid();
    var order = OrderRecord(
      id: orderId,
      number: _randomNo(orders.map((x) => x.number).toSet()),
      token: _token(),
      source: 'mobile',
      type: o.type,
      items: items,
      subtotal: q.subtotal,
      discount: q.discount,
      shippingFee: null,
      total: q.total,
      promoId: q.promo?.id,
      payment: o.payment,
      payStatus: payStatus,
      status: status,
      name: cleanName,
      phone: phone,
      note: o.note ?? '',
      pickupTime: pickupTime,
      people: o.pkg?.people ?? o.people,
      tableNo: (o.tableNo?.isEmpty ?? true) ? null : o.tableNo,
      packageDesc: o.pkg?.desc,
      packageUnits: o.pkg?.units,
      date: o.pkg?.date,
      courier: o.pkg?.courier,
      address: o.pkg?.address,
      proof: o.proof,
      createdAt: nowIso,
      logs: [StatusLogEntry(at: nowIso, from: null, to: status, by: 'Pelanggan')],
    );

    if (o.type == OrderType.paketTempat && (o.pkg?.reserve ?? false)) {
      final resId = _uid();
      final takenCodes = reservations
          .map((r) => int.tryParse(r.code.replaceAll(RegExp(r'\D'), '')) ?? -1)
          .toSet();
      final res = ReservationRecord(
        id: resId,
        code: 'RSV-${_randomNo(takenCodes)}',
        name: order.name,
        phone: phone,
        date: o.pkg!.date,
        time: o.pkg!.time,
        people: o.pkg!.people ?? 4,
        note: o.pkg!.desc,
        status: ReservationStatus.menunggu,
        fromPaket: true,
        orderId: order.id,
        createdAt: nowIso,
      );
      order = order.copyWith(reservationId: res.id);
      reservations.insert(0, res);
    }

    if (q.promo != null) {
      final pIdx = promos.indexWhere((p) => p.id == q.promo!.id);
      if (pIdx >= 0) promos[pIdx] = promos[pIdx].copyWith(used: promos[pIdx].used + 1);
    }

    orders.insert(0, order);
    if (!isPkg) clearCart();
    notifyListeners();
    return ActionResult.success(order);
  }

  OrderRecord? lookupOrder(String numberInput, String phoneInput) {
    final numOnly = int.tryParse(numberInput.replaceAll(RegExp(r'\D'), ''));
    final digitsPhone = phoneInput.replaceAll(RegExp(r'\D'), '');
    if (numOnly == null || digitsPhone.length < 4) return null;
    final last4 = digitsPhone.substring(digitsPhone.length - 4);
    for (final o in orders) {
      if (o.number == numOnly && o.phone.endsWith(last4)) return o;
    }
    return null;
  }

  OrderRecord? orderByToken(String token) {
    for (final o in orders) {
      if (o.token == token) return o;
    }
    return null;
  }

  ActionResult<bool> uploadProof(String orderId, String proofRef) {
    final idx = orders.indexWhere((x) => x.id == orderId);
    if (idx < 0) return ActionResult.failure('Pesanan tidak ditemukan.');
    final o = orders[idx];
    if (o.payment != PayMethod.qris) {
      return ActionResult.failure('Metode bayar pesanan ini bukan QRIS.');
    }
    if (o.status == OrderStatus.konfirmasiOngkir) {
      return ActionResult.failure('Tunggu konfirmasi ongkir sebelum membayar.');
    }
    if (o.status == OrderStatus.dibatalkan) {
      return ActionResult.failure('Pesanan sudah dibatalkan.');
    }
    if (o.payStatus != PayStatus.belum && o.payStatus != PayStatus.ditolak) {
      return ActionResult.failure('Bukti bayar sudah diterima.');
    }

    final nowIso = DateTime.now().toUtc().toIso8601String();
    final updatedLogs = List<StatusLogEntry>.from(o.logs)
      ..add(
        StatusLogEntry(
          at: nowIso,
          from: o.status,
          to: o.status,
          by: 'Pelanggan',
          note: 'Unggah bukti bayar',
        ),
      );

    orders[idx] = OrderRecord(
      id: o.id,
      number: o.number,
      token: o.token,
      source: o.source,
      type: o.type,
      items: o.items,
      subtotal: o.subtotal,
      discount: o.discount,
      shippingFee: o.shippingFee,
      total: o.total,
      promoId: o.promoId,
      payment: o.payment,
      payStatus: PayStatus.verifikasi,
      status: o.status,
      name: o.name,
      phone: o.phone,
      note: o.note,
      pickupTime: o.pickupTime,
      pickupConfirmed: o.pickupConfirmed,
      people: o.people,
      tableNo: o.tableNo,
      packageDesc: o.packageDesc,
      packageUnits: o.packageUnits,
      date: o.date,
      courier: o.courier,
      address: o.address,
      proof: proofRef,
      rejectReason: null,
      cancelReason: o.cancelReason,
      reservationId: o.reservationId,
      createdAt: o.createdAt,
      completedAt: o.completedAt,
      logs: updatedLogs,
    );
    notifyListeners();
    return ActionResult.success(true);
  }

  ActionResult<bool> customerCancel(String orderId, String reason) {
    final idx = orders.indexWhere((x) => x.id == orderId);
    if (idx < 0) return ActionResult.failure('Pesanan tidak ditemukan.');
    final o = orders[idx];
    if (o.status != OrderStatus.menunggu && o.status != OrderStatus.konfirmasiOngkir) {
      return ActionResult.failure('Pesanan sudah diproses dapur, hubungi resto lewat WhatsApp.');
    }
    if (o.payStatus == PayStatus.lunas || o.payStatus == PayStatus.verifikasi) {
      return ActionResult.failure('Pesanan sudah dibayar. Ajukan pembatalan & pengembalian dana lewat WhatsApp.');
    }
    final note = 'Dibatalkan pelanggan${reason.trim().isNotEmpty ? ': ${reason.trim()}' : ''}';
    if (o.promoId != null) {
      final pIdx = promos.indexWhere((p) => p.id == o.promoId);
      if (pIdx >= 0) promos[pIdx] = promos[pIdx].copyWith(used: max(0, promos[pIdx].used - 1));
    }
    if (o.reservationId != null) {
      final rIdx = reservations.indexWhere((r) => r.id == o.reservationId);
      if (rIdx >= 0) {
        reservations[rIdx] = reservations[rIdx].copyWith(status: ReservationStatus.dibatalkan);
      }
    }
    final nowIso = DateTime.now().toUtc().toIso8601String();
    orders[idx] = o.copyWith(
      status: OrderStatus.dibatalkan,
      cancelReason: note,
      logs: [
        ...o.logs,
        StatusLogEntry(
          at: nowIso,
          from: o.status,
          to: OrderStatus.dibatalkan,
          by: 'Pelanggan',
          note: note,
        ),
      ],
    );
    notifyListeners();
    return ActionResult.success(true);
  }

  ActionResult<ReservationRecord> addReservation({
    required String name,
    required String phone,
    required String date,
    required String time,
    required int people,
    required String note,
  }) {
    final cleanName = name.trim();
    if (cleanName.length < 2) return ActionResult.failure('Nama minimal 2 karakter.');
    final normPhone = normalizePhone(phone);
    if (normPhone == null) return ActionResult.failure('Nomor WhatsApp tidak valid.');
    if (date.isEmpty || date.compareTo(wibToday) < 0) {
      return ActionResult.failure('Tanggal reservasi minimal hari ini.');
    }
    if (date == wibToday && time.isNotEmpty && toMin(time) < wibMinutes) {
      return ActionResult.failure('Jam reservasi hari ini tidak boleh lebih awal dari jam sekarang.');
    }
    if (time.isEmpty || !inOpenHours(time)) {
      return ActionResult.failure('Jam reservasi harus dalam jam buka ${settings.openHour} - ${settings.closeHour}.');
    }
    if (people < 1 || people > settings.maxGuests) {
      return ActionResult.failure('Jumlah tamu 1 sampai ${settings.maxGuests} orang.');
    }
    if (note.length > 300) return ActionResult.failure('Catatan maksimal 300 karakter.');

    final takenCodes = reservations
        .map((r) => int.tryParse(r.code.replaceAll(RegExp(r'\D'), '')) ?? -1)
        .toSet();
    final res = ReservationRecord(
      id: _uid(),
      code: 'RSV-${_randomNo(takenCodes)}',
      name: cleanName,
      phone: normPhone,
      date: date,
      time: time,
      people: people,
      note: note,
      status: ReservationStatus.menunggu,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    reservations.insert(0, res);
    notifyListeners();
    return ActionResult.success(res);
  }

  ReservationRecord? lookupReservation(String codeInput, String phoneInput) {
    final codeDigits = codeInput.replaceAll(RegExp(r'\D'), '');
    final phoneDigits = phoneInput.replaceAll(RegExp(r'\D'), '');
    if (codeDigits.isEmpty || phoneDigits.length < 4) return null;
    final last4 = phoneDigits.substring(phoneDigits.length - 4);
    for (final r in reservations) {
      final rCodeDigits = r.code.replaceAll(RegExp(r'\D'), '');
      if (rCodeDigits == codeDigits && r.phone.endsWith(last4)) return r;
    }
    return null;
  }

  ActionResult<bool> cancelReservation(String reservationId) {
    final idx = reservations.indexWhere((x) => x.id == reservationId);
    if (idx < 0) return ActionResult.failure('Reservasi tidak ditemukan.');
    final r = reservations[idx];
    if (r.status != ReservationStatus.menunggu && r.status != ReservationStatus.dikonfirmasi) {
      return ActionResult.failure('Reservasi ini tidak bisa dibatalkan.');
    }
    if (r.fromPaket) {
      return ActionResult.failure('Reservasi ini bagian dari pesanan paket. Batalkan lewat halaman status pesanan.');
    }
    reservations[idx] = r.copyWith(status: ReservationStatus.dibatalkan);
    notifyListeners();
    return ActionResult.success(true);
  }
}