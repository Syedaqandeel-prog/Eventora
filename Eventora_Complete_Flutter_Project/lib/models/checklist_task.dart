class ChecklistTask {
  ChecklistTask({required this.id, required this.title, this.done = false});

  final String id;
  String title;
  bool done;

  Map<String, dynamic> toJson() => {'id': id, 'title': title, 'done': done};

  factory ChecklistTask.fromJson(Map<String, dynamic> j) => ChecklistTask(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        done: j['done'] as bool? ?? false,
      );
}
