import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/drill.dart';
import '../services/drill_repository.dart';

/// Shared application state managing drill fetching, offline sync status,
/// search/track filtering, bookmarked routine IDs, and compact card settings.
class DrillProvider extends ChangeNotifier {
  DrillProvider({
    DrillRepository? repository,
    Box<dynamic>? savedRoutineBox,
    Box<dynamic>? settingsBox,
  })  : _repository = repository ?? DrillRepository(),
        _savedRoutineBox =
            savedRoutineBox ?? Hive.box<dynamic>('saved_routine'),
        _settingsBox = settingsBox ?? Hive.box<dynamic>('settings') {
    _hydrateFromHive();
  }

  static const String compactModeKey = 'compactMode';

  final DrillRepository _repository;
  final Box<dynamic> _savedRoutineBox;
  final Box<dynamic> _settingsBox;

  List<Drill> _drills = <Drill>[];
  bool _isLoading = false;
  bool _isOffline = false;
  DateTime? _lastSync;
  String? _error;
  Set<int> _savedIds = <int>{};
  bool _compactMode = false;
  String _searchQuery = '';
  int? _selectedTrack;

  List<Drill> get drills => List<Drill>.unmodifiable(_drills);
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  DateTime? get lastSync => _lastSync;
  String? get error => _error;
  Set<int> get savedIds => Set<int>.unmodifiable(_savedIds);
  bool get compactMode => _compactMode;
  String get searchQuery => _searchQuery;
  int? get selectedTrack => _selectedTrack;

  /// Drills filtered by active Routine Track (1-10) and search query.
  List<Drill> get filteredDrills {
    return _drills.where((Drill drill) {
      final matchesTrack =
          _selectedTrack == null || drill.userId == _selectedTrack;
      final matchesSearch = drill.matchesQuery(_searchQuery);
      return matchesTrack && matchesSearch;
    }).toList();
  }

  /// Bookmarked drills ordered by drill number.
  List<Drill> get savedDrills {
    return _drills.where((Drill drill) => _savedIds.contains(drill.id)).toList();
  }

  /// Returns true when [id] is bookmarked in `saved_routine`.
  bool isSaved(int id) => _savedIds.contains(id);

  void _hydrateFromHive() {
    _compactMode = _settingsBox.get(compactModeKey, defaultValue: false) == true;
    _lastSync = _repository.getCachedTimestamp();

    final restoredIds = <int>{};
    for (final dynamic key in _savedRoutineBox.keys) {
      if (_savedRoutineBox.get(key) == true) {
        final parsedId = key is int ? key : int.tryParse(key.toString());
        if (parsedId != null) {
          restoredIds.add(parsedId);
        }
      }
    }
    _savedIds = restoredIds;
  }

  /// Loads drills from API or falls back to Hive cache. Used on launch,
  /// pull-to-refresh, and Retry actions.
  Future<void> loadDrills() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repository.fetchDrills();
      _drills = result.drills;
      _isOffline = result.isOffline;
      _lastSync = result.savedAt ?? _lastSync;
      _error = null;
    } catch (e) {
      _isOffline = false;
      final rawMessage = e.toString().replaceFirst('Exception: ', '');
      _error = rawMessage.isEmpty
          ? 'No internet connection and no saved drill cache available.'
          : rawMessage;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alias for [loadDrills] when triggered from an error state Retry button.
  Future<void> retry() => loadDrills();

  /// Updates the search text and notifies listeners.
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Updates the selected Routine Track (1-10) or `null` for all tracks.
  void setSelectedTrack(int? track) {
    _selectedTrack = track;
    notifyListeners();
  }

  /// Adds or removes [id] in the `saved_routine` Hive box.
  Future<void> toggleSaved(int id) async {
    if (_savedIds.contains(id)) {
      _savedIds.remove(id);
      await _savedRoutineBox.delete(id);
    } else {
      _savedIds.add(id);
      await _savedRoutineBox.put(id, true);
    }
    notifyListeners();
  }

  /// Updates the compact card preference and persists it to `settings`.
  Future<void> setCompactMode(bool value) async {
    _compactMode = value;
    await _settingsBox.put(compactModeKey, value);
    notifyListeners();
  }

  /// Clears cached API JSON from `drills_cache`.
  Future<void> clearCache() async {
    await _repository.clearCache();
    _lastSync = null;
    notifyListeners();
  }
}
