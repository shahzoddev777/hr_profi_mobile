import '../../../../core/utils/json.dart';
import '../../domain/entities/checklist.dart';

class ChecklistModel {
  static ChecklistItem itemFromJson(Map<String, dynamic> j) => ChecklistItem(
      id: (pick<num>(j, ['id']) ?? 0).toInt(),
      text: pick<String>(j, ['text', 'title']) ?? '',
      done: j['done'] == true);

  static Checklist fromJson(Map<String, dynamic> j) => Checklist(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        title: pick<String>(j, ['title', 'name']) ?? '',
        period: pick<String>(j, ['period']) == 'weekly' ? 'Haftalik' : 'Kunlik',
        items: ((j['items'] as List?) ?? const [])
            .map((e) => itemFromJson(asJsonMap(e)))
            .toList(),
        submitted: j['submitted'] == true,
      );
}
