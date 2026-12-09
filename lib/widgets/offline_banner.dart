import 'package:flutter/material.dart';

/// Reusable banner displayed above cached drills when operating offline.
class OfflineBanner extends StatelessWidget {
  final DateTime? lastSync;

  const OfflineBanner({
    super.key,
    required this.lastSync,
  });

  String _formatTimestamp(DateTime? timestamp) {
    if (timestamp == null) {
      return 'Unknown sync time';
    }
    final DateTime local = timestamp.toLocal();
    final String year = local.year.toString().padLeft(4, '0');
    final String month = local.month.toString().padLeft(2, '0');
    final String day = local.day.toString().padLeft(2, '0');
    final String hour = local.hour.toString().padLeft(2, '0');
    final String minute = local.minute.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: <Widget>[
            Icon(
              Icons.wifi_off_rounded,
              size: 20,
              color: colors.onTertiaryContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Offline — showing cached drills (Last sync: ${_formatTimestamp(lastSync)})',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onTertiaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
