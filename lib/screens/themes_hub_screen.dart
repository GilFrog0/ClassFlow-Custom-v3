import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../data/app_icons_catalog.dart';
import '../models/classflow_models.dart';
import '../models/theme_settings.dart';
import '../theme/palettes.dart';
import '../utils/theme_helper.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/themed_background.dart';

class ThemesHubScreen extends StatefulWidget {
  const ThemesHubScreen({
    super.key,
    required this.settings,
    required this.onUpdateTheme,
    required this.onOpenLegacyThemes,
  });

  final AppSettings settings;
  final ValueChanged<ThemeSettings> onUpdateTheme;
  final VoidCallback onOpenLegacyThemes;

  @override
  State<ThemesHubScreen> createState() => _ThemesHubScreenState();
}

class _ThemesHubScreenState extends State<ThemesHubScreen> {
  static const _channel = MethodChannel('com.classflow.app/widgets');

  int _tab = 0; // 0 = Палитры, 1 = Стиль и обои, 2 = Иконки (29)
  String _cat = 'Все';

  static const _accents = [
    0xFF3B82F6,
    0xFF8B5CF6,
    0xFF10B981,
    0xFFEF4444,
    0xFFF59E0B,
    0xFFEC4899,
    0xFF06B6D4,
    0xFFF8FAFC,
    0xFF6366F1,
    0xFF14B8A6,
    0xFFFB7185,
    0xFFFBBF24,
  ];

  Future<void> _pickWallpaper() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (picked == null) return;
      final ts = widget.settings.themeSettings;
      widget.onUpdateTheme(ts.copyWith(bgImagePath: picked.path));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Обои приложения установлены')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось выбрать фото из галереи')),
      );
    }
  }

  Future<void> _applyLauncherIcon(AppIconEntry item) async {
    final ts = widget.settings.themeSettings;
    widget.onUpdateTheme(ts.copyWith(selectedIconId: item.id));
    HapticFeedback.lightImpact();
    try {
      await _channel.invokeMethod<bool>('setAppIcon', {'iconId': item.id});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Иконка «${item.title}» установлена (лаунчер обновится за пару секунд)'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось сменить системную иконку')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = activePalette(widget.settings,
        platformBrightness: MediaQuery.platformBrightnessOf(context));
    final ts = widget.settings.themeSettings;

    return ThemedBackground(
      settings: ts,
      palette: p,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          title: Text(
            switch (_tab) {
              1 => 'ОФОРМЛЕНИЕ И ОБОИ',
              2 => 'ИКОНКИ (${kAppIconsCatalog.length})',
              _ => 'ТЕМЫ И ПАЛИТРЫ',
            },
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.3,
              color: p.onBg,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Выбрать обои из галереи',
              icon: Icon(Icons.wallpaper_rounded, color: p.onBg),
              onPressed: _pickWallpaper,
            ),
          ],
        ),
        body: switch (_tab) {
          1 => _buildStyleTab(p, ts),
          2 => _buildIconsTab(p, ts),
          _ => _buildPalettesTab(p, ts),
        },
        bottomNavigationBar: FloatingNavBar(
          palette: p,
          style: ts.navStyle,
          selectedIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
          items: const [
            FloatingNavItem(icon: Icons.palette_outlined, activeIcon: Icons.palette_rounded, label: 'Палитры'),
            FloatingNavItem(icon: Icons.tune_outlined, activeIcon: Icons.tune_rounded, label: 'Стиль'),
            FloatingNavItem(icon: Icons.apps_outlined, activeIcon: Icons.apps_rounded, label: 'Иконки'),
          ],
        ),
      ),
    );
  }

  Widget _buildPalettesTab(ThemePalette p, ThemeSettings ts) {
    const cats = ['Все', 'Тёмные', 'Сезонные', 'Неон', 'Светлые'];
    String mapCat(String c) => switch (c) {
          'Тёмные' => 'dark',
          'Сезонные' => 'seasonal',
          'Неон' => 'neon',
          'Светлые' => 'light',
          _ => 'all',
        };
    final wanted = mapCat(_cat);
    final items = wanted == 'all'
        ? themeList
        : themeList.where((t) => t.category == wanted).toList();

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: cats.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = cats[i];
              final active = _cat == c;
              return ChoiceChip(
                label: Text(c),
                selected: active,
                onSelected: (_) => setState(() => _cat = c),
                selectedColor: p.accent,
                backgroundColor: p.surfaceSolid,
                labelStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? p.accentFg : p.onBg,
                ),
                side: BorderSide(color: active ? p.accent : p.borderSubtle),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.65,
            ),
            itemBuilder: (_, i) {
              final info = items[i];
              final pal = paletteFor(info.id, ts, applyOverride: false);
              final active = ts.themeId == info.id;
              return InkWell(
                onTap: () => widget.onUpdateTheme(applyThemePreset(ts, info.id)),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: pal.bg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: active ? pal.accent : Colors.white.withValues(alpha: 0.14),
                      width: active ? 2.2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              info.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: pal.onBg,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              info.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10.5, color: pal.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(radius: 6, backgroundColor: pal.accent),
                          const SizedBox(height: 4),
                          CircleAvatar(radius: 6, backgroundColor: pal.lessonB),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStyleTab(ThemePalette p, ThemeSettings ts) {
    Widget card(String title, Widget child) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: p.onBg,
                ),
              ),
              const SizedBox(height: 10),
              child,
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      children: [
        card(
          'Обои приложения',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _pickWallpaper,
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: p.accentFg,
                      ),
                      icon: const Icon(Icons.photo_library_rounded, size: 18),
                      label: const Text('Из галереи'),
                    ),
                  ),
                  if (ts.bgImagePath.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () =>
                          widget.onUpdateTheme(ts.copyWith(bgImagePath: '')),
                      child: const Text('Сбросить'),
                    ),
                  ],
                ],
              ),
              if (ts.bgImagePath.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Затемнение обоев: ${(ts.bgImageDim * 100).round()}%',
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
                Slider(
                  value: ts.bgImageDim,
                  min: 0.0,
                  max: 0.85,
                  activeColor: p.accent,
                  onChanged: (v) =>
                      widget.onUpdateTheme(ts.copyWith(bgImageDim: v)),
                ),
              ],
            ],
          ),
        ),
        card(
          'Акцентный цвет',
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ..._accents.map((hex) {
                final sel = ts.accentOverride == hex;
                return GestureDetector(
                  onTap: () => widget.onUpdateTheme(ts.copyWith(accentOverride: hex)),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(hex),
                      border: Border.all(
                        color: sel ? Colors.white : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                  ),
                );
              }),
              ActionChip(
                label: const Text('Сброс'),
                onPressed: () => widget.onUpdateTheme(ts.copyWith(accentOverride: 0)),
              ),
            ],
          ),
        ),
        card(
          'Форма нижней панели',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: NavBarStyle.values.map((st) {
              final sel = ts.navStyle == st;
              return ChoiceChip(
                label: Text(st.label),
                selected: sel,
                selectedColor: p.accent,
                labelStyle: TextStyle(
                  color: sel ? p.accentFg : p.onBg,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => widget.onUpdateTheme(ts.copyWith(navStyle: st)),
              );
            }).toList(),
          ),
        ),
        card(
          'Форма карточек',
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: CardShape.values.map((sh) {
              final sel = ts.cardShape == sh;
              return ChoiceChip(
                label: Text(sh.label),
                selected: sel,
                selectedColor: p.accent,
                labelStyle: TextStyle(
                  color: sel ? p.accentFg : p.onBg,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => widget.onUpdateTheme(ts.copyWith(cardShape: sh)),
              );
            }).toList(),
          ),
        ),
        card(
          'Сезонные эффекты (для любой темы)',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ThemeEffect.values.map((fx) {
                  final sel = ts.effect == fx;
                  return ChoiceChip(
                    label: Text(fx.label),
                    selected: sel,
                    selectedColor: p.accent,
                    labelStyle: TextStyle(
                      color: sel ? p.accentFg : p.onBg,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => widget.onUpdateTheme(ts.copyWith(effect: fx)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Новогодняя гирлянда сверху', style: TextStyle(color: p.onBg, fontSize: 13.5)),
                value: ts.newYearGarland,
                onChanged: (v) => widget.onUpdateTheme(ts.copyWith(newYearGarland: v)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Экономия ОЗУ (минимум анимаций)', style: TextStyle(color: p.onBg, fontSize: 13.5)),
                value: ts.ramEconomy,
                onChanged: (v) => widget.onUpdateTheme(ts.copyWith(ramEconomy: v)),
              ),
            ],
          ),
        ),
        card(
          'Фон и прозрачность карточек (${(ts.cardAlpha * 100).round()}%)',
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                children: BgStyle.values.map((b) {
                  final sel = ts.bgStyle == b;
                  return ChoiceChip(
                    label: Text(b.label),
                    selected: sel,
                    selectedColor: p.accent,
                    labelStyle: TextStyle(
                      color: sel ? p.accentFg : p.onBg,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => widget.onUpdateTheme(ts.copyWith(bgStyle: b)),
                  );
                }).toList(),
              ),
              Slider(
                value: ts.cardAlpha,
                min: 0.25,
                max: 1.0,
                activeColor: p.accent,
                onChanged: (v) => widget.onUpdateTheme(ts.copyWith(cardAlpha: v)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIconsTab(ThemePalette p, ThemeSettings ts) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: kAppIconsCatalog.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.84,
      ),
      itemBuilder: (_, i) {
        final item = kAppIconsCatalog[i];
        final sel = ts.selectedIconId == item.id;
        return InkWell(
          onTap: () => _applyLauncherIcon(item),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: sel ? p.accent : p.borderSubtle,
                width: sel ? 2 : 1,
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      item.assetPath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Icon(Icons.pets_rounded, color: p.accent),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: sel ? p.accent : p.onBg,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
