import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:mangatracker/core/router/app_router.dart';
import 'package:mangatracker/features/download/services/download_manager_service.dart';

/// Ouverture d'une carte manga (extrait tel quel de `manga_card.dart` lors
/// de la refonte visuelle 2026-12 : le fichier dépassait la limite de
/// lignes ; aucune règle n'a changé).
///
/// - filtre « téléchargés seulement » actif et chapitres téléchargés :
///   ouvre le lecteur hors ligne sur le chapitre à reprendre ;
/// - sinon : page de détail du titre.
Future<void> openMangaCard(
  BuildContext context, {
  required String muId,
  required String mangaTitle,
  required String? mediumImgPath,
  required num? readChapter,
  required bool showDownloadedOnly,
}) async {
  if (showDownloadedOnly) {
    final downloadManager = DownloadManagerService();
    final downloadedChapters = await downloadManager.getDownloadedChapters(
      int.parse(muId),
    );

    if (downloadedChapters.isNotEmpty && context.mounted) {
      // Trier les chapitres téléchargés par numéro
      final sortedChapters =
          downloadedChapters.toList()
            ..sort((a, b) => a.chapterNumber.compareTo(b.chapterNumber));

      // Chapitre à ouvrir : reprise de lecture, sinon prochain non lu.
      int targetChapterNumber;
      if (readChapter != null && readChapter > 0) {
        final lastReadChapterNum = readChapter.toInt();

        // Dernier chapitre lu téléchargé avec une position sauvegardée ?
        final lastReadChapter =
            sortedChapters
                .where(
                  (ch) =>
                      ch.chapterNumber == lastReadChapterNum &&
                      ch.scrollPosition != null &&
                      ch.scrollPosition! > 0,
                )
                .firstOrNull;

        if (lastReadChapter != null) {
          // Reprendre la lecture du dernier chapitre lu là où on s'est arrêté
          targetChapterNumber = lastReadChapterNum;
        } else {
          // Chercher le prochain chapitre non lu (dernier lu + 1)
          final nextChapter = lastReadChapterNum + 1;
          final nextChapterDownloaded =
              sortedChapters
                  .where((ch) => ch.chapterNumber == nextChapter)
                  .firstOrNull;

          if (nextChapterDownloaded != null) {
            targetChapterNumber = nextChapter;
          } else {
            // Sinon, le chapitre téléchargé le plus proche après le dernier lu
            final nextAvailable =
                sortedChapters
                    .where((ch) => ch.chapterNumber > lastReadChapterNum)
                    .firstOrNull;
            targetChapterNumber =
                nextAvailable?.chapterNumber ??
                sortedChapters.first.chapterNumber;
          }
        }
      } else {
        // Aucun chapitre lu, ouvrir le premier téléchargé
        targetChapterNumber = sortedChapters.first.chapterNumber;
      }

      // En mode téléchargé uniquement, utiliser directement le titre fourni
      // pour éviter toute requête réseau qui pourrait ralentir ou échouer
      if (context.mounted) {
        await context.push(
          '/manga/$muId/read-offline?chapter=$targetChapterNumber',
          extra: OfflineReaderExtras(mangaTitle: mangaTitle),
        );
        return;
      }
    }
  }

  // Sinon, aller sur le détail normal
  if (!context.mounted) return;
  context.push(
    '/manga/$muId',
    extra: MangaDetailExtras(title: mangaTitle, coverPath: mediumImgPath),
  );
}
