import 'package:flutter/material.dart';
import 'update_revenue_oprational_page.dart';
import 'package:book_tickets/api/api.dart';

class OprationalSideViewRevenuePage extends StatelessWidget {
  const OprationalSideViewRevenuePage({super.key, required this.purchase});

  final Purchase purchase;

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

    String formatDateOnly(String iso) {
      if (iso.isEmpty) {
        return '';
      }
      final idx = iso.indexOf('T');
      if (idx > 0) {
        return iso.substring(0, idx);
      }
      return iso;
    }

    Future<void> showPopup(String title, String message) async {
      await showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    }

    Future<void> confirmDelete() async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Delete?'),
            content: const Text('Yakin ingin menghapus pembelian ini?'),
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

      try {
        await purchaseApi.deletePurchase(purchase.id);
        await showPopup('Berhasil', 'Pembelian berhasil dihapus.');
        Navigator.of(context).maybePop(true);
      } catch (err) {
        String message;
        if (err is ApiException) {
          final code = err.statusCode == null ? '' : ' (HTTP ${err.statusCode})';
          message = '${err.message}$code';
        } else {
          message = 'Gagal menghapus pembelian. Silakan coba lagi.';
        }
        await showPopup('Gagal', message);
      }
    }

    Widget label(String text) {
      return Text(
        '$text :',
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      );
    }

    Widget dashedLine() {
      return LayoutBuilder(
        builder: (context, constraints) {
          final dashWidth = 6.0;
          final dashSpace = 4.0;
          final dashCount = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(dashCount, (_) {
              return Container(
                width: dashWidth,
                height: 2,
                color: primaryBlue.withOpacity(0.4),
              );
            }),
          );
        },
      );
    }

    Widget summaryCard() {
      final schedule = purchase.scheduleDetails;
      final trainName = schedule?.trainDetails?.name ?? '-';
      final trainType = schedule?.trainDetails?.type ?? '';
      final name = trainType.isEmpty ? trainName : '$trainName ($trainType)';
      final origin = schedule?.departuredLocation ?? '-';
      final destination = schedule?.arrivedLocation ?? '-';
      final date = formatDateOnly(purchase.purchaseDate);

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: primaryBlue, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Text('Nama kereta', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                Spacer(),
                Text('Tanggal', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  date,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(origin, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                Text(destination, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
          ],
        ),
      );
    }

    Widget paxForm(PurchaseDetail detail) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label('NIK'),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: detail.passangerId),
            readOnly: true,
            enableInteractiveSelection: false,
            decoration: decoration(),
          ),
          const SizedBox(height: 12),
          label('Name'),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: detail.passangerName),
            readOnly: true,
            enableInteractiveSelection: false,
            decoration: decoration(),
          ),
          const SizedBox(height: 12),
          label('Seat'),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: detail.seatNumber),
            readOnly: true,
            enableInteractiveSelection: false,
            decoration: decoration(),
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
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Order details',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 16),
                          summaryCard(),
                          const SizedBox(height: 16),
                          for (var i = 0; i < purchase.purchasesDetails.length; i++) ...[
                            dashedLine(),
                            const SizedBox(height: 12),
                            paxForm(purchase.purchasesDetails[i]),
                            const SizedBox(height: 12),
                          ],
                          if (purchase.purchasesDetails.isNotEmpty) dashedLine(),
                          const SizedBox(height: 18),
                          SizedBox(
                            height: 40,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryBlue,
                                side: const BorderSide(color: primaryBlue, width: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => OprationalSideUpdateRevenuePage(purchase: purchase),
                                  ),
                                );
                              },
                              child: const Text(
                                'Update',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 40,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFE24545),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 0,
                              ),
                              onPressed: confirmDelete,
                              child: const Text(
                                'Delete',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 40,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () {
                                Navigator.of(context).maybePop();
                              },
                              child: const Text(
                                'Back',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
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
