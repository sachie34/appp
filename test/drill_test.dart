import 'package:flutter_test/flutter_test.dart';
import 'package:gym_bench/models/drill.dart';

void main() {
  group('Drill model', () {
    test('fromJson parses valid JSONPlaceholder post and formats labels', () {
      final Map<String, dynamic> json = <String, dynamic>{
        'id': 14,
        'userId': 2,
        'title': '  Incline Dumbbell Press  ',
        'body': '  3 sets of 10 reps with controlled eccentric.\nKeep shoulder blades retracted.  ',
      };

      final Drill drill = Drill.fromJson(json);

      expect(drill.id, 14);
      expect(drill.userId, 2);
      expect(drill.title, 'Incline Dumbbell Press');
      expect(
        drill.body,
        '3 sets of 10 reps with controlled eccentric.\nKeep shoulder blades retracted.',
      );
      expect(drill.drillNumberLabel, 'Drill #14');
      expect(drill.routineTrackLabel, 'Routine Track 2');
    });

    test('toJson serializes all fields cleanly', () {
      const Drill drill = Drill(
        id: 7,
        userId: 1,
        title: 'Barbell Back Squat',
        body: '4 sets x 6 reps at 80% 1RM.',
      );

      final Map<String, dynamic> map = drill.toJson();

      expect(map, <String, dynamic>{
        'id': 7,
        'userId': 1,
        'title': 'Barbell Back Squat',
        'body': '4 sets x 6 reps at 80% 1RM.',
      });
      expect(Drill.fromJson(map), equals(drill));
    });

    test('fromJson throws FormatException on invalid or missing fields', () {
      expect(
        () => Drill.fromJson(<String, dynamic>{
          'id': 0,
          'userId': 1,
          'title': 'Valid Title',
          'body': 'Valid Body',
        }),
        throwsFormatException,
      );

      expect(
        () => Drill.fromJson(<String, dynamic>{
          'id': 1,
          'userId': -3,
          'title': 'Valid Title',
          'body': 'Valid Body',
        }),
        throwsFormatException,
      );

      expect(
        () => Drill.fromJson(<String, dynamic>{
          'id': 1,
          'userId': 1,
          'title': '   ',
          'body': 'Valid Body',
        }),
        throwsFormatException,
      );

      expect(
        () => Drill.fromJson(<String, dynamic>{
          'id': 1,
          'userId': 1,
          'title': 'Valid Title',
          'body': null,
        }),
        throwsFormatException,
      );
    });
  });
}
