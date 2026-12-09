/// Domain model representing a single workout drill reference card
/// mapped from a JSONPlaceholder `/posts` record.
class Drill {
  /// Drill number (`1`–`100`), mapped from JSONPlaceholder `id`.
  final int id;

  /// Routine track number (`1`–`10`), mapped from JSONPlaceholder `userId`.
  final int userId;

  /// Drill name, mapped from JSONPlaceholder `title`.
  final String title;

  /// Training notes, mapped from JSONPlaceholder `body`.
  final String body;

  const Drill({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  /// Formatted display label for the drill number (e.g., `"Drill #1"`).
  String get drillNumberLabel => 'Drill #$id';

  /// Formatted display label for the routine track (e.g., `"Routine Track 1"`).
  String get routineTrackLabel => 'Routine Track $userId';

  /// Parses and validates a JSON object into a [Drill] instance.
  ///
  /// Throws a [FormatException] if required fields are missing, invalid, or
  /// out of expected bounds.
  factory Drill.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'];
    final dynamic rawUserId = json['userId'];
    final dynamic rawTitle = json['title'];
    final dynamic rawBody = json['body'];

    if (rawId is! int || rawId <= 0) {
      throw const FormatException('Invalid or missing drill "id".');
    }
    if (rawUserId is! int || rawUserId <= 0) {
      throw const FormatException('Invalid or missing drill "userId".');
    }
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('Invalid or missing drill "title".');
    }
    if (rawBody is! String || rawBody.trim().isEmpty) {
      throw const FormatException('Invalid or missing drill "body".');
    }

    return Drill(
      id: rawId,
      userId: rawUserId,
      title: rawTitle.trim(),
      body: rawBody.trim(),
    );
  }

  /// Serializes this [Drill] back into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'title': title,
      'body': body,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Drill &&
        other.id == id &&
        other.userId == userId &&
        other.title == title &&
        other.body == body;
  }

  @override
  int get hashCode => Object.hash(id, userId, title, body);

  @override
  String toString() =>
      'Drill(id: $id, userId: $userId, title: $title, body: $body)';
}
