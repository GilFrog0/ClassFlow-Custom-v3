enum CardShape {
  square('Квадрат', 0.25, 6),
  soft('Мягкие', 0.65, 14),
  round('Круглые', 1.0, 22),
  pill('Капсулы', 1.45, 32);

  const CardShape(this.label, this.scale, this.widgetRadius);
  final String label;
  final double scale;
  final double widgetRadius;
}

enum NavBarStyle {
  capsule('Капсула'),
  soft('Мягкий'),
  square('Квадрат'),
  glass('Стекло');

  const NavBarStyle(this.label);
  final String label;
}

enum ThemeEffect {
  none('Без эффекта'),
  snow('Снег'),
  sakura('Сакура'),
  leaves('Листья'),
  stars('Звёзды'),
  rain('Дождь');

  const ThemeEffect(this.label);
  final String label;
}

enum ThemeFontChoice {
  sans('Обычный'),
  condensed('Компактный'),
  mono('Моно'),
  light('Лёгкий'),
  serif('Серифный'),
  custom('Свой (.ttf / .otf)');

  const ThemeFontChoice(this.label);
  final String label;
}

enum BgStyle {
  solid('Цвет'),
  gradient('Градиент'),
  aurora('Сияние');

  const BgStyle(this.label);
  final String label;
}

enum AnimMode {
  off('Выкл', 0.0),
  normal('Обычные', 1.0),
  slow('Плавные', 1.7);

  const AnimMode(this.label, this.scale);
  final String label;
  final double scale;
}

enum WidgetBg {
  gradient('Градиент'),
  solid('Цвет'),
  glass('Стекло');

  const WidgetBg(this.label);
  final String label;
}

enum WidgetStyle {
  classic('Классика'),
  obsidian('Obsidian'),
  neon('Neon'),
  glass('Glass'),
  minimal('Minimal'),
  cyber('Cyber'),
  nature('Nature'),
  liquid('Liquid'),
  darkFantasy('Dark Fantasy'),
  retro('Retro'),
  elegant('Elegant'),
  space('Space'),
  newYear('Новогодняя');

  const WidgetStyle(this.label);
  final String label;
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  if (name == null) return fallback;
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

class ThemeSettings {
  const ThemeSettings({
    this.themeId = 'obsidian_blue',
    this.cardShape = CardShape.round,
    this.navStyle = NavBarStyle.capsule,
    this.font = ThemeFontChoice.sans,
    this.customFontPath = '',
    this.customFontName = '',
    this.cardAlpha = 0.96,
    this.bgStyle = BgStyle.solid,
    this.bgImagePath = '',
    this.bgImageDim = 0.50,
    this.animation = AnimMode.normal,
    this.accentOverride = 0,
    this.followSystemTheme = false,
    this.customBg = 0xFF0F1014,
    this.customAccent = 0xFF3B82F6,
    this.customAccent2 = 0xFF60A5FA,
    this.newYearSnow = true,
    this.newYearGarland = false,
    this.effect = ThemeEffect.none,
    this.selectedIconId = 'face_main',
    this.ramEconomy = true,
    this.widgetThemeId = 'app',
    this.widgetBg = WidgetBg.solid,
    this.widgetAlpha = 1.0,
    this.widgetCorner = CardShape.round,
    this.widgetTextScale = 1.0,
    this.widgetStyle = WidgetStyle.obsidian,
    this.widgetTextColor = 0,
    this.widgetShowRoom = true,
    this.widgetShowNext = true,
    this.widgetShowProgress = true,
    this.widgetBgImagePath = '',
    this.widgetBgImageDim = 0.45,
  });

  final String themeId;
  final CardShape cardShape;
  final NavBarStyle navStyle;
  final ThemeFontChoice font;
  final String customFontPath;
  final String customFontName;
  final double cardAlpha;
  final BgStyle bgStyle;
  final String bgImagePath;
  final double bgImageDim;
  final AnimMode animation;
  final int accentOverride; // 0 = по умолчанию темы
  final bool followSystemTheme;
  final int customBg;
  final int customAccent;
  final int customAccent2;
  final bool newYearSnow;
  final bool newYearGarland;
  final ThemeEffect effect;
  final String selectedIconId;
  final bool ramEconomy;

  final String widgetThemeId;
  final WidgetBg widgetBg;
  final double widgetAlpha;
  final CardShape widgetCorner;
  final double widgetTextScale;
  final WidgetStyle widgetStyle;
  final int widgetTextColor;
  final bool widgetShowRoom;
  final bool widgetShowNext;
  final bool widgetShowProgress;
  final String widgetBgImagePath;
  final double widgetBgImageDim;

  ThemeSettings copyWith({
    String? themeId,
    CardShape? cardShape,
    NavBarStyle? navStyle,
    ThemeFontChoice? font,
    String? customFontPath,
    String? customFontName,
    double? cardAlpha,
    BgStyle? bgStyle,
    String? bgImagePath,
    double? bgImageDim,
    AnimMode? animation,
    int? accentOverride,
    bool? followSystemTheme,
    int? customBg,
    int? customAccent,
    int? customAccent2,
    bool? newYearSnow,
    bool? newYearGarland,
    ThemeEffect? effect,
    String? selectedIconId,
    bool? ramEconomy,
    String? widgetThemeId,
    WidgetBg? widgetBg,
    double? widgetAlpha,
    CardShape? widgetCorner,
    double? widgetTextScale,
    WidgetStyle? widgetStyle,
    int? widgetTextColor,
    bool? widgetShowRoom,
    bool? widgetShowNext,
    bool? widgetShowProgress,
    String? widgetBgImagePath,
    double? widgetBgImageDim,
  }) {
    return ThemeSettings(
      themeId: themeId ?? this.themeId,
      cardShape: cardShape ?? this.cardShape,
      navStyle: navStyle ?? this.navStyle,
      font: font ?? this.font,
      customFontPath: customFontPath ?? this.customFontPath,
      customFontName: customFontName ?? this.customFontName,
      cardAlpha: cardAlpha ?? this.cardAlpha,
      bgStyle: bgStyle ?? this.bgStyle,
      bgImagePath: bgImagePath ?? this.bgImagePath,
      bgImageDim: bgImageDim ?? this.bgImageDim,
      animation: animation ?? this.animation,
      accentOverride: accentOverride ?? this.accentOverride,
      followSystemTheme: followSystemTheme ?? this.followSystemTheme,
      customBg: customBg ?? this.customBg,
      customAccent: customAccent ?? this.customAccent,
      customAccent2: customAccent2 ?? this.customAccent2,
      newYearSnow: newYearSnow ?? this.newYearSnow,
      newYearGarland: newYearGarland ?? this.newYearGarland,
      effect: effect ?? this.effect,
      selectedIconId: selectedIconId ?? this.selectedIconId,
      ramEconomy: ramEconomy ?? this.ramEconomy,
      widgetThemeId: widgetThemeId ?? this.widgetThemeId,
      widgetBg: widgetBg ?? this.widgetBg,
      widgetAlpha: widgetAlpha ?? this.widgetAlpha,
      widgetCorner: widgetCorner ?? this.widgetCorner,
      widgetTextScale: widgetTextScale ?? this.widgetTextScale,
      widgetStyle: widgetStyle ?? this.widgetStyle,
      widgetTextColor: widgetTextColor ?? this.widgetTextColor,
      widgetShowRoom: widgetShowRoom ?? this.widgetShowRoom,
      widgetShowNext: widgetShowNext ?? this.widgetShowNext,
      widgetShowProgress: widgetShowProgress ?? this.widgetShowProgress,
      widgetBgImagePath: widgetBgImagePath ?? this.widgetBgImagePath,
      widgetBgImageDim: widgetBgImageDim ?? this.widgetBgImageDim,
    );
  }

  double radiusValue(double base) => base * cardShape.scale;

  Duration animDuration(int baseMs) =>
      Duration(milliseconds: (baseMs * animation.scale).round());

  Map<String, dynamic> toJson() => {
        'themeId': themeId,
        'cardShape': cardShape.name,
        'navStyle': navStyle.name,
        'font': font.name,
        'customFontPath': customFontPath,
        'customFontName': customFontName,
        'cardAlpha': cardAlpha,
        'bgStyle': bgStyle.name,
        'bgImagePath': bgImagePath,
        'bgImageDim': bgImageDim,
        'animation': animation.name,
        'accentOverride': accentOverride,
        'followSystemTheme': followSystemTheme,
        'customBg': customBg,
        'customAccent': customAccent,
        'customAccent2': customAccent2,
        'newYearSnow': newYearSnow,
        'newYearGarland': newYearGarland,
        'effect': effect.name,
        'selectedIconId': selectedIconId,
        'ramEconomy': ramEconomy,
        'widgetThemeId': widgetThemeId,
        'widgetBg': widgetBg.name,
        'widgetAlpha': widgetAlpha,
        'widgetCorner': widgetCorner.name,
        'widgetTextScale': widgetTextScale,
        'widgetStyle': widgetStyle.name,
        'widgetTextColor': widgetTextColor,
        'widgetShowRoom': widgetShowRoom,
        'widgetShowNext': widgetShowNext,
        'widgetShowProgress': widgetShowProgress,
        'widgetBgImagePath': widgetBgImagePath,
        'widgetBgImageDim': widgetBgImageDim,
      };

  factory ThemeSettings.fromJson(Map<String, dynamic>? json) {
    const d = ThemeSettings();
    if (json == null) return d;
    return ThemeSettings(
      themeId: (json['themeId'] as String?) ?? d.themeId,
      cardShape: _enumByName(CardShape.values, json['cardShape'] as String?, d.cardShape),
      navStyle: _enumByName(NavBarStyle.values, json['navStyle'] as String?, d.navStyle),
      font: _enumByName(ThemeFontChoice.values, json['font'] as String?, d.font),
      customFontPath: (json['customFontPath'] as String?) ?? d.customFontPath,
      customFontName: (json['customFontName'] as String?) ?? d.customFontName,
      cardAlpha: ((json['cardAlpha'] as num?)?.toDouble() ?? d.cardAlpha).clamp(0.12, 1.0),
      bgStyle: _enumByName(BgStyle.values, json['bgStyle'] as String?, d.bgStyle),
      bgImagePath: (json['bgImagePath'] as String?) ?? d.bgImagePath,
      bgImageDim: ((json['bgImageDim'] as num?)?.toDouble() ?? d.bgImageDim).clamp(0.0, 0.85),
      animation: _enumByName(AnimMode.values, json['animation'] as String?, d.animation),
      accentOverride: (json['accentOverride'] as num?)?.toInt() ?? d.accentOverride,
      followSystemTheme: json['followSystemTheme'] as bool? ?? d.followSystemTheme,
      customBg: (json['customBg'] as num?)?.toInt() ?? d.customBg,
      customAccent: (json['customAccent'] as num?)?.toInt() ?? d.customAccent,
      customAccent2: (json['customAccent2'] as num?)?.toInt() ?? d.customAccent2,
      newYearSnow: json['newYearSnow'] as bool? ?? d.newYearSnow,
      newYearGarland: json['newYearGarland'] as bool? ?? d.newYearGarland,
      effect: _enumByName(ThemeEffect.values, json['effect'] as String?, d.effect),
      selectedIconId: (json['selectedIconId'] as String?) ?? d.selectedIconId,
      ramEconomy: json['ramEconomy'] as bool? ?? d.ramEconomy,
      widgetThemeId: (json['widgetThemeId'] as String?) ?? d.widgetThemeId,
      widgetBg: _enumByName(WidgetBg.values, json['widgetBg'] as String?, d.widgetBg),
      widgetAlpha: ((json['widgetAlpha'] as num?)?.toDouble() ?? d.widgetAlpha).clamp(0.15, 1.0),
      widgetCorner: _enumByName(CardShape.values, json['widgetCorner'] as String?, d.widgetCorner),
      widgetTextScale: ((json['widgetTextScale'] as num?)?.toDouble() ?? d.widgetTextScale).clamp(0.8, 1.3),
      widgetStyle: _enumByName(WidgetStyle.values, json['widgetStyle'] as String?, d.widgetStyle),
      widgetTextColor: (json['widgetTextColor'] as num?)?.toInt() ?? d.widgetTextColor,
      widgetShowRoom: json['widgetShowRoom'] as bool? ?? d.widgetShowRoom,
      widgetShowNext: json['widgetShowNext'] as bool? ?? d.widgetShowNext,
      widgetShowProgress: json['widgetShowProgress'] as bool? ?? d.widgetShowProgress,
      widgetBgImagePath: (json['widgetBgImagePath'] as String?) ?? d.widgetBgImagePath,
      widgetBgImageDim: ((json['widgetBgImageDim'] as num?)?.toDouble() ?? d.widgetBgImageDim).clamp(0.0, 0.85),
    );
  }
}
