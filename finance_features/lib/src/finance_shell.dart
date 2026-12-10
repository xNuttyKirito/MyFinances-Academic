import 'dart:async';

import 'package:flutter/material.dart';

import 'finance_theme.dart';
import 'overview_store.dart';

part 'pages/home_page.dart';
part 'shared/finance_layout.dart';

/// MyFinances application shell: owns main navigation and refresh lifecycle.
///
/// All feature widgets belong to this Dart library during the mechanical
/// extraction. A future stage can migrate them to independent Dart libraries
/// after their dependencies are made explicit and verified.

/// Hosts the single MyFinances UI and connects it to the supplied store.
class FinanceShell extends StatefulWidget {
  const FinanceShell({
    super.key,
    required this.store,
    this.appearance = FinanceAppearance.dark,
    this.onAppearanceChanged,
    this.onExitSpace,
  });

  final OverviewStore store;
  final VoidCallback? onExitSpace;
  final FinanceAppearance appearance;
  final ValueChanged<FinanceAppearance>? onAppearanceChanged;

  @override
  State<FinanceShell> createState() => _FinanceShellState();
}

class _FinanceShellState extends State<FinanceShell>
    with WidgetsBindingObserver {
  Timer? _calendarTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _calendarTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      widget.store.refreshCalendarMonth();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.store.refreshCalendarMonth();
    }
  }

  @override
  void dispose() {
    _calendarTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  static const _labels = ['Home', 'Activity', 'Bills', 'Savings', 'Reports'];
  static const _icons = [
    Icons.home_rounded,
    Icons.receipt_long_rounded,
    Icons.calendar_month_rounded,
    Icons.lock_rounded,
    Icons.bar_chart_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: FinancePalette.accent(widget.appearance),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              const Text(
                'My Finances',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          actions: [
            if (widget.onExitSpace != null)
              IconButton(
                tooltip: 'Financial Spaces',
                icon: const Icon(Icons.swap_horiz_rounded),
                onPressed: widget.onExitSpace,
              ),
            const IconButton(
              tooltip: 'Notifications — future update',
              icon: Icon(Icons.notifications_none_rounded),
              onPressed: null,
            ),
            IconButton(
              tooltip: 'Appearance settings',
              icon: Icon(switch (widget.appearance) {
                FinanceAppearance.light => Icons.light_mode_rounded,
                FinanceAppearance.dark => Icons.dark_mode_rounded,
                FinanceAppearance.warm => Icons.wb_twilight_rounded,
                FinanceAppearance.lavender => Icons.local_florist_rounded,
              }, color: Theme.of(context).colorScheme.primary),
              onPressed: () => _showAppearanceDialog(context),
            ),
          ],
        ),
        body: FinanceThemeScope(
          appearance: widget.appearance,
          child: SafeArea(
            child: Column(children: [Expanded(child: _HomePage(widget.store))]),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          height: 75,
          selectedIndex: 0,
          onDestinationSelected: null,
          destinations: [
            for (var i = 0; i < _labels.length; i++)
              NavigationDestination(
                icon: Icon(
                  _icons[i],
                  color: const [
                    FinancePalette.teal,
                    FinancePalette.amber,
                    FinancePalette.coral,
                    Color(0xFF9585D9),
                    Color(0xFF4D9BCB),
                  ][i],
                ),
                selectedIcon: Icon(
                  _icons[i],
                  color: const [
                    FinancePalette.teal,
                    FinancePalette.amber,
                    FinancePalette.coral,
                    Color(0xFF9585D9),
                    Color(0xFF4D9BCB),
                  ][i],
                ),
                enabled: i == 0,
                label: _labels[i],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAppearanceDialog(BuildContext context) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Appearance'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final choice in FinanceAppearance.values)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                widget.appearance == choice
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: Theme.of(dialogContext).colorScheme.primary,
              ),
              title: Text(choice.label),
              trailing: Icon(switch (choice) {
                FinanceAppearance.light => Icons.light_mode_rounded,
                FinanceAppearance.dark => Icons.dark_mode_rounded,
                FinanceAppearance.warm => Icons.wb_twilight_rounded,
                FinanceAppearance.lavender => Icons.local_florist_rounded,
              }, color: Theme.of(dialogContext).colorScheme.primary),
              enabled: widget.onAppearanceChanged != null,
              onTap: widget.onAppearanceChanged == null
                  ? null
                  : () {
                      widget.onAppearanceChanged!(choice);
                      Navigator.pop(dialogContext);
                    },
            ),
          if (widget.onAppearanceChanged == null)
            const Text(
              'Theme control is provided by the host application.',
              style: TextStyle(fontSize: 12),
            ),
        ],
      ),
    ),
  );
}
