import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mangatracker/core/components/app_back_button.dart';
import 'package:mangatracker/core/components/app_error_state.dart';
import 'package:mangatracker/core/network/api_error_message.dart';
import 'package:mangatracker/core/router/route_extras.dart';
import 'package:mangatracker/core/theme/app_colors.dart';
import 'package:mangatracker/core/theme/app_surfaces.dart';
import 'package:mangatracker/features/release_calendar/bloc/release_calendar_bloc.dart';
import 'package:mangatracker/features/release_calendar/widgets/release_calendar_list.dart';
import 'package:mangatracker/features/stats/widgets/reading_history_footer.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Calendrier des sorties estimées de la bibliothèque (`/release-calendar`),
/// ouvert depuis la barre de la bibliothèque. Se reconstruit depuis l'URL
/// seule ; hors ligne, le dernier calendrier reste lisible.
class ReleaseCalendarPage extends StatelessWidget {
  /// Injectable pour les tests ; sinon une instance par ouverture.
  final ReleaseCalendarBloc Function()? createBloc;

  const ReleaseCalendarPage({super.key, this.createBloc});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReleaseCalendarBloc>(
      create:
          (_) =>
              (createBloc?.call() ?? ReleaseCalendarBloc())
                ..add(const LoadReleaseCalendar()),
      child: const _ReleaseCalendarScaffold(),
    );
  }
}

class _ReleaseCalendarScaffold extends StatelessWidget {
  const _ReleaseCalendarScaffold();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final brightness = Theme.of(context).brightness;
    final scheme = Theme.of(context).colorScheme;
    final bg =
        brightness == Brightness.dark
            ? AppColors.dsBgDark
            : AppColors.dsBgLight;
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        leading: const AppBackButton(fallback: '/library'),
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: AppSurfaces.hairline(scheme))),
        title: Text(
          l10n.releaseCalendarTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const body = _ReleaseCalendarBody();
          if (constraints.maxWidth < AppSurfaces.panelBreakpoint) return body;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSurfaces.panelMaxWidth,
              ),
              child: body,
            ),
          );
        },
      ),
    );
  }
}

class _ReleaseCalendarBody extends StatelessWidget {
  const _ReleaseCalendarBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ReleaseCalendarBloc, ReleaseCalendarState>(
      builder: (context, state) {
        final bloc = context.read<ReleaseCalendarBloc>();
        final calendar = state.calendar;
        if (state.status == ReleaseCalendarStatus.failure) {
          return AppErrorState(
            message: userFacingErrorMessage(
              state.error,
              l10n,
              fallback: l10n.releaseCalendarLoadError,
            ),
            retryLabel: l10n.retry,
            onRetry: () => bloc.add(const LoadReleaseCalendar()),
          );
        }
        if (calendar == null) return const ReadingHistorySkeleton();
        return ReleaseCalendarList(
          calendar: calendar,
          isOffline: state.isOffline,
          requiresReauth: state.requiresReauth,
          onOpen:
              (entry) => context.push(
                '/manga/${entry.muId}',
                extra: MangaDetailExtras(title: entry.title),
              ),
          onRefresh: () {
            final done = Completer<void>();
            bloc.add(RefreshReleaseCalendar(completer: done));
            return done.future;
          },
        );
      },
    );
  }
}
