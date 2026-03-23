import 'package:isar/isar.dart';

part 'note_node.g.dart';

enum NodeType {
  text,
  task,
  journal,
  goal,
}

@collection
class NoteNode {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  late String title;
  late String content;

  @Enumerated(EnumType.ordinal)
  late NodeType type;

  late double x;
  late double y;
  
  // Stored as ARGB int
  int color = 0xFFFFFFFF;

  late List<String> tags;

  // New Specialized Features
  DateTime? deadline;
  double progress = 0.0; // 0.0 to 1.0
  int? priority; // 0: Low, 1: Medium, 2: High
  String? mood;
  bool isCompleted = false;
  
  // Checklist Support (Multi-Task)
  List<String> checklist = [];
  List<bool> checklistCompleted = [];

  late DateTime createdAt;
  late DateTime updatedAt;

  bool isExpanded = true;
  bool isFavorite = false;
}
