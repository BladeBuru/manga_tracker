import 'package:flutter_test/flutter_test.dart';
import 'package:mangatracker/features/manga/dto/season_chapter.dto.dart';
import 'package:mangatracker/features/manga/helpers/chapter_section.helper.dart';

void main() {
  // 250 chapitres sans saison : 1-100, 101-200, 201-250.
  final sections = ChapterSectionHelper.calculateSections(totalChapters: 250);

  int? open(num lastRead) =>
      ChapterSectionHelper.sectionIndexToOpen(sections, lastRead);

  group('sectionIndexToOpen', () {
    test('rien lu : première section', () {
      expect(open(0), 0);
      expect(open(-1), 0);
    });

    test('milieu de section : celle du prochain chapitre', () {
      expect(open(150), 1);
    });

    test('frontière : dernier lu = fin de section, le suivant ouvre la suivante',
        () {
      expect(open(99), 0);
      expect(open(100), 1);
      expect(open(200), 2);
    });

    test('tout lu : dernière section', () {
      expect(open(250), 2);
      expect(open(999), 2);
    });

    test('total inconnu ou < 100 sans saison : aucune section', () {
      expect(
        ChapterSectionHelper.sectionIndexToOpen(
          ChapterSectionHelper.calculateSections(totalChapters: 0),
          5,
        ),
        isNull,
      );
      expect(ChapterSectionHelper.sectionIndexToOpen(const [], 0), isNull);
    });

    test('avec saisons', () {
      final s = ChapterSectionHelper.calculateSections(
        totalChapters: 30,
        seasonChapters: const [
          SeasonChapter(season: 'S1', chapters: 10),
          SeasonChapter(season: 'S2', chapters: 20),
        ],
      );
      expect(ChapterSectionHelper.sectionIndexToOpen(s, 0), 0);
      expect(ChapterSectionHelper.sectionIndexToOpen(s, 10), 1);
      expect(ChapterSectionHelper.sectionIndexToOpen(s, 30), 1);
    });
  });
}
