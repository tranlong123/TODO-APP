/// Trạng thái của task. Lưu Firestore dưới dạng chuỗi [name].
enum TaskStatus {
  todo,
  inProgress,
  done;

  static TaskStatus fromName(String? value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskStatus.todo,
    );
  }

  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'Cần làm';
      case TaskStatus.inProgress:
        return 'Đang làm';
      case TaskStatus.done:
        return 'Hoàn thành';
    }
  }
}
