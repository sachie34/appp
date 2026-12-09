import 'package:flutter/material.dart';

import '../models/drill.dart';

/// Reusable reference card displaying a [Drill] item in either standard or
/// compact layout mode.
class DrillCard extends StatelessWidget {
  final Drill drill;
  final bool isSaved;
  final bool compact;
  final VoidCallback onTap;
  final VoidCallback? onToggleSaved;

  const DrillCard({
    super.key,
    required this.drill,
    required this.isSaved,
    required this.compact,
    required this.onTap,
    this.onToggleSaved,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Card(
      margin: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: compact ? 4 : 6,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      drill.drillNumberLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      drill.routineTrackLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (onToggleSaved != null)
                    IconButton(
                      onPressed: onToggleSaved,
                      tooltip: isSaved ? 'Remove from Routine' : 'Save to Routine',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        isSaved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: isSaved ? colors.primary : colors.outline,
                      ),
                    )
                  else if (isSaved)
                    Icon(
                      Icons.bookmark_rounded,
                      size: 20,
                      color: colors.primary,
                    ),
                ],
              ),
              SizedBox(height: compact ? 6 : 10),
              Text(
                drill.title,
                maxLines: compact ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: (compact
                        ? theme.textTheme.titleSmall
                        : theme.textTheme.titleMedium)
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              if (!compact) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  drill.body.replaceAll('\n', ' '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
