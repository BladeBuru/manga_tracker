import 'package:flutter/material.dart';
import 'package:mangatracker/core/components/app_skeleton_box.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/core/theme/app_spacing.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Bas de l'historique : chargement de la page suivante, ou échec + reprise.
class ReadingHistoryFooter extends StatelessWidget {
  final bool failed;
  final VoidCallback onRetry;

  const ReadingHistoryFooter({
    super.key,
    required this.failed,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!failed) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.m),
        child: Center(
          child: SizedBox.square(
            dimension: AppSpacing.l,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s,
        children: [
          Text(
            l10n.readingHistoryLoadMoreError,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}

/// Squelette du premier chargement (aucun cache).
class ReadingHistorySkeleton extends StatelessWidget {
  const ReadingHistorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.m),
      itemCount: 6,
      itemBuilder:
          (context, _) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s),
            child: AppSkeletonBox(
              height: AppSpacing.jumbo + AppSpacing.l,
              borderRadius: AppRadius.circularXxxl,
            ),
          ),
    );
  }
}
