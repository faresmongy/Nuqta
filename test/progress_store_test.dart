import 'package:flutter_test/flutter_test.dart';
import 'package:nuqta_learning/data/curriculum.dart';
import 'package:nuqta_learning/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = ProgressStore.instance;

  Future<void> freshStore([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    await store.load();
  }

  test('starts empty and sized to the curriculum', () async {
    await freshStore();
    expect(store.xp, 0);
    expect(store.bestStars.length, totalLessons);
    expect(store.completedLessons, 0);
    expect(store.progress, 0);
    expect(store.level, 1);
  });

  test('keeps the best stars, accumulates XP and completes at two stars', () async {
    await freshStore();
    await store.recordLesson(index: 2, stars: 1, gainedXp: 20);
    expect(store.isLessonCompleted(2), isFalse);
    await store.recordLesson(index: 2, stars: 3, gainedXp: 40);
    await store.recordLesson(index: 2, stars: 2, gainedXp: 30);
    expect(store.starsForLesson(2), 3);
    expect(store.xp, 90);
    expect(store.isLessonCompleted(2), isTrue);
    expect(store.completedLessons, 1);
    expect(store.totalStars, 3);
  });

  test('persists across a reload', () async {
    await freshStore();
    await store.recordLesson(index: 0, stars: 3, gainedXp: 60);
    await store.load();
    expect(store.xp, 60);
    expect(store.starsForLesson(0), 3);
  });

  test('ignores out-of-range lessons', () async {
    await freshStore();
    await store.recordLesson(index: -1, stars: 3, gainedXp: 50);
    await store.recordLesson(index: totalLessons, stars: 3, gainedXp: 50);
    expect(store.xp, 0);
  });

  test('computes level and XP to next level', () async {
    await freshStore({'faris_xp': 250});
    expect(store.level, 3);
    expect(store.xpToNextLevel, 50);
  });

  test('ignores corrupted stored stars', () async {
    await freshStore({'faris_stars': List<String>.filled(totalLessons, '9')});
    expect(store.totalStars, 0);
    await freshStore({'faris_stars': ['1', '2']});
    expect(store.totalStars, 0);
  });
}
