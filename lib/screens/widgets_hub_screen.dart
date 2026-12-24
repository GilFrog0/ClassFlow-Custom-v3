import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/classflow_models.dart';
import '../models/theme_settings.dart';
import '../utils/theme_helper.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/themed_background.dart';
import 'mods_screen.dart';
import 'widgets_screen.dart';

class _WidgetCardEntry {
  const _WidgetCardEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.pinSize,
    required this.icon,
    this.isFolder = false,
    this.isMedia = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category; // school | folders | system | decor
  final String pinSize;
  final IconData icon;
  final bool isFolder;
  final bool isMedia;
}

const List<_WidgetCardEntry> _kWidgets = [
  _WidgetCardEntry(
    id: 'school_4x2',
    title: 'ШКОЛА 4×2',
    subtitle: 'Урок, кабинет и кольцо таймера',
    category: 'school',
    pinSize: '4x2',
    icon: Icons.school_rounded,
  ),
  _WidgetCardEntry(
    id: 'school_2x2',
    title: 'ШКОЛА 2×2',
    subtitle: 'Компактный таймер до звонка',
    category: 'school',
    pinSize: '2x2',
    icon: Icons.timelapse_rounded,
  ),
  _WidgetCardEntry(
    id: 'folder_3x3',
    title: 'ПАПКА 3×3',
    subtitle: 'До 9 приложений для Widget Stack',
    category: 'folders',
    pinSize: 'folder3x3',
    icon: Icons.apps_rounded,
    isFolder: true,
  ),
  _WidgetCardEntry(
    id: 'folder_2x2',
    title: 'ПАПКА 2×2',
    subtitle: 'До 4 приложений в компактной сетке',
    category: 'folders',
    pinSize: 'folder2x2',
    icon: Icons.grid_view_rounded,
    isFolder: true,
  ),
  _WidgetCardEntry(
    id: 'gallery_2x2',
    title: 'ГАЛЕРЕЯ 2×2',
    subtitle: 'Статичное фото без нагрузки на ОЗУ',
    category: 'decor',
    pinSize: 'media2x2',
    icon: Icons.photo_library_rounded,
    isMedia: true,
  ),
  _WidgetCardEntry(
    id: 'system_temp',
    title: 'ТЕМПЕРАТУРА 2×2',
    subtitle: 'Отдельный виджет: батарея и CPU',
    category: 'system',
    pinSize: 'temp2x2',
    icon: Icons.thermostat_rounded,
  ),
  _WidgetCardEntry(
    id: 'system_4x2',
    title: 'СИСТЕМА 4×2',
    subtitle: 'Отдельный виджет: батарея, CPU и ОЗУ',
    category: 'system',
    pinSize: 'system4x2',
    icon: Icons.memory_rounded,
  ),
  _WidgetCardEntry(
    id: 'clock_2x2',
    title: 'ЧАСЫ 2×2',
    subtitle: 'Отдельный виджет: крупные цифры',
    category: 'decor',
    pinSize: 'clock2x2',
    icon: Icons.access_time_rounded,
  ),
  _WidgetCardEntry(
    id: 'calendar_2x2',
    title: 'КАЛЕНДАРЬ 2×2',
    subtitle: 'Отдельный виджет: дата и день недели',
    category: 'decor',
    pinSize: 'calendar2x2',
    icon: Icons.calendar_month_rounded,
  ),
  _WidgetCardEntry(
    id: 'mascot_2x2',
    title: 'МОРДОЧКА 2×2',
    subtitle: 'Отдельный декор-виджет с нашей иконкой',
    category: 'decor',
    pinSize: 'mascot2x2',
    icon: Icons.pets_rounded,
  ),
];

class WidgetsHubScreen extends StatefulWidget {
  const WidgetsHubScreen({
    super.key,
    required this.settings,
    required this.schedule,
    required this.bells,
    required this.onUpdateTheme,
  });

  final AppSettings settings;
  final WeeklySchedule schedule;
  final List<BellSlot> bells;
  final ValueChanged<ThemeSettings> onUpdateTheme;

  @override
  State<WidgetsHubScreen> createState() => _WidgetsHubScreenState();
}

class _WidgetsHubScreenState extends State<WidgetsHubScreen> {
  static const _channel = MethodChannel('com.classflow.app/widgets');

  int _tab = 0; // 0=Главная, 1=Школа, 2=Папки, 3=Система, 4=Декор, 5=Моды
  Map<String, dynamic>? _thermal;

  @override
  void initState() {
    super.initState();
    _loadThermal();
  }

  Future<void> _loadThermal() async {
    try {
      final res = await _channel
          .invokeMapMethod<String, dynamic>('getDeviceThermalInfo');
      if (mounted && res != null) {
        setState(() => _thermal = res);
      }
    } catch (_) {}
  }

  Future<void> _pin(String size) async {
    try {
      final ok = await _channel.invokeMethod<bool>('pinWidget', {'size': size});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok == true
                ? 'Запрос на добавление виджета отправлен'
                : 'Зажми рабочий стол → Виджеты → ClassFlow',
          ),
        ),
      );
    } catch (_) {}
  }

  Future<void> _openQuickSettings(_WidgetCardEntry entry) async {
    if (entry.isFolder) {
      try {
        await _channel.invokeMethod<void>('openFolderConfig');
      } catch (_) {}
      return;
    }
    if (entry.isMedia) {
      try {
        await _channel.invokeMethod<void>('openMediaConfig');
      } catch (_) {}
      return;
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WidgetsScreen(
          settings: widget.settings,
          schedule: widget.schedule,
          bells: widget.bells,
          onUpdateTheme: widget.onUpdateTheme,
        ),
      ),
    );
  }

  List<_WidgetCardEntry> _visible() {
    return switch (_tab) {
      1 => _kWidgets.where((w) => w.category == 'school').toList(),
      2 => _kWidgets.where((w) => w.category == 'folders').toList(),
      3 => _kWidgets.where((w) => w.category == 'system').toList(),
      4 => _kWidgets.where((w) => w.category == 'decor').toList(),
      _ => _kWidgets,
    };
  }

  @override
  Widget build(BuildContext context) {
    final p = activePalette(widget.settings,
        platformBrightness: MediaQuery.platformBrightnessOf(context));
    final ts = widget.settings.themeSettings;
    final items = _visible();

    final batTemp = _thermal?['batteryTempC'];
    final cpuTemp = _thermal?['cpuTempC'];
    final ramUsed = _thermal?['ramUsedMb'];
    final ramTotal = _thermal?['ramTotalMb'];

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
            'ВИДЖЕТЫ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: p.onBg,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          children: [
            if (_thermal != null && (_tab == 0 || _tab == 3))
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.accent.withValues(alpha: 0.45)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _MiniStat(
                      label: 'Батарея',
                      value: batTemp != null ? '$batTemp°C' : 'Н/Д',
                      accent: p.accent,
                      muted: p.muted,
                    ),
                    _MiniStat(
                      label: 'CPU',
                      value: cpuTemp != null
                          ? '${(cpuTemp as num).toStringAsFixed(0)}°C'
                          : 'Н/Д',
                      accent: p.accent,
                      muted: p.muted,
                    ),
                    _MiniStat(
                      label: 'ОЗУ',
                      value: (ramUsed != null && ramTotal != null)
                          ? '${((ramUsed as int) / 1024).toStringAsFixed(1)}/${((ramTotal as int) / 1024).toStringAsFixed(0)} ГБ'
                          : 'Н/Д',
                      accent: p.accent,
                      muted: p.muted,
                    ),
                  ],
                ),
              ),
            ...items.map((w) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(w.icon, color: p.accent, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            w.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: p.onBg,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            w.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: p.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _openQuickSettings(w),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.22),
                          border: Border.all(
                            color: const Color(0xFF8B5CF6),
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.tune_rounded,
                          size: 18,
                          color: Color(0xFFA78BFA),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _pin(w.pinSize),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: p.accent.withValues(alpha: 0.16),
                          border: Border.all(color: p.accent, width: 1.2),
                        ),
                        child: Icon(Icons.add_rounded, size: 20, color: p.accent),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (_tab == 2)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Подсказка: после добавления приложений в папку удали их дубликаты с рабочего стола вручную (ограничение One UI).',
                  style: TextStyle(fontSize: 12, color: p.muted),
                ),
              ),
          ],
        ),
        bottomNavigationBar: FloatingNavBar(
          palette: p,
          style: ts.navStyle,
          scrollable: true,
          selectedIndex: _tab,
          onSelected: (i) {
            if (i == 5) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ModsScreen(settings: widget.settings),
                ),
              );
              return;
            }
            setState(() => _tab = i);
          },
          items: const [
            FloatingNavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Главная'),
            FloatingNavItem(icon: Icons.school_outlined, activeIcon: Icons.school_rounded, label: 'Школа'),
            FloatingNavItem(icon: Icons.apps_outlined, activeIcon: Icons.apps_rounded, label: 'Папки'),
            FloatingNavItem(icon: Icons.thermostat_outlined, activeIcon: Icons.thermostat_rounded, label: 'Система'),
            FloatingNavItem(icon: Icons.auto_awesome_outlined, activeIcon: Icons.auto_awesome_rounded, label: 'Декор'),
            FloatingNavItem(icon: Icons.arrow_forward_rounded, label: 'Моды'),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.accent,
    required this.muted,
  });

  final String label;
  final String value;
  final Color accent;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: muted)),
      ],
    );
  }
}
