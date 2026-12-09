import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/drill.dart';
import '../providers/drill_provider.dart';
import '../widgets/drill_card.dart';
import '../widgets/offline_banner.dart';
import 'drill_detail_screen.dart';

/// Main catalog screen displaying workout drills with search, Routine Track
/// filtering (`1`–`10` + All), pull-to-refresh, and offline banner support.
class DrillListScreen extends StatefulWidget {
  const DrillListScreen({super.key});

  @override
  State<DrillListScreen> createState() => _DrillListScreenState();
}

class _DrillListScreenState extends State<DrillListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('GymBench Drills'),
      ),
      body: Consumer<DrillProvider>(
        builder: (BuildContext context, DrillProvider provider, _) {
          // Keep controller in sync if filters were reset externally.
          if (_searchController.text != provider.searchQuery) {
            _searchController.text = provider.searchQuery;
            _searchController.selection = TextSelection.fromPosition(
              TextPosition(offset: _searchController.text.length),
            );
          }

          if (provider.isLoading && provider.drills.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading workout drills...'),
                ],
              ),
            );
          }

          if (provider.error != null && provider.drills.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.cloud_off_rounded,
                      size: 56,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Could Not Load Drills',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.error!,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => provider.retry(),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final List<Drill> visibleDrills = provider.filteredDrills;

          return Column(
            children: <Widget>[
              if (provider.isOffline)
                OfflineBanner(lastSync: provider.lastSync),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: provider.setSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search by drill name, notes, or #ID...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: 11,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    if (index == 0) {
                      final bool selected = provider.selectedTrack == null;
                      return FilterChip(
                        label: const Text('All'),
                        selected: selected,
                        onSelected: (_) => provider.setSelectedTrack(null),
                      );
                    }
                    final int track = index;
                    final bool selected = provider.selectedTrack == track;
                    return FilterChip(
                      label: Text('Track $track'),
                      selected: selected,
                      onSelected: (_) => provider.setSelectedTrack(
                        selected ? null : track,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      provider.loadDrills(showLoadingIndicator: false),
                  child: visibleDrills.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: <Widget>[
                            const SizedBox(height: 80),
                            Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No drills match your current filter.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  provider.clearFilters();
                                },
                                child: const Text('Reset Filters'),
                              ),
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(top: 4, bottom: 16),
                          itemCount: visibleDrills.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Drill drill = visibleDrills[index];
                            return DrillCard(
                              drill: drill,
                              isSaved: provider.isSaved(drill.id),
                              compact: provider.compactMode,
                              onTap: () => _openDetail(context, drill),
                              onToggleSaved: () =>
                                  provider.toggleSaved(drill.id),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
