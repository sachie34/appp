import 'dart:async';
import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

import '../models/drill.dart';

/// Result returned by [DrillRepository.fetchDrills], containing the parsed
/// drills, offline status flag, and optional last-sync timestamp.
class DrillFetchResult {
  final List<Drill> drills;
  final bool isOffline;
  final DateTime? lastSync;

  const DrillFetchResult({
    required this.drills,
    required this.isOffline,
    this.lastSync,
  });
}

/// Exception thrown when both remote fetching and local cache fallback fail.
class DrillRepositoryException implements Exception {
  final String message;

  const DrillRepositoryException(this.message);

  @override
  String toString() => message;
}

/// Fetches workout drills from JSONPlaceholder and manages Hive offline cache.
class DrillRepository {
  static const String endpoint = 'https://jsonplaceholder.typicode.com/posts';
  static const String cacheKey = 'latest_posts';
  static const Duration requestTimeout = Duration(seconds: 10);

  final http.Client _client;
  final Box<dynamic> _cacheBox;

  DrillRepository({
    http.Client? client,
    required Box<dynamic> cacheBox,
  })  : _client = client ?? http.Client(),
        _cacheBox = cacheBox;

  /// Fetches drills from the remote API with a 10-second timeout.
  ///
  /// On success, validates and parses all records, persists the raw JSON
  /// response string and ISO-8601 timestamp into `drills_cache`, and returns
  /// [DrillFetchResult] with `isOffline = false`.
  ///
  /// On any failure (network error, timeout, non-200 HTTP status, or malformed
  /// payload), falls back to the latest valid cached entry in `drills_cache`
  /// with `isOffline = true`. Throws [DrillRepositoryException] if no valid
  /// cache exists.
  Future<DrillFetchResult> fetchDrills() async {
    try {
      final http.Response response = await _client
          .get(
            Uri.parse(endpoint),
            headers: const <String, String>{
              'Accept': 'application/json',
            },
          )
          .timeout(requestTimeout);

      if (response.statusCode != 200) {
        throw DrillRepositoryException(
          'Server returned HTTP ${response.statusCode}.',
        );
      }

      final List<Drill> drills = _parseDrills(response.body);
      final DateTime now = DateTime.now().toUtc();

      await _cacheBox.put(cacheKey, <String, dynamic>{
        'rawJson': response.body,
        'savedAt': now.toIso8601String(),
      });

      return DrillFetchResult(
        drills: drills,
        isOffline: false,
        lastSync: now,
      );
    } catch (_) {
      return _loadFromCache();
    }
  }

  /// Reads and validates the cached payload from Hive.
  DrillFetchResult _loadFromCache() {
    final dynamic cached = _cacheBox.get(cacheKey);
    if (cached is Map) {
      final dynamic rawJson = cached['rawJson'];
      final dynamic savedAtRaw = cached['savedAt'];

      if (rawJson is String && rawJson.isNotEmpty) {
        try {
          final List<Drill> drills = _parseDrills(rawJson);
          final DateTime? savedAt = savedAtRaw is String
              ? DateTime.tryParse(savedAtRaw)
              : null;

          return DrillFetchResult(
            drills: drills,
            isOffline: true,
            lastSync: savedAt,
          );
        } catch (_) {
          // Cached payload is corrupted; fall through to user-readable error.
        }
      }
    }

    throw const DrillRepositoryException(
      'Unable to load drills. Check your internet connection and try again.',
    );
  }

  /// Decodes and validates a JSON array string into a complete list of [Drill]s.
  List<Drill> _parseDrills(String rawJson) {
    final dynamic decoded = jsonDecode(rawJson);
    if (decoded is! List) {
      throw const FormatException('Expected a JSON list of drill records.');
    }
    if (decoded.isEmpty) {
      throw const FormatException('Drill payload was empty.');
    }

    return decoded.map<Drill>((dynamic item) {
      if (item is! Map<String, dynamic>) {
        if (item is Map) {
          return Drill.fromJson(Map<String, dynamic>.from(item));
        }
        throw const FormatException('Invalid drill item structure.');
      }
      return Drill.fromJson(item);
    }).toList(growable: false);
  }

  /// Removes cached API data from the `drills_cache` Hive box.
  Future<void> clearCache() async {
    await _cacheBox.delete(cacheKey);
  }
}
