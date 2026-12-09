import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/drill_provider.dart';

/// Detail view displaying full drill metadata, training notes, and a persistent
/// routine bookmark toggle.
class DrillDetailScreen extends StatelessWidget {
  final Drill drill;

  const DrillDetailScreen({
    super.key,
    required this.drill,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Consumer<DrillProvider>(
      builder: (BuildContext context, DrillProvider provider, _) {
        final bool isSaved = provider.isSaved(drill.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(drill.drillNumberLabel),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      Chip(
                        avatar: Icon(
                          Icons.fitness_center_rounded,
                          size: 18,
                          color: colors.onPrimaryContainer,
                        ),
                        label: Text(
                          drill.drillNumberLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: colors.primaryContainer,
                        side: BorderSide.none,
                      ),
                      Chip(
                        avatar: Icon(
                          Icons.route_rounded,
                          size: 18,
                          color: colors.onSecondaryContainer,
                        ),
                        label: Text(
                          drill.routineTrackLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onSecondaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: colors.secondaryContainer,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    drill.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Training Notes',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          drill.body,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => provider.toggleSaved(drill.id),
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_remove_rounded
                            : Icons.bookmark_add_rounded,
                      ),
                      label: Text(
                        isSaved ? 'Remove from Routine' : 'Save to Routine',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
