class Goal {
  final String id;
  final String title;
  final String? description;
  final DateTime? targetDate;
  final bool completed;
  final DateTime createdAt;
  final DateTime updatedAt;

  Goal({
    required this.id,
    required this.title,
    this.description,
    this.targetDate,
    this.completed = false,
    required this.createdAt,
    required this.updatedAt,
  });

  Goal copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? targetDate,
    bool? completed,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Goal(
        id: id ?? this.id,
        title: title ?? this.title,
        description: description ?? this.description,
        targetDate: targetDate ?? this.targetDate,
        completed: completed ?? this.completed,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'targetDate': targetDate?.toIso8601String(),
        'completed': completed,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String?,
        targetDate: json['targetDate'] != null ? DateTime.parse(json['targetDate'] as String) : null,
        completed: (json['completed'] as bool?) ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
