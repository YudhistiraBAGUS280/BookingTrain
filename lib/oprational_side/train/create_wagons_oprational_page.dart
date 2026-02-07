import 'package:flutter/material.dart';

import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideCreateWagonsPage extends StatefulWidget {
  const OprationalSideCreateWagonsPage({super.key, required this.train});

  final Train train;

  @override
  State<OprationalSideCreateWagonsPage> createState() => _OprationalSideCreateWagonsPageState();
}

class _OprationalSideCreateWagonsPageState extends State<OprationalSideCreateWagonsPage> {
  final List<TextEditingController> _nameCtrls = <TextEditingController>[];
  final List<TextEditingController> _seatCountCtrls = <TextEditingController>[];

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _addWagon();
    _addWagon();
  }

  @override
  void dispose() {
    for (final c in _nameCtrls) {
      c.dispose();
    }
    for (final c in _seatCountCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _addWagon() {
    _nameCtrls.add(TextEditingController());
    _seatCountCtrls.add(TextEditingController());
  }

  void _removeWagon(int index) {
    if (_nameCtrls.length <= 1) {
      return;
    }

    _nameCtrls[index].dispose();
    _seatCountCtrls[index].dispose();
    _nameCtrls.removeAt(index);
    _seatCountCtrls.removeAt(index);
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }

    final wagons = <Map<String, Object?>>[];

    for (var i = 0; i < _nameCtrls.length; i++) {
      final name = _nameCtrls[i].text.trim();
      final seatCountText = _seatCountCtrls[i].text.trim();

      if (name.isEmpty && seatCountText.isEmpty) {
        continue;
      }

      if (name.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Wagon ${i + 1}: name tidak boleh kosong.')),
        );
        return;
      }

      final seatCount = int.tryParse(seatCountText);
      if (seatCount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Wagon ${i + 1}: Count seats harus angka.')),
        );
        return;
      }
      if (seatCount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Wagon ${i + 1}: Count seats harus lebih dari 0.')),
        );
        return;
      }

      wagons.add(<String, Object?>{
        'name': name,
        'seat_count': seatCount,
      });
    }

    if (wagons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal isi 1 wagon (name).')),
      );
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      await trainApi.createWagons(
        trainId: widget.train.id,
        wagons: wagons,
      );

      if (!mounted) {
        return;
      }

      await showSuccessPopup(
        context,
        message: 'Wagon berhasil dibuat',
      );
      Navigator.of(context).pop(true);
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal membuat wagon. Silakan coba lagi.';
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
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      );
    }

    Widget rowHeader({
      required int index,
      required VoidCallback onAdd,
      required VoidCallback onRemove,
    }) {
      return Row(
        children: [
          label('name'),
          const Spacer(),
          InkWell(
            onTap: _nameCtrls.length <= 1 ? null : onRemove,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1.5),
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.center,
              child: const Text(
                '−',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(width: 12),
          InkWell(
            onTap: onAdd,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 1.5),
                borderRadius: BorderRadius.circular(4),
              ),
              alignment: Alignment.center,
              child: const Text(
                '+',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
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
                          'Create Wagons',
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
                              children: List.generate(_nameCtrls.length, (index) {
                                return Padding(
                                  padding: EdgeInsets.only(bottom: index == _nameCtrls.length - 1 ? 0 : 18),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      rowHeader(
                                        index: index,
                                        onAdd: () {
                                          setState(_addWagon);
                                        },
                                        onRemove: () {
                                          setState(() {
                                            _removeWagon(index);
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 10),
                                      TextField(
                                        controller: _nameCtrls[index],
                                        decoration: decoration(),
                                      ),
                                      const SizedBox(height: 14),
                                      label('Count seats'),
                                      const SizedBox(height: 8),
                                      TextField(
                                        controller: _seatCountCtrls[index],
                                        keyboardType: TextInputType.number,
                                        decoration: decoration(),
                                      ),
                                    ],
                                  ),
                                );
                              }),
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
                              'Create Wagon',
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
                              backgroundColor: bgBlue,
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
