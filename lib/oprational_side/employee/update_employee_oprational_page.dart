import 'package:flutter/material.dart';
import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideUpdateEmployeePage extends StatefulWidget {
  const OprationalSideUpdateEmployeePage({super.key, required this.employee});

  final Employee employee;

  @override
  State<OprationalSideUpdateEmployeePage> createState() => _OprationalSideUpdateEmployeePageState();
}

class _OprationalSideUpdateEmployeePageState extends State<OprationalSideUpdateEmployeePage> {
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _nikCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _phoneCtrl;

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _usernameCtrl = TextEditingController(text: widget.employee.userDetails?.username ?? '');
    _passwordCtrl = TextEditingController();
    _nikCtrl = TextEditingController(text: widget.employee.nik);
    _nameCtrl = TextEditingController(text: widget.employee.name);
    _addressCtrl = TextEditingController(text: widget.employee.address);
    _phoneCtrl = TextEditingController(text: widget.employee.phone);
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _nikCtrl.dispose();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Employee _mergeEmployee({
    required Employee? updated,
    required String username,
    required String nik,
    required String name,
    required String address,
    required String phone,
  }) {
    final base = updated ?? widget.employee;
    final oldDetails = widget.employee.userDetails;

    UserDetails? mergedDetails;
    if (base.userDetails != null) {
      mergedDetails = base.userDetails;
    } else if (oldDetails != null) {
      mergedDetails = UserDetails(
        id: oldDetails.id,
        username: username.isEmpty ? oldDetails.username : username,
        role: oldDetails.role,
        appUserToken: oldDetails.appUserToken,
      );
    }

    return Employee(
      id: base.id,
      nik: nik.isEmpty ? base.nik : nik,
      name: name.isEmpty ? base.name : name,
      address: address.isEmpty ? base.address : address,
      phone: phone.isEmpty ? base.phone : phone,
      userId: base.userId,
      appUserToken: base.appUserToken,
      userDetails: mergedDetails,
    );
  }

  Future<void> _submit() async {
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();
    final nik = _nikCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final address = _addressCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();

    setState(() {
      _submitting = true;
    });

    try {
      final updated = await employeeApi.updateEmployee(
        id: widget.employee.id,
        username: username.isEmpty ? null : username,
        password: password.isEmpty ? null : password,
        nik: nik.isEmpty ? null : nik,
        name: name.isEmpty ? null : name,
        address: address.isEmpty ? null : address,
        phone: phone.isEmpty ? null : phone,
      );

      if (!mounted) {
        return;
      }

      final merged = _mergeEmployee(
        updated: updated,
        username: username,
        nik: nik,
        name: name,
        address: address,
        phone: phone,
      );
      await showSuccessPopup(
        context,
        message: 'Employee berhasil diupdate',
      );
      Navigator.of(context).pop<Employee>(merged);
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal update employee. Silakan coba lagi.';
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
                          'Update Employee',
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
                        TextField(controller: _usernameCtrl, decoration: decoration()),
                        const SizedBox(height: 12),
                        // Password
                        label('Password'),
                        const SizedBox(height: 8),
                        TextField(controller: _passwordCtrl, obscureText: true, decoration: decoration()),
                        const SizedBox(height: 12),
                        // NIK
                        label('NIK'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nikCtrl,
                          keyboardType: TextInputType.number,
                          decoration: decoration(),
                        ),
                        const SizedBox(height: 12),
                        // Name
                        label('Name'),
                        const SizedBox(height: 8),
                        TextField(controller: _nameCtrl, decoration: decoration()),
                        const SizedBox(height: 12),
                        // Address
                        label('Address'),
                        const SizedBox(height: 8),
                        TextField(controller: _addressCtrl, decoration: decoration()),
                        const SizedBox(height: 12),
                        // Phone
                        label('Phone'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: decoration(),
                        ),
                        const SizedBox(height: 18),
                        // Update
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
                            onPressed: _submitting ? null : _submit,
                            child: const Text(
                              'Update',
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
