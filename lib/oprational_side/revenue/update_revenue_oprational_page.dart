import 'package:flutter/material.dart';
import 'package:book_tickets/api/api.dart';

class OprationalSideUpdateRevenuePage extends StatefulWidget {
  const OprationalSideUpdateRevenuePage({super.key, required this.purchase});

  final Purchase purchase;

  @override
  State<OprationalSideUpdateRevenuePage> createState() => _OprationalSideUpdateRevenuePageState();
}

class _OprationalSideUpdateRevenuePageState extends State<OprationalSideUpdateRevenuePage> {
  final TextEditingController _purchaseDateCtrl = TextEditingController();
  final TextEditingController _customerIdCtrl = TextEditingController();
  final TextEditingController _scheduleIdCtrl = TextEditingController();

  final List<Map<String, String>> passengers = <Map<String, String>>[];

  final List<TextEditingController> _nikCtrls = <TextEditingController>[];
  final List<TextEditingController> _nameCtrls = <TextEditingController>[];
  final List<TextEditingController> _seatCtrls = <TextEditingController>[];

  late final List<String> _seatOptions = _buildSeatOptions();

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _purchaseDateCtrl.text = _formatDateOnly(widget.purchase.purchaseDate);
    _customerIdCtrl.text = widget.purchase.customerId.toString();
    _scheduleIdCtrl.text = widget.purchase.scheduleId.toString();

    final details = widget.purchase.purchasesDetails;
    if (details.isEmpty) {
      passengers.add({'nik': '', 'name': '', 'seat': ''});
      passengers.add({'nik': '', 'name': '', 'seat': ''});
    } else {
      for (final d in details) {
        passengers.add({
          'nik': d.passangerId,
          'name': d.passangerName,
          'seat': d.seatNumber,
        });
      }
    }

    for (final p in passengers) {
      _nikCtrls.add(TextEditingController(text: p['nik'] ?? ''));
      _nameCtrls.add(TextEditingController(text: p['name'] ?? ''));
      _seatCtrls.add(TextEditingController(text: p['seat'] ?? ''));
    }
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

  @override
  void dispose() {
    _purchaseDateCtrl.dispose();
    _customerIdCtrl.dispose();
    _scheduleIdCtrl.dispose();

    for (final c in _nikCtrls) {
      c.dispose();
    }
    for (final c in _nameCtrls) {
      c.dispose();
    }
    for (final c in _seatCtrls) {
      c.dispose();
    }

    super.dispose();
  }

  void addPassenger() {
    setState(() {
      passengers.add({'nik': '', 'name': '', 'seat': ''});
      _nikCtrls.add(TextEditingController());
      _nameCtrls.add(TextEditingController());
      _seatCtrls.add(TextEditingController());
    });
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

  Future<void> _pickDate() async {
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
      _purchaseDateCtrl.text = '$y-$m-$d';
      setState(() {});
    }
  }

  Future<void> _submit() async {
    final purchaseDate = _purchaseDateCtrl.text.trim();
    final customerIdText = _customerIdCtrl.text.trim();
    final scheduleIdText = _scheduleIdCtrl.text.trim();

    final customerId = customerIdText.isEmpty ? null : int.tryParse(customerIdText);
    if (customerIdText.isNotEmpty && customerId == null) {
      await _showPopup('Gagal', 'Customer ID tidak valid. Isi dengan angka.');
      return;
    }

    final scheduleId = scheduleIdText.isEmpty ? null : int.tryParse(scheduleIdText);
    if (scheduleIdText.isNotEmpty && scheduleId == null) {
      await _showPopup('Gagal', 'Schedule ID tidak valid. Isi dengan angka.');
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
      await purchaseApi.updatePurchase(
        widget.purchase.id,
        purchaseDate: purchaseDate.isEmpty ? null : purchaseDate,
        customerId: customerId,
        scheduleId: scheduleId,
        details: details,
      );

      if (!mounted) {
        return;
      }

      await _showPopup('Berhasil', 'Pembelian berhasil diupdate.');
      if (!mounted) {
        return;
      }
      Navigator.of(context).maybePop(true);
    } catch (err) {
      if (!mounted) {
        return;
      }
      String message;
      if (err is ApiException) {
        final code = err.statusCode == null ? '' : ' (HTTP ${err.statusCode})';
        message = '${err.message}$code';
      } else {
        message = 'Gagal update pembelian. Silakan coba lagi.';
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
      if (passengers.isNotEmpty) {
        passengers.removeLast();

        if (_nikCtrls.isNotEmpty) {
          _nikCtrls.removeLast().dispose();
        }
        if (_nameCtrls.isNotEmpty) {
          _nameCtrls.removeLast().dispose();
        }
        if (_seatCtrls.isNotEmpty) {
          _seatCtrls.removeLast().dispose();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    InputDecoration decoration() {
      return InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: primaryBlue, width: 1.5),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: primaryBlue, width: 2),
        ),
      );
    }

    Widget label(String text) {
      return Text(
        '$text :',
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      );
    }

    Widget dashedLine() {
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

    Widget summaryCard() {
      final schedule = widget.purchase.scheduleDetails;
      final trainName = schedule?.trainDetails?.name ?? '-';
      final trainType = schedule?.trainDetails?.type ?? '';
      final name = trainType.isEmpty ? trainName : '$trainName ($trainType)';
      final origin = schedule?.departuredLocation ?? '-';
      final destination = schedule?.arrivedLocation ?? '-';
      final price = schedule?.price ?? 0;
      final date = _formatDateOnly(widget.purchase.purchaseDate);

      return Container(
        padding: const EdgeInsets.all(16),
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
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Text(date, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(origin, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                Text(destination, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(width: 8),
                Text('Rp $price', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              ],
            ),
          ],
        ),
      );
    }

    Widget headerOrder() {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Order',
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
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
                  child: const Icon(Icons.remove, size: 18, color: primaryBlue),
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
                  child: const Icon(Icons.add, size: 18, color: primaryBlue),
                ),
              ),
            ],
          )
        ],
      );
    }

    Widget paxForm(int index) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('NIK'),
          const SizedBox(height: 8),
          TextField(
            controller: _nikCtrls[index],
            decoration: decoration(),
            onChanged: (v) => passengers[index]['nik'] = v,
          ),
          const SizedBox(height: 12),
          label('Name'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrls[index],
            decoration: decoration(),
            onChanged: (v) => passengers[index]['name'] = v,
          ),
          const SizedBox(height: 12),
          label('Seat'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: (_seatCtrls[index].text.trim().isEmpty) ? null : _seatCtrls[index].text.trim().toUpperCase(),
            decoration: decoration().copyWith(hintText: 'Pilih seat'),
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
                final v = (value ?? '').trim().toUpperCase();
                passengers[index]['seat'] = v;
                _seatCtrls[index].text = v;
              });
            },
          ),
        ],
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
                      child: Icon(Icons.arrow_back, color: primaryBlue),
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.menu, color: Colors.white, size: 28),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const CircleAvatar(
              radius: 54,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 70, color: primaryBlue),
            ),
            const SizedBox(height: 14),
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
                          const Text(
                            'update Order',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Purchase date :',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _purchaseDateCtrl,
                            readOnly: true,
                            enableInteractiveSelection: false,
                            onTap: _pickDate,
                            decoration: decoration().copyWith(
                              hintText: 'YYYY-MM-DD',
                              suffixIcon: const Icon(Icons.calendar_today, size: 18),
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Customer ID :',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _customerIdCtrl,
                            keyboardType: TextInputType.number,
                            decoration: decoration(),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Schedule ID :',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _scheduleIdCtrl,
                            keyboardType: TextInputType.number,
                            decoration: decoration(),
                          ),
                          const SizedBox(height: 16),
                          summaryCard(),
                          const SizedBox(height: 16),
                          headerOrder(),
                          const SizedBox(height: 8),
                          for (var i = 0; i < passengers.length; i++) ...[
                            const SizedBox(height: 8),
                            paxForm(i),
                            const SizedBox(height: 12),
                            if (i != passengers.length - 1) ...[
                              dashedLine(),
                              const SizedBox(height: 12),
                            ],
                          ],
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 40,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                elevation: 0,
                              ),
                              onPressed: _submitting ? null : _submit,
                              child: const Text('Update', style: TextStyle(fontWeight: FontWeight.w700)),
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
