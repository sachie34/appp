import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/drill_provider.dart';
import '../widgets/drill_card.dart';
import 'drill_detail_screen.dart';

/// Combined screen showing the user's Hive-persisted Saved Routine drills and
/// app settings (Compact cards toggle + Clear Cached API Data with confirmation).
class SavedSettingsScreen extends StatelessWidget {
  const SavedSettingsScreen({super.key});

  Future<void> _confirmClearCache(
    BuildContext context,
    DrillProvider provider,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Clear Cached API Data?'),
          content: const Text(
            'This removes the offline drill cache stored on your device. '
            'Your saved routine bookmarks will remain intact.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear Cache'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await provider.clearCache();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cached API data cleared.'),
          ),
        );
      }
    }
  }

  void _openDetail(BuildContext context, Drill drill) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DrillDetailScreen(drill: drill),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved & Settings'),
      ),
      body: Consumer<DrillProvider>(
        builder: (BuildContext context, DrillProvider provider, _) {
          final List<Drill> savedDrills = provider.savedDrills;

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text(
                  'Settings',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colors.primary,
                  ),
                ),
              ),
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      title: const Text('Compact cards'),
                      subtitle: const Text(
                        'Show condensed drill rows without multi-line previews',
                      ),
                      value: provider.compactMode,
                      onChanged: (bool value) => provider.setCompactMode(value),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.delete_sweep_rounded,
                        color: colors.error,
                      ),
                      title: const Text('Clear Cached API Data'),
                      subtitle: const Text(
                        'Delete cached JSON payload from local storage',
                      ),
                      onTap: () => _confirmClearCache(context, provider),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      'Saved Routine',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${savedDrills.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (savedDrills.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 48,
                        color: colors.outline,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No Saved Drills Yet',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Bookmark drills from the Drills list or detail screen '
                        'to build your offline workout routine.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...savedDrills.map(
                  (Drill drill) => DrillCard(
                    drill: drill,
                    isSaved: true,
                    compact: provider.compactMode,
                    onTap: () => _openDetail(context, drill),
                    onToggleSaved: () => provider.toggleSaved(drill.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
