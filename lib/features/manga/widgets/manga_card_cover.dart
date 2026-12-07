import 'package:flutter/material.dart';
import 'package:mangatracker/core/components/cover_badge.dart';
import 'package:mangatracker/core/components/hover_feedback.dart';
import 'package:mangatracker/core/components/refreshable_manga_image.dart';
import 'package:mangatracker/core/theme/app_radius.dart';
import 'package:mangatracker/features/manga/widgets/manga_card_progress.dart';
import 'package:mangatracker/l10n/app_localizations.dart';

/// Jaquette d'une [MangaCard] (refonte « aniverse », 2026-12) : coins
/// `AppRadius.cover`, fond `surfaceContainerHigh` pendant le chargement,
/// fine bordure au lieu d'une ombre portée, pastilles et progression posées
/// dessus.
class MangaCardCover extends StatelessWidget {
  final String muId;
  final String? mediumImgPath;
  final double height;
  final String? badgeLabel;
  final bool inLibrary;

  /// Progression `lus / total` posée en bas de jaquette (bibliothèque).
  final num? progressRead;
  final num? progressTotal;

  const MangaCardCover({
    super.key,
    required this.muId,
    required this.mediumImgPath,
    required this.height,
    this.badgeLabel,
    this.inLibrary = false,
    this.progressRead,
    this.progressTotal,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: ClipRRect(
        borderRadius: AppRadius.circularCover,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: scheme.surfaceContainerHigh),
            // useProxy: true (hotfix-v0-10-1 US-2) — l'URL MU brute est
            // bloquée par CORS sur le web ; le proxy gère les deux
            // plateformes (302 mobile, stream web).
            HoverZoom(
              child: RefreshableMangaImage(
                muId: muId,
                originalUrl: mediumImgPath,
                width: double.infinity,
                height: height,
                useProxy: true,
              ),
            ),
            if (progressTotal != null)
              MangaCardProgressOverlay(
                readChapter: progressRead,
                lastChapter: progressTotal!,
              ),
            if (badgeLabel != null) CoverBadge(label: badgeLabel!),
            // Haut DROIT : jamais superposé à la pastille de type.
            if (inLibrary)
              CoverBadge.icon(
                icon: Icons.bookmark_added_outlined,
                semanticsLabel: AppLocalizations.of(context)!.libraryOwnedBadge,
              ),
            // Bordure fine par-dessus l'image : la jaquette se détache du
            // fond sans ombre portée (rognée par les carrousels).
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AppRadius.circularCover,
                  border: Border.all(color: scheme.outlineVariant),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
