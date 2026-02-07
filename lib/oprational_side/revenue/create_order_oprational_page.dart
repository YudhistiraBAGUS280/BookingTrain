import 'package:flutter/material.dart';
import 'package:book_tickets/api/api.dart';

class OprationalSideCreateOrderPage extends StatefulWidget {
  const OprationalSideCreateOrderPage({super.key, required this.schedule});

  final Map<String, String> schedule; // expects: name, time, origin, destination, price

  @override
  State<OprationalSideCreateOrderPage> createState() => _OprationalSideCreateOrderPageState();
}

class _OprationalSideCreateOrderPageState extends State<OprationalSideCreateOrderPage> {
  final TextEditingController _accountCtrl = TextEditingController();
  final List<Map<String, String>> _passengers = [
    {'nik': '', 'name': '', 'seat': ''},
  ];

  bool _submitting = false;

  bool _loadingCustomers = true;
  List<Customer> _customers = <Customer>[];
  int? _selectedCustomerId;

  late final List<String> _seatOptions = _buildSeatOptions();

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  List<String> _buildSeatOptions() {
    final options = <String>[];
    const rows = ['A', 'B', 'C', 'D', 'E'];
    for (final row in rows) {
      for (var i = 1; i <= 24; i++) {
        options.add('$row${i.toString().padLeft(2, '0')}');
      }
    }
    return options;
  }

  Future<void> _loadCustomers() async {
    setState(() {
      _loadingCustomers = true;
    });

    try {
      final customers = await customerApi.getCustomers();
      if (!mounted) {
        return;
      }
      setState(() {
        _customers = customers;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }
      setState(() {
        _customers = <Customer>[];
      });
    } finally {
      if (mounted) {
        setState(() {
          _loadingCustomers = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _accountCtrl.dispose();
    super.dispose();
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

  Future<void> _submit() async {
    final rawScheduleId = widget.schedule['schedule_id'];
    final scheduleId = int.tryParse(rawScheduleId ?? '');
    if (scheduleId == null) {
      await _showPopup('Gagal', 'Schedule ID tidak valid. Silakan pilih jadwal lagi.');
      return;
    }

    final customerId = _selectedCustomerId ?? int.tryParse(_accountCtrl.text.trim());
    if (customerId == null) {
      await _showPopup('Gagal', 'Customer ID tidak valid. Isi dengan angka.');
      return;
    }

    final details = _passengers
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
      await purchaseApi.createPurchase(
        purchaseDate: _todayDate(),
        customerId: customerId,
        scheduleId: scheduleId,
        details: details,
      );

      if (!mounted) {
        return;
      }

      await _showPopup('Berhasil', 'Pembelian berhasil dibuat.');
      if (!mounted) {
        return;
      }
      Navigator.of(context).maybePop();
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

  void _addPassenger() {
    setState(() => _passengers.add({'nik': '', 'name': '', 'seat': ''}));
  }

  void _removePassenger() {
    setState(() {
      if (_passengers.isNotEmpty) _passengers.removeLast();
    });
  }

  InputDecoration _decoration(Color primaryBlue, {String? hint}) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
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

  Widget _dashedLine(Color primaryBlue) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 6.0;
        const dashSpace = 4.0;
        final dashCount = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(dashCount, (_) => Container(width: dashWidth, height: 2, color: primaryBlue.withOpacity(0.4))),
        );
      },
    );
  }

  Widget _summaryCard(Color primaryBlue) {
    final name = widget.schedule['name'] ?? 'Eksekutif';
    final time = widget.schedule['time'] ?? '20:15:00';
    final origin = widget.schedule['origin'] ?? 'Medan';
    final destination = widget.schedule['destination'] ?? 'sby';
    final price = widget.schedule['price'] ?? 'RP 300000';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: primaryBlue, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('Nama kereta', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              Spacer(),
              Text('Tanggal', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const Spacer(),
              Text(time, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(origin, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward, size: 16),
              const SizedBox(width: 10),
              Text(time, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const Spacer(),
              Text(price, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(origin, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              const Spacer(),
              Text(destination, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _paxForm(int index, Color primaryBlue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('NIK :', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 6),
        TextField(
          decoration: _decoration(primaryBlue),
          onChanged: (v) => _passengers[index]['nik'] = v,
        ),
        const SizedBox(height: 12),
        const Text('Name :', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 6),
        TextField(
          decoration: _decoration(primaryBlue),
          onChanged: (v) => _passengers[index]['name'] = v,
        ),
        const SizedBox(height: 12),
        const Text('Seat :', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: (_passengers[index]['seat'] ?? '').isEmpty ? null : _passengers[index]['seat'],
          decoration: _decoration(primaryBlue, hint: 'Pilih seat'),
          items: _seatOptions
              .map(
                (s) => DropdownMenuItem<String>(
                  value: s,
                  child: Text(s),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _passengers[index]['seat'] = value ?? '';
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
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.arrow_back, color: primaryBlue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const CircleAvatar(
              radius: 54,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 70, color: primaryBlue),
            ),
            const SizedBox(height: 14),
            // Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(34)),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('create Order', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                          const SizedBox(height: 16),
                          const Text('Select account :', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                          const SizedBox(height: 6),
                          if (_loadingCustomers)
                            const SizedBox(
                              height: 46,
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (_customers.isNotEmpty)
                            DropdownButtonFormField<int>(
                              value: _selectedCustomerId,
                              decoration: _decoration(primaryBlue, hint: 'Pilih customer'),
                              items: _customers
                                  .map(
                                    (c) => DropdownMenuItem<int>(
                                      value: c.id,
                                      child: Text('${c.name} (${c.nik}) - ${c.id}'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedCustomerId = value;
                                  _accountCtrl.text = value?.toString() ?? '';
                                });
                              },
                            )
                          else
                            TextField(
                              controller: _accountCtrl,
                              keyboardType: TextInputType.number,
                              decoration: _decoration(primaryBlue, hint: 'Customer ID'),
                            ),
                          const SizedBox(height: 14),
                          _summaryCard(primaryBlue),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Text('Order', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                              const Spacer(),
                              InkWell(
                                onTap: _removePassenger,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(border: Border.all(color: primaryBlue, width: 2), borderRadius: BorderRadius.circular(6)),
                                  child: Icon(Icons.remove, size: 18, color: primaryBlue),
                                ),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: _addPassenger,
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(border: Border.all(color: primaryBlue, width: 2), borderRadius: BorderRadius.circular(6)),
                                  child: Icon(Icons.add, size: 18, color: primaryBlue),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          for (var i = 0; i < _passengers.length; i++) ...[
                            const SizedBox(height: 8),
                            _paxForm(i, primaryBlue),
                            const SizedBox(height: 12),
                            if (i != _passengers.length - 1) ...[
                              _dashedLine(primaryBlue),
                              const SizedBox(height: 12),
                            ],
                          ],
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                elevation: 0,
                              ),
                              onPressed: _submitting ? null : _submit,
                              child: const Text('Create', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                            ),
                          ),
                        ],
                      ),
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
