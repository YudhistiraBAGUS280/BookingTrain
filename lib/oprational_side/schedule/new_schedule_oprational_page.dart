import 'package:flutter/material.dart';
import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideNewSchedulePage extends StatefulWidget {
  const OprationalSideNewSchedulePage({super.key});

  @override
  State<OprationalSideNewSchedulePage> createState() => _OprationalSideNewSchedulePageState();
}

class _OprationalSideNewSchedulePageState extends State<OprationalSideNewSchedulePage> {
  final TextEditingController _departuredLocCtrl = TextEditingController();
  final TextEditingController _arrivedLocCtrl = TextEditingController();
  final TextEditingController _departuredTimeCtrl = TextEditingController();
  final TextEditingController _arrivedTimeCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();

  bool _loadingTrains = true;
  List<Train> _trains = <Train>[];
  int? _selectedTrainId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadTrains();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  String _formatDateTime(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = _two(dt.month);
    final d = _two(dt.day);
    final hh = _two(dt.hour);
    final mm = _two(dt.minute);
    final ss = _two(dt.second);
    return '$y-$m-$d $hh:$mm:$ss';
  }

  Future<void> _pickDateTime(TextEditingController controller) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate == null) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (pickedTime == null) {
      return;
    }

    final dt = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
      0,
    );

    controller.text = _formatDateTime(dt);
    setState(() {});
  }

  @override
  void dispose() {
    _departuredLocCtrl.dispose();
    _arrivedLocCtrl.dispose();
    _departuredTimeCtrl.dispose();
    _arrivedTimeCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadTrains() async {
    setState(() {
      _loadingTrains = true;
    });

    try {
      final trains = await trainApi.getTrains();
      if (!mounted) {
        return;
      }
      setState(() {
        _trains = trains;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal mengambil data kereta. Silakan coba lagi.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      setState(() {
        _trains = <Train>[];
      });
    } finally {
      if (!mounted) {
        return;
      }
      setState(() {
        _loadingTrains = false;
      });
    }
  }

  Future<void> _submit() async {
    final trainId = _selectedTrainId;
    final departuredLocation = _departuredLocCtrl.text.trim();
    final arrivedLocation = _arrivedLocCtrl.text.trim();
    final departuredTime = _departuredTimeCtrl.text.trim();
    final arrivedTime = _arrivedTimeCtrl.text.trim();
    final priceText = _priceCtrl.text.trim();

    if (trainId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih train terlebih dahulu')),
      );
      return;
    }
    if (departuredLocation.isEmpty || arrivedLocation.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Departured dan Arrived tidak boleh kosong')),
      );
      return;
    }
    if (departuredTime.isEmpty || arrivedTime.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Departured time dan Arrived time tidak boleh kosong')),
      );
      return;
    }
    final price = int.tryParse(priceText);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Price harus angka')),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      await scheduleApi.createSchedule(
        departuredLocation: departuredLocation,
        arrivedLocation: arrivedLocation,
        departuredTime: departuredTime,
        arrivedTime: arrivedTime,
        trainId: trainId,
        price: price,
      );

      if (!mounted) {
        return;
      }
      await showSuccessPopup(
        context,
        message: 'Schedule berhasil dibuat',
      );
      Navigator.of(context).maybePop();
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal membuat schedule. Silakan coba lagi.';
      await showFailedPopup(
        context,
        message: message,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
      });
    }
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

    Widget label(String text) {
      return Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'New Schedule',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                label('Train'),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<int>(
                                  decoration: decoration(),
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  initialValue: null,
                                  items: _loadingTrains
                                      ? const []
                                      : _trains
                                          .map(
                                            (t) => DropdownMenuItem<int>(
                                              value: t.id,
                                              child: Text(t.name),
                                            ),
                                          )
                                          .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedTrainId = value;
                                    });
                                  },
                                ),
                                const SizedBox(height: 12),
                                label('Departured :'),
                                const SizedBox(height: 8),
                                TextField(controller: _departuredLocCtrl, decoration: decoration()),
                                const SizedBox(height: 12),
                                label('Departured time :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _departuredTimeCtrl,
                                  readOnly: true,
                                  enableInteractiveSelection: false,
                                  onTap: () => _pickDateTime(_departuredTimeCtrl),
                                  decoration: decoration().copyWith(
                                    hintText: 'YYYY-MM-DD HH:MM:SS',
                                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                label('Arrived :'),
                                const SizedBox(height: 8),
                                TextField(controller: _arrivedLocCtrl, decoration: decoration()),
                                const SizedBox(height: 12),
                                label('Arrived Time :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _arrivedTimeCtrl,
                                  readOnly: true,
                                  enableInteractiveSelection: false,
                                  onTap: () => _pickDateTime(_arrivedTimeCtrl),
                                  decoration: decoration().copyWith(
                                    hintText: 'YYYY-MM-DD HH:MM:SS',
                                    suffixIcon: const Icon(Icons.calendar_today, size: 18),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                label('Price :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _priceCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: decoration(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryBlue,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).maybePop();
                                  },
                                  child: const Text(
                                    'Back',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SizedBox(
                                height: 44,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: primaryBlue,
                                    side: const BorderSide(color: primaryBlue, width: 2),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                  ),
                                  onPressed: _submitting ? null : _submit,
                                  child: const Text(
                                    'Create Schedule',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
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
    );
  }
}
