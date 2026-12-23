/// حساب المستويات من نقاط الخبرة.
///
/// المستوى n يبدأ عند 50·n·(n-1) نقطة: 0، 100، 300، 600، 1000...
/// هذه هي الصيغة التي تعرضها الشاشات وتحسبها الشارات، وهي المرجع الوحيد.
int xpForLevelStart(int level) => 50 * level * (level - 1);

/// المستوى الذي يبلغه اللاعب عند [xp] نقطة.
int levelForXp(int xp) {
  var level = 1;
  while (xpForLevelStart(level + 1) <= xp) {
    level++;
  }
  return level;
}

/// عدد النقاط بين بداية المستوى وبداية المستوى التالي.
int xpSpanForLevel(int level) => xpForLevelStart(level + 1) - xpForLevelStart(level);
