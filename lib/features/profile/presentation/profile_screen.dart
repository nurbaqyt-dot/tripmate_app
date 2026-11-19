import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/presentation/user_provider.dart';
import '../../trips/presentation/trips_provider.dart';
import 'settings_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final settings = context.watch<SettingsProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          user.name.isEmpty ? 'A' : user.name[0].toUpperCase(),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: theme.textTheme.titleLarge),
                            Text(user.email, style: theme.textTheme.bodyMedium),
                            const SizedBox(height: 4),
                            Text(
                              user.isGuest ? 'Guest mode' : 'Demo account',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Consumer<TripsProvider>(
                  builder: (context, trips, _) => _ProfileStat(
                    label: 'Trips planned',
                    value: '${trips.trips.length}',
                    icon: Icons.luggage_outlined,
                  ),
                ),
                const SizedBox(height: 24),
                Text('Appearance', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    _ThemeChoice(
                      label: 'System',
                      mode: ThemeMode.system,
                      selectedMode: settings.themeMode,
                    ),
                    _ThemeChoice(
                      label: 'Light',
                      mode: ThemeMode.light,
                      selectedMode: settings.themeMode,
                    ),
                    _ThemeChoice(
                      label: 'Dark',
                      mode: ThemeMode.dark,
                      selectedMode: settings.themeMode,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('Currency', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                Consumer<SettingsProvider>(
                  builder: (context, currentSettings, _) => Wrap(
                    spacing: 8,
                    children: ['USD', 'EUR', 'KZT'].map((currency) {
                      return ChoiceChip(
                        label: Text(currency),
                        selected: currentSettings.currency == currency,
                        onSelected: (_) =>
                            currentSettings.setCurrency(currency),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: 'State lab',
                  style: AppButtonStyle.secondary,
                  icon: Icons.science_outlined,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.stateLab),
                ),
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: () {
                    context.read<UserProvider>().signOut();
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      AppRoutes.auth,
                      (route) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign out'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
          ),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.label,
    required this.mode,
    required this.selectedMode,
  });

  final String label;
  final ThemeMode mode;
  final ThemeMode selectedMode;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: mode == selectedMode,
      onSelected: (_) => context.read<SettingsProvider>().setThemeMode(mode),
    );
  }
}
