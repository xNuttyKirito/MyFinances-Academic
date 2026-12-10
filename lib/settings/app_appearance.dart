import 'package:finance_features/finance_features.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppAppearance {
  static const _key = 'myfinances_appearance';

  static final current = ValueNotifier<FinanceAppearance>(
    FinanceAppearance.light,
  );

  static final _preferences = SharedPreferencesAsync();

  static Future<void> load() async {
    try {
      final saved = await _preferences.getString(_key);

      current.value = FinanceAppearance.values.firstWhere(
        (item) => item.name == saved,
        orElse: () => FinanceAppearance.light,
      );
    } catch (_) {
      current.value = FinanceAppearance.light;
    }
  }

  static Future<void> set(FinanceAppearance appearance) async {
    current.value = appearance;
    await _preferences.setString(_key, appearance.name);
  }

  static IconData icon(FinanceAppearance appearance) {
    return switch (appearance) {
      FinanceAppearance.light => Icons.light_mode_rounded,
      FinanceAppearance.dark => Icons.dark_mode_rounded,
      FinanceAppearance.warm => Icons.wb_twilight_rounded,
      FinanceAppearance.lavender => Icons.local_florist_rounded,
    };
  }

  static Future<void> showPicker(BuildContext context) async {
    final selected = await showDialog<FinanceAppearance>(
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
                  current.value == choice
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: Theme.of(dialogContext).colorScheme.primary,
                ),
                title: Text(choice.label),
                trailing: Icon(
                  icon(choice),
                  color: Theme.of(dialogContext).colorScheme.primary,
                ),
                onTap: () => Navigator.pop(dialogContext, choice),
              ),
          ],
        ),
      ),
    );

    if (selected != null) {
      try {
        await set(selected);
      } catch (_) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to save appearance preference')),
        );
      }
    }
  }
}

class AppAppearanceButton extends StatelessWidget {
  const AppAppearanceButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<FinanceAppearance>(
      valueListenable: AppAppearance.current,
      builder: (context, appearance, child) {
        return IconButton(
          tooltip: 'Appearance settings',
          icon: Icon(
            AppAppearance.icon(appearance),
            color: Theme.of(context).colorScheme.primary,
          ),
          onPressed: () => AppAppearance.showPicker(context),
        );
      },
    );
  }
}
