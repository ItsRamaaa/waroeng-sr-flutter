import '../models/store_models.dart';
import '../providers/store_provider.dart';

const String kWebBaseUrl = 'https://waroengsr.id';

class WaHelper {
  const WaHelper._();

  static Uri buildUri(String phoneDigits, [String? text]) {
    final cleanPhone = phoneDigits.replaceAll(RegExp(r'\D'), '');
    if (text == null || text.isEmpty) {
      return Uri.parse('https://wa.me/$cleanPhone');
    }
    return Uri.parse(
      'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(text)}',
    );
  }

  static String statusUrl(OrderRecord o) => '$kWebBaseUrl/status/${o.token}';

  static String reservationStatusUrl(ReservationRecord r) =>
      '$kWebBaseUrl/status?reservasi=${r.code}';

  static String _formatItems(StoreProvider store, OrderRecord o) {
    return o.items
        .map((it) => '• ${it.name} x${it.qty} = ${store.formatRp(it.price * it.qty)}')
        .join('\n');
  }

  static String umum() {
    return 'Halo *Waroeng SR & Tengkleng Djowo Mbah Sum*,\n'
        'saya ingin bertanya tentang menu / pemesanan.\n\n'
        'Nama: \n'
        'Pertanyaan: ';
  }

  static String paket() {
    return 'Halo *Waroeng SR*,\n'
        'saya ingin bertanya tentang *Paket Panggang / Hantaran*.\n\n'
        'Nama: \n'
        'Tanggal acara: \n'
        'Jumlah ekor / paket: \n'
        'Ambil di resto / dikirim: ';
  }

  static String wisata(String paket) {
    return 'Halo *Waroeng SR*,\n'
        'saya tertarik dengan paket wisata off road *$paket*.\n\n'
        'Nama: \n'
        'Tanggal rencana: \n'
        'Jumlah orang: \n'
        'Mohon info ketersediaannya. Terima kasih.';
  }

  static String reservasiTanya() {
    return 'Halo *Waroeng SR*,\n'
        'saya ingin bertanya tentang *reservasi meja*.\n\n'
        'Nama: \n'
        'Tanggal & jam: \n'
        'Jumlah orang: ';
  }

  static String tanyaPesanan(StoreProvider store, OrderRecord o) {
    return 'Halo *Waroeng SR*,\n'
        'saya ingin menanyakan pesanan saya.\n\n'
        '*No. Pesanan:* #${store.orderNo(o)}\n'
        '*Nama:* ${o.name}\n'
        '*Tipe:* ${o.type.label}\n'
        '*Total:* ${store.formatRp(o.total)}\n'
        '*Status:* ${o.status.label} · ${o.payStatus.label}\n\n'
        'Pertanyaan: ';
  }

  static String batalPesanan(StoreProvider store, OrderRecord o) {
    return 'Halo *Waroeng SR*,\n'
        'saya ingin *membatalkan pesanan* berikut:\n\n'
        '*No. Pesanan:* #${store.orderNo(o)}\n'
        '*Nama:* ${o.name}\n'
        '*Total:* ${store.formatRp(o.total)} (${o.payStatus.label})\n\n'
        'Alasan: \n'
        'Mohon info pengembalian dananya. Terima kasih.';
  }

  static String tanyaReservasi(ReservationRecord r) {
    return 'Halo *Waroeng SR*,\n'
        'saya ingin menanyakan reservasi saya.\n\n'
        '*Kode:* ${r.code}\n'
        '*Nama:* ${r.name}\n'
        '*Jadwal:* ${r.date} pukul ${r.time}\n'
        '*Jumlah:* ${r.people} orang\n'
        '*Status:* ${r.status.label}\n\n'
        'Pertanyaan: ';
  }

  static String kabariPesanan(StoreProvider store, OrderRecord o) {
    final jam = o.pickupConfirmed ?? o.pickupTime;
    final lines = <String>[
      'Halo Kak *${o.name}*,',
      'terima kasih sudah memesan di *Waroeng SR*.',
      '',
      '*No. Pesanan:* #${store.orderNo(o)}',
      '*Tipe:* ${o.type.label}${o.date != null ? ' · ${o.date}' : ''}',
      _formatItems(store, o),
      if (o.discount > 0) 'Promo: -${store.formatRp(o.discount)}',
      if (o.shippingFee != null && o.courier != null)
        'Ongkir (${o.courier}): ${store.formatRp(o.shippingFee!)}',
      '*Total: ${store.formatRp(o.total)}*',
      '*Pembayaran:* ${o.payment.label} · ${o.payStatus.label}',
      '*Status:* ${o.status.label}',
      '*Jam ambil/tiba:* $jam',
    ];

    if (o.status == OrderStatus.menunggu &&
        o.payment == PayMethod.qris &&
        o.payStatus != PayStatus.lunas) {
      lines.addAll([
        '',
        'Silakan bayar lewat QRIS sesuai total dan unggah bukti di tautan di bawah.',
      ]);
    }
    if (o.status == OrderStatus.selesai) {
      lines.addAll([
        '',
        'Pesanan sudah *siap*. Silakan diambil, tunjukkan nomor pesanan ke kasir ya.',
      ]);
    }
    if (o.status == OrderStatus.dibatalkan) {
      final reasonText = (o.cancelReason?.isNotEmpty ?? false)
          ? ' Alasan: ${o.cancelReason}'
          : '';
      lines.addAll([
        '',
        'Mohon maaf, pesanan dibatalkan.$reasonText',
      ]);
    }

    lines.addAll([
      '',
      'Cek status: ${statusUrl(o)}',
      '',
      'Salam hangat,',
      '*Waroeng SR & Tengkleng Djowo Mbah Sum*',
    ]);

    return lines.join('\n');
  }

  static String kabariReservasi(ReservationRecord r, int holdMinutes) {
    final head = 'Halo Kak *${r.name}*,\n'
        'berikut info reservasi Anda di *Waroeng SR*:\n\n'
        '*Kode:* ${r.code}\n'
        '*Jadwal:* ${r.date} pukul ${r.time} WIB\n'
        '*Jumlah:* ${r.people} orang\n';

    final String body;
    if (r.status == ReservationStatus.dikonfirmasi) {
      body = '*Status: DIKONFIRMASI*\n\n'
          'Meja kami tahan sampai $holdMinutes menit dari jam reservasi. Kabari kami bila ada perubahan.';
    } else if (r.status == ReservationStatus.ditolak) {
      final reasonLine = (r.rejectReason?.isNotEmpty ?? false)
          ? '\nAlasan: ${r.rejectReason}'
          : '';
      body = '*Status: Belum dapat kami terima*$reasonLine\n\n'
          'Silakan pilih jadwal lain, kami siap membantu.';
    } else {
      body = '*Status: ${r.status.label}*';
    }

    return '$head$body\n\n'
        'Cek status: ${reservationStatusUrl(r)}\n\n'
        'Salam hangat,\n'
        '*Waroeng SR & Tengkleng Djowo Mbah Sum*';
  }
}