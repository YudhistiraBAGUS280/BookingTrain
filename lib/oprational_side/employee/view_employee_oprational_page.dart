import 'package:flutter/material.dart';
import 'update_employee_oprational_page.dart';
import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideViewEmployeePage extends StatefulWidget {
  const OprationalSideViewEmployeePage({super.key, required this.employee});

  final Employee employee;

  @override
  State<OprationalSideViewEmployeePage> createState() => _OprationalSideViewEmployeePageState();
}

class _OprationalSideViewEmployeePageState extends State<OprationalSideViewEmployeePage> {
  bool _deleting = false;
  late Employee _employee;

  @override
  void initState() {
    super.initState();
    _employee = widget.employee;
  }

  String _mapDeleteEmployeeError(Object err) {
    if (err is ApiException) {
      final msg = err.message.toLowerCase();
      final code = err.statusCode;

      final looksLikeOrderRelation = msg.contains('purchase') ||
          msg.contains('pesanan') ||
          msg.contains('order') ||
          msg.contains('transaksi') ||
          msg.contains('ticket') ||
          msg.contains('foreign') ||
          msg.contains('constraint') ||
          msg.contains('used') ||
          msg.contains('dipakai') ||
          msg.contains('terpakai');

      if (code == 409 || code == 400 || looksLikeOrderRelation) {
        return 'User ini sudah berada dalam pesanan, tidak bisa dihapus.';
      }

      return err.message;
    }
    return 'Gagal menghapus employee. Silakan coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    Widget label(String text) {
      return Text(
        '$text :',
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
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        const Text(
                          'View Employee',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Username
                        label('Username'),
                        const SizedBox(height: 8),
                        TextField(
                          enabled: false,
                          controller: TextEditingController(text: _employee.userDetails?.username ?? ''),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Password
                        label('Password'),
                        const SizedBox(height: 8),
                        const TextField(
                          enabled: false,
                          obscureText: true,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // NIK
                        label('NIK'),
                        const SizedBox(height: 8),
                        TextField(
                          enabled: false,
                          controller: TextEditingController(text: _employee.nik),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Name
                        label('Name'),
                        const SizedBox(height: 8),
                        TextField(
                          enabled: false,
                          controller: TextEditingController(text: _employee.name),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Address
                        label('Address'),
                        const SizedBox(height: 8),
                        TextField(
                          enabled: false,
                          controller: TextEditingController(text: _employee.address),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Phone
                        label('Phone'),
                        const SizedBox(height: 8),
                        TextField(
                          enabled: false,
                          controller: TextEditingController(text: _employee.phone),
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                          ),
                        ),
                        const SizedBox(height: 18),
                        // Update profile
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
                              Navigator.of(context)
                                  .push<Employee>(
                                MaterialPageRoute<Employee>(
                                  builder: (_) => OprationalSideUpdateEmployeePage(employee: _employee),
                                ),
                              )
                                  .then((updated) {
                                if (!mounted || updated == null) {
                                  return;
                                }
                                setState(() {
                                  _employee = updated;
                                });
                              });
                            },
                            child: const Text(
                              'Update profile',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Delete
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
                            onPressed: _deleting
                                ? null
                                : () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text('Hapus Employee?'),
                                          content: const Text('Data employee akan dihapus permanen.'),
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
                                      await employeeApi.deleteEmployee(id: _employee.id);
                                      if (!mounted) {
                                        return;
                                      }
                                      await showSuccessPopup(
                                        context,
                                        message: 'Employee berhasil dihapus',
                                      );
                                      Navigator.of(context).maybePop();
                                    } catch (err) {
                                      if (!mounted) {
                                        return;
                                      }

                                      final message = _mapDeleteEmployeeError(err);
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
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Back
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
          ],
        ),
      ),
    );
  }
}
