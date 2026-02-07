import 'package:flutter/material.dart';

import 'package:book_tickets/api/api.dart';
import 'create_wagons_oprational_page.dart';
import 'update_wagon_oprational_page.dart';
import 'view_seats_oprational_page.dart';
import '../success_popup.dart';

class OprationalSideViewWagonsPage extends StatefulWidget {
  const OprationalSideViewWagonsPage({super.key, required this.train});

  final Train train;

  @override
  State<OprationalSideViewWagonsPage> createState() => _OprationalSideViewWagonsPageState();
}

class _OprationalSideViewWagonsPageState extends State<OprationalSideViewWagonsPage> {
  bool _loading = true;
  bool _mutating = false;
  Train? _train;

  @override
  void initState() {
    super.initState();
    _train = widget.train;
    _load();
  }

  @override
  void dispose() {
    super.dispose();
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
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal mengambil data wagon. Silakan coba lagi.';
      await showFailedPopup(
        context,
        message: message,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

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

  Future<bool> _confirmDeleteWagon() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Wagon?'),
          content: const Text('Wagon akan dihapus permanen.'),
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

    return ok == true;
  }

  Future<void> _deleteWagon(Wagon wagon) async {
    if (_mutating) {
      return;
    }

    final ok = await _confirmDeleteWagon();
    if (!ok) {
      return;
    }

    setState(() {
      _mutating = true;
    });

    try {
      await trainApi.deleteWagon(id: wagon.id);
      if (!mounted) {
        return;
      }
      await _load();
      if (!mounted) {
        return;
      }
      await showSuccessPopup(
        context,
        message: 'Wagon berhasil dihapus',
      );
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal menghapus wagon. Silakan coba lagi.';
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
        _mutating = false;
      });
    }
  }

  Future<void> _createWagon() async {
    final train = _train ?? widget.train;
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => OprationalSideCreateWagonsPage(train: train),
      ),
    );

    if (!mounted) {
      return;
    }

    if (created == true) {
      await _load();
      if (!mounted) {
        return;
      }
      await showSuccessPopup(
        context,
        message: 'Wagon berhasil dibuat',
      );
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

    final train = _train ?? widget.train;
    final wagons = train.wagons;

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
                        if (_loading)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 12),
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        const Text(
                          'View Wagons',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Expanded(
                          child: wagons.isEmpty
                              ? const SizedBox.shrink()
                              : ListView.builder(
                                  itemCount: wagons.length,
                                  itemBuilder: (context, index) {
                                    final wagon = wagons[index];

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          label('Name'),
                                          const SizedBox(height: 8),
                                          TextFormField(
                                            key: ValueKey<String>(
                                              'wagon-${wagon.id}-${wagon.name}-${wagon.seatCount}',
                                            ),
                                            readOnly: true,
                                            enableInteractiveSelection: false,
                                            decoration: decoration(),
                                            initialValue: wagon.name,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 18,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            height: 36,
                                            child: OutlinedButton(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: primaryBlue,
                                                side: const BorderSide(color: primaryBlue, width: 2),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(18),
                                                ),
                                              ),
                                              onPressed: _mutating
                                                  ? null
                                                  : () async {
                                                      final updated = await Navigator.of(context).push<bool>(
                                                        MaterialPageRoute<bool>(
                                                          builder: (_) => OprationalSideUpdateWagonPage(wagon: wagon),
                                                        ),
                                                      );

                                                      if (!mounted) {
                                                        return;
                                                      }

                                                      if (updated == true) {
                                                        await _load();
                                                      }
                                                    },
                                              child: const Text(
                                                'Update',
                                                style: TextStyle(fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            height: 36,
                                            child: OutlinedButton(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: primaryBlue,
                                                side: const BorderSide(color: primaryBlue, width: 2),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(18),
                                                ),
                                              ),
                                              onPressed: _mutating
                                                  ? null
                                                  : () {
                                                      Navigator.of(context)
                                                          .push(
                                                        MaterialPageRoute<void>(
                                                          builder: (_) => OprationalSideViewSeatsPage(wagon: wagon),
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
                                                'Create Seat',
                                                style: TextStyle(fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          SizedBox(
                                            height: 36,
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(0xFFE24545),
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(18),
                                                ),
                                                elevation: 0,
                                              ),
                                              onPressed: _mutating ? null : () => _deleteWagon(wagon),
                                              child: const Text(
                                                'Delete',
                                                style: TextStyle(fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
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
                            onPressed: _mutating ? null : _createWagon,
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
