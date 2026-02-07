import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'main_user_home.dart';
import 'account_user_page.dart';

class UserSideTicketPage extends StatelessWidget {
  const UserSideTicketPage({super.key, required this.ticket});

  final Map<String, dynamic> ticket; // expects: name,time,origin,destination,price, passengers: List<{nik,name,seat}>

  String _two(int n) => n.toString().padLeft(2, '0');

  String _fmtTime(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${_two(dt.hour)}:${_two(dt.minute)}';
    } catch (_) {
      final parts = raw.split(':');
      if (parts.length >= 2) {
        return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
      }
      return raw;
    }
  }

  String _fmtDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return '${_two(dt.day)}/${_two(dt.month)}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  Future<void> _printPdf(BuildContext context) async {
    final name = (ticket['name'] as String?) ?? '-';
    final rawDepTime = (ticket['departed_time'] ?? ticket['time'] ?? '') as String;
    final rawArrTime = (ticket['arrived_time'] ?? '') as String;
    final origin = (ticket['origin'] as String?) ?? '-';
    final destination = (ticket['destination'] as String?) ?? '-';
    final price = (ticket['price'] as String?) ?? '-';
    final passengers = (ticket['passengers'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

    final depTime = _fmtTime(rawDepTime);
    final arrTime = rawArrTime.isNotEmpty ? _fmtTime(rawArrTime) : '-';
    final date = _fmtDate(rawDepTime);

    final pdf = pw.Document();
    final blue = PdfColor.fromInt(0xFF2B7DBF);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  'Train Ticket',
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: blue),
                ),
              ),
              pw.SizedBox(height: 20),
              // Ticket card
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: blue, width: 2),
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Row 1: Name + Date
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(name, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                        pw.Text(date, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                      ],
                    ),
                    pw.SizedBox(height: 12),
                    // Row 2: Dep time + origin → Arr time + destination + price
                    pw.Row(
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(depTime, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                            pw.SizedBox(height: 2),
                            pw.Text(origin, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                          ],
                        ),
                        pw.SizedBox(width: 12),
                        pw.Expanded(
                          child: pw.Container(
                            height: 2,
                            color: PdfColors.grey400,
                            margin: const pw.EdgeInsets.only(top: 8),
                          ),
                        ),
                        pw.SizedBox(width: 12),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(arrTime, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                            pw.SizedBox(height: 2),
                            pw.Text(destination, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
                          ],
                        ),
                        pw.SizedBox(width: 16),
                        pw.Text(price, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: blue)),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
              // Passengers
              for (var i = 0; i < passengers.length; i++) ...[
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Passenger ${i + 1}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: blue)),
                      pw.SizedBox(height: 6),
                      pw.Row(children: [
                        pw.Text('NIK: ', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                        pw.Text((passengers[i]['nik'] as String?) ?? '-', style: const pw.TextStyle(fontSize: 11)),
                      ]),
                      pw.SizedBox(height: 4),
                      pw.Row(children: [
                        pw.Text('Name: ', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                        pw.Text((passengers[i]['name'] as String?) ?? '-', style: const pw.TextStyle(fontSize: 11)),
                      ]),
                      pw.SizedBox(height: 4),
                      pw.Row(children: [
                        pw.Text('Seat: ', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                        pw.Text((passengers[i]['seat'] as String?) ?? '-', style: const pw.TextStyle(fontSize: 11)),
                      ]),
                    ],
                  ),
                ),
                pw.SizedBox(height: 8),
              ],
              pw.SizedBox(height: 8),
              // Payment
              pw.Divider(color: PdfColors.grey400),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Payment Total', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text(price, style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: blue)),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Payment Method', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                  pw.Text('Transfer', style: const pw.TextStyle(fontSize: 12)),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Ticket_$name',
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);


    Widget dashedLine() {
      return LayoutBuilder(
        builder: (context, constraints) {
          const dashWidth = 6.0;
          const dashSpace = 4.0;
          final dashCount = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(dashCount, (_) {
              return Container(width: dashWidth, height: 2, color: primaryBlue.withOpacity(0.4));
            }),
          );
        },
      );
    }

    Widget readBox(String label, String value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: primaryBlue, width: 1.5),
            ),
            child: Text(value.isEmpty ? '-' : value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ),
        ],
      );
    }

    Widget ticketCard() {
      final name = (ticket['name'] as String?) ?? 'Eksekutif';
      final rawDepTime = (ticket['departed_time'] ?? ticket['time'] ?? '') as String;
      final rawArrTime = (ticket['arrived_time'] ?? '') as String;
      final origin = (ticket['origin'] as String?) ?? 'Medan';
      final destination = (ticket['destination'] as String?) ?? 'Surabaya';
      final price = (ticket['price'] as String?) ?? 'Rp 300.000';
      final passengers = (ticket['passengers'] as List?)?.cast<Map<String, dynamic>>() ?? const [];

      final depTime = _fmtTime(rawDepTime);
      final arrTime = rawArrTime.isNotEmpty ? _fmtTime(rawArrTime) : '-';
      final date = _fmtDate(rawDepTime);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Summary Card (outlined)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: primaryBlue, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      date,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Row 2: Jam + Kota berangkat — garis panah — Jam + Kota tiba — Harga
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          depTime,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          origin,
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
                          arrTime,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          destination,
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
                        price,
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
          const SizedBox(height: 12),
          // Passenger sections with dashed separators
          for (var i = 0; i < passengers.length; i++) ...[
            readBox('NIK', (passengers[i]['nik'] as String?) ?? ''),
            const SizedBox(height: 10),
            readBox('Name', (passengers[i]['name'] as String?) ?? ''),
            const SizedBox(height: 10),
            readBox('seat', (passengers[i]['seat'] as String?) ?? ''),
            const SizedBox(height: 12),
            if (i != passengers.length - 1) ...[
              dashedLine(),
              const SizedBox(height: 12),
            ],
          ],
          // last dashed line
          dashedLine(),
          const SizedBox(height: 12),
          // Payment Details
          const Text('Payment Details', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(child: Text('Payment Total', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
              Text(price, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: const [
              Expanded(child: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
              Text('Transfer', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          // Important info box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFEE5A6)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.info_outline, size: 18, color: Color(0xFF8A6D3B)),
                    SizedBox(width: 8),
                    Text('Important information', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('• Please carry a valid ID proof while traveling', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
                const SizedBox(height: 4),
                const Text('• Be at the station at least 30 minutes before departure', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 11)),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    onPressed: () {},
                    child: const Text('Receipt', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, decoration: TextDecoration.underline)),
                  ),
                ),
              ],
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
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Image.asset(
                'assets/images/train_header.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return DecoratedBox(
                    decoration: const BoxDecoration(color: bgBlue),
                    child: Center(
                      child: SizedBox(
                        height: 96,
                        child: Image.asset(
                          'assets/images/train_header.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.train, size: 72, color: Colors.white);
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: Container
              (
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Here Your Ticket', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                        const SizedBox(height: 16),
                        ticketCard(),
                        const SizedBox(height: 16),
                        Center(
                          child: SizedBox(
                            width: 120,
                            child: ElevatedButton.icon(
                              onPressed: () => _printPdf(context),
                              icon: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 16),
                              label: const Text('Cetak PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      bottomNavigationBar: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const UserSideMainHomePage(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.home, color: Colors.grey, size: 24),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(color: bgBlue, borderRadius: BorderRadius.circular(20)),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.confirmation_number, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text('Orders', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                ],
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const UserSideAccountPage(),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.person, color: Colors.grey, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
