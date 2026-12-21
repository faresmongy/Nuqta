import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/services/progress_store.dart';

void main() {
  group('Curriculum coverage', () {
    test('contains the four textbook units and all sixteen lessons', () {
      expect(curriculum.length, 4);
      expect(curriculum.map((unit) => unit.lessons.length).toList(), [5, 2, 3, 6]);
      expect(totalLessons, 16);
      expect(allLessons.map((lesson) => lesson.id).toSet().length, 16);
      expect(allLessons.map((lesson) => lesson.bookPage).toList(), [2, 7, 14, 19, 24, 32, 39, 47, 55, 60, 69, 77, 84, 90, 98, 104]);
    });

    test('each lesson has source page, explanation, visual activity and quiz', () {
      for (final lesson in allLessons) {
        expect(lesson.title.trim(), isNotEmpty);
        expect(lesson.bookPage, greaterThan(0));
        expect(lesson.hook.trim(), isNotEmpty);
        expect(lesson.concept.trim().length, greaterThan(60));
        expect(lesson.example.trim(), isNotEmpty);
        expect(lesson.steps.length, greaterThanOrEqualTo(3));
        expect(lesson.objectives, isNotEmpty);
        expect(lesson.visualType, isNotEmpty);
        expect(lesson.questions.length, greaterThanOrEqualTo(5));
      }
      expect(totalQuestions, 80);
    });

    test('all question answer indexes are valid', () {
      for (final lesson in allLessons) {
        for (final question in lesson.questions) {
          expect(question.prompt.trim(), isNotEmpty);
          expect(question.options.length, 4);
          expect(question.answerIndex, inInclusiveRange(0, question.options.length - 1));
          expect(question.hint.trim(), isNotEmpty);
          expect(question.explanation.trim(), isNotEmpty);
          expect(question.options.toSet().length, question.options.length);
        }
      }
    });
  });

  group('Progress scoring', () {
    test('requires at least sixty percent for two stars', () {
      expect(starsForScore(0, 5), 0);
      expect(starsForScore(1, 5), 0);
      expect(starsForScore(2, 5), 1);
      expect(starsForScore(3, 5), 2);
      expect(starsForScore(4, 5), 2);
      expect(starsForScore(5, 5), 3);
      expect(starsForScore(0, 0), 0);
    });

    test('normalizes Arabic and Persian numerals', () {
      expect(normalizeArabicDigits('١٢٣'), '123');
      expect(normalizeArabicDigits('۱۲۳'), '123');
      expect(normalizeArabicDigits('س = ٤'), 'س = 4');
    });
  });
}
