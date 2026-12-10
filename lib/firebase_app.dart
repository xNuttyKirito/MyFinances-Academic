import 'settings/app_appearance.dart';
import 'account/account_management.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:finance_features/finance_features.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'auth/auth_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await GoogleSignIn.instance.initialize();

  await AppAppearance.load();

  runApp(
    ValueListenableBuilder<FinanceAppearance>(
      valueListenable: AppAppearance.current,
      builder: (context, appearance, child) {
        return MyFinancesApp(appearance: appearance);
      },
    ),
  );
}

class MyFinancesApp extends StatelessWidget {
  const MyFinancesApp({super.key, this.appearance = FinanceAppearance.light});

  final FinanceAppearance appearance;

  static final Stream<User?> _userChanges = FirebaseAuth.instance.userChanges();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyFinances',
      debugShowCheckedModeBanner: false,
      theme: FinanceTheme.forAppearance(appearance),
      home: StreamBuilder<User?>(
        stream: _userChanges,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Scaffold(
              body: Center(child: Text('Authentication unavailable')),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final user = snapshot.data;

          if (user == null) {
            return const AuthPage();
          }

          return AccountAccessGate(key: ValueKey(user.uid), user: user);
        },
      ),
    );
  }
}

class AccountPage extends StatelessWidget {
  final User user;

  const AccountPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MyFinances')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.verified_user_outlined, size: 72),
              const SizedBox(height: 24),
              Text(
                'Welcome, ${user.displayName ?? user.email ?? "User"}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text('Successfully signed in'),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  try {
                    await GoogleSignIn.instance.signOut();
                  } finally {
                    await FirebaseAuth.instance.signOut();
                  }
                },
                child: const Text('Sign out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
