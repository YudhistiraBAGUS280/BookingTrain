import 'package:flutter/material.dart';

import 'update_schedule_oprational_page.dart';
import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideViewSchedulePage extends StatefulWidget {
  const OprationalSideViewSchedulePage({super.key, required this.schedule});

  final Schedule schedule;

  @override
  State<OprationalSideViewSchedulePage> createState() => _OprationalSideViewSchedulePageState();
}

class _OprationalSideViewSchedulePageState extends State<OprationalSideViewSchedulePage> {
  late Schedule _schedule;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _schedule = widget.schedule;
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    String two(int n) => n.toString().padLeft(2, '0');

    String formatTime(DateTime dt) => '${two(dt.hour)}:${two(dt.minute)}';

    final trainName = _schedule.trainDetails?.name.isNotEmpty == true
        ? _schedule.trainDetails!.name
        : 'Kereta';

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
                          'View Schedule',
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
                                TextField(
                                  controller: TextEditingController(text: trainName),
                                  decoration: decoration(),
                                  readOnly: true,
                                ),
                                const SizedBox(height: 12),
                                label('Departured :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: TextEditingController(
                                    text: _schedule.departuredLocation,
                                  ),
                                  decoration: decoration(),
                                  readOnly: true,
                                ),
                                const SizedBox(height: 12),
                                label('Departured time :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: TextEditingController(
                                    text: formatTime(_schedule.departuredTime),
                                  ),
                                  decoration: decoration(),
                                  readOnly: true,
                                ),
                                const SizedBox(height: 12),
                                label('Arrived :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: TextEditingController(
                                    text: _schedule.arrivedLocation,
                                  ),
                                  decoration: decoration(),
                                  readOnly: true,
                                ),
                                const SizedBox(height: 12),
                                label('Arrived Time :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: TextEditingController(
                                    text: formatTime(_schedule.arrivedTime),
                                  ),
                                  decoration: decoration(),
                                  readOnly: true,
                                ),
                                const SizedBox(height: 12),
                                label('Price :'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: TextEditingController(
                                    text: _schedule.price.toString(),
                                  ),
                                  decoration: decoration(),
                                  readOnly: true,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryBlue,
                              side: const BorderSide(color: primaryBlue, width: 2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context)
                                  .push<int>(
                                MaterialPageRoute<int>(
                                  builder: (_) => OprationalSideUpdateSchedulePage(schedule: _schedule),
                                ),
                              )
                                  .then((newPrice) {
                                if (!mounted || newPrice == null) {
                                  return;
                                }
                                setState(() {
                                  _schedule = Schedule(
                                    id: _schedule.id,
                                    departuredLocation: _schedule.departuredLocation,
                                    departuredTime: _schedule.departuredTime,
                                    arrivedLocation: _schedule.arrivedLocation,
                                    arrivedTime: _schedule.arrivedTime,
                                    trainId: _schedule.trainId,
                                    price: newPrice,
                                    trainDetails: _schedule.trainDetails,
                                  );
                                });
                              });
                            },
                            child: const Text(
                              'Update',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE24545),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _deleting
                                ? null
                                : () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text('Hapus Schedule?'),
                                          content: const Text('Data schedule akan dihapus permanen.'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(context).pop(false),
                                              child: const Text('Batal'),
                                            ),
                                            TextButton(
                                              onPressed: () => Navigator.of(context).pop(true),
                                              child: const Text('Hapus'),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (confirm != true) {
                                      return;
                                    }

                                    setState(() {
                                      _deleting = true;
                                    });

                                    try {
                                      await scheduleApi.deleteSchedule(id: _schedule.id);
                                      if (!mounted) {
                                        return;
                                      }
                                      await showSuccessPopup(
                                        context,
                                        message: 'Schedule berhasil dihapus',
                                      );
                                      Navigator.of(context).maybePop();
                                    } catch (err) {
                                      if (!mounted) {
                                        return;
                                      }
                                      final message = err is ApiException
                                          ? err.message
                                          : 'Gagal menghapus schedule. Silakan coba lagi.';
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
                                        _deleting = false;
                                      });
                                    }
                                  },
                            child: const Text(
                              'Delete',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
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
