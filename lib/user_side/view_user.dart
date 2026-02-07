import 'package:flutter/material.dart';

import 'package:book_tickets/api/api.dart';
import 'package:book_tickets/api/api_config.dart';
import 'update_user.dart';

class UserSideViewUserPage extends StatefulWidget {
  const UserSideViewUserPage({super.key});

  @override
  State<UserSideViewUserPage> createState() => _UserSideViewUserPageState();
}

class _UserSideViewUserPageState extends State<UserSideViewUserPage> {
  late Future<Customer?> _future;

  @override
  void initState() {
    super.initState();
    _future = customerApi.getMe();
  }

  void _refresh() {
    setState(() {
      _future = customerApi.getMe();
    });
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
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryBlue,
            width: 1.5,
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
                              'My Account',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (snapshot.connectionState == ConnectionState.waiting) ...[
                              const Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(vertical: 16),
                                  child: CircularProgressIndicator(color: primaryBlue),
                                ),
                              ),
                            ] else if (snapshot.hasError) ...[
                              const Text(
                                'Gagal memuat profil.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w700, color: Colors.red),
                              ),
                              const SizedBox(height: 12),
                            ] else if (customer == null) ...[
                              const Text(
                                'Profil tidak ditemukan.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 12),
                            ],
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    label('Username :'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      enabled: false,
                                      controller: TextEditingController(text: username ?? '-'),
                                      decoration: decoration(),
                                    ),
                                    const SizedBox(height: 14),
                                    label('NIK :'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      enabled: false,
                                      controller: TextEditingController(text: customer?.nik ?? '-'),
                                      decoration: decoration(),
                                    ),
                                    const SizedBox(height: 14),
                                    label('Name :'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      enabled: false,
                                      controller: TextEditingController(text: customer?.name ?? '-'),
                                      decoration: decoration(),
                                    ),
                                    const SizedBox(height: 14),
                                    label('Address :'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      enabled: false,
                                      controller: TextEditingController(text: customer?.address ?? '-'),
                                      decoration: decoration(),
                                    ),
                                    const SizedBox(height: 14),
                                    label('Phone :'),
                                    const SizedBox(height: 8),
                                    TextField(
                                      enabled: false,
                                      controller: TextEditingController(text: customer?.phone ?? '-'),
                                      decoration: decoration(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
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
                                  onPressed: customer == null
                                      ? null
                                      : () async {
                                          final updated = await Navigator.of(context).push<bool>(
                                            MaterialPageRoute<bool>(
                                              builder: (_) => const UserSideUpdateUserPage(),
                                            ),
                                          );

                                          if (updated == true) {
                                            _refresh();
                                          }
                                        },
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
