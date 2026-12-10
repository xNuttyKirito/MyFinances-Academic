import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../spaces/financial_spaces_page.dart';

DocumentReference<Map<String, dynamic>> _accountDeletion(String uid) =>
    FirebaseFirestore.instance.collection('accountDeletions').doc(uid);

Future<void> _signOut() async {
  try {
    await GoogleSignIn.instance.signOut();
  } finally {
    await FirebaseAuth.instance.signOut();
  }
}

Future<bool> _verifyIdentity(BuildContext context, User user) async {
  final providers = user.providerData.map((p) => p.providerId).toSet();

  if (providers.contains('password') && user.email != null) {
    String password = '';

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Verify your identity'),
        content: TextField(
          autofocus: true,
          obscureText: true,
          enableSuggestions: false,
          autocorrect: false,
          decoration: const InputDecoration(
            hintText: 'Password',
            prefixIcon: Icon(Icons.lock_outline),
          ),
          onChanged: (value) => password = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, password),
            child: const Text('Verify'),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) return false;

    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: result),
    );
  } else if (providers.contains('google.com')) {
    final account = await GoogleSignIn.instance.authenticate();

    final idToken = account.authentication.idToken;

    if (idToken == null) {
      throw StateError('Google identity verification unavailable');
    }

    await user.reauthenticateWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  } else {
    throw StateError('Unsupported authentication provider');
  }

  await user.getIdToken(true);
  return true;
}

class AccountAccessGate extends StatefulWidget {
  const AccountAccessGate({super.key, required this.user});

  final User user;

  @override
  State<AccountAccessGate> createState() => _AccountAccessGateState();
}

class _AccountAccessGateState extends State<AccountAccessGate> {
  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _status;

  @override
  void initState() {
    super.initState();

    _status = _accountDeletion(widget.user.uid)
        .snapshots(includeMetadataChanges: true);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _status,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('MyFinances')),
            body: const Center(child: Text('Unable to verify account status.')),
          );
        }

        final document = snapshot.data;

        if (document == null ||
            document.metadata.isFromCache ||
            document.metadata.hasPendingWrites) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!document.exists) {
          return FinancialSpacesPage(
            key: ValueKey(widget.user.uid),
            user: widget.user,
          );
        }

        final deletedAt = document.data()?['deletedAt'];

        if (deletedAt is! Timestamp) {
          return const Scaffold(
            body: Center(child: Text('Account unavailable')),
          );
        }

        return RestoreAccountPage(
          user: widget.user,
          deletedAt: deletedAt.toDate(),
        );
      },
    );
  }
}

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({
    super.key,
    required this.user,
    required this.onBack,
  });

  final User user;
  final VoidCallback onBack;

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  bool _busy = false;

  Future<void> _deleteAccount() async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Delete your account?'),
          content: const Text(
            'Your account and financial data will become inaccessible. '
            'You can restore your account within 30 days by signing in again. '
            'After 30 days, your account cannot be restored.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );

      if (!mounted || confirmed != true) return;

      final user = widget.user;

      if (!await _verifyIdentity(context, user)) return;

      if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;

      await _accountDeletion(widget.user.uid)
          .set({'deletedAt': FieldValue.serverTimestamp()});

      await _signOut();
    } catch (error) {
      debugPrint("Account management error: $error");
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to delete account. Please verify your identity and try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleSignOut() async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await _signOut();
    } catch (error) {
      debugPrint("Account management error: $error");
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to sign out')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Settings'),
        leading: BackButton(onPressed: _busy ? null : widget.onBack),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person_outline),
                    title: const Text('Full name'),
                    subtitle: Text(widget.user.displayName ?? 'Not set'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: const Text('Email address'),
                    subtitle: Text(widget.user.email ?? 'Not set'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.logout),
                    title: const Text('Sign out'),
                    onTap: _busy ? null : _handleSignOut,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(Icons.delete_outline, color: colors.error),
                    title: Text(
                      'Delete account',
                      style: TextStyle(color: colors.error),
                    ),
                    onTap: _busy ? null : _deleteAccount,
                  ),
                ],
              ),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}

class RestoreAccountPage extends StatefulWidget {
  const RestoreAccountPage({
    super.key,
    required this.user,
    required this.deletedAt,
  });

  final User user;
  final DateTime deletedAt;

  @override
  State<RestoreAccountPage> createState() => _RestoreAccountPageState();
}

class _RestoreAccountPageState extends State<RestoreAccountPage> {
  bool _busy = false;

  Future<void> _restore() async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final user = widget.user;

      if (!await _verifyIdentity(context, user)) return;

      if (FirebaseAuth.instance.currentUser?.uid != user.uid) return;

      await _accountDeletion(user.uid).delete();
    } catch (error) {
      debugPrint("Account management error: $error");
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to restore account. The recovery period may have expired.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _leave() async {
    setState(() => _busy = true);

    try {
      await _signOut();
    } catch (error) {
      debugPrint("Account management error: $error");
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Unable to sign out')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.deletedAt
        .add(const Duration(days: 30))
        .difference(DateTime.now());

    final expired = remaining <= Duration.zero;

    final daysLeft = (remaining.inMilliseconds / 86400000).ceil().clamp(0, 30);

    return Scaffold(
      appBar: AppBar(title: const Text('MyFinances')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  expired ? Icons.lock_outline : Icons.restore,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  expired ? 'Account recovery expired' : 'Restore your account',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  expired
                      ? 'The 30-day recovery period has ended. '
                            'This account can no longer be restored.'
                      : 'Your account is deactivated. Restore it to '
                            'regain access to your financial spaces and records.',
                  textAlign: TextAlign.center,
                ),
                if (!expired) ...[
                  const SizedBox(height: 16),
                  Text('$daysLeft days remaining'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      onPressed: _busy ? null : _restore,
                      child: const Text('Restore account'),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _busy ? null : _leave,
                  child: const Text('Sign out'),
                ),
                if (_busy) const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
