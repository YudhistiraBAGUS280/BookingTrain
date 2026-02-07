import 'package:flutter/material.dart';

import 'main_oprational_home.dart';
import 'package:book_tickets/api/api.dart';

class OprationalSideLoginPage extends StatefulWidget {
  const OprationalSideLoginPage({super.key});

  @override
  State<OprationalSideLoginPage> createState() => _OprationalSideLoginPageState();
}

class _OprationalSideLoginPageState extends State<OprationalSideLoginPage> {
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 220,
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
                              return const Icon(
                                Icons.train,
                                size: 72,
                                color: Colors.white,
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(text: 'Good to See '),
                              TextSpan(
                                text: 'You',
                                style: TextStyle(color: primaryBlue),
                              ),
                              TextSpan(text: ' Again !!'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(text: 'The Tracks Await. '),
                              TextSpan(
                                text: 'Login',
                                style: TextStyle(color: primaryBlue),
                              ),
                              TextSpan(text: ' to continue your journey.'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Username :',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _usernameCtrl,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            prefixIcon: const Icon(Icons.person_outline),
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
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Password :',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          obscureText: true,
                          controller: _passwordCtrl,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            prefixIcon: const Icon(Icons.lock_outline),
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
                          ),
                        ),
                        const SizedBox(height: 18),
                        Center(
                          child: SizedBox(
                            width: 140,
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
                                final username = _usernameCtrl.text.trim();
                                final password = _passwordCtrl.text.trim();

                                if (username.isEmpty || password.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Username and password are required.'),
                                    ),
                                  );
                                  return;
                                }

                                authApi
                                    .login(username: username, password: password)
                                    .then((res) {
                                  final token = AuthApi.extractToken(res);
                                  if (token == null || token.isEmpty) {
                                    throw ApiException(message: 'Token not found in the login response.');
                                  }

                                  final role = (AuthApi.extractRole(res) ?? '').trim().toUpperCase();
                                  if (role == 'CUSTOMER') {
                                    throw ApiException(message: 'CUSTOMER accounts cannot log in to the Operational Side.');
                                  }

                                  return TokenStorage.saveToken(token).then((_) {
                                    return TokenStorage.saveUsername(username);
                                  });
                                }).then((_) {
                                  return employeeApi.getMe().then((employee) {
                                    if (employee == null) {
                                      throw ApiException(message: 'This account does not have access to the Operational Side.');
                                    }
                                  });
                                }).then((_) {
                                  if (!context.mounted) {
                                    return;
                                  }

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Login successful.'),
                                    ),
                                  );

                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => const OprationalSideMainPage(),
                                    ),
                                  );
                                }).catchError((err) async {
                                  if (!context.mounted) {
                                    return;
                                  }

                                  TokenStorage.clearToken();

                                  final message = err is ApiException
                                      ? err.message
                                      : 'Login failed. Please try again.';

                                  await showDialog<void>(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        title: const Text('Login failed'),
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
                                });
                              },
                              child: const Text(
                                'Login',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          "If you dont have any account you can click",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const OprationalSideRegisterPage(),
                              ),
                            );
                          },
                          child: const Text(
                            'here to register.',
                            style: TextStyle(
                              color: primaryBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Copyright all asgard @2025',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OprationalSideRegisterPage extends StatefulWidget {
  const OprationalSideRegisterPage({super.key});

  @override
  State<OprationalSideRegisterPage> createState() => _OprationalSideRegisterPageState();
}

class _OprationalSideRegisterPageState extends State<OprationalSideRegisterPage> {
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _nikCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    InputDecoration decoration(IconData icon) {
      return InputDecoration(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        prefixIcon: Icon(icon),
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

    return Scaffold(
      backgroundColor: bgBlue,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 220,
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
                              return const Icon(
                                Icons.train,
                                size: 72,
                                color: Colors.white,
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Before we start our journey lets register the account.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Username :',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _usernameCtrl,
                          decoration: decoration(Icons.person_outline),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Password :',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          obscureText: true,
                          controller: _passwordCtrl,
                          decoration: decoration(Icons.lock_outline),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'NIK :',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          keyboardType: TextInputType.number,
                          controller: _nikCtrl,
                          decoration: decoration(Icons.badge_outlined),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Name :',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameCtrl,
                          decoration: decoration(Icons.person),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Address :',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _addressCtrl,
                          decoration: decoration(Icons.home_outlined),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Phone :',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          keyboardType: TextInputType.phone,
                          controller: _phoneCtrl,
                          decoration: decoration(Icons.phone_outlined),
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
                              onPressed: () {
                                final username = _usernameCtrl.text.trim();
                                final password = _passwordCtrl.text.trim();
                                final nik = _nikCtrl.text.trim();
                                final name = _nameCtrl.text.trim();
                                final address = _addressCtrl.text.trim();
                                final phone = _phoneCtrl.text.trim();

                                if (username.isEmpty ||
                                    password.isEmpty ||
                                    nik.isEmpty ||
                                    name.isEmpty ||
                                    address.isEmpty ||
                                    phone.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('All fields are required.'),
                                    ),
                                  );
                                  return;
                                }

                                employeeApi
                                    .register(
                                      username: username,
                                      password: password,
                                      nik: nik,
                                      name: name,
                                      address: address,
                                      phone: phone,
                                    )
                                    .then((_) {
                                  if (!context.mounted) {
                                    return;
                                  }

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Employee registration successful. Please log in.'),
                                    ),
                                  );

                                  Navigator.of(context).pop();
                                }).catchError((err) {
                                  if (!context.mounted) {
                                    return;
                                  }

                                  final message = err is ApiException
                                      ? err.message
                                      : 'Registration failed. Please try again.';
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(message)),
                                  );
                                });
                              },
                              child: const Text(
                                'Register',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Do you have account account ? please Login',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text(
                            'Login',
                            style: TextStyle(
                              color: primaryBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Copyright all asgard @2025',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
