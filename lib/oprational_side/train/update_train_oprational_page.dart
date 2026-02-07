import 'package:flutter/material.dart';

import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideUpdateTrainPage extends StatefulWidget {
  const OprationalSideUpdateTrainPage({super.key, required this.train});

  final Train train;

  @override
  State<OprationalSideUpdateTrainPage> createState() => _OprationalSideUpdateTrainPageState();
}

class _OprationalSideUpdateTrainPageState extends State<OprationalSideUpdateTrainPage> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  String? _selectedType;
  bool _submitting = false;

  static const List<String> _typeOptions = <String>[
    'eksekutif',
    'bisnis',
    'ekonomi',
  ];

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.train.name;
    _descCtrl.text = widget.train.descriptions;
    final initialType = widget.train.type.trim().toLowerCase();
    _selectedType = _typeOptions.contains(initialType) ? initialType : null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }

    final type = _selectedType;
    final name = _nameCtrl.text.trim();
    final descriptions = _descCtrl.text.trim();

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
      await trainApi.updateTrain(
        id: widget.train.id,
        name: name,
        descriptions: descriptions,
        type: type,
      );

      if (!mounted) {
        return;
      }

      await showSuccessPopup(
        context,
        message: 'Train berhasil diupdate',
      );
      Navigator.of(context).maybePop(true);
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal update train. Silakan coba lagi.';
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
            SizedBox(
              height: 140,
              width: double.infinity,
              child: Image.asset(
                'assets/images/train_header.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(
                      Icons.person,
                      size: 90,
                      color: Colors.white,
                    ),
                  );
                },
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
                          'Update Train',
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
                                  value: _selectedType,
                                  items: _typeOptions
                                      .map(
                                        (t) => DropdownMenuItem(value: t, child: Text(t)),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedType = value;
                                    });
                                  },
                                ),
                                const SizedBox(height: 12),
                                label('Name'),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _nameCtrl,
                                  decoration: decoration(),
                                ),
                                const SizedBox(height: 12),
                                label('Descriptions:'),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 80,
                                  child: TextField(
                                    controller: _descCtrl,
                                    maxLines: null,
                                    expands: true,
                                    decoration: decoration(),
                                  ),
                                ),
                                const SizedBox(height: 22),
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
                              'Update Train',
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
