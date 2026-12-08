import 'package:flutter/material.dart';
import 'package:mangatracker/core/components/app_empty_state.dart';
import 'package:mangatracker/core/components/offline_banner.dart';
import 'package:mangatracker/core/components/session_rejected_banner.dart';
import 'package:mangatracker/core/router/navigation_helpers.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/features/release_calendar/dto/release_calendar.dto.dart';
import 'package:mangatracker/features/release_calendar/helpers/release_calendar_grouping.dart';
import 'package:mangatracker/features/release_calendar/widgets/release_calendar_entry_tile.dart';
import 'package:mangatracker/features/release_calendar/widgets/release_calendar_summary.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Calendrier : bandeaux d'état, avertissement « estimations », sorties
/// groupées par jour, puis les séries sans estimation.
class ReleaseCalendarList extends StatelessWidget {
  final ReleaseCalendarDto calendar;
  final bool isOffline;
  final bool requiresReauth;
  final ValueChanged<ReleaseCalendarEntryDto> onOpen;
  final Future<void> Function() onRefresh;

  const ReleaseCalendarList({
    super.key,
    required this.calendar,
    required this.isOffline,
    required this.requiresReauth,
    required this.onOpen,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = ReleaseCalendarGrouping.flatten(
      calendar.entries,
      DateTime.now(),
    );
    final head = <Widget>[
      if (requiresReauth)
        SessionRejectedBanner(onReconnect: () => goToLogin(context))
      else if (isOffline)
        const OfflineBanner(),
      const ReleaseCalendarDisclaimer(),
    ];
    final bodyCount = entries.isEmpty ? 1 : entries.length;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          AppSpacing.s,
          AppSpacing.m,
          AppSpacing.l,
        ),
        itemCount: head.length + bodyCount + 1,
        itemBuilder: (context, index) {
          if (index < head.length) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: head[index],
            );
          }
          final i = index - head.length;
          if (i == bodyCount) {
            return ReleaseCalendarNotPredicted(summary: calendar.summary);
          }
          if (entries.isEmpty) {
            return AppEmptyState(
              icon: Icons.event_busy_outlined,
              title: l10n.releaseCalendarEmptyTitle,
              subtitle: l10n.releaseCalendarEmptySubtitle,
            );
          }
          return switch (entries[i]) {
            final ReleaseCalendarDayHeader h => ReleaseCalendarDayLabel(
              header: h,
            ),
            ReleaseCalendarItem(:final entry) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s),
              child: ReleaseCalendarEntryTile(
                key: ValueKey('${entry.muId}-${entry.nextChapter}'),
                entry: entry,
                onTap: entry.muId > 0 ? () => onOpen(entry) : null,
              ),
            ),
          };
        },
      ),
    );
  }
}
