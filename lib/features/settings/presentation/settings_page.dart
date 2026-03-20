import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../scheduler_settings/logic/scheduler_settings_notifier.dart';
import '../logic/theme_notifier.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMode = ref.watch(themeModeProvider);
    final schedulerSettings = ref.watch(schedulerSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Beállítások')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Megjelenés',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          RadioListTile<ThemeMode>(
            value: ThemeMode.system,
            groupValue: selectedMode,
            title: const Text('Rendszer téma'),
            onChanged: (value) {
              if (value != null) {
                ref.read(themeModeProvider.notifier).setThemeMode(value);
              }
            },
          ),
          RadioListTile<ThemeMode>(
            value: ThemeMode.light,
            groupValue: selectedMode,
            title: const Text('Világos mód'),
            onChanged: (value) {
              if (value != null) {
                ref.read(themeModeProvider.notifier).setThemeMode(value);
              }
            },
          ),
          RadioListTile<ThemeMode>(
            value: ThemeMode.dark,
            groupValue: selectedMode,
            title: const Text('Sötét mód'),
            onChanged: (value) {
              if (value != null) {
                ref.read(themeModeProvider.notifier).setThemeMode(value);
              }
            },
          ),
          const Divider(height: 32),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Fairness 2.0',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          if (schedulerSettings == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            SwitchListTile(
              value: schedulerSettings.fairnessEnabled,
              title: const Text('Fairness 2.0 bekapcsolva'),
              subtitle: const Text(
                'A generálás fejlettebb szabályokkal működik.',
              ),
              onChanged: (value) async {
                await ref
                    .read(schedulerSettingsProvider.notifier)
                    .setFairnessEnabled(value);
              },
            ),
            SwitchListTile(
              value: schedulerSettings.weeklyLimitEnabled,
              title: const Text('Heti limit figyelése'),
              subtitle: const Text(
                'Egy dolgozó heti maximális terhelését figyeli.',
              ),
              onChanged: schedulerSettings.fairnessEnabled
                  ? (value) async {
                      await ref
                          .read(schedulerSettingsProvider.notifier)
                          .setWeeklyLimitEnabled(value);
                    }
                  : null,
            ),
            SwitchListTile(
              value: schedulerSettings.restDaysEnabled,
              title: const Text('Pihenőnap figyelése'),
              subtitle: const Text(
                'Kötelező kihagyást vesz figyelembe két munkanap között.',
              ),
              onChanged: schedulerSettings.fairnessEnabled
                  ? (value) async {
                      await ref
                          .read(schedulerSettingsProvider.notifier)
                          .setRestDaysEnabled(value);
                    }
                  : null,
            ),
            SwitchListTile(
              value: schedulerSettings.workstationPriorityEnabled,
              title: const Text('Állomás prioritás figyelése'),
              subtitle: const Text('A fontosabb állomásokat tölti fel előbb.'),
              onChanged: schedulerSettings.fairnessEnabled
                  ? (value) async {
                      await ref
                          .read(schedulerSettingsProvider.notifier)
                          .setWorkstationPriorityEnabled(value);
                    }
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
