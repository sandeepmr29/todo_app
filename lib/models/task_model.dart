class Task {
  String? id;
  String userId;
  String title;
  String description;
  bool completed;
  List<String> sharedWith;

  Task({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    this.completed = false,
    this.sharedWith = const [],
  });

  // Convert Firestore document to Task
  factory Task.fromMap(Map<String, dynamic> map, String docId) {
    return Task(
      id: docId,
      title: map['title'] ?? '',
      userId: map['userId'] ?? '',
      description: map['description'] ?? '',
      completed: map['completed'] ?? false,
      sharedWith: List<String>.from(map['sharedWith'] ?? []),
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'userId': userId,
      'description': description,
      'completed': completed,
      'sharedWith': sharedWith,
    };
  }


  Task copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    bool? completed,
    List<String>? sharedWith,
  }) {
    return Task(
      id: id ?? this.id,
          userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      completed: completed ?? this.completed,
      sharedWith: sharedWith ?? [],
    );
  }
}

