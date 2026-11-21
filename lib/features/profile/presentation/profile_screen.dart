import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/state/app_providers.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/next_up_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/trip_row.dart';
import '../../trips/domain/trip_backup.dart';
import '../../trips/presentation/trips_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userStateProvider).user;
    final settings = ref.watch(settingsStateProvider);
    final trips = ref.watch(tripsStateProvider).trips;
    final savedCountries = ref.watch(placesStateProvider).favoriteNames.length;
    final packedCount = trips.fold<int>(
      0,
      (total, trip) =>
          total + trip.packingItems.where((item) => item.isDone).length,
    );
    final upcomingTrips = trips.where((trip) => trip.isUpcoming).toList()
      ..sort((first, second) => first.startDate.compareTo(second.startDate));
    final nextTrip = upcomingTrips.firstOrNull;
    final theme = Theme.of(context);

    return AdaptiveScaffold(
      selectedIndex: 3,
      onDestinationSelected: (index) => navigateToMainSection(context, index),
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
                              user.isGuest
                                  ? 'Guest mode'
                                  : user.isRemote
                                  ? 'Synced account'
                                  : 'Local account',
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
                if (user.isGuest) ...[
                  const SizedBox(height: 12),
                  Material(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.auth,
                        arguments: true,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.cloud_sync_rounded,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sign in to sync your trips',
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Create an account to keep your plans in the cloud.',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 600 ? 3 : 2;
                    final width =
                        (constraints.maxWidth - (columns - 1) * 10) / columns;
                    return Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        SizedBox(
                          width: width,
                          child: StatTile(
                            icon: Icons.luggage_outlined,
                            label: 'Trips',
                            value: '${trips.length}',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: StatTile(
                            icon: Icons.public_rounded,
                            label: 'Countries',
                            value: '$savedCountries',
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: StatTile(
                            icon: Icons.check_circle_outline_rounded,
                            label: 'Packed',
                            value: '$packedCount',
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (nextTrip != null) ...[
                  const SizedBox(height: 22),
                  const SectionTitle(title: 'Next up'),
                  const SizedBox(height: 10),
                  NextUpCard(
                    trip: nextTrip,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.tripDetails,
                      arguments: TripDetailsArguments(trip: nextTrip),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TripRow(
                    trip: nextTrip,
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.tripDetails,
                      arguments: TripDetailsArguments(trip: nextTrip),
                    ),
                  ),
                ],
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
                Wrap(
                  spacing: 8,
                  children: ['USD', 'EUR', 'KZT'].map((currency) {
                    return ChoiceChip(
                      label: Text(currency),
                      selected: settings.currency == currency,
                      onSelected: (_) =>
                          ref.read(settingsStateProvider).setCurrency(currency),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                Text('Your data', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Trips and checklist items are stored on this device.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Preview and export JSON',
                  style: AppButtonStyle.secondary,
                  icon: Icons.data_object_rounded,
                  onPressed: () => _showExportPreview(context, ref),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Import a JSON backup',
                  style: AppButtonStyle.secondary,
                  icon: Icons.upload_file_rounded,
                  onPressed: () => _importTrips(context, ref),
                ),
                const SizedBox(height: 28),
                AppButton(
                  label: 'State lab',
                  style: AppButtonStyle.secondary,
                  icon: Icons.science_outlined,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.stateLab),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Keys lab',
                  style: AppButtonStyle.secondary,
                  icon: Icons.key_rounded,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.keysLab),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Streams lab',
                  style: AppButtonStyle.secondary,
                  icon: Icons.account_tree_rounded,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.streamsLab),
                ),
                const SizedBox(height: 14),
                TextButton.icon(
                  onPressed: () async {
                    final users = ref.read(userStateProvider);
                    final navigator = Navigator.of(context);
                    final shouldSignOut = await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('Sign out?'),
                        content: Text(
                          user.isGuest ? 'Your trips stay on this device.' : 'You can sign in again to access your saved plans.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            style: TextButton.styleFrom(
                              foregroundColor: theme.colorScheme.error,
                            ),
                            child: const Text('Sign out'),
                          ),
                        ],
                      ),
                    );
                    if (shouldSignOut != true || !context.mounted) return;
                    await users.signOut();
                    if (!context.mounted) return;
                    navigator.pushNamedAndRemoveUntil(
                      AppRoutes.auth,
                      (route) => false,
                    );
                  },
                  icon: Icon(
                    Icons.logout_rounded,
                    color: theme.colorScheme.error,
                  ),
                  label: const Text('Sign out'),
                  style: TextButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'TripMate · ${ref.watch(appVersionProvider)}',
                    style: theme.textTheme.labelMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showExportPreview(BuildContext context, WidgetRef ref) async {
  final trips = ref.read(tripsStateProvider);
  final messenger = ScaffoldMessenger.of(context);
  final now = DateTime.now();
  final content = {
    'schemaVersion': 1,
    'exportedAt': now.toIso8601String(),
    'trips': trips.trips.map((trip) => trip.toJson()).toList(),
  };
  final json = const JsonEncoder.withIndent('  ').convert(content);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: AppSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Export trips',
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Copy this backup or save a JSON file to this device.',
              style: Theme.of(sheetContext).textTheme.bodyMedium,
            ),
            const SizedBox(height: 14),
            Container(
              height: MediaQuery.sizeOf(sheetContext).height * 0.34,
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(sheetContext)
                    .colorScheme
                    .surfaceContainerHighest,
                borderRadius: BorderRadius.circular(18),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  json,
                  style: Theme.of(sheetContext).textTheme.bodySmall
                      ?.copyWith(fontFamily: 'monospace'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Copy JSON',
              icon: Icons.copy_rounded,
              onPressed: () async {
                final sheetNavigator = Navigator.of(sheetContext);
                await Clipboard.setData(ClipboardData(text: json));
                if (!context.mounted || !sheetContext.mounted) return;
                sheetNavigator.pop();
                messenger.showSnackBar(
                  const SnackBar(content: Text('Trip backup copied.')),
                );
              },
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Save JSON file',
              style: AppButtonStyle.secondary,
              icon: Icons.download_rounded,
              onPressed: () async {
                final sheetNavigator = Navigator.of(sheetContext);
                if (!sheetContext.mounted || !context.mounted) return;
                sheetNavigator.pop();
                await _saveTripFile(context, trips, messenger);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _saveTripFile(
  BuildContext context,
  TripsProvider trips,
  ScaffoldMessengerState messenger,
) async {
  try {
    final path = await trips.exportBackup();
    if (!context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text('Backup saved: $path')));
  } on Object catch (error) {
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Couldn’t export trips: $error')),
    );
  }
}

Future<void> _importTrips(BuildContext context, WidgetRef ref) async {
  final trips = ref.read(tripsStateProvider);
  final messenger = ScaffoldMessenger.of(context);
  List<TripBackup> backups;
  try {
    backups = await trips.listBackups();
  } on Object catch (error) {
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Couldn’t find backups: $error')),
    );
    return;
  }
  if (!context.mounted) return;
  if (backups.isEmpty) {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('No backups found'),
        content: const Text(
          'Export a backup first. TripMate JSON files are stored in the app’s Documents folder.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
    return;
  }

  final selected = await showDialog<TripBackup>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: const Text('Choose a backup'),
      children: backups
          .map(
            (backup) => SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, backup),
              child: Text(backup.name),
            ),
          )
          .toList(),
    ),
  );
  if (!context.mounted || selected == null) return;

  try {
    final imported = await trips.importBackup(selected.path);
    if (!context.mounted) return;
    final shouldReplace = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Replace current trips?'),
        content: Text(
          'This backup contains ${imported.length} trips. It will replace '
          'the ${trips.trips.length} trips on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Replace trips'),
          ),
        ],
      ),
    );
    if (shouldReplace != true || !context.mounted) return;
    await trips.replaceTrips(imported);
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Imported ${imported.length} trips')),
    );
  } on Object catch (error) {
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Couldn’t import this backup: $error')),
    );
  }
}

class _ThemeChoice extends ConsumerWidget {
  const _ThemeChoice({
    required this.label,
    required this.mode,
    required this.selectedMode,
  });

  final String label;
  final ThemeMode mode;
  final ThemeMode selectedMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ChoiceChip(
      label: Text(label),
      selected: mode == selectedMode,
      onSelected: (_) => ref.read(settingsStateProvider).setThemeMode(mode),
    );
  }
}
