import '../../../../core/utils/json.dart';
import '../../domain/entities/library_doc.dart';

class LibraryDocModel {
  static LibraryDoc fromJson(Map<String, dynamic> j) => LibraryDoc(
        id: (pick<num>(j, ['id']) ?? 0).toInt(),
        title: pick<String>(j, ['title']) ?? '',
        category: pick<String>(j, ['category_name', 'category']) ?? 'Boshqa',
        body: pick<String>(j, ['body', 'text']),
        version: (pick<num>(j, ['version']) ?? 1).toInt(),
        requiresAck: j['requires_ack'] == true,
        acknowledged: j['acknowledged'] == true,
      );
}
