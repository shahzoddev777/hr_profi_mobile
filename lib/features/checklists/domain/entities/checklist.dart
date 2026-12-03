class ChecklistItem {
  final int id;
  final String text;
  bool done;
  ChecklistItem({required this.id, required this.text, this.done = false});
}

class Checklist {
  final int id;
  final String title;
  final String period;
  final List<ChecklistItem> items;
  bool submitted;

  Checklist(
      {required this.id,
      required this.title,
      required this.period,
      required this.items,
      this.submitted = false});

  int get doneCount => items.where((e) => e.done).length;
  double get progress => items.isEmpty ? 0 : doneCount / items.length;
}
