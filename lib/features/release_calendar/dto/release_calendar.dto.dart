/// Réponse de `GET /library/release-calendar` (API 2026-12).
///
/// Les dates sont des jours calendaires `YYYY-MM-DD` (sans heure) : elles
/// sont lues en date locale, minuit, pour ne pas glisser d'un jour selon le
/// fuseau.
class ReleaseCalendarDto {
  final DateTime? today;
  final int horizonDays;
  final List<ReleaseCalendarEntryDto> entries;
  final ReleaseCalendarSummaryDto summary;

  const ReleaseCalendarDto({
    this.today,
    this.horizonDays = 14,
    this.entries = const [],
    this.summary = const ReleaseCalendarSummaryDto(),
  });

  factory ReleaseCalendarDto.fromJson(Object? json) {
    if (json is! Map) return const ReleaseCalendarDto();
    final raw = json['entries'];
    final summary = json['summary'];
    return ReleaseCalendarDto(
      today: parseDay(json['today']),
      horizonDays: (json['horizonDays'] as num?)?.toInt() ?? 14,
      entries:
          raw is List
              ? raw
                  .whereType<Map>()
                  .map(
                    (e) => ReleaseCalendarEntryDto.fromJson(
                      Map<String, dynamic>.from(e),
                    ),
                  )
                  .where((e) => e.expectedOn != null)
                  .toList()
              : const [],
      summary:
          summary is Map
              ? ReleaseCalendarSummaryDto.fromJson(
                Map<String, dynamic>.from(summary),
              )
              : const ReleaseCalendarSummaryDto(),
    );
  }

  Map<String, dynamic> toJson() => {
    'today': formatDay(today),
    'horizonDays': horizonDays,
    'entries': entries.map((e) => e.toJson()).toList(),
    'summary': summary.toJson(),
  };

  /// `YYYY-MM-DD` → date locale à minuit ; tout autre format → `null`.
  static DateTime? parseDay(Object? value) {
    final match = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})$',
    ).firstMatch('${value ?? ''}');
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  static String? formatDay(DateTime? day) =>
      day == null
          ? null
          : '${day.year.toString().padLeft(4, '0')}-'
              '${day.month.toString().padLeft(2, '0')}-'
              '${day.day.toString().padLeft(2, '0')}';
}

enum ReleaseConfidence { high, medium, low }

/// Une sortie ESTIMÉE (jamais une date officielle).
class ReleaseCalendarEntryDto {
  final int muId;
  final String title;
  final String? coverUrl;
  final int nextChapter;
  final DateTime? expectedOn;
  final ReleaseConfidence confidence;

  /// `weekly` ou `fixed_interval`.
  final String rhythm;
  final int intervalDays;

  /// Jour ISO (1 = lundi … 7 = dimanche) si le rythme y est calé.
  final int? weekday;

  /// Dates attendues déjà passées sans sortie : la série est en retard.
  final int missedSlots;
  final DateTime? lastReleaseOn;
  final int lastChapter;

  const ReleaseCalendarEntryDto({
    required this.muId,
    required this.title,
    this.coverUrl,
    required this.nextChapter,
    required this.expectedOn,
    this.confidence = ReleaseConfidence.low,
    this.rhythm = 'fixed_interval',
    this.intervalDays = 7,
    this.weekday,
    this.missedSlots = 0,
    this.lastReleaseOn,
    this.lastChapter = 0,
  });

  bool get isLate => missedSlots > 0;

  static int _int(Object? v) =>
      v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

  factory ReleaseCalendarEntryDto.fromJson(Map<String, dynamic> json) {
    final weekday = json['weekday'];
    return ReleaseCalendarEntryDto(
      muId: _int(json['muId']),
      title: json['title'] as String? ?? '',
      coverUrl: json['coverUrl'] as String?,
      nextChapter: _int(json['nextChapter']),
      expectedOn: ReleaseCalendarDto.parseDay(json['expectedOn']),
      confidence: switch (json['confidence']) {
        'high' => ReleaseConfidence.high,
        'medium' => ReleaseConfidence.medium,
        _ => ReleaseConfidence.low,
      },
      rhythm: json['rhythm'] as String? ?? 'fixed_interval',
      intervalDays: _int(json['intervalDays']),
      weekday:
          weekday is num && weekday >= 1 && weekday <= 7
              ? weekday.toInt()
              : null,
      missedSlots: _int(json['missedSlots']),
      lastReleaseOn: ReleaseCalendarDto.parseDay(json['lastReleaseOn']),
      lastChapter: _int(json['lastChapter']),
    );
  }

  Map<String, dynamic> toJson() => {
    'muId': muId,
    'title': title,
    'coverUrl': coverUrl,
    'nextChapter': nextChapter,
    'expectedOn': ReleaseCalendarDto.formatDay(expectedOn),
    'confidence': confidence.name,
    'rhythm': rhythm,
    'intervalDays': intervalDays,
    'weekday': weekday,
    'missedSlots': missedSlots,
    'lastReleaseOn': ReleaseCalendarDto.formatDay(lastReleaseOn),
    'lastChapter': lastChapter,
  };
}

/// Séries de la bibliothèque sans date dans l'horizon, par motif.
class ReleaseCalendarSummaryDto {
  final int total;
  final int predicted;
  final int beyondHorizon;
  final int insufficientData;
  final int irregular;
  final int hiatus;
  final int completed;

  const ReleaseCalendarSummaryDto({
    this.total = 0,
    this.predicted = 0,
    this.beyondHorizon = 0,
    this.insufficientData = 0,
    this.irregular = 0,
    this.hiatus = 0,
    this.completed = 0,
  });

  static int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  factory ReleaseCalendarSummaryDto.fromJson(Map<String, dynamic> json) =>
      ReleaseCalendarSummaryDto(
        total: _int(json['total']),
        predicted: _int(json['predicted']),
        beyondHorizon: _int(json['beyondHorizon']),
        insufficientData: _int(json['insufficientData']),
        irregular: _int(json['irregular']),
        hiatus: _int(json['hiatus']),
        completed: _int(json['completed']),
      );

  int get notPredicted =>
      beyondHorizon + insufficientData + irregular + hiatus + completed;

  Map<String, dynamic> toJson() => {
    'total': total,
    'predicted': predicted,
    'beyondHorizon': beyondHorizon,
    'insufficientData': insufficientData,
    'irregular': irregular,
    'hiatus': hiatus,
    'completed': completed,
  };
}
