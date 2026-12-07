/// Indicateurs d'activité de `/user/stats` (champ `activity`, API 2026-12).
///
/// Absent d'une ancienne API → [ReadingActivityDto.empty] : l'écran reste
/// utilisable, les cartes affichent simplement 0.
class ReadingActivityDto {
  final int chaptersLast7Days;
  final int chaptersLast30Days;
  final int chaptersThisMonth;
  final int chaptersPreviousMonth;
  final int activeDaysLast30;
  final int currentStreakDays;
  final int longestStreakDays;
  final double averagePerActiveDay;

  const ReadingActivityDto({
    this.chaptersLast7Days = 0,
    this.chaptersLast30Days = 0,
    this.chaptersThisMonth = 0,
    this.chaptersPreviousMonth = 0,
    this.activeDaysLast30 = 0,
    this.currentStreakDays = 0,
    this.longestStreakDays = 0,
    this.averagePerActiveDay = 0,
  });

  static const ReadingActivityDto empty = ReadingActivityDto();

  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  factory ReadingActivityDto.fromJson(Map<String, dynamic>? json) {
    if (json == null) return empty;
    return ReadingActivityDto(
      chaptersLast7Days: _int(json['chaptersLast7Days']),
      chaptersLast30Days: _int(json['chaptersLast30Days']),
      chaptersThisMonth: _int(json['chaptersThisMonth']),
      chaptersPreviousMonth: _int(json['chaptersPreviousMonth']),
      activeDaysLast30: _int(json['activeDaysLast30']),
      currentStreakDays: _int(json['currentStreakDays']),
      longestStreakDays: _int(json['longestStreakDays']),
      averagePerActiveDay:
          (json['averagePerActiveDay'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'chaptersLast7Days': chaptersLast7Days,
    'chaptersLast30Days': chaptersLast30Days,
    'chaptersThisMonth': chaptersThisMonth,
    'chaptersPreviousMonth': chaptersPreviousMonth,
    'activeDaysLast30': activeDaysLast30,
    'currentStreakDays': currentStreakDays,
    'longestStreakDays': longestStreakDays,
    'averagePerActiveDay': averagePerActiveDay,
  };
}

/// Série parmi les plus lues (`topSeries`, sessions du journal).
class TopSeriesDto {
  final int muId;
  final String title;
  final String? coverUrl;
  final int chaptersRead;
  final DateTime? lastReadAt;

  const TopSeriesDto({
    required this.muId,
    required this.title,
    required this.coverUrl,
    required this.chaptersRead,
    required this.lastReadAt,
  });

  factory TopSeriesDto.fromJson(Map<String, dynamic> json) => TopSeriesDto(
    muId:
        (json['muId'] as num?)?.toInt() ?? int.tryParse('${json['muId']}') ?? 0,
    title: json['title'] as String? ?? '',
    coverUrl: json['coverUrl'] as String?,
    chaptersRead: (json['chaptersRead'] as num?)?.toInt() ?? 0,
    lastReadAt: DateTime.tryParse(json['lastReadAt'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'muId': muId,
    'title': title,
    'coverUrl': coverUrl,
    'chaptersRead': chaptersRead,
    'lastReadAt': lastReadAt?.toIso8601String(),
  };
}
