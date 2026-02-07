import 'package:flutter/material.dart';
import 'ticket_user_page.dart';
import 'main_user_home.dart';
import 'account_user_page.dart';
import 'package:book_tickets/api/api.dart';

class UserSideOrdersPage extends StatefulWidget {
  const UserSideOrdersPage({super.key});

  @override
  State<UserSideOrdersPage> createState() => _UserSideOrdersPageState();
}

class _UserSideOrdersPageState extends State<UserSideOrdersPage> {
  final TextEditingController startDateController = TextEditingController();
  final TextEditingController endDateController = TextEditingController();

  bool _loading = false;
  List<Purchase> _purchases = <Purchase>[];

  Future<void> _selectDate(TextEditingController controller) async {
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

  @override
  void dispose() {
    startDateController.dispose();
    endDateController.dispose();
    super.dispose();
  }

  String _formatDateOnly(String iso) {
    if (iso.isEmpty) {
      return '';
    }
    final idx = iso.indexOf('T');
    if (idx > 0) {
      return iso.substring(0, idx);
    }
    return iso;
  }

  Future<void> _loadPurchases() async {
    final startDate = startDateController.text.trim();
    final endDate = endDateController.text.trim();

    if (startDate.isEmpty || endDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi start date dan end date terlebih dahulu')),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final purchases = await purchaseApi.getCustomerPurchases(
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
          _loading = false;
        });
      }
    }
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _parseTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${_two(dt.hour)}:${_two(dt.minute)}';
    } catch (_) {
      return '-';
    }
  }

  String _parseDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${_two(dt.day)}/${_two(dt.month)}/${dt.year}';
    } catch (_) {
      return _formatDateOnly(iso);
    }
  }

  Widget _purchaseCard(Purchase p, Color primaryBlue) {
    final schedule = p.scheduleDetails;
    final trainName = schedule?.trainDetails?.name ?? '-';
    final trainType = schedule?.trainDetails?.type ?? '';
    final name = trainType.isEmpty ? trainName : '$trainName ($trainType)';
    final date = _parseDate(schedule?.departuredTime ?? p.purchaseDate);
    final depTime = _parseTime(schedule?.departuredTime ?? '');
    final arrTime = _parseTime(schedule?.arrivedTime ?? '');
    final depCity = schedule?.departuredLocation ?? '-';
    final arrCity = schedule?.arrivedLocation ?? '-';
    final paxCount = p.purchasesDetails.length;
    final price = schedule?.price ?? 0;
    final total = paxCount * price;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        final ticket = {
          'name': name,
          'time': schedule?.departuredTime ?? '',
          'departed_time': schedule?.departuredTime ?? '',
          'arrived_time': schedule?.arrivedTime ?? '',
          'origin': depCity,
          'destination': arrCity,
          'price': 'Rp $total',
          'passengers': p.purchasesDetails
              .map(
                (d) => {
                  'nik': d.passangerId,
                  'name': d.passangerName,
                  'seat': d.seatNumber,
                },
              )
              .toList(),
        };

        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => UserSideTicketPage(ticket: ticket),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: primaryBlue, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
            // Row 2: Jam + Kota berangkat — garis panah — Jam + Kota tiba — Harga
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
                      depCity,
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
                      arrCity,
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
            const SizedBox(height: 8),
            // Row 3: Passenger count
            Text(
              'Passenger: $paxCount',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    InputDecoration decoration() {
      return InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryBlue,
            width: 1.5,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryBlue,
            width: 2,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Image.asset(
                'assets/images/train_header.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return DecoratedBox(
                    decoration: const BoxDecoration(color: bgBlue),
                    child: Center(
                      child: SizedBox(
                        height: 96,
                        child: Image.asset(
                          'assets/images/train_header.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.train,
                              size: 72,
                              color: Colors.white,
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      const Text(
                        'History Ticket',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Start date',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: startDateController,
                                  decoration: decoration().copyWith(
                                    hintText: 'YYYY-MM-DD',
                                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                                  ),
                                  readOnly: true,
                                  enableInteractiveSelection: false,
                                  onTap: () => _selectDate(startDateController),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'End date',
                                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: endDateController,
                                  decoration: decoration().copyWith(
                                    hintText: 'YYYY-MM-DD',
                                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                                  ),
                                  readOnly: true,
                                  enableInteractiveSelection: false,
                                  onTap: () => _selectDate(endDateController),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 40,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            elevation: 0,
                          ),
                          onPressed: _loading ? null : _loadPurchases,
                          child: const Text('Search', style: TextStyle(fontWeight: FontWeight.w800)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: _loading
                            ? const Center(child: CircularProgressIndicator())
                            : _purchases.isEmpty
                                ? const Center(child: Text('Belum ada data. Pilih tanggal lalu tekan Search.'))
                                : ListView.builder(
                                    itemCount: _purchases.length,
                                    itemBuilder: (context, index) {
                                      return _purchaseCard(_purchases[index], primaryBlue);
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const UserSideMainHomePage(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.home, color: Colors.grey, size: 24),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(color: primaryBlue, borderRadius: BorderRadius.circular(20)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.confirmation_number, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text('History', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const UserSideAccountPage(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.person, color: Colors.grey, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
