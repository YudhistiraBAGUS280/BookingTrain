import 'package:flutter/material.dart';
import 'package:book_tickets/api/api.dart';

class OprationalSideSelectSchedulePage extends StatefulWidget {
  const OprationalSideSelectSchedulePage({super.key});

  @override
  State<OprationalSideSelectSchedulePage> createState() => _OprationalSideSelectSchedulePageState();
}

class _OprationalSideSelectSchedulePageState extends State<OprationalSideSelectSchedulePage> {
  bool _loading = true;
  List<Schedule> _schedules = <Schedule>[];

  String _two(int n) => n.toString().padLeft(2, '0');

  String _formatTime(DateTime dt) => '${_two(dt.hour)}:${_two(dt.minute)}';

  String _formatDate(DateTime dt) => '${_two(dt.day)}/${_two(dt.month)}/${dt.year}';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });

    try {
      final schedules = await scheduleApi.getSchedules();
      if (!mounted) {
        return;
      }
      setState(() {
        _schedules = schedules;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }
      final message = err is ApiException
          ? err.message
          : 'Gagal mengambil data jadwal. Silakan coba lagi.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      setState(() {
        _schedules = <Schedule>[];
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    Widget scheduleCard(Schedule schedule) {
      final trainName = schedule.trainDetails?.name.isNotEmpty == true
          ? schedule.trainDetails!.name
          : 'Kereta';
      final trainType = schedule.trainDetails?.type.isNotEmpty == true
          ? schedule.trainDetails!.type
          : '';
      final name = trainType.isEmpty ? trainName : '$trainName ($trainType)';

      final item = <String, String>{
        'schedule_id': schedule.id.toString(),
        'name': name,
        'time': _formatTime(schedule.departuredTime),
        'origin': schedule.departuredLocation,
        'destination': schedule.arrivedLocation,
        'price': 'Rp ${schedule.price}',
      };

      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).pop(item);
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
                    _formatDate(schedule.departuredTime),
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
                        _formatTime(schedule.departuredTime),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        schedule.departuredLocation,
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
                        _formatTime(schedule.arrivedTime),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        schedule.arrivedLocation,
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
                      item['price'] ?? '-',
                      style: const TextStyle(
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
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: Column(
          children: [
            // Header with avatar and back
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Select Schedule', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                        const SizedBox(height: 16),
                        if (_loading)
                          const Expanded(
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (_schedules.isEmpty)
                          const Expanded(
                            child: Center(child: Text('Data jadwal kosong')),
                          )
                        else
                          Expanded(
                            child: ListView.builder(
                              itemCount: _schedules.length,
                              itemBuilder: (context, index) => scheduleCard(_schedules[index]),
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
    );
  }
}
