import 'package:flutter/material.dart';

import 'update_train_oprational_page.dart';
import 'view_wagons_oprational_page.dart';
import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideViewTrainPage extends StatefulWidget {
  const OprationalSideViewTrainPage({super.key, required this.train});

  final Train train;

  @override
  State<OprationalSideViewTrainPage> createState() => _OprationalSideViewTrainPageState();
}

class _OprationalSideViewTrainPageState extends State<OprationalSideViewTrainPage> {
  bool _deleting = false;
  bool _loading = true;
  Train? _train;

  @override
  void initState() {
    super.initState();
    _train = widget.train;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
    });

    try {
      final fresh = await trainApi.getTrainById(id: widget.train.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _train = fresh ?? widget.train;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _train = widget.train;
      });
    } finally {
      if (!mounted) {
        return;
      }
      setState(() {
        _loading = false;
      });
    }
  }

  Future<bool> _confirmDelete({
    required String title,
    required String content,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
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
    return result == true;
  }

  String _mapDeleteTrainError(Object err) {
    if (err is ApiException) {
      final msg = err.message.toLowerCase();
      final code = err.statusCode;
      final looksLikeConstraint = msg.contains('schedule') ||
          msg.contains('foreign') ||
          msg.contains('constraint') ||
          msg.contains('used') ||
          msg.contains('dipakai') ||
          msg.contains('terpakai');

      if (code == 409 || code == 400 || looksLikeConstraint) {
        return 'Kereta sudah digunakan di schedule, tidak bisa dihapus.';
      }
      return err.message;
    }
    return 'Gagal menghapus train. Silakan coba lagi.';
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

    final train = _train ?? widget.train;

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
                  const Spacer(),
                  const Icon(
                    Icons.menu,
                    color: Colors.white,
                    size: 28,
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
                    child: ListView(
                      children: [
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 16),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        const Text(
                          'View Train',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 24),
                        label('Type'),
                        const SizedBox(height: 8),
                        TextField(
                          decoration: decoration().copyWith(
                            suffixIcon: const Icon(Icons.keyboard_arrow_down),
                          ),
                          enabled: false,
                          controller: TextEditingController(text: train.type),
                        ),
                        const SizedBox(height: 12),
                        label('Name'),
                        const SizedBox(height: 8),
                        TextField(
                          decoration: decoration(),
                          enabled: false,
                          controller: TextEditingController(text: train.name),
                        ),
                        const SizedBox(height: 12),
                        label('Descriptions:'),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 90,
                          child: TextField(
                            maxLines: null,
                            expands: true,
                            decoration: decoration(),
                            enabled: false,
                            controller: TextEditingController(text: train.descriptions),
                          ),
                        ),
                        const SizedBox(height: 14),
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
                                  .push(
                                MaterialPageRoute<void>(
                                  builder: (_) => OprationalSideViewWagonsPage(train: train),
                                ),
                              )
                                  .then((_) {
                                if (!mounted) {
                                  return;
                                }
                                _load();
                              });
                            },
                            child: const Text(
                              'Wagons',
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
                                  .push(
                                MaterialPageRoute<bool>(
                                  builder: (_) => OprationalSideUpdateTrainPage(train: train),
                                ),
                              )
                                  .then((updated) {
                                if (!mounted) {
                                  return;
                                }
                                if (updated == true) {
                                  _load();
                                }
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
                                          title: const Text('Hapus Train?'),
                                          content: const Text('Data train akan dihapus permanen.'),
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
                                      await trainApi.deleteTrain(id: train.id);
                                      if (!mounted) {
                                        return;
                                      }
                                      await showSuccessPopup(
                                        context,
                                        message: 'Train berhasil dihapus',
                                      );
                                      Navigator.of(context).maybePop();
                                    } catch (err) {
                                      if (!mounted) {
                                        return;
                                      }
                                      final message = _mapDeleteTrainError(err);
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
