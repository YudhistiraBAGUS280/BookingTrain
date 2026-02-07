import 'package:flutter/material.dart';
import 'view_revenue_oprational_page.dart';
import 'select_schedule_oprational_page.dart';
import 'create_order_oprational_page.dart';
import 'package:book_tickets/api/api.dart';

class OprationalSideRevenuePage extends StatefulWidget {
  const OprationalSideRevenuePage({super.key});

  @override
  State<OprationalSideRevenuePage> createState() => _OprationalSideRevenuePageState();
}

class _OprationalSideRevenuePageState extends State<OprationalSideRevenuePage> {
  final TextEditingController _startCtrl = TextEditingController();
  final TextEditingController _endCtrl = TextEditingController();

  bool _loadingIncome = true;
  List<PurchaseIncome> _income = <PurchaseIncome>[];

  bool _loadingPurchases = false;
  List<Purchase> _purchases = <Purchase>[];

  @override
  void initState() {
    super.initState();
    _loadIncome();
  }

  Future<void> _loadPurchases() async {
    final startDate = _startCtrl.text.trim();
    final endDate = _endCtrl.text.trim();

    if (startDate.isEmpty || endDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi start date dan end date terlebih dahulu')),
      );
      return;
    }

    setState(() {
      _loadingPurchases = true;
    });

    try {
      final purchases = await purchaseApi.getPurchases(
        startDate: startDate,
        endDate: endDate,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _purchases = purchases;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal mengambil data pembelian. Silakan coba lagi.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      setState(() {
        _purchases = <Purchase>[];
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingPurchases = false;
        });
      }
    }
  }

  Future<void> _loadIncome() async {
    setState(() {
      _loadingIncome = true;
    });

    try {
      final income = await purchaseApi.getIncome();
      if (!mounted) {
        return;
      }

      setState(() {
        _income = income;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal mengambil data income. Silakan coba lagi.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      setState(() {
        _income = <PurchaseIncome>[];
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingIncome = false;
        });
      }
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _fmtTime(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${_two(dt.hour)}:${_two(dt.minute)}';
    } catch (_) {
      final parts = raw.split(':');
      if (parts.length >= 2) {
        return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
      }
      return raw;
    }
  }

  String _fmtDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${_two(dt.day)}/${_two(dt.month)}/${dt.year}';
    } catch (_) {
      return '';
    }
  }


  Widget _purchaseCard(Purchase p, Color primaryBlue) {
    final schedule = p.scheduleDetails;
    final trainName = schedule?.trainDetails?.name ?? '-';
    final trainType = schedule?.trainDetails?.type ?? '';
    final name = trainType.isEmpty ? trainName : '$trainName ($trainType)';
    final depTime = _fmtTime(schedule?.departuredTime ?? '');
    final arrTime = _fmtTime(schedule?.arrivedTime ?? '');
    final origin = schedule?.departuredLocation ?? '-';
    final destination = schedule?.arrivedLocation ?? '-';
    final date = _fmtDate(p.purchaseDate);
    final paxCount = p.purchasesDetails.length;
    final price = schedule?.price ?? 0;
    final total = paxCount * price;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final changed = await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => OprationalSideViewRevenuePage(purchase: p),
          ),
        );
        if (!mounted) {
          return;
        }
        if (changed == true) {
          _loadPurchases();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: primaryBlue, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Nama kereta + Tanggal
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  date,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Row 2: Dep time + city — line arrow — Arr time + city — Price
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      depTime,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      origin,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: SizedBox(
                    width: 135,
                    child: Container(
                      height: 2,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      arrTime,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      destination,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'Rp $total',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$paxCount Penumpang',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      controller.text = '$y-$m-$d';
      setState(() {});
    }
  }

  InputDecoration _dateDecoration(Color primaryBlue, String hint) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      hintText: hint,
      suffixIcon: const Icon(Icons.calendar_today, size: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primaryBlue, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: primaryBlue, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    Widget bar({required double height}) {
      return Expanded(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: height,
            decoration: BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      );
    }

    Widget revenueChart() {
      if (_loadingIncome) {
        return const SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (_income.isEmpty) {
        return const SizedBox(
          height: 200,
          child: Center(child: Text('Data income kosong')),
        );
      }

      final totals = _income.map((e) => e.total).toList();
      final maxTotal = totals.fold<int>(0, (prev, el) => el > prev ? el : prev);
      final maxBarHeight = 180.0;

      final bars = totals
          .map((t) => maxTotal <= 0 ? 0.0 : (t / maxTotal) * maxBarHeight)
          .toList();

      String shortMonth(String purchaseTime) {
        final parts = purchaseTime.split(' ');
        if (parts.isEmpty) {
          return purchaseTime;
        }
        final month = parts.first;
        final year = parts.length > 1 ? parts.last : '';
        final m = month.length >= 3 ? month.substring(0, 3) : month;
        final y = year.length >= 2 ? year.substring(year.length - 2) : year;
        return y.isEmpty ? m : '$m $y';
      }

      String toCompactRupiah(int value) {
        if (value >= 1000000000) {
          final v = value / 1000000000;
          return 'Rp${v.toStringAsFixed(1)}B';
        }
        if (value >= 1000000) {
          final v = value / 1000000;
          return 'Rp${v.toStringAsFixed(1)}Jt';
        }
        if (value >= 1000) {
          final v = value / 1000;
          return 'Rp${v.toStringAsFixed(0)}K';
        }
        return 'Rp$value';
      }

      final midTotal = (maxTotal / 2).round();
      final labels = <String>[toCompactRupiah(maxTotal), toCompactRupiah(midTotal), 'Rp0'];

      return SizedBox(
        height: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Y: Total income (Rp) | X: Bulan',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 56,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(labels[0], style: const TextStyle(fontSize: 10, color: Colors.black54)),
                        const Spacer(),
                        Text(labels[1], style: const TextStyle(fontSize: 10, color: Colors.black54)),
                        const Spacer(),
                        Text(labels[2], style: const TextStyle(fontSize: 10, color: Colors.black54)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var i = 0; i < bars.length; i++) ...[
                                  bar(height: bars[i]),
                                  if (i != bars.length - 1) const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 28,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < _income.length; i++) ...[
                                Expanded(
                                  child: Text(
                                    shortMonth(_income[i].purchaseTime),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 10, color: Colors.black54),
                                  ),
                                ),
                                if (i != _income.length - 1) const SizedBox(width: 8),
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
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      Navigator.of(context).maybePop();
                    },
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.arrow_back,
                        color: primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const CircleAvatar(
              radius: 54,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 70,
                color: primaryBlue,
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(34),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        const Text(
                          'Income',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        revenueChart(),
                        const SizedBox(height: 10),
                        Row(
                          children: const [
                            Expanded(
                              child: Text('Start date', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text('End date', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _startCtrl,
                                readOnly: true,
                                enableInteractiveSelection: false,
                                onTap: () => _pickDate(_startCtrl),
                                decoration: _dateDecoration(primaryBlue, 'YYYY-MM-DD'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _endCtrl,
                                readOnly: true,
                                enableInteractiveSelection: false,
                                onTap: () => _pickDate(_endCtrl),
                                decoration: _dateDecoration(primaryBlue, 'YYYY-MM-DD'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 40,
                                child: ElevatedButton(
                                  // style: OutlinedButton.styleFrom(
                                  //   foregroundColor: primaryBlue,
                                  //   side: const BorderSide(color: primaryBlue, width: 2),
                                  //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  // ),
                                  style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                  onPressed: _loadingPurchases ? null : _loadPurchases,
                                  child: const Text('Search', style: TextStyle(fontWeight: FontWeight.w800)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(
                              height: 40,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  elevation: 0,
                                ),
                                onPressed: () async {
                                  final selected = await Navigator.of(context).push<Map<String, String>>(
                                    MaterialPageRoute<Map<String, String>>(
                                      builder: (_) => const OprationalSideSelectSchedulePage(),
                                    ),
                                  );
                                  if (!mounted) return;
                                  if (selected != null) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => OprationalSideCreateOrderPage(schedule: selected),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('New', style: TextStyle(fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'List Pembelian',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        if (_loadingPurchases)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (_purchases.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Text('Belum ada data. Pilih tanggal lalu tekan Search.'),
                          )
                        else
                          for (final p in _purchases) _purchaseCard(p, primaryBlue),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
