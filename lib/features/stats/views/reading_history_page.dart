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
import 'package:mangatracker/features/stats/bloc/reading_history_bloc.dart';
import 'package:mangatracker/features/stats/widgets/reading_history_footer.dart';
import 'package:mangatracker/features/stats/widgets/reading_history_list.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Historique complet de lecture (`/stats/history`), ouvert par « Voir
/// plus » sous « Dernières lectures ». Se reconstruit depuis l'URL seule ;
/// hors ligne, la première page en cache reste lisible.
class ReadingHistoryPage extends StatelessWidget {
  /// Injectable pour les tests ; sinon une instance par ouverture.
  final ReadingHistoryBloc Function()? createBloc;

  const ReadingHistoryPage({super.key, this.createBloc});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ReadingHistoryBloc>(
      create:
          (_) =>
              (createBloc?.call() ?? ReadingHistoryBloc())
                ..add(const LoadReadingHistory()),
      child: const _ReadingHistoryScaffold(),
    );
  }
}

class _ReadingHistoryScaffold extends StatelessWidget {
  const _ReadingHistoryScaffold();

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
        leading: const AppBackButton(fallback: '/stats'),
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        shape: Border(bottom: BorderSide(color: AppSurfaces.hairline(scheme))),
        title: Text(
          l10n.readingHistoryTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          const body = _ReadingHistoryBody();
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

class _ReadingHistoryBody extends StatelessWidget {
  const _ReadingHistoryBody();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ReadingHistoryBloc, ReadingHistoryState>(
      builder: (context, state) {
        final bloc = context.read<ReadingHistoryBloc>();
        switch (state.status) {
          case ReadingHistoryStatus.initial:
          case ReadingHistoryStatus.loading:
            return const ReadingHistorySkeleton();
          case ReadingHistoryStatus.failure:
            return AppErrorState(
              message: userFacingErrorMessage(
                state.error,
                l10n,
                fallback: l10n.readingHistoryLoadError,
              ),
              retryLabel: l10n.retry,
              onRetry: () => bloc.add(const LoadReadingHistory()),
            );
          case ReadingHistoryStatus.loaded:
            return ReadingHistoryList(
              items: state.items,
              isOffline: state.isOffline,
              requiresReauth: state.requiresReauth,
              hasMore: state.hasMore,
              isLoadingMore: state.isLoadingMore,
              loadMoreFailed: state.loadMoreFailed,
              onOpen:
                  (item) => context.push(
                    '/manga/${item.muId}',
                    extra: MangaDetailExtras(title: item.mangaTitle),
                  ),
              onLoadMore: () => bloc.add(const LoadMoreReadingHistory()),
              onRefresh: () {
                final done = Completer<void>();
                bloc.add(RefreshReadingHistory(completer: done));
                return done.future;
              },
            );
        }
      },
    );
  }
}
