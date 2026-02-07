import 'package:flutter/material.dart';

import 'package:book_tickets/api/api.dart';
import '../oprational_side/success_popup.dart';

class UserSideUpdateUserPage extends StatefulWidget {
  const UserSideUpdateUserPage({super.key});

  @override
  State<UserSideUpdateUserPage> createState() => _UserSideUpdateUserPageState();
}

class _UserSideUpdateUserPageState extends State<UserSideUpdateUserPage> {
  late Future<Customer?> _future;

  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _nikCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

  bool _prefilled = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _future = customerApi.getMe();
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _nikCtrl.dispose();
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }

    final address = _addressCtrl.text.trim();
    if (address.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat tidak boleh kosong.')),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      final updated = await customerApi.updateMeAddress(address: address);
      if (!mounted) {
        return;
      }

      if (updated == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal update alamat.')),
        );
        return;
      }

      await showSuccessPopup(
        context,
        message: 'Alamat berhasil diupdate',
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      await showFailedPopup(
        context,
        message: e.message,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      await showFailedPopup(
        context,
        message: 'Terjadi kesalahan saat update alamat.',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Terjadi kesalahan saat update alamat.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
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
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      );
    }

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: FutureBuilder<Customer?>(
          future: _future,
          builder: (context, snapshot) {
            final customer = snapshot.data;
            final username = customer?.userDetails?.username;

            if (!_prefilled && customer != null) {
              _prefilled = true;
              _usernameCtrl.text = username ?? '';
              _nikCtrl.text = customer.nik;
              _nameCtrl.text = customer.name;
              _addressCtrl.text = customer.address;
              _phoneCtrl.text = customer.phone;
            }

            return SingleChildScrollView(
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
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  const CircleAvatar(
                    radius: 46,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 54,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: MediaQuery.of(context).size.height * 0.62,
                          ),
                          child: SizedBox(
                            height: MediaQuery.of(context).size.height * 0.62,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Text(
                                  'Update Account',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 18),
                                if (snapshot.connectionState == ConnectionState.waiting) ...[
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(vertical: 24),
                                      child: CircularProgressIndicator(color: primaryBlue),
                                    ),
                                  ),
                                ] else if (snapshot.hasError) ...[
                                  const Text(
                                    'Gagal memuat profil.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontWeight: FontWeight.w700, color: Colors.red),
                                  ),
                                  const SizedBox(height: 16),
                                ] else if (customer == null) ...[
                                  const Text(
                                    'Profil tidak ditemukan.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                label('Address :'),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: TextField(
                                    controller: _addressCtrl,
                                    keyboardType: TextInputType.multiline,
                                    maxLines: null,
                                    expands: true,
                                    textAlignVertical: TextAlignVertical.top,
                                    decoration: decoration(),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Center(
                                  child: SizedBox(
                                    width: 160,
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
                                      onPressed: (customer == null || _loading) ? null : _submit,
                                      child: const Text(
                                        'Update',
                                        style: TextStyle(fontWeight: FontWeight.w700),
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
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
