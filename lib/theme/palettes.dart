import 'package:flutter/material.dart';
import '../models/theme_settings.dart';

class ThemePalette {
  const ThemePalette({
    required this.dark,
    required this.bg,
    required this.bgEnd,
    required this.surface,
    required this.surfaceSolid,
    required this.surfaceHi,
    required this.onBg,
    required this.muted,
    required this.accent,
    required this.lessonA,
    required this.lessonB,
    required this.breakA,
    required this.breakB,
    required this.beforeA,
    required this.beforeB,
    required this.idleA,
    required this.idleB,
  });

  final bool dark;
  final Color bg;
  final Color bgEnd;
  final Color surface;
  final Color surfaceSolid;
  final Color surfaceHi;
  final Color onBg;
  final Color muted;
  final Color accent;
  final Color lessonA;
  final Color lessonB;
  final Color breakA;
  final Color breakB;
  final Color beforeA;
  final Color beforeB;
  final Color idleA;
  final Color idleB;

  Color get borderSubtle =>
      dark ? Colors.white.withValues(alpha: 0.10) : Colors.black.withValues(alpha: 0.08);

  Color get inset =>
      dark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.04);

  Color get accentFg =>
      accent.computeLuminance() > 0.42 ? const Color(0xFF09090D) : Colors.white;

  Color get readableAccent {
    if (dark) return accent;
    if (accent.computeLuminance() <= 0.35) return accent;
    final hsl = HSLColor.fromColor(accent);
    return hsl.withLightness((hsl.lightness * 0.58).clamp(0.18, 0.42)).toColor();
  }

  ThemePalette withAccent(Color custom) {
    return ThemePalette(
      dark: dark,
      bg: bg,
      bgEnd: bgEnd,
      surface: surface,
      surfaceSolid: surfaceSolid,
      surfaceHi: surfaceHi,
      onBg: onBg,
      muted: muted,
      accent: custom,
      lessonA: custom,
      lessonB: lessonB,
      breakA: breakA,
      breakB: breakB,
      beforeA: beforeA,
      beforeB: beforeB,
      idleA: idleA,
      idleB: idleB,
    );
  }
}

class ThemeInfo {
  const ThemeInfo(this.id, this.name, this.subtitle, {this.category = 'dark'});
  final String id;
  final String name;
  final String subtitle;
  final String category; // dark | seasonal | neon | light | color
}

const List<ThemeInfo> themeList = [
  // Основная
  ThemeInfo('obsidian_blue', 'Основная', 'Тёмный мат и синий', category: 'dark'),
  ThemeInfo('oled_black', 'OLED Чёрная', 'Чистый чёрный + синий', category: 'dark'),
  ThemeInfo('oled_white', 'OLED Моно', 'Чёрно-белый строгий', category: 'dark'),
  ThemeInfo('midnight', 'Midnight', 'Глубокий фиолетовый', category: 'dark'),
  ThemeInfo('nord', 'Nord', 'Холодный скандинавский', category: 'dark'),
  ThemeInfo('slate', 'Slate', 'Графит и сталь', category: 'dark'),
  ThemeInfo('dracula', 'Dracula', 'Ночной вампирский', category: 'dark'),
  ThemeInfo('ocean', 'Ocean', 'Глубокий океан', category: 'dark'),

  // Сезонные и с эффектами
  ThemeInfo('newyear', 'Новый год', 'Ёлка, снег и гирлянда', category: 'seasonal'),
  ThemeInfo('newyear_blue', 'Зима · Синяя', 'Мороз, снег и синий свет', category: 'seasonal'),
  ThemeInfo('newyear_gold', 'Новый год · Золото', 'Шампань, огни и снег', category: 'seasonal'),
  ThemeInfo('frost', 'Метель', 'Ледяной хрусталь и снег', category: 'seasonal'),
  ThemeInfo('sakura', 'Сакура', 'Вишнёвые лепестки', category: 'seasonal'),
  ThemeInfo('autumn', 'Осень', 'Янтарный листопад', category: 'seasonal'),
  ThemeInfo('space', 'Космос', 'Ночное небо и звёзды', category: 'seasonal'),
  ThemeInfo('rainy_city', 'Ночной дождь', 'Капли и холодный неон', category: 'seasonal'),

  // Яркие / Неон
  ThemeInfo('neon', 'Neon', 'Маджента и бирюза', category: 'neon'),
  ThemeInfo('cyber', 'Cyber', 'Матрица и моно', category: 'neon'),
  ThemeInfo('synthwave', 'Synthwave', 'Ретро-закат 80-х', category: 'neon'),
  ThemeInfo('crimson', 'Алый', 'Тёмный бордо и кровь', category: 'neon'),
  ThemeInfo('tokyo', 'Tokyo Night', 'Индиго и электрик', category: 'neon'),

  // Природа и стекло
  ThemeInfo('glass', 'Glass', 'Воздушное стекло', category: 'color'),
  ThemeInfo('liquid', 'Liquid', 'Северное сияние', category: 'color'),
  ThemeInfo('nature', 'Nature', 'Лесной изумруд', category: 'color'),
  ThemeInfo('amber', 'Янтарь', 'Тёплое золото и кофе', category: 'color'),
  ThemeInfo('lavender', 'Лаванда', 'Мягкий индиго', category: 'color'),

  // Светлые
  ThemeInfo('minimal', 'Minimal', 'Чистый светлый', category: 'light'),
  ThemeInfo('paper', 'Бумага', 'Тёплый кремовый', category: 'light'),
  ThemeInfo('ice_light', 'Лёд', 'Светлый голубой', category: 'light'),

  // Своя
  ThemeInfo('custom', 'Custom', 'Своя палитра', category: 'color'),
];

class _BuiltinTheme {
  const _BuiltinTheme({
    required this.id,
    required this.palette,
    required this.shape,
    required this.defaultFont,
    required this.alpha,
    required this.bgStyle,
    this.defaultEffect = ThemeEffect.none,
    this.defaultGarland = false,
  });

  final String id;
  final ThemePalette palette;
  final CardShape shape;
  final ThemeFontChoice defaultFont;
  final double alpha;
  final BgStyle bgStyle;
  final ThemeEffect defaultEffect;
  final bool defaultGarland;
}

ThemePalette _darkPal({
  required Color bg,
  required Color bgEnd,
  required Color surface,
  required Color hi,
  required Color accent,
  Color accent2 = const Color(0xFF60A5FA),
  Color onBg = const Color(0xFFF3F4F6),
  Color muted = const Color(0xFF9CA3AF),
}) =>
    ThemePalette(
      dark: true,
      bg: bg,
      bgEnd: bgEnd,
      surface: surface,
      surfaceSolid: surface,
      surfaceHi: hi,
      onBg: onBg,
      muted: muted,
      accent: accent,
      lessonA: accent,
      lessonB: accent2,
      breakA: const Color(0xFF14B8A6),
      breakB: const Color(0xFF22C55E),
      beforeA: const Color(0xFFF59E0B),
      beforeB: const Color(0xFFF97316),
      idleA: const Color(0xFF475569),
      idleB: const Color(0xFF1E293B),
    );

final List<_BuiltinTheme> _builtins = [
  _BuiltinTheme(
    id: 'obsidian_blue',
    palette: _darkPal(
      bg: const Color(0xFF0F1014),
      bgEnd: const Color(0xFF12141A),
      surface: const Color(0xFF202126),
      hi: const Color(0xFF282A31),
      accent: const Color(0xFF3B82F6),
      accent2: const Color(0xFF2563EB),
      onBg: const Color(0xFFF8FAFC),
      muted: const Color(0xFF94A3B8),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.96,
    bgStyle: BgStyle.solid,
  ),
  _BuiltinTheme(
    id: 'oled_black',
    palette: _darkPal(
      bg: const Color(0xFF000000),
      bgEnd: const Color(0xFF05070E),
      surface: const Color(0xFF0E1016),
      hi: const Color(0xFF171A24),
      accent: const Color(0xFF3B82F6),
      accent2: const Color(0xFF1D4ED8),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.98,
    bgStyle: BgStyle.solid,
  ),
  _BuiltinTheme(
    id: 'oled_white',
    palette: _darkPal(
      bg: const Color(0xFF000000),
      bgEnd: const Color(0xFF0A0A0A),
      surface: const Color(0xFF141414),
      hi: const Color(0xFF222222),
      accent: const Color(0xFFF8FAFC),
      accent2: const Color(0xFF94A3B8),
    ),
    shape: CardShape.soft,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.98,
    bgStyle: BgStyle.solid,
  ),
  _BuiltinTheme(
    id: 'midnight',
    palette: _darkPal(
      bg: const Color(0xFF09090F),
      bgEnd: const Color(0xFF121220),
      surface: const Color(0xFF141420),
      hi: const Color(0xFF1E1E2E),
      accent: const Color(0xFF9B6DFF),
      accent2: const Color(0xFF7C5CFF),
      onBg: const Color(0xFFF4F4FA),
      muted: const Color(0xFF9899AD),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.94,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'nord',
    palette: _darkPal(
      bg: const Color(0xFF242933),
      bgEnd: const Color(0xFF2E3440),
      surface: const Color(0xFF3B4252),
      hi: const Color(0xFF434C5E),
      accent: const Color(0xFF88C0D0),
      accent2: const Color(0xFF5E81AC),
      onBg: const Color(0xFFECEFF4),
      muted: const Color(0xFFD8DEE9),
    ),
    shape: CardShape.soft,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.95,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'slate',
    palette: _darkPal(
      bg: const Color(0xFF0E1117),
      bgEnd: const Color(0xFF161B22),
      surface: const Color(0xFF21262D),
      hi: const Color(0xFF30363D),
      accent: const Color(0xFF58A6FF),
      accent2: const Color(0xFF1F6FEB),
      onBg: const Color(0xFFC9D1D9),
      muted: const Color(0xFF8B949E),
    ),
    shape: CardShape.soft,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.96,
    bgStyle: BgStyle.solid,
  ),
  _BuiltinTheme(
    id: 'dracula',
    palette: _darkPal(
      bg: const Color(0xFF1E1F29),
      bgEnd: const Color(0xFF282A36),
      surface: const Color(0xFF303341),
      hi: const Color(0xFF44475A),
      accent: const Color(0xFFBD93F9),
      accent2: const Color(0xFFFF79C6),
      onBg: const Color(0xFFF8F8F2),
      muted: const Color(0xFFAAB2D1),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.95,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'ocean',
    palette: _darkPal(
      bg: const Color(0xFF051320),
      bgEnd: const Color(0xFF0C2740),
      surface: const Color(0xFF0F2B46),
      hi: const Color(0xFF183B5E),
      accent: const Color(0xFF38BDF8),
      accent2: const Color(0xFF0284C7),
      onBg: const Color(0xFFE0F2FE),
      muted: const Color(0xFF7DD3FC),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.92,
    bgStyle: BgStyle.aurora,
  ),
  _BuiltinTheme(
    id: 'newyear',
    palette: _darkPal(
      bg: const Color(0xFF061310),
      bgEnd: const Color(0xFF10241E),
      surface: const Color(0xFF0E201B),
      hi: const Color(0xFF18332B),
      accent: const Color(0xFF10B981),
      accent2: const Color(0xFF047857),
      onBg: const Color(0xFFF8FAFC),
      muted: const Color(0xFF9EC2B5),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.92,
    bgStyle: BgStyle.aurora,
    defaultEffect: ThemeEffect.snow,
    defaultGarland: true,
  ),
  _BuiltinTheme(
    id: 'newyear_blue',
    palette: _darkPal(
      bg: const Color(0xFF071224),
      bgEnd: const Color(0xFF112647),
      surface: const Color(0xFF12233E),
      hi: const Color(0xFF1B3459),
      accent: const Color(0xFF60A5FA),
      accent2: const Color(0xFF38BDF8),
      onBg: const Color(0xFFEFF6FF),
      muted: const Color(0xFF93C5FD),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.90,
    bgStyle: BgStyle.aurora,
    defaultEffect: ThemeEffect.snow,
    defaultGarland: true,
  ),
  _BuiltinTheme(
    id: 'newyear_gold',
    palette: _darkPal(
      bg: const Color(0xFF14110A),
      bgEnd: const Color(0xFF282012),
      surface: const Color(0xFF221B11),
      hi: const Color(0xFF332919),
      accent: const Color(0xFFFBBF24),
      accent2: const Color(0xFFD97706),
      onBg: const Color(0xFFFFFBEB),
      muted: const Color(0xFFFDE68A),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.serif,
    alpha: 0.92,
    bgStyle: BgStyle.aurora,
    defaultEffect: ThemeEffect.snow,
    defaultGarland: true,
  ),
  _BuiltinTheme(
    id: 'frost',
    palette: _darkPal(
      bg: const Color(0xFF081620),
      bgEnd: const Color(0xFF132D3F),
      surface: const Color(0xFF132633),
      hi: const Color(0xFF1E3A4D),
      accent: const Color(0xFF67E8F9),
      accent2: const Color(0xFF06B6D4),
      onBg: const Color(0xFFECFEFF),
      muted: const Color(0xFFA5F3FC),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.light,
    alpha: 0.88,
    bgStyle: BgStyle.aurora,
    defaultEffect: ThemeEffect.snow,
  ),
  _BuiltinTheme(
    id: 'sakura',
    palette: _darkPal(
      bg: const Color(0xFF180F17),
      bgEnd: const Color(0xFF2D1A2B),
      surface: const Color(0xFF261825),
      hi: const Color(0xFF382336),
      accent: const Color(0xFFFDA4AF),
      accent2: const Color(0xFFF472B6),
      onBg: const Color(0xFFFFF1F2),
      muted: const Color(0xFFFECDD3),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.92,
    bgStyle: BgStyle.gradient,
    defaultEffect: ThemeEffect.sakura,
  ),
  _BuiltinTheme(
    id: 'autumn',
    palette: _darkPal(
      bg: const Color(0xFF1A100B),
      bgEnd: const Color(0xFF2E1B12),
      surface: const Color(0xFF291A12),
      hi: const Color(0xFF3D271B),
      accent: const Color(0xFFF59E0B),
      accent2: const Color(0xFFEA580C),
      onBg: const Color(0xFFFFF7ED),
      muted: const Color(0xFFFDBA74),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.94,
    bgStyle: BgStyle.gradient,
    defaultEffect: ThemeEffect.leaves,
  ),
  _BuiltinTheme(
    id: 'space',
    palette: _darkPal(
      bg: const Color(0xFF050714),
      bgEnd: const Color(0xFF0D132B),
      surface: const Color(0xFF121833),
      hi: const Color(0xFF1C254A),
      accent: const Color(0xFF818CF8),
      accent2: const Color(0xFF6366F1),
      onBg: const Color(0xFFF8FAFC),
      muted: const Color(0xFF94A3B8),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.92,
    bgStyle: BgStyle.aurora,
    defaultEffect: ThemeEffect.stars,
  ),
  _BuiltinTheme(
    id: 'rainy_city',
    palette: _darkPal(
      bg: const Color(0xFF0A0E17),
      bgEnd: const Color(0xFF161E31),
      surface: const Color(0xFF172033),
      hi: const Color(0xFF212D47),
      accent: const Color(0xFF38BDF8),
      accent2: const Color(0xFF6366F1),
      onBg: const Color(0xFFF1F5F9),
      muted: const Color(0xFF94A3B8),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.90,
    bgStyle: BgStyle.gradient,
    defaultEffect: ThemeEffect.rain,
  ),
  _BuiltinTheme(
    id: 'neon',
    palette: _darkPal(
      bg: const Color(0xFF06020F),
      bgEnd: const Color(0xFF1A0536),
      surface: const Color(0xFF150A2E),
      hi: const Color(0xFF241247),
      accent: const Color(0xFFFF2BD6),
      accent2: const Color(0xFF7C3AED),
      onBg: const Color(0xFFFDF4FF),
      muted: const Color(0xFFB79AD6),
    ),
    shape: CardShape.soft,
    defaultFont: ThemeFontChoice.condensed,
    alpha: 0.90,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'cyber',
    palette: _darkPal(
      bg: const Color(0xFF020A09),
      bgEnd: const Color(0xFF04201C),
      surface: const Color(0xFF08201D),
      hi: const Color(0xFF0E332E),
      accent: const Color(0xFF00FF9C),
      accent2: const Color(0xFF0077FF),
      onBg: const Color(0xFFD8FFF2),
      muted: const Color(0xFF6FB5A2),
    ),
    shape: CardShape.square,
    defaultFont: ThemeFontChoice.mono,
    alpha: 0.95,
    bgStyle: BgStyle.solid,
  ),
  _BuiltinTheme(
    id: 'synthwave',
    palette: _darkPal(
      bg: const Color(0xFF120824),
      bgEnd: const Color(0xFF2D103D),
      surface: const Color(0xFF221138),
      hi: const Color(0xFF331B52),
      accent: const Color(0xFFF97316),
      accent2: const Color(0xFFEC4899),
      onBg: const Color(0xFFFFF7ED),
      muted: const Color(0xFFE9D5FF),
    ),
    shape: CardShape.soft,
    defaultFont: ThemeFontChoice.condensed,
    alpha: 0.92,
    bgStyle: BgStyle.aurora,
  ),
  _BuiltinTheme(
    id: 'crimson',
    palette: _darkPal(
      bg: const Color(0xFF16080C),
      bgEnd: const Color(0xFF2B0F17),
      surface: const Color(0xFF241016),
      hi: const Color(0xFF381922),
      accent: const Color(0xFFFB7185),
      accent2: const Color(0xFFE11D48),
      onBg: const Color(0xFFFFF1F2),
      muted: const Color(0xFFFDA4AF),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.95,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'tokyo',
    palette: _darkPal(
      bg: const Color(0xFF16161E),
      bgEnd: const Color(0xFF1A1B26),
      surface: const Color(0xFF24283B),
      hi: const Color(0xFF2F354D),
      accent: const Color(0xFF7AA2F7),
      accent2: const Color(0xFFBB9AF7),
      onBg: const Color(0xFFC0CAF5),
      muted: const Color(0xFF7982A9),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.95,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'glass',
    palette: ThemePalette(
      dark: true,
      bg: const Color(0xFF0B1626),
      bgEnd: const Color(0xFF193C64),
      surface: const Color(0xFFFFFFFF),
      surfaceSolid: const Color(0xFF14263F),
      surfaceHi: const Color(0xFFFFFFFF),
      onBg: const Color(0xFFF3F8FF),
      muted: const Color(0xFFA6BCD8),
      accent: const Color(0xFF38BDF8),
      lessonA: const Color(0xFF38BDF8),
      lessonB: const Color(0xFF818CF8),
      breakA: const Color(0xFF2DD4BF),
      breakB: const Color(0xFF34D399),
      beforeA: const Color(0xFFFBBF24),
      beforeB: const Color(0xFFFB923C),
      idleA: const Color(0xFF64748B),
      idleB: const Color(0xFF334155),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.light,
    alpha: 0.14,
    bgStyle: BgStyle.aurora,
  ),
  _BuiltinTheme(
    id: 'liquid',
    palette: _darkPal(
      bg: const Color(0xFF070C1C),
      bgEnd: const Color(0xFF0B1A3A),
      surface: const Color(0xFF1A2548),
      hi: const Color(0xFF26356B),
      accent: const Color(0xFF38BDF8),
      accent2: const Color(0xFF8B5CF6),
      onBg: const Color(0xFFEFF6FF),
      muted: const Color(0xFF93A5CE),
    ),
    shape: CardShape.pill,
    defaultFont: ThemeFontChoice.light,
    alpha: 0.72,
    bgStyle: BgStyle.aurora,
  ),
  _BuiltinTheme(
    id: 'nature',
    palette: _darkPal(
      bg: const Color(0xFF0A1A11),
      bgEnd: const Color(0xFF14392A),
      surface: const Color(0xFF16291E),
      hi: const Color(0xFF21402E),
      accent: const Color(0xFF4ADE80),
      accent2: const Color(0xFF16A34A),
      onBg: const Color(0xFFEAF5EC),
      muted: const Color(0xFF8FB49B),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.95,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'amber',
    palette: _darkPal(
      bg: const Color(0xFF14100B),
      bgEnd: const Color(0xFF241B11),
      surface: const Color(0xFF241C14),
      hi: const Color(0xFF33281D),
      accent: const Color(0xFFFBBF24),
      accent2: const Color(0xFFD97706),
      onBg: const Color(0xFFFFFBEB),
      muted: const Color(0xFFD6C2A3),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.96,
    bgStyle: BgStyle.gradient,
  ),
  _BuiltinTheme(
    id: 'lavender',
    palette: _darkPal(
      bg: const Color(0xFF141022),
      bgEnd: const Color(0xFF221A3B),
      surface: const Color(0xFF211A36),
      hi: const Color(0xFF2E244D),
      accent: const Color(0xFFC4B5FD),
      accent2: const Color(0xFF8B5CF6),
      onBg: const Color(0xFFF5F3FF),
      muted: const Color(0xFFC4B5FD),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.94,
    bgStyle: BgStyle.gradient,
  ),
  const _BuiltinTheme(
    id: 'minimal',
    palette: ThemePalette(
      dark: false,
      bg: Color(0xFFF3F5FA),
      bgEnd: Color(0xFFFFFFFF),
      surface: Color(0xFFFFFFFF),
      surfaceSolid: Color(0xFFFFFFFF),
      surfaceHi: Color(0xFFE8EBF4),
      onBg: Color(0xFF14172B),
      muted: Color(0xFF5A627E),
      accent: Color(0xFF2563EB),
      lessonA: Color(0xFF2563EB),
      lessonB: Color(0xFF3B82F6),
      breakA: Color(0xFF059669),
      breakB: Color(0xFF0D9488),
      beforeA: Color(0xFFD97706),
      beforeB: Color(0xFFEA580C),
      idleA: Color(0xFF64748B),
      idleB: Color(0xFF94A3B8),
    ),
    shape: CardShape.soft,
    defaultFont: ThemeFontChoice.sans,
    alpha: 1.0,
    bgStyle: BgStyle.solid,
  ),
  const _BuiltinTheme(
    id: 'paper',
    palette: ThemePalette(
      dark: false,
      bg: Color(0xFFF7F2E7),
      bgEnd: Color(0xFFEDE4D1),
      surface: Color(0xFFFFFCF5),
      surfaceSolid: Color(0xFFFFFCF5),
      surfaceHi: Color(0xFFECE5D5),
      onBg: Color(0xFF2B2620),
      muted: Color(0xFF6F665B),
      accent: Color(0xFFB45309),
      lessonA: Color(0xFFB45309),
      lessonB: Color(0xFFD97706),
      breakA: Color(0xFF059669),
      breakB: Color(0xFF0D9488),
      beforeA: Color(0xFFDC2626),
      beforeB: Color(0xFFEA580C),
      idleA: Color(0xFF78716C),
      idleB: Color(0xFFA8A29E),
    ),
    shape: CardShape.soft,
    defaultFont: ThemeFontChoice.serif,
    alpha: 1.0,
    bgStyle: BgStyle.solid,
  ),
  const _BuiltinTheme(
    id: 'ice_light',
    palette: ThemePalette(
      dark: false,
      bg: Color(0xFFEFF6FF),
      bgEnd: Color(0xFFDBEAFE),
      surface: Color(0xFFFFFFFF),
      surfaceSolid: Color(0xFFFFFFFF),
      surfaceHi: Color(0xFFDBEAFE),
      onBg: Color(0xFF0F172A),
      muted: Color(0xFF475569),
      accent: Color(0xFF0284C7),
      lessonA: Color(0xFF0284C7),
      lessonB: Color(0xFF38BDF8),
      breakA: Color(0xFF059669),
      breakB: Color(0xFF0D9488),
      beforeA: Color(0xFFD97706),
      beforeB: Color(0xFFEA580C),
      idleA: Color(0xFF64748B),
      idleB: Color(0xFF94A3B8),
    ),
    shape: CardShape.round,
    defaultFont: ThemeFontChoice.sans,
    alpha: 0.96,
    bgStyle: BgStyle.gradient,
  ),
];

ThemePalette customPalette(Color bg, Color accent, Color accent2) {
  final dark = bg.computeLuminance() < 0.5;
  final tint = dark ? Colors.white : Colors.black;
  final surface = Color.lerp(bg, tint, dark ? 0.08 : 0.04)!;
  return ThemePalette(
    dark: dark,
    bg: bg,
    bgEnd: Color.lerp(bg, accent, 0.16)!,
    surface: surface,
    surfaceSolid: surface,
    surfaceHi: Color.lerp(bg, tint, 0.14)!,
    onBg: dark ? const Color(0xFFF2F4FF) : const Color(0xFF14172B),
    muted: dark ? const Color(0xFF9AA3C0) : const Color(0xFF5A627E),
    accent: accent,
    lessonA: accent,
    lessonB: accent2,
    breakA: const Color(0xFF14B8A6),
    breakB: const Color(0xFF22C55E),
    beforeA: const Color(0xFFF59E0B),
    beforeB: const Color(0xFFF97316),
    idleA: const Color(0xFF475569),
    idleB: const Color(0xFF1E293B),
  );
}

ThemePalette paletteFor(String id, ThemeSettings s, {bool applyOverride = true}) {
  late ThemePalette pal;
  if (id == 'custom') {
    pal = customPalette(
      Color(s.customBg),
      Color(s.customAccent),
      Color(s.customAccent2),
    );
  } else {
    pal = _builtins.first.palette;
    for (final b in _builtins) {
      if (b.id == id) {
        pal = b.palette;
        break;
      }
    }
  }
  if (applyOverride && s.accentOverride != 0 && id != 'custom') {
    pal = pal.withAccent(Color(s.accentOverride));
  }
  return pal;
}

ThemeSettings applyThemePreset(ThemeSettings s, String id) {
  for (final b in _builtins) {
    if (b.id == id) {
      return s.copyWith(
        themeId: id,
        cardShape: b.shape,
        cardAlpha: b.alpha,
        bgStyle: b.bgStyle,
        accentOverride: 0,
        effect: b.defaultEffect,
        newYearSnow: b.defaultEffect == ThemeEffect.snow,
        newYearGarland: b.defaultGarland,
      );
    }
  }
  return s.copyWith(themeId: 'custom', accentOverride: 0);
}

String? fontFamilyFor(ThemeSettings s) {
  return switch (s.font) {
    ThemeFontChoice.sans => 'ClassFlowSans',
    ThemeFontChoice.condensed => 'ClassFlowCondensed',
    ThemeFontChoice.mono => 'ClassFlowMono',
    ThemeFontChoice.light => 'ClassFlowLight',
    ThemeFontChoice.serif => 'serif',
    ThemeFontChoice.custom =>
      s.customFontPath.isNotEmpty ? 'ClassFlowCustom' : 'ClassFlowSans',
  };
}

class WidgetVisualSpec {
  const WidgetVisualSpec({
    required this.bgA,
    required this.bgB,
    required this.accent,
    required this.textColor,
    required this.mutedColor,
    required this.borderColor,
    required this.glow,
  });

  final Color bgA;
  final Color bgB;
  final Color accent;
  final Color textColor;
  final Color mutedColor;
  final Color borderColor;
  final bool glow;
}

WidgetVisualSpec specForWidget(ThemeSettings s, ThemePalette appPalette) {
  final basePal =
      s.widgetThemeId == 'app' ? appPalette : paletteFor(s.widgetThemeId, s);
  late WidgetVisualSpec spec;

  switch (s.widgetStyle) {
    case WidgetStyle.obsidian:
      spec = WidgetVisualSpec(
        bgA: basePal.surfaceSolid,
        bgB: basePal.bgEnd,
        accent: basePal.accent,
        textColor: basePal.onBg,
        mutedColor: basePal.muted,
        borderColor: basePal.borderSubtle,
        glow: false,
      );
    case WidgetStyle.classic:
      final useGlass = s.widgetBg == WidgetBg.glass;
      final useSolid = s.widgetBg == WidgetBg.solid;
      spec = WidgetVisualSpec(
        bgA: useGlass
            ? basePal.surfaceSolid.withValues(alpha: 0.45)
            : basePal.surfaceSolid,
        bgB: useSolid
            ? basePal.surfaceSolid
            : (useGlass
                ? basePal.bgEnd.withValues(alpha: 0.40)
                : basePal.bgEnd),
        accent: basePal.accent,
        textColor: basePal.onBg,
        mutedColor: basePal.muted,
        borderColor: basePal.borderSubtle,
        glow: false,
      );
    case WidgetStyle.neon:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF0C051C),
        bgB: Color(0xFF1F0942),
        accent: Color(0xFFFF2BD6),
        textColor: Color(0xFFFDF4FF),
        mutedColor: Color(0xFFC4A7E7),
        borderColor: Color(0x88FF2BD6),
        glow: true,
      );
    case WidgetStyle.glass:
      spec = WidgetVisualSpec(
        bgA: const Color(0xFFFFFFFF).withValues(alpha: 0.22),
        bgB: const Color(0xFF93C5FD).withValues(alpha: 0.16),
        accent: const Color(0xFF7DD3FC),
        textColor: Colors.white,
        mutedColor: Colors.white70,
        borderColor: Colors.white.withValues(alpha: 0.35),
        glow: false,
      );
    case WidgetStyle.minimal:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFFFFFFFF),
        bgB: Color(0xFFF1F5F9),
        accent: Color(0xFF2563EB),
        textColor: Color(0xFF0F172A),
        mutedColor: Color(0xFF64748B),
        borderColor: Color(0xFFE2E8F0),
        glow: false,
      );
    case WidgetStyle.cyber:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF031210),
        bgB: Color(0xFF062924),
        accent: Color(0xFF00FF9C),
        textColor: Color(0xFFD8FFF2),
        mutedColor: Color(0xFF6FB5A2),
        borderColor: Color(0x8800FF9C),
        glow: true,
      );
    case WidgetStyle.nature:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF0E2317),
        bgB: Color(0xFF1A422B),
        accent: Color(0xFF4ADE80),
        textColor: Color(0xFFEAF5EC),
        mutedColor: Color(0xFF9BC2A8),
        borderColor: Color(0x554ADE80),
        glow: false,
      );
    case WidgetStyle.liquid:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF0B1536),
        bgB: Color(0xFF1E1B4B),
        accent: Color(0xFF38BDF8),
        textColor: Color(0xFFEFF6FF),
        mutedColor: Color(0xFF93A5CE),
        borderColor: Color(0x6638BDF8),
        glow: true,
      );
    case WidgetStyle.darkFantasy:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF160B18),
        bgB: Color(0xFF2B1224),
        accent: Color(0xFFF43F5E),
        textColor: Color(0xFFFDF2F8),
        mutedColor: Color(0xFFCBA6B7),
        borderColor: Color(0x66F43F5E),
        glow: true,
      );
    case WidgetStyle.retro:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF1F1638),
        bgB: Color(0xFF3A1C4A),
        accent: Color(0xFFFBBF24),
        textColor: Color(0xFFFFFBEB),
        mutedColor: Color(0xFFFDE68A),
        borderColor: Color(0x88FBBF24),
        glow: false,
      );
    case WidgetStyle.elegant:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF141416),
        bgB: Color(0xFF23201C),
        accent: Color(0xFFD4AF37),
        textColor: Color(0xFFFAF7F0),
        mutedColor: Color(0xFFB5ABA0),
        borderColor: Color(0x66D4AF37),
        glow: false,
      );
    case WidgetStyle.space:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF050816),
        bgB: Color(0xFF0F172A),
        accent: Color(0xFF818CF8),
        textColor: Color(0xFFF8FAFC),
        mutedColor: Color(0xFF94A3B8),
        borderColor: Color(0x66818CF8),
        glow: true,
      );
    case WidgetStyle.newYear:
      spec = const WidgetVisualSpec(
        bgA: Color(0xFF061511),
        bgB: Color(0xFF102A21),
        accent: Color(0xFFFBBF24),
        textColor: Color(0xFFF8FAFC),
        mutedColor: Color(0xFFA7C7BA),
        borderColor: Color(0x6610B981),
        glow: true,
      );
  }

  final customText = s.widgetTextColor != 0 ? Color(s.widgetTextColor) : null;
  return WidgetVisualSpec(
    bgA: spec.bgA.withValues(alpha: (spec.bgA.a * s.widgetAlpha).clamp(0.15, 1.0)),
    bgB: spec.bgB.withValues(alpha: (spec.bgB.a * s.widgetAlpha).clamp(0.15, 1.0)),
    accent: spec.accent,
    textColor: customText ?? spec.textColor,
    mutedColor: customText != null
        ? customText.withValues(alpha: 0.72)
        : spec.mutedColor,
    borderColor: spec.borderColor,
    glow: spec.glow,
  );
}
