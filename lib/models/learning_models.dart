class LessonQuestion {
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String hint;
  final String explanation;

  const LessonQuestion({
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.hint,
    required this.explanation,
  });
}

class MathLesson {
  final String id;
  final String title;
  final String icon;
  final int bookPage;
  final String hook;
  final String concept;
  final String example;
  final List<String> steps;
  final String formula;
  final String visualType;
  final List<String> objectives;
  final List<LessonQuestion> questions;

  const MathLesson({
    required this.id,
    required this.title,
    required this.icon,
    required this.bookPage,
    required this.hook,
    required this.concept,
    required this.example,
    required this.steps,
    required this.formula,
    required this.visualType,
    required this.objectives,
    required this.questions,
  });
}

class MathUnit {
  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final int colorValue;
  final List<MathLesson> lessons;

  const MathUnit({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colorValue,
    required this.lessons,
  });
}
