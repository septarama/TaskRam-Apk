import 'package:hive/hive.dart';
import '../models/task.dart';

class TaskService {
  static const boxName = 'tasks';

  static Box<Task> get _box => Hive.box<Task>(boxName);

  static Future<void> add(Task task) async {
    await _box.add(task);
  }

  static Future<void> updateTask(
    Task task, {
    String? title,
    String? desc,
    int? priority,
    bool? isDone,
  }) async {
    if (title != null) task.title = title;
    if (desc != null) task.description = desc;
    if (priority != null) task.priority = priority;
    if (isDone != null) task.isDone = isDone;
    await task.save();
  }

  static Future<void> delete(Task task) async {
    await task.delete();
  }
}
