part of '../finance_shell.dart';

/// Displays the financial overview.
class _HomePage extends StatelessWidget {
  const _HomePage(this.store);
  final OverviewStore store;

  @override
  Widget build(BuildContext context) {
    final overview = store.overview;
    return _PageFrame(
      title: 'Your money, clearly.',
      subtitle: 'One calm place to understand your finances.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Color.lerp(
                    Theme.of(context).colorScheme.primary,
                    Colors.black,
                    .42,
                  )!,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: FinancePalette.teal.withValues(alpha: .16),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOTAL BALANCE',
                  style: TextStyle(
                    color: Color(0xFFD1EDE7),
                    fontSize: 12,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Builder(
                  builder: (context) {
                    final totalColor = overview.total.agorot > 0
                        ? FinancePalette.positive
                        : overview.total.agorot < 0
                        ? FinancePalette.negative
                        : Colors.white;
                    return FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        overview.total.toString(),
                        style: TextStyle(
                          color: totalColor,
                          fontSize: 38,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    // All three metrics remain readable on narrower phone screens.
                    final compact = constraints.maxWidth < 360;
                    final income = overview.income;
                    final used = overview.used;
                    final wealthChange = overview.wealthChange;
                    final wealthColor = wealthChange.agorot > 0
                        ? FinancePalette.positive
                        : wealthChange.agorot < 0
                        ? FinancePalette.negative
                        : FinancePalette.neutral;
                    final metrics = [
                      _HeroMetric(
                        'Income',
                        income.toString(),
                        Icons.arrow_upward_rounded,
                        FinancePalette.positive,
                      ),
                      _HeroMetric(
                        'Used',
                        used.toString(),
                        Icons.arrow_downward_rounded,
                        FinancePalette.negative,
                      ),
                      _HeroMetric(
                        'Net wealth change',
                        wealthChange.agorot > 0
                            ? "+$wealthChange"
                            : wealthChange.toString(),
                        Icons.trending_up_rounded,
                        wealthColor,
                      ),
                    ];
                    // Two KPI cards above the full-width monthly wealth change.
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(child: metrics[0]),
                            SizedBox(width: compact ? 10 : 12),
                            Expanded(child: metrics[1]),
                          ],
                        ),
                        const SizedBox(height: 18),
                        metrics[2],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric(this.label, this.value, this.icon, this.color);
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontSize: 11, color: Colors.white),
            ),
          ),
        ],
      ),
      const SizedBox(height: 6),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
            color: color,
          ),
        ),
      ),
    ],
  );
}
