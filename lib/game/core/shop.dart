class ShopItem {
  final String id;
  final String name;
  final int price;
  final int index; // رقم اللون أو الإكسسوار
  const ShopItem(this.id, this.name, this.price, this.index);
}

/// ألوان جسم نُقطة (اللون 0 مجاني).
const List<int> mascotColors = [0xFF168A80, 0xFFFF8A45, 0xFF8A6AA8, 0xFF477DA4, 0xFFE86A9A, 0xFF7CB342];

const List<ShopItem> colorItems = [
  ShopItem('c0', 'فيروزي', 0, 0),
  ShopItem('c1', 'برتقالي', 30, 1),
  ShopItem('c2', 'بنفسجي', 40, 2),
  ShopItem('c3', 'أزرق', 40, 3),
  ShopItem('c4', 'وردي', 50, 4),
  ShopItem('c5', 'أخضر', 50, 5),
];

/// الإكسسوارات: 0 بدون، 1 قبعة حفلة، 2 تاج، 3 نظارة، 4 سماعات، 5 قبعة ساحر، 6 شريط رأس.
const List<ShopItem> hatItems = [
  ShopItem('h0', 'بدون', 0, 0),
  ShopItem('h6', 'شريط رأس', 30, 6),
  ShopItem('h1', 'قبعة حفلة', 25, 1),
  ShopItem('h3', 'نظارة', 40, 3),
  ShopItem('h4', 'سماعات', 60, 4),
  ShopItem('h5', 'قبعة ساحر', 70, 5),
  ShopItem('h2', 'تاج', 80, 2),
];

const List<String> levelTitles = [
  'نُقطة مبتدئة',
  'مستكشف',
  'رحّالة',
  'محلّل',
  'صانع حلول',
  'خبير',
  'بطل الأرقام',
  'عالِم',
  'ملك الرياضيات',
  'أسطورة نُقطة',
];

String titleForLevel(int level) => levelTitles[(level - 1).clamp(0, levelTitles.length - 1)];
