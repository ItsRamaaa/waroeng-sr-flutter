import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/store_provider.dart';

enum _TrackTab { menu, hantaran, reservasi }

enum _TrackStage { menunggu, diproses, selesai, dibatalkan }

class TrackedReceiptInput {
  final String code;
  final String category; // 'menu' | 'hantaran' | 'reservasi'
  final String customerName;
  final String phone;
  final String subtitle;
  final String requestedTime;
  final String confirmedTime;
  final List<(String label, String price)> lines;
  final int total;
  final String paymentMethod;
  final bool isPaid;
  final String helperNote;

  const TrackedReceiptInput({
    required this.code,
    required this.category,
    required this.customerName,
    required this.phone,
    required this.subtitle,
    required this.requestedTime,
    this.confirmedTime = 'Menunggu konfirmasi',
    required this.lines,
    required this.total,
    required this.paymentMethod,
    this.isPaid = false,
    this.helperNote =
        'Tunjukkan nomor pesanan ke kasir saat mengambil pesanan.',
  });
}

class _TrackedItem {
  final String code;
  final _TrackTab tab;
  final String customerName;
  final String phone;
  final String subtitle;
  final String requestedTime;
  final String confirmedTime;
  final List<(String label, String price)> lines;
  final int total;
  final String paymentMethod;
  final String badgeText;
  final bool badgePositive;
  final bool isPaid;
  final _TrackStage stage;
  final String helperNote;

  const _TrackedItem({
    required this.code,
    required this.tab,
    required this.customerName,
    required this.phone,
    required this.subtitle,
    required this.requestedTime,
    required this.confirmedTime,
    required this.lines,
    required this.total,
    required this.paymentMethod,
    required this.badgeText,
    required this.badgePositive,
    required this.isPaid,
    required this.stage,
    required this.helperNote,
  });

  _TrackedItem copyWith({_TrackStage? stage}) {
    return _TrackedItem(
      code: code,
      tab: tab,
      customerName: customerName,
      phone: phone,
      subtitle: subtitle,
      requestedTime: requestedTime,
      confirmedTime: confirmedTime,
      lines: lines,
      total: total,
      paymentMethod: paymentMethod,
      badgeText: badgeText,
      badgePositive: badgePositive,
      isPaid: isPaid,
      stage: stage ?? this.stage,
      helperNote: helperNote,
    );
  }
}

class LacakPesananPage extends StatefulWidget {
  final String? initialCode;
  final TrackedReceiptInput? submittedReceipt;
  final List<TrackedReceiptInput>? submittedReceipts;
  final VoidCallback? onBackToMenu;

  const LacakPesananPage({
    super.key,
    this.initialCode,
    this.submittedReceipt,
    this.submittedReceipts,
    this.onBackToMenu,
  });

  @override
  State<LacakPesananPage> createState() => _LacakPesananPageState();
}

class _LacakPesananPageState extends State<LacakPesananPage> {
  static const Color _bgPaper = Color(0xFFF6F7F4);
  static const Color _cardSurface = Color(0xFFFFFFFF);
  static const Color _deepForest = Color(0xFF14452F);
  static const Color _forestSoft = Color(0xFF2E7D32);
  static const Color _accentRed = Color(0xFFD32F2F);
  static const Color _creamTint = Color(0xFFEAF3EE);
  static const Color _borderWarm = Color(0xFFE1EAE4);
  static const Color _inkDark = Color(0xFF142D21);
  static const Color _inkMuted = Color(0xFF557264);

  _TrackTab _activeTab = _TrackTab.menu;
  final _codeCtrl = TextEditingController();
  final _waLast4Ctrl = TextEditingController();

  String? _codeError;
  String? _waError;
  bool _hasSearched = true;

  // Menyimpan seluruh struk (3+ hantaran, 3+ reservasi, maupun menu) tanpa batas & tidak saling mereset
  final List<_TrackedItem> _localRecords = [];

  _TrackTab _resolveTab(String category, String code) {
    final c = category.toLowerCase().trim();
    if (c.contains('hantaran') ||
        c.contains('paket') ||
        code.startsWith('PKT')) {
      return _TrackTab.hantaran;
    }
    if (c.contains('reservasi') ||
        c.contains('meja') ||
        code.startsWith('RSV')) {
      return _TrackTab.reservasi;
    }
    return _TrackTab.menu;
  }

  _TrackedItem _toTrackedItem(TrackedReceiptInput input) {
    final cleanCode = input.code.trim().toUpperCase().replaceFirst('#', '');
    final tab = _resolveTab(input.category, cleanCode);
    return _TrackedItem(
      code: cleanCode,
      tab: tab,
      customerName: input.customerName.trim().isEmpty
          ? 'Pelanggan'
          : input.customerName.trim(),
      phone: input.phone.trim(),
      subtitle: input.subtitle.trim(),
      requestedTime: input.requestedTime.trim(),
      confirmedTime: input.confirmedTime.trim(),
      lines: input.lines,
      total: input.total,
      paymentMethod: input.paymentMethod.trim(),
      badgeText: input.isPaid
          ? 'LUNAS'
          : (tab == _TrackTab.hantaran ? 'MENUNGGU ONGKIR' : 'BELUM BAYAR'),
      badgePositive: input.isPaid,
      isPaid: input.isPaid,
      stage: _TrackStage.menunggu,
      helperNote: input.helperNote,
    );
  }

  void _syncSubmittedReceipts({TrackedReceiptInput? newestSingle}) {
    if (widget.submittedReceipts != null &&
        widget.submittedReceipts!.isNotEmpty) {
      for (final rec in widget.submittedReceipts!) {
        final cleanCode = rec.code.trim().toUpperCase().replaceFirst('#', '');
        if (cleanCode.isEmpty) continue;

        final item = _toTrackedItem(rec);
        final existingIdx = _localRecords.indexWhere(
          (r) => r.code.toUpperCase() == cleanCode,
        );
        if (existingIdx >= 0) {
          final prevStage = _localRecords[existingIdx].stage;
          _localRecords[existingIdx] = item.copyWith(stage: prevStage);
        } else {
          _localRecords.add(item);
        }
      }
    }

    if (newestSingle != null) {
      final cleanCode =
          newestSingle.code.trim().toUpperCase().replaceFirst('#', '');
      if (cleanCode.isNotEmpty) {
        final item = _toTrackedItem(newestSingle);
        final existingIdx = _localRecords.indexWhere(
          (r) => r.code.toUpperCase() == cleanCode,
        );
        if (existingIdx >= 0) {
          final prevStage = _localRecords[existingIdx].stage;
          _localRecords[existingIdx] = item.copyWith(stage: prevStage);
        } else {
          _localRecords.insert(0, item);
        }
        _activeTab = item.tab;
      }
    } else if (widget.submittedReceipt != null && _localRecords.isEmpty) {
      final item = _toTrackedItem(widget.submittedReceipt!);
      if (item.code.isNotEmpty) {
        _localRecords.insert(0, item);
        _activeTab = item.tab;
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _syncSubmittedReceipts();
    if (widget.submittedReceipt == null &&
        (widget.submittedReceipts == null ||
            widget.submittedReceipts!.isEmpty) &&
        widget.initialCode != null &&
        widget.initialCode!.trim().isNotEmpty) {
      final raw = widget.initialCode!.trim().toUpperCase().replaceFirst('#', '');
      _activeTab = _resolveTab('', raw);
    }
  }

  @override
  void didUpdateWidget(covariant LacakPesananPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final singleChanged = widget.submittedReceipt != null &&
        widget.submittedReceipt != oldWidget.submittedReceipt;
    final listChanged = widget.submittedReceipts != null &&
        widget.submittedReceipts != oldWidget.submittedReceipts;

    if (singleChanged || listChanged) {
      setState(() {
        _syncSubmittedReceipts(
          newestSingle: singleChanged ? widget.submittedReceipt : null,
        );
        _hasSearched = true;
      });
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _waLast4Ctrl.dispose();
    super.dispose();
  }

  String _formatRpFallback(int amount) {
    final neg = amount < 0;
    final digits = amount.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buf.write('.');
      }
      buf.write(digits[i]);
    }
    return '${neg ? '-' : ''}Rp ${buf.toString()}';
  }

  String _rp(StoreProvider store, int amount) {
    try {
      return store.formatRp(amount);
    } catch (_) {
      return _formatRpFallback(amount);
    }
  }

  List<_TrackedItem> _collectAllRecords(StoreProvider store) {
    final result = <_TrackedItem>[];

    // Ambil pesanan menu yang baru diinput user ke StoreProvider (jika ada)
    try {
      final dynamic dynStore = store;
      final List<dynamic>? rawOrders = dynStore.orders as List<dynamic>?;
      if (rawOrders != null) {
        for (final o in rawOrders) {
          final String code = (dynStore.orderNo(o) ?? o.id ?? '')
              .toString()
              .replaceFirst('#', '')
              .trim();
          if (code.isEmpty) continue;

          final String customerName = (o.name ?? 'Pelanggan').toString();
          final String phone = (o.phone ?? '').toString();
          final bool isDineIn =
              o.type.toString().toLowerCase().contains('makan');
          final String subtitle =
              isDineIn ? 'Makan di Tempat' : 'Bawa Pulang';
          final String reqTime = (o.pickupTime ?? '').toString().isNotEmpty
              ? o.pickupTime.toString()
              : 'Secepatnya (± 30 menit)';
          final bool paid =
              (o.proof != null && o.proof.toString().isNotEmpty) ||
                  o.payment.toString().toLowerCase().contains('qris');
          final String statusStr =
              (o.status ?? 'menunggu').toString().toLowerCase();

          _TrackStage stage = _TrackStage.menunggu;
          if (statusStr.contains('batal')) {
            stage = _TrackStage.dibatalkan;
          } else if (statusStr.contains('selesai')) {
            stage = _TrackStage.selesai;
          } else if (statusStr.contains('proses') ||
              statusStr.contains('dapur')) {
            stage = _TrackStage.diproses;
          }

          final totalVal = (o.total is int) ? o.total as int : 0;
          final lines = <(String, String)>[
            ('Total Pesanan Menu', _rp(store, totalVal)),
          ];

          result.add(
            _TrackedItem(
              code: code,
              tab: _TrackTab.menu,
              customerName: customerName,
              phone: phone,
              subtitle: subtitle,
              requestedTime: reqTime,
              confirmedTime: 'Menunggu konfirmasi',
              lines: lines,
              total: totalVal,
              paymentMethod: o.payment.toString().toLowerCase().contains('qris')
                  ? 'QRIS'
                  : 'Bayar di kasir',
              badgeText: paid ? 'LUNAS' : 'BELUM BAYAR',
              badgePositive: paid,
              isPaid: paid,
              stage: stage,
              helperNote:
                  'Tunjukkan nomor pesanan ke kasir saat mengambil pesanan.',
            ),
          );
        }
      }
    } catch (_) {
      // Abaikan jika struktur StoreProvider berbeda
    }

    for (final rec in _localRecords) {
      final existsIdx = result.indexWhere(
        (item) => item.code.toUpperCase() == rec.code.toUpperCase(),
      );
      if (existsIdx >= 0) {
        result[existsIdx] = result[existsIdx].copyWith(stage: rec.stage);
      } else {
        result.add(rec);
      }
    }

    return result;
  }

  List<_TrackedItem> _filteredRecords(StoreProvider store) {
    final all = _collectAllRecords(store);
    final codeQuery =
        _codeCtrl.text.trim().toUpperCase().replaceAll('#', '');
    final waQuery = _waLast4Ctrl.text.trim().replaceAll(RegExp(r'[^0-9]'), '');

    return all.where((item) {
      if (item.tab != _activeTab) return false;

      if (codeQuery.isNotEmpty) {
        final cleanCode = item.code.toUpperCase();
        final matchesCode =
            cleanCode.contains(codeQuery) || cleanCode.endsWith(codeQuery);
        if (!matchesCode) return false;
      }

      if (waQuery.isNotEmpty) {
        final digits = item.phone.replaceAll(RegExp(r'[^0-9]'), '');
        if (!digits.endsWith(waQuery)) return false;
      }

      return true;
    }).toList();
  }

  void _onSearchPressed() {
    setState(() {
      _codeError = null;
      _waError = null;
      _hasSearched = true;
    });
  }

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

  Future<void> _openWhatsApp(_TrackedItem item, String waSetting) async {
    final cleanWa = _normalizeWa(waSetting);
    final msg = Uri.encodeComponent(
      'Halo Waroeng SR, saya mau tanya status #${item.code} atas nama ${item.customerName}.',
    );
    final uri = Uri.parse('https://wa.me/$cleanWa?text=$msg');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nomor WhatsApp Waroeng SR: $waSetting')),
      );
    }
  }

  void _cancelItem(_TrackedItem item) {
    if (item.isPaid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pesanan yang sudah dibayar dibatalkan lewat WhatsApp untuk pengembalian dana.',
          ),
        ),
      );
      return;
    }

    if (item.stage == _TrackStage.diproses ||
        item.stage == _TrackStage.selesai) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembatalan hanya bisa sebelum pesanan diproses dapur.',
          ),
        ),
      );
      return;
    }

    final idx = _localRecords.indexWhere(
      (r) => r.code.toUpperCase() == item.code.toUpperCase(),
    );
    setState(() {
      if (idx != -1) {
        _localRecords[idx] =
            _localRecords[idx].copyWith(stage: _TrackStage.dibatalkan);
      } else {
        _localRecords.insert(0, item.copyWith(stage: _TrackStage.dibatalkan));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('#${item.code} berhasil dibatalkan.')),
    );
  }

  Widget _buildTabPill({
    required String label,
    required _TrackTab tab,
  }) {
    final selected = _activeTab == tab;
    return InkWell(
      onTap: () => setState(() {
        _activeTab = tab;
        _codeError = null;
        _waError = null;
      }),
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _deepForest : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? _deepForest : const Color(0xFFD5E1DA),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : _inkDark,
          ),
        ),
      ),
    );
  }

  InputDecoration _searchInputDeco({
    required String hint,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontFamily: 'sans-serif',
        fontSize: 15,
        color: Color(0xFF9EB0A7),
      ),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, size: 19, color: _inkMuted),
      filled: true,
      fillColor: const Color(0xFFFAFBF9),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _borderWarm),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _borderWarm),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _deepForest, width: 1.6),
      ),
    );
  }

  Widget _buildStepper(_TrackedItem item) {
    if (item.stage == _TrackStage.dibatalkan) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Status: Dibatalkan',
          style: TextStyle(
            fontFamily: 'Georgia',
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _accentRed,
          ),
        ),
      );
    }

    final currentIndex = switch (item.stage) {
      _TrackStage.menunggu => 0,
      _TrackStage.diproses => 1,
      _TrackStage.selesai => 2,
      _TrackStage.dibatalkan => 0,
    };

    final stepLabels = switch (item.tab) {
      _TrackTab.menu => const [
          'Menunggu',
          'Diproses',
          'Selesai (siap diambil)',
        ],
      _TrackTab.hantaran => const [
          'Menunggu',
          'Disiapkan',
          'Dikirim / Siap',
        ],
      _TrackTab.reservasi => const [
          'Menunggu',
          'Dikonfirmasi',
          'Selesai',
        ],
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < 3; i++) ...[
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i <= currentIndex
                              ? _forestSoft
                              : const Color(0xFFDCE5E0),
                        ),
                      ),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= currentIndex
                            ? _forestSoft
                            : const Color(0xFFE6ECE9),
                      ),
                      child: Center(
                        child: i < currentIndex ||
                                (i == currentIndex &&
                                    item.stage == _TrackStage.selesai)
                            ? const Icon(
                                Icons.check,
                                size: 17,
                                color: Colors.white,
                              )
                            : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontFamily: 'sans-serif',
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: i <= currentIndex
                                      ? Colors.white
                                      : const Color(0xFF8C9E95),
                                ),
                              ),
                      ),
                    ),
                    if (i < 2)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: i < currentIndex
                              ? _forestSoft
                              : const Color(0xFFDCE5E0),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  stepLabels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 12,
                    fontWeight:
                        i == currentIndex ? FontWeight.w600 : FontWeight.w400,
                    color: i <= currentIndex ? _inkDark : _inkMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDetailCard(StoreProvider store, _TrackedItem item, String waNum) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cardSurface,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: _deepForest,
                        ),
                        children: [
                          const TextSpan(
                            text: '# ',
                            style: TextStyle(
                              color: Color(0xFF9EB0A7),
                              fontSize: 24,
                            ),
                          ),
                          TextSpan(text: item.code),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.customerName} · ${item.subtitle}',
                      style: const TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14,
                        color: _inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: item.badgePositive
                      ? const Color(0xFFE8F5E9)
                      : _accentRed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.badgeText,
                  style: TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                    color: item.badgePositive ? _forestSoft : Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildStepper(item),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _creamTint,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jam usulan',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14,
                        color: _inkMuted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        item.requestedTime,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: _inkDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      width: 110,
                      child: Text(
                        'Jam dikonfirmasi admin',
                        style: TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 14,
                          color: _inkMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.confirmedTime,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: _inkDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final line in item.lines) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          line.$1,
                          style: const TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 14.5,
                            color: _inkDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          line.$2,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontFamily: 'sans-serif',
                            fontSize: 14.5,
                            color: _inkDark,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                const Divider(height: 18, color: Color(0xFFD5E4DA)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _inkDark,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        _rp(store, item.total),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: _inkDark,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Metode bayar',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 14,
                        color: _inkMuted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.paymentMethod,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontFamily: 'sans-serif',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: _inkDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F8F4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDDEAE2)),
            ),
            child: Text(
              item.helperNote,
              style: const TextStyle(
                fontFamily: 'sans-serif',
                fontSize: 13.5,
                height: 1.45,
                color: _inkMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => _openWhatsApp(item, waNum),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF426E44),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Tanya Lewat\nWhatsApp',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
              if (item.stage != _TrackStage.dibatalkan) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _cancelItem(item),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _accentRed,
                      side: const BorderSide(color: Color(0xFFE0E8E3)),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Batalkan Pesanan',
                      style: TextStyle(
                        fontFamily: 'sans-serif',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Pembatalan hanya bisa sebelum pesanan diproses dapur. Pesanan yang sudah dibayar dibatalkan lewat WhatsApp untuk pengembalian dana.',
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 12.5,
              height: 1.45,
              color: Color(0xFF6A8377),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<StoreProvider>();
    final waNum =
        store.settings.wa.isNotEmpty ? store.settings.wa : '0812-2920-1970';
    final matches = _hasSearched ? _filteredRecords(store) : <_TrackedItem>[];

    return Container(
      color: _bgPaper,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 36),
        children: [
          const Text(
            'LACAK',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'sans-serif',
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              color: _accentRed,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Cek Status',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Georgia',
              fontSize: 40,
              fontWeight: FontWeight.w700,
              color: _deepForest,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTabPill(label: 'Pesanan Menu', tab: _TrackTab.menu),
              _buildTabPill(label: 'Paket Hantaran', tab: _TrackTab.hantaran),
              _buildTabPill(label: 'Reservasi Meja', tab: _TrackTab.reservasi),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _cardSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _borderWarm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _codeCtrl,
                  onChanged: (_) => setState(() => _codeError = null),
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 15,
                    color: _inkDark,
                  ),
                  decoration: _searchInputDeco(
                    hint: switch (_activeTab) {
                      _TrackTab.menu => 'Kode pesanan, mis. 4539 atau WSR-4539',
                      _TrackTab.hantaran =>
                        'Kode hantaran, mis. 8821 atau PKT-8821',
                      _TrackTab.reservasi =>
                        'Kode reservasi, mis. 3094 atau RSV-3094',
                    },
                  ),
                ),
                if (_codeError != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    _codeError!,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _accentRed,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _waLast4Ctrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() => _waError = null),
                  style: const TextStyle(
                    fontFamily: 'sans-serif',
                    fontSize: 15,
                    color: _inkDark,
                  ),
                  decoration: _searchInputDeco(
                    hint: '4 digit terakhir nomor WhatsApp',
                  ),
                ),
                if (_waError != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    _waError!,
                    style: const TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _accentRed,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _onSearchPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1F4231),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.search, size: 20),
                  label: const Text(
                    'Cek',
                    style: TextStyle(
                      fontFamily: 'sans-serif',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (matches.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _cardSurface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: _borderWarm),
              ),
              child: Column(
                children: [
                  const Text(
                    'Belum ada struk atau data pesanan yang diinput.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 13.5,
                      color: _inkMuted,
                    ),
                  ),
                  if (widget.onBackToMenu != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: widget.onBackToMenu,
                      child: const Text('Kembali ke Menu'),
                    ),
                  ],
                ],
              ),
            )
          else
            for (final item in matches)
              _buildDetailCard(store, item, waNum),
        ],
      ),
    );
  }
}