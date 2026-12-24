class AppIconEntry {
  const AppIconEntry(this.id, this.title, this.category);
  final String id;
  final String title;
  final String category; // core | color | season | custom | katana

  String get assetPath => 'assets/icons/$id.png';
}

const List<AppIconEntry> kAppIconsCatalog = [
  // Основная (1)
  AppIconEntry('face_main', 'Основная', 'core'),

  // Цветовые мордочки (10)
  AppIconEntry('face_blue', 'Тёмно-синяя', 'color'),
  AppIconEntry('face_white', 'Инверсия (белая)', 'color'),
  AppIconEntry('face_oled_blue', 'OLED Синяя', 'color'),
  AppIconEntry('face_lavender', 'Лавандовая', 'color'),
  AppIconEntry('face_emerald', 'Изумрудная', 'color'),
  AppIconEntry('face_crimson', 'Вишнёвая', 'color'),
  AppIconEntry('face_amber', 'Янтарная', 'color'),
  AppIconEntry('face_ice', 'Ледяная', 'color'),
  AppIconEntry('face_aurora', 'Синий градиент', 'color'),
  AppIconEntry('face_titanium', 'Титан стекло', 'color'),

  // Сезонные и с деталями (8)
  AppIconEntry('face_winter', 'Зима · Снежинки', 'season'),
  AppIconEntry('face_newyear', 'Новый год · Колпак', 'season'),
  AppIconEntry('face_sakura', 'Весна · Сакура', 'season'),
  AppIconEntry('face_glasses', 'В очках', 'season'),
  AppIconEntry('face_autumn', 'Осень · Листья', 'season'),
  AppIconEntry('face_space', 'Космос · Луна', 'season'),
  AppIconEntry('face_gaming', 'Игры · Наушники', 'season'),
  AppIconEntry('face_school', 'Школа · Шапочка', 'season'),

  // Готовые пользовательские без изменений (3)
  AppIconEntry('user_red_eye', 'Красный знак', 'custom'),
  AppIconEntry('user_green_clock', 'Зелёный знак', 'custom'),
  AppIconEntry('user_critical_error', 'Critical Error', 'custom'),

  // Катана: оригинал + 6 вариаций (7)
  AppIconEntry('katana_orig', 'Катана · Оригинал', 'katana'),
  AppIconEntry('katana_bw', 'Катана · Ч/Б', 'katana'),
  AppIconEntry('katana_inverted', 'Катана · Манга', 'katana'),
  AppIconEntry('katana_crimson', 'Катана · Алая', 'katana'),
  AppIconEntry('katana_blue', 'Катана · Синяя', 'katana'),
  AppIconEntry('katana_emerald', 'Катана · Зелёная', 'katana'),
  AppIconEntry('katana_gold', 'Катана · Золотая', 'katana'),
];
