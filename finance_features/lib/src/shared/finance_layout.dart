part of '../finance_shell.dart';

/// Shared page scaffolding and appearance-aware layout components.
/// Shares the selected preview appearance with page components.
class FinanceThemeScope extends InheritedWidget {
  const FinanceThemeScope({
    super.key,
    required this.appearance,
    required super.child,
  });
  final FinanceAppearance appearance;

  static FinanceAppearance of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FinanceThemeScope>()
          ?.appearance ??
      FinanceAppearance.dark;

  @override
  bool updateShouldNotify(FinanceThemeScope oldWidget) =>
      appearance != oldWidget.appearance;
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title;
  final String subtitle;
  final Widget child;

  static IconData iconForTitle(String title) => switch (title) {
    'Your money, clearly.' => Icons.home_rounded,
    'Activity' => Icons.swap_horiz_rounded,
    'Bills' => Icons.calendar_month_rounded,
    'Savings' => Icons.lock_rounded,
    'Reports' => Icons.bar_chart_rounded,
    _ => Icons.account_balance_wallet_rounded,
  };

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: FinancePalette.accentSurface(
                FinanceThemeScope.of(context),
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              iconForTitle(title),
              size: 24,
              color: FinancePalette.accent(FinanceThemeScope.of(context)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      const SizedBox(height: 5),
      Text(
        subtitle,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 22),
      child,
    ],
  );
}
