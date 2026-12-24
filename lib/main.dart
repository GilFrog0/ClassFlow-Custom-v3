import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'data/default_data.dart';
import 'models/classflow_models.dart';
import 'models/theme_settings.dart';
import 'screens/games_hub_screen.dart';
import 'screens/hub_home_screen.dart';
import 'screens/mods_screen.dart';
import 'screens/school_hub_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/themes_hub_screen.dart';
import 'screens/themes_screen.dart';
import 'screens/widgets_hub_screen.dart';
import 'services/storage_service.dart';
import 'utils/schedule_timer.dart';
import 'utils/theme_helper.dart';
import 'widgets/themed_background.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.init();
  final initial = storage.loadSettings();
  await loadCustomFontIfPresent(initial.themeSettings.customFontPath);
  runApp(ClassFlowApp(storage: storage));
}

Future<void> loadCustomFontIfPresent(String path) async {
  if (path.isEmpty) return;
  try {
    final f = File(path);
    if (!await f.exists()) return;
    final bytes = await f.readAsBytes();
    final loader = FontLoader('ClassFlowCustom');
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
  } catch (_) {}
}

class ClassFlowApp extends StatefulWidget {
  final StorageService storage;

  const ClassFlowApp({super.key, required this.storage});

  @override
  State<ClassFlowApp> createState() => _ClassFlowAppState();
}

class _ClassFlowAppState extends State<ClassFlowApp>
    with WidgetsBindingObserver {
  static const _widgetChannel = MethodChannel('com.classflow.app/widgets');

  late final ValueNotifier<AppSettings> _settingsNotifier;
  late WeeklySchedule _schedule;
  late List<BellSlot> _bells;
  DateTime _now = DateTime.now();
  Timer? _clockTimer;
  String _lastBellAlertKey = '';
  String _lastSyncedPhaseKey = '';
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  AppSettings get _settings => _settingsNotifier.value;

  @override
  void initState() {
    super.initState();
    final initial = widget.storage.loadSettings();
    _settingsNotifier = ValueNotifier<AppSettings>(initial);
    _schedule = widget.storage.loadSchedule();
    _bells = widget.storage.loadBells();

    WidgetsBinding.instance.addObserver(this);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final now = DateTime.now();
      final live = computeLiveScheduleStatus(now, _schedule, _bells,
          language: _settings.language);
      final phaseKey =
          '${live.kind.name}|${live.headline}|${live.currentLesson?.number}|${live.nextLesson?.number}';
      if (_lastSyncedPhaseKey.isNotEmpty && _lastSyncedPhaseKey != phaseKey) {
        _syncAndroidWidgets();
      }
      _lastSyncedPhaseKey = phaseKey;
      setState(() => _now = now);
      _checkPreBellNotification(now);
    });
    _syncAndroidWidgets();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() => _now = DateTime.now());
      _syncAndroidWidgets();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    _settingsNotifier.dispose();
    super.dispose();
  }

  void _checkPreBellNotification(DateTime now) {
    final leadMin = _settings.notifyBeforeBellMin;
    if (leadMin <= 0) return;
    final live = computeLiveScheduleStatus(now, _schedule, _bells,
        language: _settings.language);
    if (live.remainingSeconds <= 0) return;
    if (live.remainingSeconds <= leadMin * 60 &&
        live.remainingSeconds >= leadMin * 60 - 2) {
      final key =
          '${now.year}-${now.month}-${now.day}-${live.headline}-${live.ringLabel}';
      if (_lastBellAlertKey == key) return;
      _lastBellAlertKey = key;
      if (_settings.notifySound) SystemSound.play(SystemSoundType.alert);
      if (_settings.notifyVibration) HapticFeedback.heavyImpact();
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: Text('Через $leadMin мин: ${live.ringLabel} (${live.headline})'),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Future<void> _syncAndroidWidgets() async {
    try {
      final schedMap = <String, dynamic>{};
      for (final entry in _schedule.entries) {
        schedMap[entry.key.name] = entry.value.map((e) => e.toJson()).toList();
      }
      final p = activePalette(_settings);
      final themeMap = _settings.themeSettings.toJson()
        ..['appShowRoom'] = _settings.showRoom
        ..['appLanguage'] = _settings.language.name
        ..['appDark'] = p.dark
        ..['appOnBg'] = p.onBg.toARGB32()
        ..['appSurfaceSolid'] = p.surfaceSolid.toARGB32()
        ..['appLessonA'] = p.lessonA.toARGB32()
        ..['appLessonB'] = p.lessonB.toARGB32()
        ..['appBreakA'] = p.breakA.toARGB32()
        ..['appBreakB'] = p.breakB.toARGB32()
        ..['appBeforeA'] = p.beforeA.toARGB32()
        ..['appBeforeB'] = p.beforeB.toARGB32()
        ..['appIdleA'] = p.idleA.toARGB32()
        ..['appIdleB'] = p.idleB.toARGB32();
      await _widgetChannel.invokeMethod<void>('syncData', {
        'scheduleJson': jsonEncode(schedMap),
        'bellsJson': jsonEncode(_bells.map((e) => e.toJson()).toList()),
        'themeJson': jsonEncode(themeMap),
      });
    } catch (_) {}
  }

  void _updateSettings(AppSettings next) {
    _settingsNotifier.value = next;
    widget.storage.saveSettings(next);
    _syncAndroidWidgets();
  }

  void _updateThemeSettings(ThemeSettings nextTheme) {
    _updateSettings(_settings.copyWith(themeSettings: nextTheme));
  }

  void _updateSchedule(WeeklySchedule next) {
    setState(() => _schedule = next);
    widget.storage.saveSchedule(next);
    _syncAndroidWidgets();
  }

  void _updateBells(List<BellSlot> next) {
    final byNum = <int, BellSlot>{for (final b in next) b.number: b};
    final updatedSchedule = <WeekdayKey, List<LessonItem>>{};
    for (final entry in _schedule.entries) {
      updatedSchedule[entry.key] = entry.value.map((lesson) {
        final match = byNum[lesson.number];
        if (match == null) return lesson;
        return lesson.copyWith(
          startTime: match.startTime,
          endTime: match.endTime,
        );
      }).toList();
    }
    setState(() {
      _bells = next;
      _schedule = updatedSchedule;
    });
    widget.storage.saveBells(next);
    widget.storage.saveSchedule(updatedSchedule);
    _syncAndroidWidgets();
  }

  void _toggleHomework(WeekdayKey day, String lessonId) {
    final next = Map<WeekdayKey, List<LessonItem>>.from(_schedule);
    final list = (next[day] ?? []).map((e) {
      return e.id == lessonId ? e.copyWith(done: !e.done) : e;
    }).toList();
    next[day] = list;
    _updateSchedule(next);
  }

  Future<void> _resetAll() async {
    await widget.storage.resetAllData();
    _settingsNotifier.value = const AppSettings();
    setState(() {
      _schedule = createDefaultSchedule();
      _bells = List<BellSlot>.from(kDefaultBells);
    });
    _syncAndroidWidgets();
  }

  Future<void> _editTitle() async {
    final ctx = _navKey.currentContext;
    if (ctx == null) return;
    final ctrl = TextEditingController(
      text: _settings.appTitle.isEmpty || _settings.appTitle == 'ClassFlow'
          ? 'ГЛАВНАЯ'
          : _settings.appTitle,
    );
    final ok = await showDialog<bool>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        title: const Text('Название главной'),
        content: TextField(
          controller: ctrl,
          maxLength: 24,
          decoration: const InputDecoration(hintText: 'ГЛАВНАЯ'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (ok == true) {
      _updateSettings(_settings.copyWith(appTitle: ctrl.text.trim()));
    }
  }

  void _openSchool() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<AppSettings>(
          valueListenable: _settingsNotifier,
          builder: (_, live, __) => SchoolHubScreen(
            settings: live,
            storage: widget.storage,
            now: _now,
            schedule: _schedule,
            bells: _bells,
            onUpdateSchedule: _updateSchedule,
            onUpdateBells: _updateBells,
            onUpdateSettings: _updateSettings,
            onToggleHomework: _toggleHomework,
          ),
        ),
      ),
    );
  }

  void _openWidgets() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<AppSettings>(
          valueListenable: _settingsNotifier,
          builder: (_, live, __) => WidgetsHubScreen(
            settings: live,
            schedule: _schedule,
            bells: _bells,
            onUpdateTheme: _updateThemeSettings,
          ),
        ),
      ),
    );
  }

  void _openGames() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<AppSettings>(
          valueListenable: _settingsNotifier,
          builder: (_, live, __) => GamesHubScreen(
            settings: live,
            storage: widget.storage,
          ),
        ),
      ),
    );
  }

  void _openMods() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<AppSettings>(
          valueListenable: _settingsNotifier,
          builder: (_, live, __) => ModsScreen(settings: live),
        ),
      ),
    );
  }

  void _openLegacyThemes() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<AppSettings>(
          valueListenable: _settingsNotifier,
          builder: (_, live, __) => ThemesScreen(
            settings: live,
            onUpdateTheme: _updateThemeSettings,
            onUpdateSettings: _updateSettings,
          ),
        ),
      ),
    );
  }

  void _openThemes() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<AppSettings>(
          valueListenable: _settingsNotifier,
          builder: (_, live, __) => ThemesHubScreen(
            settings: live,
            onUpdateTheme: _updateThemeSettings,
            onOpenLegacyThemes: _openLegacyThemes,
          ),
        ),
      ),
    );
  }

  void _openSettings() {
    _navKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ValueListenableBuilder<AppSettings>(
          valueListenable: _settingsNotifier,
          builder: (_, live, __) => SettingsScreen(
            settings: live,
            storage: widget.storage,
            schedule: _schedule,
            onUpdateSettings: _updateSettings,
            onImportSchedule: _updateSchedule,
            onApplyBells: _updateBells,
            onOpenThemes: _openThemes,
            onOpenWidgets: _openWidgets,
            onResetAll: _resetAll,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final platBright = MediaQuery.platformBrightnessOf(context);
    return ValueListenableBuilder<AppSettings>(
      valueListenable: _settingsNotifier,
      builder: (context, settings, _) {
        final theme = buildAppTheme(settings, platformBrightness: platBright);
        final p = activePalette(settings, platformBrightness: platBright);
        final ts = settings.themeSettings;

        return MaterialApp(
          navigatorKey: _navKey,
          scaffoldMessengerKey: _messengerKey,
          title: settings.appTitle.isEmpty ? 'ClassFlow' : settings.appTitle,
          debugShowCheckedModeBanner: false,
          theme: theme,
          builder: (context, child) {
            final sysScale = MediaQuery.textScalerOf(context).scale(1.0);
            final appScale = textScaleFromSettings(settings);
            final combined = (sysScale * appScale).clamp(0.85, 1.35);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(combined),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: ThemedBackground(
            settings: ts,
            palette: p,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: HubHomeScreen(
                settings: settings,
                onOpenSchool: _openSchool,
                onOpenWidgets: _openWidgets,
                onOpenGames: _openGames,
                onOpenMods: _openMods,
                onOpenThemes: _openThemes,
                onOpenSettings: _openSettings,
                onEditTitle: _editTitle,
              ),
            ),
          ),
        );
      },
    );
  }
}
