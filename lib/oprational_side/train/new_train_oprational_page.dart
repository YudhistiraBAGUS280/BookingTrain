import 'package:flutter/material.dart';
import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideNewTrainPage extends StatefulWidget {
  const OprationalSideNewTrainPage({super.key});

  @override
  State<OprationalSideNewTrainPage> createState() => _OprationalSideNewTrainPageState();
}

class _OprationalSideNewTrainPageState extends State<OprationalSideNewTrainPage> {
  List<Map<String, dynamic>> wagons = [];

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  String? _selectedType;
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final descriptions = _descCtrl.text.trim();
    final type = _selectedType;

    if (type == null || type.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih type terlebih dahulu')),
      );
      return;
    }
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name tidak boleh kosong')),
      );
      return;
    }
    if (descriptions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Descriptions tidak boleh kosong')),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final created = await trainApi.createTrain(
        name: name,
        descriptions: descriptions,
        type: type,
      );

      if (created == null) {
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuat train. Silakan coba lagi.')),
        );
        return;
      }

      final validWagonInputs = wagons
          .map((w) {
            final wagonName = (w['name'] as String?)?.trim() ?? '';
            final seatCount = (w['seatCount'] as int?) ?? 0;
            final seatNumbers = (w['seats'] as List<String>?)
                    ?.map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList() ??
                <String>[];
            return <String, Object?>{
              'name': wagonName,
              'seat_count': seatCount,
              '_seat_numbers': seatNumbers,
            };
          })
          .where((w) {
            final n = (w['name'] as String?) ?? '';
            final sc = (w['seat_count'] as int?) ?? 0;
            return n.isNotEmpty && sc > 0;
          })
          .toList();

      String? wagonSeatWarning;
      if (validWagonInputs.isNotEmpty) {
        final wagonPayload = validWagonInputs
            .map((w) => <String, Object?>{
                  'name': (w['name'] as String?) ?? '',
                  'seat_count': (w['seat_count'] as int?) ?? 0,
                })
            .toList();
        final createdWagons = await trainApi.createWagons(
          trainId: created.id,
          wagons: wagonPayload,
        );

        if (createdWagons.isEmpty) {
          wagonSeatWarning =
              'Train berhasil dibuat, tapi data wagon_id tidak diterima dari server (seat tidak bisa dibuat otomatis).';
        }

        for (var i = 0; i < createdWagons.length; i++) {
          final createdWagon = createdWagons[i];
          final inputWagon = i < validWagonInputs.length ? validWagonInputs[i] : null;
          if (inputWagon == null) {
            continue;
          }

          final seatNumbers = (inputWagon['_seat_numbers'] as List<String>?) ?? <String>[];

          if (seatNumbers.isEmpty) {
            continue;
          }

          if (seatNumbers.length != createdWagon.seatCount) {
            wagonSeatWarning =
                'Seat untuk ${createdWagon.name} belum lengkap. Isi ${createdWagon.seatCount} seat_number.';
            continue;
          }

          try {
            await trainApi.createWagonSeats(
              wagonId: createdWagon.id,
              seatNumbers: seatNumbers,
            );
          } catch (err) {
            if (err is ApiException) {
              wagonSeatWarning = err.message;
            } else {
              wagonSeatWarning = 'Train berhasil dibuat, tapi pembuatan seat gagal.';
            }
          }
        }
      }

      if (!mounted) {
        return;
      }

      if (wagonSeatWarning != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(wagonSeatWarning)),
        );
      }

      await showSuccessPopup(
        context,
        message: wagonSeatWarning == null
            ? 'Train berhasil dibuat'
            : 'Train berhasil dibuat (cek detail seat)',
      );
      Navigator.of(context).maybePop();
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal membuat train. Silakan coba lagi.';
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

  void addWagon() {
    setState(() {
      wagons.add({
        'name': '',
        'seatCount': 0,
        'seats': <String>[],
      });
    });
  }

  void removeWagon() {
    setState(() {
      if (wagons.isNotEmpty) {
        wagons.removeLast();
      }
    });
  }

  void incrementSeatCount(int index) {
    setState(() {
      wagons[index]['seatCount']++;
      final seats = wagons[index]['seats'] as List<String>;
      seats.add('');
    });
  }

  void decrementSeatCount(int index) {
    setState(() {
      if (wagons[index]['seatCount'] > 0) {
        wagons[index]['seatCount']--;
        final seats = wagons[index]['seats'] as List<String>;
        if (seats.isNotEmpty) {
          seats.removeLast();
        }
      }
    });
  }

  void updateSeatLabel(int wagonIndex, int seatIndex, String value) {
    setState(() {
      final seats = wagons[wagonIndex]['seats'] as List<String>;
      seats[seatIndex] = value;
    });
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
          fontWeight: FontWeight.w800,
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
                          'New Train',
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
                                label('Type'),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  decoration: decoration(),
                                  icon: const Icon(Icons.keyboard_arrow_down),
                                  initialValue: null,
                                  items: const [
                                    DropdownMenuItem(value: 'eksekutif', child: Text('eksekutif')),
                                    DropdownMenuItem(value: 'bisnis', child: Text('bisnis')),
                                    DropdownMenuItem(value: 'ekonomi', child: Text('ekonomi')),
                                  ],
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedType = value;
                                    });
                                  },
                                ),
                                const SizedBox(height: 12),
                                label('Name'),
                                const SizedBox(height: 8),
                                TextField(controller: _nameCtrl, decoration: decoration()),
                                const SizedBox(height: 12),
                                label('Descriptions:'),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 80,
                                  child: TextField(
                                    maxLines: null,
                                    expands: true,
                                    controller: _descCtrl,
                                    decoration: decoration(),
                                  ),
                                ),
                                const SizedBox(height: 12),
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
                            onPressed: _submitting ? null : _submit,
                            child: const Text(
                              'Create Train',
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
