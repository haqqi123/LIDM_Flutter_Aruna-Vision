class HistoryEntry {
  final String studentName;
  final String topic;
  final int score;
  final String date;

  HistoryEntry({
    required this.studentName,
    required this.topic,
    required this.score,
    required this.date,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      studentName: json['studentName'] as String,
      topic: json['topic'] as String,
      score: json['score'] as int,
      date: json['date'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentName': studentName,
      'topic': topic,
      'score': score,
      'date': date,
    };
  }

  String get formattedDate {
    final parsed = DateTime.tryParse(date);
    if (parsed == null) {
      return date;
    }
    return '${parsed.day}/${parsed.month}/${parsed.year}';
  }
}
