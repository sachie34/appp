import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bench/services/drill_repository.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory tempDir;
  late Box<dynamic> cacheBox;

  const String samplePayload = '''
[
  {
    "userId": 1,
    "id": 1,
    "title": "Barbell Bench Press",
    "body": "4 sets of 8 reps with 2-second pause on chest."
  },
  {
    "userId": 2,
    "id": 11,
    "title": "Romanian Deadlift",
    "body": "3 sets of 10 reps focusing on hamstring stretch."
  }
]
''';

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('gym_bench_repo_test_');
    Hive.init(tempDir.path);
    cacheBox = await Hive.openBox<dynamic>('drills_cache_test');
  });

  tearDown(() async {
    await cacheBox.close();
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('DrillRepository', () {
    test('(a) online fetch parses all drills and writes raw JSON + timestamp to cache', () async {
      final MockClient mockClient = MockClient((http.Request request) async {
        expect(request.url.toString(), DrillRepository.endpoint);
        return http.Response(samplePayload, 200);
      });

      final DrillRepository repository = DrillRepository(
        client: mockClient,
        cacheBox: cacheBox,
      );

      final DrillFetchResult result = await repository.fetchDrills();

      expect(result.isOffline, isFalse);
      expect(result.lastSync, isNotNull);
      expect(result.drills.length, 2);
      expect(result.drills.first.id, 1);
      expect(result.drills.first.title, 'Barbell Bench Press');
      expect(result.drills.last.id, 11);

      final dynamic stored = cacheBox.get(DrillRepository.cacheKey);
      expect(stored, isA<Map<dynamic, dynamic>>());
      final Map<dynamic, dynamic> storedMap = stored as Map<dynamic, dynamic>;
      expect(storedMap['rawJson'], samplePayload);
      expect(DateTime.tryParse(storedMap['savedAt'] as String), isNotNull);
    });

    test('(b) network or HTTP failure falls back to cached drills with isOffline=true', () async {
      final DateTime cachedTime = DateTime.utc(2026, 12, 9, 8, 30);
      await cacheBox.put(DrillRepository.cacheKey, <String, dynamic>{
        'rawJson': samplePayload,
        'savedAt': cachedTime.toIso8601String(),
      });

      final MockClient failingClient = MockClient((http.Request request) async {
        return http.Response('Service Unavailable', 503);
      });

      final DrillRepository repository = DrillRepository(
        client: failingClient,
        cacheBox: cacheBox,
      );

      final DrillFetchResult result = await repository.fetchDrills();

      expect(result.isOffline, isTrue);
      expect(result.lastSync, cachedTime);
      expect(result.drills.length, 2);
      expect(result.drills.first.drillNumberLabel, 'Drill #1');
    });

    test('(c) failure with no valid cache throws DrillRepositoryException', () async {
      final MockClient throwingClient = MockClient((http.Request request) async {
        throw const SocketException('No internet connection');
      });

      final DrillRepository repository = DrillRepository(
        client: throwingClient,
        cacheBox: cacheBox,
      );

      expect(
        () => repository.fetchDrills(),
        throwsA(isA<DrillRepositoryException>()),
      );
    });

    test('clearCache removes cached payload so subsequent failure throws', () async {
      await cacheBox.put(DrillRepository.cacheKey, <String, dynamic>{
        'rawJson': jsonEncode(<Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'userId': 1,
            'title': 'Push-Up',
            'body': '3 sets to technical failure.',
          },
        ]),
        'savedAt': DateTime.now().toUtc().toIso8601String(),
      });

      final MockClient failingClient = MockClient((http.Request request) async {
        throw const SocketException('Offline');
      });

      final DrillRepository repository = DrillRepository(
        client: failingClient,
        cacheBox: cacheBox,
      );

      await repository.clearCache();
      expect(cacheBox.get(DrillRepository.cacheKey), isNull);

      expect(
        () => repository.fetchDrills(),
        throwsA(isA<DrillRepositoryException>()),
      );
    });
  });
}
