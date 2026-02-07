import 'package:flutter/material.dart';
import 'ticket_user_page.dart';
import 'main_user_home.dart';
import 'account_user_page.dart';
import '../shared/seat_options.dart';
import 'package:book_tickets/api/api.dart';

class UserSideFinishOrderPage extends StatefulWidget {
  const UserSideFinishOrderPage({super.key, required this.order});

  final Map<String, dynamic> order; // expects: name, time, price, origin, destination

  @override
  State<UserSideFinishOrderPage> createState() => _UserSideFinishOrderPageState();
}

class _UserSideFinishOrderPageState extends State<UserSideFinishOrderPage> {
  final List<Map<String, String>> passengers = [
    {'nik': '', 'name': '', 'seat': ''},
  ];

  bool _submitting = false;

  void addPassenger() {
    setState(() => passengers.add({'nik': '', 'name': '', 'seat': ''}));
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _todayDate() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${_two(now.month)}-${_two(now.day)}';
  }

  Future<void> _showPopup(String title, String message) async {
    if (!mounted) {
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitPurchase() async {
    final scheduleId = widget.order['schedule_id'];
    if (scheduleId is! int) {
      await _showPopup('Gagal', 'Schedule ID tidak valid.');
      return;
    }

    final details = passengers
        .map(
          (p) => <String, String>{
            'passanger_id': (p['nik'] ?? '').trim(),
            'passanger_name': (p['name'] ?? '').trim(),
            'seat_number': (p['seat'] ?? '').trim().toUpperCase(),
          },
        )
        .toList();

    final invalid = details.any(
      (d) => d['passanger_id']!.isEmpty || d['passanger_name']!.isEmpty || d['seat_number']!.isEmpty,
    );
    if (invalid) {
      await _showPopup('Gagal', 'NIK, Name, dan Seat wajib diisi untuk semua penumpang.');
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final createRes = await purchaseApi.createCustomerPurchase(
        purchaseDate: _todayDate(),
        scheduleId: scheduleId,
        details: details,
      );

      if (!mounted) {
        return;
      }

      await _showPopup('Berhasil', 'Pembelian berhasil.');

      // Extract purchase ID from create response and fetch full detail
      int? purchaseId;
      if (createRes is Map) {
        final data = createRes['data'];
        if (data is Map) {
          purchaseId = (data['id'] as num?)?.toInt();
        }
      }

      Map<String, dynamic> orderToTicket = {
        ...widget.order,
        'passengers': passengers,
      };

      if (purchaseId != null) {
        final purchase = await purchaseApi.getCustomerPurchaseById(purchaseId);
        if (purchase != null && purchase.scheduleDetails != null) {
          final sd = purchase.scheduleDetails!;
          final trainName = sd.trainDetails?.name ?? '';
          final trainType = sd.trainDetails?.type ?? '';
          final name = trainType.isEmpty ? trainName : '$trainName ($trainType)';
          final paxCount = purchase.purchasesDetails.length;
          final total = paxCount * sd.price;

          orderToTicket = {
            'name': name.isNotEmpty ? name : widget.order['name'],
            'departed_time': sd.departuredTime,
            'arrived_time': sd.arrivedTime,
            'origin': sd.departuredLocation,
            'destination': sd.arrivedLocation,
            'price': 'Rp $total',
            'passengers': purchase.purchasesDetails
                .map((d) => {
                      'nik': d.passangerId,
                      'name': d.passangerName,
                      'seat': d.seatNumber,
                    })
                .toList(),
          };
        }
      }

      if (!mounted) {
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => UserSideTicketPage(ticket: orderToTicket),
        ),
      );
    } catch (err) {
      if (!mounted) {
        return;
      }

      String message;
      if (err is ApiException) {
        final code = err.statusCode == null ? '' : ' (HTTP ${err.statusCode})';
        message = '${err.message}$code';
      } else {
        message = 'Gagal membuat pembelian. Silakan coba lagi.';
      }
      await _showPopup('Gagal', message);
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  void removePassenger() {
    setState(() {
      if (passengers.isNotEmpty) passengers.removeLast();
    });
  }

  InputDecoration decoration(Color primaryBlue) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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

  Widget label(String text) {
    return Text('$text :', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12));
  }

  Widget dashedLine(Color primaryBlue) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) {
            return Container(width: dashWidth, height: 2, color: primaryBlue.withOpacity(0.4));
          }),
        );
      },
    );
  }

  String _formatTimeFromOrder(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${_two(dt.hour)}:${_two(dt.minute)}';
    } catch (_) {
      // fallback: if already "HH:mm" or "HH:mm:ss"
      final parts = raw.split(':');
      if (parts.length >= 2) {
        return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
      }
      return raw;
    }
  }

  String _formatDateFromOrder(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${_two(dt.day)}/${_two(dt.month)}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  Widget summaryCard(Color primaryBlue) {
    final name = widget.order['name'] as String? ?? 'Eksekutif';
    final rawDepTime = (widget.order['departed_time'] ?? widget.order['time'] ?? '') as String;
    final rawArrTime = (widget.order['arrived_time'] ?? '') as String;
    final price = widget.order['price'] as String? ?? 'Rp 300.000';
    final origin = widget.order['origin'] as String? ?? 'Medan';
    final destination = widget.order['destination'] as String? ?? 'Surabaya';

    final depTime = _formatTimeFromOrder(rawDepTime);
    final arrTime = rawArrTime.isNotEmpty ? _formatTimeFromOrder(rawArrTime) : destination;
    final date = _formatDateFromOrder(rawDepTime);

    return Container(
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
          // Row 2: Jam berangkat — garis panah — Jam tiba — Harga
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
                  price,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget headerOrder(Color primaryBlue) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Order', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        Row(
          children: [
            InkWell(
              onTap: removePassenger,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  border: Border.all(color: primaryBlue, width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.remove, size: 18, color: primaryBlue),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: addPassenger,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  border: Border.all(color: primaryBlue, width: 2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.add, size: 18, color: primaryBlue),
              ),
            ),
          ],
        )
      ],
    );
  }

  Widget paxForm(int index, Color primaryBlue) {
    final selectedSeat = (passengers[index]['seat'] ?? '').trim().toUpperCase();
    final dropdownValue = seatOptions.contains(selectedSeat) ? selectedSeat : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label('NIK'),
        const SizedBox(height: 8),
        TextField(
          decoration: decoration(primaryBlue),
          onChanged: (v) => passengers[index]['nik'] = v,
        ),
        const SizedBox(height: 12),
        label('Name'),
        const SizedBox(height: 8),
        TextField(
          decoration: decoration(primaryBlue),
          onChanged: (v) => passengers[index]['name'] = v,
        ),
        const SizedBox(height: 12),
        label('Seat'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: dropdownValue,
          decoration: decoration(primaryBlue),
          icon: const Icon(Icons.keyboard_arrow_down),
          items: seatOptions
              .map(
                (s) => DropdownMenuItem<String>(
                  value: s,
                  child: Text(s),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              passengers[index]['seat'] = value ?? '';
            });
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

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
                            return const Icon(Icons.train, size: 72, color: Colors.white);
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
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Finish your Order', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                        const SizedBox(height: 16),
                        summaryCard(primaryBlue),
                        const SizedBox(height: 16),
                        headerOrder(primaryBlue),
                        const SizedBox(height: 8),
                        for (var i = 0; i < passengers.length; i++) ...[
                          const SizedBox(height: 8),
                          paxForm(i, primaryBlue),
                          const SizedBox(height: 12),
                          if (i != passengers.length - 1) ...[
                            dashedLine(primaryBlue),
                            const SizedBox(height: 12),
                          ],
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryBlue,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                              elevation: 0,
                            ),
                            onPressed: _submitting ? null : _submitPurchase,
                            child: const Text('Buy', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          ),
                        ),
                      ],
                    ),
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
            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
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
                  Text('Orders', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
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
