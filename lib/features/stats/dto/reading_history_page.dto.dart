/// Une page de `GET /user/stats/history` (historique complet, API 2026-12).
class ReadingHistoryPageDto {
  final List<ReadingHistoryItemDto> items;

  /// Curseur de la page suivante ; `null` = fin de l'historique.
  final String? nextCursor;

  const ReadingHistoryPageDto({required this.items, this.nextCursor});

  factory ReadingHistoryPageDto.fromJson(Object? json) {
    if (json is! Map) return const ReadingHistoryPageDto(items: []);
    final raw = json['items'];
    final cursor = json['nextCursor'];
    return ReadingHistoryPageDto(
      items:
          raw is List
              ? raw
                  .whereType<Map>()
                  .map(
                    (e) => ReadingHistoryItemDto.fromJson(
                      Map<String, dynamic>.from(e),
                    ),
                  )
                  .toList()
              : const [],
      nextCursor: cursor == null ? null : '$cursor',
    );
  }

  Map<String, dynamic> toJson() => {
    'items': items.map((i) => i.toJson()).toList(),
    'nextCursor': nextCursor,
  };
}

/// Un chapitre terminé du journal de lecture.
class ReadingHistoryItemDto {
  /// Identifiant stable de la session (dédoublonnage entre pages).
  final int id;
  final int muId;
  final String mangaTitle;
  final String? coverUrl;
  final num chapterNumber;
  final bool isBonus;
  final DateTime readAt;

  const ReadingHistoryItemDto({
    required this.id,
    required this.muId,
    required this.mangaTitle,
    required this.coverUrl,
    required this.chapterNumber,
    required this.isBonus,
    required this.readAt,
  });

  static int _int(Object? v) =>
      v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

  factory ReadingHistoryItemDto.fromJson(Map<String, dynamic> json) =>
      ReadingHistoryItemDto(
        id: _int(json['id']),
        muId: _int(json['muId']),
        mangaTitle: json['mangaTitle'] as String? ?? '',
        coverUrl: json['coverUrl'] as String?,
        chapterNumber:
            json['chapterNumber'] is num
                ? json['chapterNumber'] as num
                : num.tryParse('${json['chapterNumber']}') ?? 0,
        isBonus: json['isBonus'] as bool? ?? false,
        readAt:
            DateTime.tryParse(json['readAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'muId': muId,
    'mangaTitle': mangaTitle,
    'coverUrl': coverUrl,
    'chapterNumber': chapterNumber,
    'isBonus': isBonus,
    'readAt': readAt.toIso8601String(),
  };

  /// « 247 » plutôt que « 247.0 ».
  String get chapterLabel =>
      chapterNumber == chapterNumber.truncate()
          ? chapterNumber.truncate().toString()
          : chapterNumber.toString();
}
