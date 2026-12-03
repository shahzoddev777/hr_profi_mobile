class LibraryDoc {
  final int id;
  final String title;
  final String category;
  final String? body;
  final int version;
  final bool requiresAck;
  final bool acknowledged;

  const LibraryDoc({
    required this.id,
    required this.title,
    required this.category,
    this.body,
    this.version = 1,
    this.requiresAck = false,
    this.acknowledged = false,
  });

  LibraryDoc ack() => LibraryDoc(
        id: id,
        title: title,
        category: category,
        body: body,
        version: version,
        requiresAck: requiresAck,
        acknowledged: true,
      );
}
