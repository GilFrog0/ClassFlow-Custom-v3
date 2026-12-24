import 'package:flutter/material.dart';
import '../models/classflow_models.dart';
import '../services/storage_service.dart';
import '../utils/theme_helper.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/themed_background.dart';
import 'home_screen.dart';
import 'schedule_screen.dart';

class SchoolHubScreen extends StatefulWidget {
  const SchoolHubScreen({
    super.key,
    required this.settings,
    required this.storage,
    required this.now,
    required this.schedule,
    required this.bells,
    required this.onUpdateSchedule,
    required this.onUpdateBells,
    required this.onUpdateSettings,
    required this.onToggleHomework,
  });

  final AppSettings settings;
  final StorageService storage;
  final DateTime now;
  final WeeklySchedule schedule;
  final List<BellSlot> bells;
  final ValueChanged<WeeklySchedule> onUpdateSchedule;
  final ValueChanged<List<BellSlot>> onUpdateBells;
  final ValueChanged<AppSettings> onUpdateSettings;
  final void Function(WeekdayKey day, String lessonId) onToggleHomework;

  @override
  State<SchoolHubScreen> createState() => _SchoolHubScreenState();
}

class _SchoolHubScreenState extends State<SchoolHubScreen> {
  int _tab = 0;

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
            _tab == 0 ? 'ШКОЛА' : 'УРОКИ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: p.onBg,
            ),
          ),
        ),
        body: _tab == 0
            ? HomeScreen(
                settings: widget.settings,
                now: widget.now,
                schedule: widget.schedule,
                bells: widget.bells,
                onNavigateTab: (t) {
                  if (t == TabId.schedule) {
                    setState(() => _tab = 1);
                  }
                },
                onToggleHomework: widget.onToggleHomework,
              )
            : ScheduleScreen(
                settings: widget.settings,
                storage: widget.storage,
                now: widget.now,
                schedule: widget.schedule,
                bells: widget.bells,
                onUpdateSchedule: widget.onUpdateSchedule,
                onUpdateBells: widget.onUpdateBells,
                onUpdateSettings: widget.onUpdateSettings,
              ),
        bottomNavigationBar: FloatingNavBar(
          palette: p,
          style: ts.navStyle,
          selectedIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
          items: const [
            FloatingNavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home_rounded,
              label: 'Главная',
            ),
            FloatingNavItem(
              icon: Icons.calendar_today_outlined,
              activeIcon: Icons.calendar_today_rounded,
              label: 'Уроки',
            ),
          ],
        ),
      ),
    );
  }
}
