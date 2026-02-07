import 'package:flutter/material.dart';
import 'schedule/schedule_oprational_page.dart';
import 'train/train_oprational_page.dart';
import 'view_oprational.dart';
import 'employee/employee_oprational_page.dart';
import 'customer/customer_oprational_page.dart';
import 'revenue/revenue_oprational_page.dart';
import 'auth_oprational_side.dart';
import 'package:book_tickets/api/api.dart';

class OprationalSideMainPage extends StatelessWidget {
  const OprationalSideMainPage({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF2B7DBF);
    const bgBlue = Color(0xFF3D93B6);

    Widget actionButton(String label, VoidCallback onPressed) {
      return SizedBox(
        height: 46,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryBlue,
            side: const BorderSide(color: primaryBlue, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: onPressed,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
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
                  const Spacer(),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.menu,
                      color: Colors.white,
                      size: 28,
                    ),
                    onSelected: (value) async {
                      if (value == 'account') {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const OprationalSideViewUserPage(),
                          ),
                        );
                        return;
                      }

                      if (value == 'logout') {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text('Log out?'),
                              content: const Text('You will be signed out of this account.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text('Log out'),
                                ),
                              ],
                            );
                          },
                        );

                        if (confirm != true) {
                          return;
                        }

                        await TokenStorage.clearToken();
                        if (!context.mounted) {
                          return;
                        }

                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute<void>(
                            builder: (_) => const OprationalSideLoginPage(),
                          ),
                          (route) => false,
                        );
                      }
                    },
                    itemBuilder: (context) {
                      return const [
                        PopupMenuItem<String>(
                          value: 'account',
                          child: Text('My Account'),
                        ),
                        PopupMenuItem<String>(
                          value: 'logout',
                          child: Text('Logout'),
                        ),
                      ];
                    },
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
                    padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: const TextSpan(
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(text: 'Welcome to '),
                              TextSpan(
                                text: 'Operational Side',
                                style: TextStyle(color: primaryBlue),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        actionButton('History', () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const OprationalSideRevenuePage(),
                            ),
                          );
                        }),
                        const SizedBox(height: 14),
                        actionButton('Schedule', () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const OprationalSideSchedulePage(),
                            ),
                          );
                        }),
                        const SizedBox(height: 14),
                        actionButton('Train', () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const OprationalSideTrainPage(),
                            ),
                          );
                        }),
                        const SizedBox(height: 14),
                        actionButton('Employee', () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const OprationalSideEmployeePage(),
                            ),
                          );
                        }),
                        const SizedBox(height: 14),
                        actionButton('Customer', () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const OprationalSideCustomerPage(),
                            ),
                          );
                        }),
                        const Spacer(),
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
