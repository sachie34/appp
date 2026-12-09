import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../models/drill.dart';
import '../services/drill_repository.dart';

/// Application state container managing drills, offline status, filters,
/// saved routine IDs, and persisted user settings.
class DrillProvider extends ChangeNotifier {
  static const String compactModeKey = 'compactMode';

  final DrillRepository _repository;
  final Box<dynamic> _savedRoutineBox;
  final Box<dynamic> _settingsBox;

  bool _isLoading = false;
  List<Drill> _drills = const <Drill>[];
  bool _isOffline = false;
  DateTime? _lastSync;
  String? _error;
  final Set<int> _savedIds = <int>{};
  bool _compactMode = false;

  String _searchQuery = '';
  int? _selectedTrack;

  DrillProvider({
    required DrillRepository repository,
    required Box<dynamic> savedRoutineBox,
    required Box<dynamic> settingsBox,
  })  : _repository = repository,
        _savedRoutineBox = savedRoutineBox,
        _settingsBox = settingsBox {
    _restorePersistedState();
  }

  /// Reads saved drill IDs and settings flags from Hive on startup.
  void _restorePersistedState() {
    _savedIds.clear();
    for (final dynamic key in _savedRoutineBox.keys) {
      if (key is int && _savedRoutineBox.get(key) == true) {
        _savedIds.add(key);
      }
    }

    final dynamic storedCompact = _settingsBox.get(compactModeKey);
    _compactMode = storedCompact is bool ? storedCompact : false;
  }

  // --- Public State Getters ---

  bool get isLoading => _isLoading;
  List<Drill> get drills => List<Drill>.unmodifiable(_drills);
  bool get isOffline => _isOffline;
  DateTime? get lastSync => _lastSync;
  String? get error => _error;
  Set<int> get savedIds => Set<int>.unmodifiable(_savedIds);
  bool get compactMode => _compactMode;
  String get searchQuery => _searchQuery;
  int? get selectedTrack => _selectedTrack;

  /// Returns all drills filtered by the active search query (title, body, or ID)
  /// and selected Routine Track (`1`–`10`, or `null` for All).
  List<Drill> get filteredDrills {
    final String query = _searchQuery.trim().toLowerCase();

    return _drills.where((Drill drill) {
      if (_selectedTrack != null && drill.userId != _selectedTrack) {
        return false;
      }

      if (query.isEmpty) {
        return true;
      }

      final bool matchesId = drill.id.toString().contains(query);
      final bool matchesTitle = drill.title.toLowerCase().contains(query);
      final bool matchesBody = drill.body.toLowerCase().contains(query);
      return matchesId || matchesTitle || matchesBody;
    }).toList(growable: false);
  }

  /// Returns the subset of loaded drills currently saved in the user's routine.
  List<Drill> get savedDrills {
    return _drills
        .where((Drill drill) => _savedIds.contains(drill.id))
        .toList(growable: false);
  }

  // --- Actions ---

  /// Fetches drills from the repository (network first, Hive cache fallback).
  Future<void> loadDrills({bool showLoadingIndicator = true}) async {
    if (showLoadingIndicator) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    } else {
      _error = null;
    }

    try {
      final DrillFetchResult result = await _repository.fetchDrills();
      _drills = result.drills;
      _isOffline = result.isOffline;
      _lastSync = result.lastSync;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retries loading drills after an error state.
  Future<void> retry() => loadDrills(showLoadingIndicator: true);

  /// Updates the active search filter and notifies listeners.
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// Updates the active Routine Track filter (`1`–`10`, or `null` for All).
  void setSelectedTrack(int? track) {
    if (_selectedTrack == track) return;
    _selectedTrack = track;
    notifyListeners();
  }

  /// Resets both search and Routine Track filters.
  void clearFilters() {
    _searchQuery = '';
    _selectedTrack = null;
    notifyListeners();
  }

  /// Returns whether a drill [id] is bookmarked in `saved_routine`.
  bool isSaved(int id) => _savedIds.contains(id);

  /// Toggles bookmark state for a drill [id] and persists to `saved_routine`.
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

  /// Persists compact card display mode to the `settings` Hive box.
  Future<void> setCompactMode(bool value) async {
    if (_compactMode == value) return;
    _compactMode = value;
    await _settingsBox.put(compactModeKey, value);
    notifyListeners();
  }

  /// Clears cached API payload from `drills_cache` in Hive.
  Future<void> clearCache() async {
    await _repository.clearCache();
    _lastSync = null;
    notifyListeners();
  }
}
