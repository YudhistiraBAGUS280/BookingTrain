import 'package:flutter/material.dart';

import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideUpdateWagonPage extends StatefulWidget {
  const OprationalSideUpdateWagonPage({super.key, required this.wagon});

  final Wagon wagon;

  @override
  State<OprationalSideUpdateWagonPage> createState() => _OprationalSideUpdateWagonPageState();
}

class _OprationalSideUpdateWagonPageState extends State<OprationalSideUpdateWagonPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _seatCountCtrl;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.wagon.name);
    _seatCountCtrl = TextEditingController(text: widget.wagon.seatCount.toString());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _seatCountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }

    final name = _nameCtrl.text.trim();
    final seatCountText = _seatCountCtrl.text.trim();

    if (name.isEmpty && seatCountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi minimal 1 field untuk update.')),
      );
      return;
    }

    int? seatCount;
    if (seatCountText.isNotEmpty) {
      seatCount = int.tryParse(seatCountText);
      if (seatCount == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Count seats harus angka.')),
        );
        return;
      }
      if (seatCount <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Count seats harus lebih dari 0.')),
        );
        return;
      }
    }

    setState(() {
      _submitting = true;
    });

    try {
      final updated = await trainApi.updateWagon(
        id: widget.wagon.id,
        name: name.isEmpty ? null : name,
        seatCount: seatCount,
      );

      if (!mounted) {
        return;
      }

      if (updated == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal update wagon.')),
        );
        return;
      }

      await showSuccessPopup(
        context,
        message: 'Wagon berhasil diupdate',
      );
      Navigator.of(context).pop(true);
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal update wagon. Silakan coba lagi.';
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
                          'Update Wagon',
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
                                label('name'),
                                const SizedBox(height: 10),
                                TextField(
                                  controller: _nameCtrl,
                                  decoration: decoration(),
                                ),
                                const SizedBox(height: 14),
                                label('Count seats'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _seatCountCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: decoration(),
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
                            onPressed: _submitting ? null : _submit,
                            child: const Text(
                              'Update Wagon',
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
