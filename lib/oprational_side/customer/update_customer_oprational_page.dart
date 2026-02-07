import 'package:flutter/material.dart';
import 'package:book_tickets/api/api.dart';
import '../success_popup.dart';

class OprationalSideUpdateCustomerPage extends StatefulWidget {
  const OprationalSideUpdateCustomerPage({super.key, required this.customer});

  final Customer customer;

  @override
  State<OprationalSideUpdateCustomerPage> createState() => _OprationalSideUpdateCustomerPageState();
}

class _OprationalSideUpdateCustomerPageState extends State<OprationalSideUpdateCustomerPage> {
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
    _usernameCtrl = TextEditingController(text: widget.customer.userDetails?.username ?? '');
    _passwordCtrl = TextEditingController();
    _nikCtrl = TextEditingController(text: widget.customer.nik);
    _nameCtrl = TextEditingController(text: widget.customer.name);
    _addressCtrl = TextEditingController(text: widget.customer.address);
    _phoneCtrl = TextEditingController(text: widget.customer.phone);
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

  Customer _mergeCustomer({
    required Customer? updated,
    required String username,
    required String nik,
    required String name,
    required String address,
    required String phone,
  }) {
    final base = updated ?? widget.customer;
    final oldDetails = widget.customer.userDetails;

    CustomerUserDetails? mergedDetails;
    if (base.userDetails != null) {
      mergedDetails = base.userDetails;
    } else if (oldDetails != null) {
      mergedDetails = CustomerUserDetails(
        id: oldDetails.id,
        username: username.isEmpty ? oldDetails.username : username,
        role: oldDetails.role,
        appUserToken: oldDetails.appUserToken,
      );
    }

    return Customer(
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
      final updated = await customerApi.updateCustomer(
        id: widget.customer.id,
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

      final merged = _mergeCustomer(
        updated: updated,
        username: username,
        nik: nik,
        name: name,
        address: address,
        phone: phone,
      );
      await showSuccessPopup(
        context,
        message: 'Customer berhasil diupdate',
      );
      Navigator.of(context).pop<Customer>(merged);
    } catch (err) {
      if (!mounted) {
        return;
      }

      final message = err is ApiException
          ? err.message
          : 'Gagal update customer. Silakan coba lagi.';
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
                          'Update Customer',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        label('Username'),
                        const SizedBox(height: 8),
                        TextField(controller: _usernameCtrl, decoration: decoration()),
                        const SizedBox(height: 12),
                        label('Password'),
                        const SizedBox(height: 8),
                        TextField(controller: _passwordCtrl, obscureText: true, decoration: decoration()),
                        const SizedBox(height: 12),
                        label('NIK'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nikCtrl,
                          keyboardType: TextInputType.number,
                          decoration: decoration(),
                        ),
                        const SizedBox(height: 12),
                        label('Name'),
                        const SizedBox(height: 8),
                        TextField(controller: _nameCtrl, decoration: decoration()),
                        const SizedBox(height: 12),
                        label('Address'),
                        const SizedBox(height: 8),
                        TextField(controller: _addressCtrl, decoration: decoration()),
                        const SizedBox(height: 12),
                        label('Phone'),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: decoration(),
                        ),
                        const SizedBox(height: 18),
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
                            child: const Text('Update', style: TextStyle(fontWeight: FontWeight.w700)),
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
