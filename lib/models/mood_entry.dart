class MoodEntry {
  final DateTime date; // day precision
  final int mood; // 1-5
  final String? note;

  MoodEntry({required this.date, required this.mood, this.note});

  Map<String, dynamic> toJson() => {
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'mood': mood,
        'note': note,
      };

  factory MoodEntry.fromJson(Map<String, dynamic> json) => MoodEntry(
        date: DateTime.parse(json['date'] as String),
        mood: (json['mood'] as num).toInt(),
        note: json['note'] as String?,
      );
}
