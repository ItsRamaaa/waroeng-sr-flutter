# Waroeng SR · Sedoeloer Rejeki (`waroeng_sr_flutter`)

Aplikasi Flutter multi-platform untuk **Waroeng SR (Sedoeloer Rejeki)** — kuliner khas Baturraden/Purwokerto dengan spesialisasi tengkleng tanpa santan, minyak, dan pengawet (100% halal), paket panggang & hantaran, reservasi meja, pelacakan pesanan, informasi wisata sekitar, serta kontak & lokasi resto.

## Fitur Utama

- **Beranda (`HomePage`)**: Ringkasan profil Waroeng SR, navigasi cepat ke fitur utama, dan akses cek status pesanan.
- **Menu & Keranjang (`MenuPage`, `CartPage`, `keranjang_receipt_view.dart`)**: Penelusuran menu, pengelolaan keranjang belanja berbasis `Provider`, dan struk pesanan.
- **Paket Panggang & Hantaran (`PaketPage`, `PesanPaketPage`, `paket_receipt_view.dart`)**: Informasi paket makan di tempat dan hantaran/oleh-oleh (pre-order H-1), pemesanan paket dengan kode `PKT-`, serta tampilan struk terpisah.
- **Reservasi (`ReservasiPage`, `reservasi_receipt_view.dart`)**: Form reservasi kunjungan/meja beserta struk konfirmasi.
- **Lacak Pesanan (`LacakPesananPage`)**: Pencarian dan pemantauan status pesanan/paket/reservasi yang telah dikirim.
- **Cerita & Wisata (`CeritaPage`, `WisataPage`)**: Sejarah/cerita Waroeng SR dan informasi wisata di kawasan Baturraden.
- **Kontak & Lokasi (`KontakPage`)**: Peta lokasi interaktif berbasis `flutter_map` & `latlong2` di koordinat `-7.364206840327409, 109.2389047695279` (Jl. Raya Baturraden, Rempoah, Banyumas), lokasi awal 2015 di Jl. KS. Tubun No. 2B, Purwokerto Utara, jam operasional, tautan WhatsApp (`0812-2920-1970`), media sosial, dan layanan pesan antar.

## Tech Stack & Konfigurasi

- **Framework**: Flutter (`sdk: ^3.5.0`)
- **State Management**: `provider`
- **Peta & Utilitas**: `flutter_map`, `latlong2`, `url_launcher`, `file_picker`, `flutter_launcher_icons`
- **Branding**: Nama aplikasi **Waroeng SR**, ikon/aset logo di `assets/logo/logo.jpeg`, dan font kustom `Georgia` di `assets/fonts/`.

## Menjalankan Proyek

1. Install dependensi:
   ```bash
   flutter pub get
