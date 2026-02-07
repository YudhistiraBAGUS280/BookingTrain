import 'package:flutter/material.dart';

import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';
import '../../shared/seat_options.dart';

class OprationalSideViewSeatsPage extends StatefulWidget {
  const OprationalSideViewSeatsPage({super.key, required this.wagon});

  final Wagon wagon;

  @override
  State<OprationalSideViewSeatsPage> createState() => _OprationalSideViewSeatsPageState();
}

class _OprationalSideViewSeatsPageState extends State<OprationalSideViewSeatsPage> {
  bool _loading = true;
  bool _mutating = false;
  Train? _train;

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
      final fresh = await trainApi.getTrainById(id: widget.wagon.trainId);
      if (!mounted) {
        return;
      }
      setState(() {
        _train = fresh;
      });
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal mengambil data seat. Silakan coba lagi.';
      await showFailedPopup(
        context,
        message: message,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

      setState(() {
        _train = null;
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

  Wagon? get _wagon {
    final train = _train;
    if (train == null) {
      return widget.wagon;
    }

    for (final w in train.wagons) {
      if (w.id == widget.wagon.id) {
        return w;
      }
    }

    return widget.wagon;
  }


  Future<void> _createSeat() async {
    if (_mutating) {
      return;
    }

    final existing = (_wagon?.seats ?? <Seat>[])
        .map((s) => s.seatNumber.trim().toUpperCase())
        .where((s) => s.isNotEmpty)
        .toSet();

    final available = seatOptions.where((s) => !existing.contains(s)).toList();

    final seatNumbers = await showDialog<List<String>?>
    (
      context: context,
      builder: (context) {
        String? selected;
        final chosen = <String>[];

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create Seat'),
              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.6,
                  maxWidth: double.maxFinite,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (available.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text('Seat sudah penuh'),
                        )
                      else
                        DropdownButtonFormField<String>(
                          value: selected,
                          items: available
                              .map(
                                (s) => DropdownMenuItem<String>(
                                  value: s,
                                  child: Text(s),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              selected = value;
                            });
                          },
                          decoration: const InputDecoration(
                            labelText: 'Seat Number',
                          ),
                        ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: (available.isEmpty || selected == null)
                              ? null
                              : () {
                                  final v = selected;
                                  if (v == null) {
                                    return;
                                  }
                                  if (!chosen.contains(v)) {
                                    setDialogState(() {
                                      chosen.add(v);
                                      selected = null;
                                    });
                                  }
                                },
                          child: const Text('Tambah'),
                        ),
                      ),
                      if (chosen.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: chosen
                                .map(
                                  (s) => Chip(
                                    label: Text(s),
                                    onDeleted: () {
                                      setDialogState(() {
                                        chosen.remove(s);
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(chosen);
                  },
                  child: const Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );

    final values = seatNumbers ?? <String>[];
    if (values.isEmpty) {
      return;
    }

    setState(() {
      _mutating = true;
    });

    try {
      await trainApi.createWagonSeats(
        wagonId: widget.wagon.id,
        seatNumbers: values,
      );

      if (!mounted) {
        return;
      }

      await _load();
      if (!mounted) {
        return;
      }
      await showSuccessPopup(
        context,
        message: 'Seat berhasil dibuat',
      );
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal membuat seat. Silakan coba lagi.';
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

  Future<void> _updateSeat(Seat seat) async {
    if (_mutating) {
      return;
    }

    final initial = seat.seatNumber.trim().toUpperCase();
    final value = await showDialog<String?>
    (
      context: context,
      builder: (context) {
        String? selected = seatOptions.contains(initial) ? initial : null;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Update Seat'),
              content: DropdownButtonFormField<String>(
                value: selected,
                items: seatOptions
                    .map(
                      (s) => DropdownMenuItem<String>(
                        value: s,
                        child: Text(s),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setDialogState(() {
                    selected = value;
                  });
                },
                decoration: const InputDecoration(labelText: 'Seat Number'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(selected),
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );

    final next = value?.trim().toUpperCase() ?? '';
    if (next.isEmpty || next == seat.seatNumber) {
      return;
    }

    setState(() {
      _mutating = true;
    });

    try {
      await trainApi.updateSeat(id: seat.id, seatNumber: next);
      if (!mounted) {
        return;
      }
      await _load();
      if (!mounted) {
        return;
      }
      await showSuccessPopup(
        context,
        message: 'Seat berhasil diupdate',
      );
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal update seat. Silakan coba lagi.';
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

  Future<void> _deleteSeat(Seat seat) async {
    if (_mutating) {
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Seat?'),
          content: const Text('Seat akan dihapus permanen.'),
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

    if (ok != true) {
      return;
    }

    setState(() {
      _mutating = true;
    });

    try {
      await trainApi.deleteSeat(id: seat.id);
      if (!mounted) {
        return;
      }
      await _load();
      if (!mounted) {
        return;
      }
      await showSuccessPopup(
        context,
        message: 'Seat berhasil dihapus',
      );
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal menghapus seat. Silakan coba lagi.';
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

    final seats = _wagon?.seats ?? <Seat>[];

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
                          'View seat',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Expanded(
                          child: seats.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Seat masih kosong',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: seats.length,
                                  itemBuilder: (context, index) {
                                    final seat = seats[index];

                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          label(index == 0 ? 'name' : 'Name'),
                                          const SizedBox(height: 8),
                                          TextFormField(
                                            key: ValueKey<String>('seat-${seat.id}-${seat.seatNumber}'),
                                            readOnly: true,
                                            enableInteractiveSelection: false,
                                            decoration: decoration(),
                                            initialValue: seat.seatNumber,
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 18,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: SizedBox(
                                                  height: 36,
                                                  child: OutlinedButton(
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor: primaryBlue,
                                                      side: const BorderSide(color: primaryBlue, width: 2),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(18),
                                                      ),
                                                    ),
                                                    onPressed: _mutating ? null : () => _updateSeat(seat),
                                                    child: const Text(
                                                      'Update',
                                                      style: TextStyle(fontWeight: FontWeight.w700),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: SizedBox(
                                                  height: 36,
                                                  child: OutlinedButton(
                                                    style: OutlinedButton.styleFrom(
                                                      foregroundColor: primaryBlue,
                                                      side: const BorderSide(color: primaryBlue, width: 2),
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(18),
                                                      ),
                                                    ),
                                                    onPressed: _mutating ? null : () => _deleteSeat(seat),
                                                    child: const Text(
                                                      'Delete',
                                                      style: TextStyle(fontWeight: FontWeight.w700),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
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
                            onPressed: _mutating ? null : _createSeat,
                            child: const Text(
                              'Create Seat',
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
