import 'package:cloud_firestore/cloud_firestore.dart';

import '../settings/app_appearance.dart';

import 'package:finance_features/finance_features.dart';
import 'package:flutter/material.dart';

class SpaceDashboardPage extends StatefulWidget {
  final String spaceId;
  final String spaceName;
  final VoidCallback onExit;

  const SpaceDashboardPage({
    super.key,
    required this.spaceId,
    required this.spaceName,
    required this.onExit,
  });

  @override
  State<SpaceDashboardPage> createState() => _SpaceDashboardPageState();
}

class _SpaceDashboardPageState extends State<SpaceDashboardPage> {
  OverviewStore? _store;

  String? _error;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('spaces')
          .doc(widget.spaceId)
          .get(const GetOptions(source: Source.server));

      if (!snapshot.exists) {
        throw StateError('Financial space not found');
      }

      final store = await OverviewStore.loadFirestore(spaceId: widget.spaceId);

      if (!mounted) {
        store.dispose();
        return;
      }

      setState(() {
        _store = store;
      });
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString());
      }
    }
  }

  Future<void> _changeAppearance(FinanceAppearance appearance) async {
    try {
      await AppAppearance.set(appearance);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save appearance preference')),
      );
    }
  }

  void _exit() {
    if (_closing) return;

    setState(() => _closing = true);

    widget.onExit();
  }

  @override
  void dispose() {
    _store?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.spaceName),
          leading: BackButton(onPressed: _exit),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Unable to load financial space.\n$_error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (_store == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return ValueListenableBuilder<FinanceAppearance>(
      valueListenable: AppAppearance.current,
      builder: (context, appearance, child) {
        return FinanceShell(
          store: _store!,
          appearance: appearance,
          onAppearanceChanged: _changeAppearance,
          onExitSpace: _closing ? null : _exit,
        );
      },
    );
  }
}
