import 'package:hive/hive.dart';

class Task extends HiveObject {
  String title;
  String description;
  bool isDone;
  int priority; // 1=Low, 2=Medium, 3=High
  DateTime createdAt;

  Task({
    required this.title,
    required this.description,
    this.isDone = false,
    this.priority = 2,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  String get priorityLabel {
    switch (priority) {
      case 1:
        return 'Low';
      case 2:
        return 'Medium';
      case 3:
        return 'High';
      default:
        return 'Medium';
    }
  }
}

/// Hive adapter manual (tanpa generator)
class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 1;

  @override
  Task read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }

    return Task(
      title: (fields[0] ?? '') as String,
      description: (fields[1] ?? '') as String,
      isDone: (fields[2] ?? false) as bool,
      priority: (fields[3] ?? 2) as int,
      createdAt: (fields[4] ?? DateTime.now()) as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(5) // jumlah field
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.description)
      ..writeByte(2)
      ..write(obj.isDone)
      ..writeByte(3)
      ..write(obj.priority)
      ..writeByte(4)
      ..write(obj.createdAt);
  }
}
