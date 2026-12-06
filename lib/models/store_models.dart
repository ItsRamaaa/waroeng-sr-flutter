enum RecTime { pagi, siang, sore, malam }

enum OrderType {
  bawaPulang('bawa-pulang', 'Bawa Pulang'),
  makanTempat('makan-tempat', 'Makan di Tempat'),
  paketTempat('paket-tempat', 'Paket Makan di Tempat'),
  paketHantaran('paket-hantaran', 'Paket Hantaran');

  final String code;
  final String label;
  const OrderType(this.code, this.label);
}

enum PayMethod {
  kasir('kasir', 'Bayar di kasir'),
  qris('qris', 'QRIS'),
  tunai('tunai', 'Tunai');

  final String code;
  final String label;
  const PayMethod(this.code, this.label);
}

enum PayStatus {
  belum('belum', 'Belum bayar'),
  verifikasi('verifikasi', 'Menunggu verifikasi'),
  lunas('lunas', 'Lunas'),
  ditolak('ditolak', 'Bukti ditolak');

  final String code;
  final String label;
  const PayStatus(this.code, this.label);
}

enum OrderStatus {
  menunggu('menunggu', 'Menunggu'),
  konfirmasiOngkir('konfirmasi-ongkir', 'Konfirmasi Ongkir'),
  diproses('diproses', 'Diproses'),
  selesai('selesai', 'Selesai'),
  dibatalkan('dibatalkan', 'Dibatalkan');

  final String code;
  final String label;
  const OrderStatus(this.code, this.label);
}

enum RecMode { manual, otomatis, gabungan }

enum ReservationStatus {
  menunggu('menunggu', 'Menunggu konfirmasi'),
  dikonfirmasi('dikonfirmasi', 'Dikonfirmasi'),
  ditolak('ditolak', 'Ditolak'),
  dibatalkan('dibatalkan', 'Dibatalkan');

  final String code;
  final String label;
  const ReservationStatus(this.code, this.label);
}

class CategoryItem {
  final String id;
  final String name;
  final bool active;

  const CategoryItem({
    required this.id,
    required this.name,
    this.active = true,
  });
}

class MenuItemModel {
  final String id;
  final String name;
  final String category;
  final String desc;
  final int price;
  final List<RecTime> recTimes;
  final bool bestSeller;
  final bool available;
  final String? photo;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.category,
    required this.desc,
    required this.price,
    required this.recTimes,
    this.bestSeller = false,
    this.available = true,
    this.photo,
  });
}

class PromoItem {
  final String id;
  final String name;
  final String kind; // 'nominal' | 'persen'
  final int value;
  final bool active;
  final int minBelanja;
  final int jamMulai;
  final int jamSelesai;
  final String tglMulai;
  final String tglSelesai;
  final String appliesTo; // 'all' | 'items'
  final List<String> itemIds;
  final int? quota;
  final int used;
  final String createdAt;

  const PromoItem({
    required this.id,
    required this.name,
    required this.kind,
    required this.value,
    required this.active,
    required this.minBelanja,
    required this.jamMulai,
    required this.jamSelesai,
    required this.tglMulai,
    required this.tglSelesai,
    required this.appliesTo,
    required this.itemIds,
    required this.quota,
    required this.used,
    required this.createdAt,
  });

  PromoItem copyWith({int? used}) {
    return PromoItem(
      id: id,
      name: name,
      kind: kind,
      value: value,
      active: active,
      minBelanja: minBelanja,
      jamMulai: jamMulai,
      jamSelesai: jamSelesai,
      tglMulai: tglMulai,
      tglSelesai: tglSelesai,
      appliesTo: appliesTo,
      itemIds: itemIds,
      quota: quota,
      used: used ?? this.used,
      createdAt: createdAt,
    );
  }
}

class OrderLineItem {
  final String menuId;
  final String name;
  final int price;
  final int qty;

  const OrderLineItem({
    required this.menuId,
    required this.name,
    required this.price,
    required this.qty,
  });
}

class StatusLogEntry {
  final String at;
  final OrderStatus? from;
  final OrderStatus to;
  final String by;
  final String? note;

  const StatusLogEntry({
    required this.at,
    required this.from,
    required this.to,
    required this.by,
    this.note,
  });
}

class OrderRecord {
  final String id;
  final int number;
  final String token;
  final String source; // 'website' | 'kasir' | 'mobile'
  final OrderType type;
  final List<OrderLineItem> items;
  final int subtotal;
  final int discount;
  final int? shippingFee;
  final int total;
  final String? promoId;
  final PayMethod payment;
  final PayStatus payStatus;
  final OrderStatus status;
  final String name;
  final String phone;
  final String note;
  final String pickupTime;
  final String? pickupConfirmed;
  final int? people;
  final String? tableNo;
  final String? packageDesc;
  final int? packageUnits;
  final String? date;
  final String? courier;
  final String? address;
  final String? proof;
  final String? rejectReason;
  final String? cancelReason;
  final String? reservationId;
  final String createdAt;
  final String? completedAt;
  final List<StatusLogEntry> logs;

  const OrderRecord({
    required this.id,
    required this.number,
    required this.token,
    required this.source,
    required this.type,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shippingFee,
    required this.total,
    this.promoId,
    required this.payment,
    required this.payStatus,
    required this.status,
    required this.name,
    required this.phone,
    required this.note,
    required this.pickupTime,
    this.pickupConfirmed,
    this.people,
    this.tableNo,
    this.packageDesc,
    this.packageUnits,
    this.date,
    this.courier,
    this.address,
    this.proof,
    this.rejectReason,
    this.cancelReason,
    this.reservationId,
    required this.createdAt,
    this.completedAt,
    required this.logs,
  });

  OrderRecord copyWith({
    PayStatus? payStatus,
    OrderStatus? status,
    String? proof,
    String? rejectReason,
    String? cancelReason,
    String? reservationId,
    List<StatusLogEntry>? logs,
  }) {
    return OrderRecord(
      id: id,
      number: number,
      token: token,
      source: source,
      type: type,
      items: items,
      subtotal: subtotal,
      discount: discount,
      shippingFee: shippingFee,
      total: total,
      promoId: promoId,
      payment: payment,
      payStatus: payStatus ?? this.payStatus,
      status: status ?? this.status,
      name: name,
      phone: phone,
      note: note,
      pickupTime: pickupTime,
      pickupConfirmed: pickupConfirmed,
      people: people,
      tableNo: tableNo,
      packageDesc: packageDesc,
      packageUnits: packageUnits,
      date: date,
      courier: courier,
      address: address,
      proof: proof ?? this.proof,
      rejectReason: rejectReason ?? this.rejectReason,
      cancelReason: cancelReason ?? this.cancelReason,
      reservationId: reservationId ?? this.reservationId,
      createdAt: createdAt,
      completedAt: completedAt,
      logs: logs ?? this.logs,
    );
  }
}

class ReservationRecord {
  final String id;
  final String code;
  final String name;
  final String phone;
  final String date;
  final String time;
  final int people;
  final String note;
  final ReservationStatus status;
  final bool fromPaket;
  final String? orderId;
  final String? rejectReason;
  final String createdAt;

  const ReservationRecord({
    required this.id,
    required this.code,
    required this.name,
    required this.phone,
    required this.date,
    required this.time,
    required this.people,
    required this.note,
    required this.status,
    this.fromPaket = false,
    this.orderId,
    this.rejectReason,
    required this.createdAt,
  });

  ReservationRecord copyWith({ReservationStatus? status}) {
    return ReservationRecord(
      id: id,
      code: code,
      name: name,
      phone: phone,
      date: date,
      time: time,
      people: people,
      note: note,
      status: status ?? this.status,
      fromPaket: fromPaket,
      orderId: orderId,
      rejectReason: rejectReason,
      createdAt: createdAt,
    );
  }
}

class StoreSettings {
  final String qris;
  final bool acceptTakeaway;
  final bool acceptDinein;
  final bool acceptDelivery;
  final int minDelay;
  final int paketQuota;
  final int preOrderDays;
  final String gofood;
  final String grabfood;
  final String openHour;
  final String closeHour;
  final String wa;
  final int maxGuests;
  final int holdMinutes;
  final bool requirePaidQris;

  const StoreSettings({
    required this.qris,
    required this.acceptTakeaway,
    required this.acceptDinein,
    required this.acceptDelivery,
    required this.minDelay,
    required this.paketQuota,
    required this.preOrderDays,
    required this.gofood,
    required this.grabfood,
    required this.openHour,
    required this.closeHour,
    required this.wa,
    required this.maxGuests,
    required this.holdMinutes,
    required this.requirePaidQris,
  });
}

class CartEntry {
  final String menuId;
  final int qty;

  const CartEntry({required this.menuId, required this.qty});

  CartEntry copyWith({int? qty}) => CartEntry(menuId: menuId, qty: qty ?? this.qty);
}

class PriceQuote {
  final int subtotal;
  final int discount;
  final PromoItem? promo;
  final int total;

  const PriceQuote({
    required this.subtotal,
    required this.discount,
    required this.promo,
    required this.total,
  });
}

class PackageOrderInput {
  final String desc;
  final int price;
  final int units;
  final String date;
  final String time;
  final String? courier;
  final String? address;
  final bool reserve;
  final int? people;

  const PackageOrderInput({
    required this.desc,
    required this.price,
    required this.units,
    required this.date,
    required this.time,
    this.courier,
    this.address,
    this.reserve = false,
    this.people,
  });
}

class PlaceOrderParams {
  final OrderType type;
  final PayMethod payment;
  final String name;
  final String phone;
  final List<CartEntry>? items;
  final bool pickupAsap;
  final String? pickupTime;
  final int? people;
  final String? tableNo;
  final String? note;
  final String? proof;
  final PackageOrderInput? pkg;

  const PlaceOrderParams({
    required this.type,
    required this.payment,
    required this.name,
    required this.phone,
    this.items,
    this.pickupAsap = true,
    this.pickupTime,
    this.people,
    this.tableNo,
    this.note,
    this.proof,
    this.pkg,
  });
}

class ActionResult<T> {
  final bool ok;
  final T? data;
  final String? error;

  const ActionResult._({required this.ok, this.data, this.error});

  factory ActionResult.success(T data) => ActionResult._(ok: true, data: data);
  factory ActionResult.failure(String error) => ActionResult._(ok: false, error: error);
}