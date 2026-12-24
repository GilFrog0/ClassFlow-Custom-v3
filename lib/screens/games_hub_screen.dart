import 'package:flutter/material.dart';
import '../models/classflow_models.dart';
import '../services/storage_service.dart';
import '../utils/theme_helper.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/themed_background.dart';
import 'games_play_screen.dart';
import 'games_screen.dart';

class GameEntry {
  const GameEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category, // Настольные | Дуэли | Логика
    required this.icon,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final IconData icon;
}

/// Утверждённые 13 оффлайн-игр (без Нардов, УНО и 2048).
const List<GameEntry> kApprovedGames = [
  // Настольные и тактика (4)
  GameEntry(id: 'chess', title: 'Шахматы', subtitle: 'Таймер, подсказки и 2 игрока', category: 'Настольные', icon: Icons.castle_rounded),
  GameEntry(id: 'checkers', title: 'Шашки', subtitle: 'Русские и на двоих', category: 'Настольные', icon: Icons.grid_on_rounded),
  GameEntry(id: 'battleship', title: 'Морской бой', subtitle: 'Флот против ИИ или друга', category: 'Настольные', icon: Icons.track_changes_rounded),
  GameEntry(id: 'othello', title: 'Отелло', subtitle: 'Захват углов и переворот фишек', category: 'Настольные', icon: Icons.blur_circular_rounded),

  // Дуэли и аркады (5)
  GameEntry(id: 'air_hockey', title: 'Аэрохоккей', subtitle: 'Быстрая шайба на одном экране', category: 'Дуэли', icon: Icons.sports_hockey_rounded),
  GameEntry(id: 'pong', title: 'Пинг-Понг', subtitle: 'Неоновая дуэль с ускорением', category: 'Дуэли', icon: Icons.sports_tennis_rounded),
  GameEntry(id: 'tanks', title: 'Танки-дуэль', subtitle: 'Арена с рикошетами снарядов', category: 'Дуэли', icon: Icons.shield_rounded),
  GameEntry(id: 'sumo', title: 'Сумо-арена', subtitle: 'Вытолкни соперника с круга', category: 'Дуэли', icon: Icons.sports_mma_rounded),
  GameEntry(id: 'reaction', title: 'Дуэль на реакцию', subtitle: 'Кто быстрее тапнет по сигналу', category: 'Дуэли', icon: Icons.touch_app_rounded),

  // Карты и логика (4)
  GameEntry(id: 'durak', title: 'Дурак', subtitle: 'Подкидной и переводной оффлайн', category: 'Логика', icon: Icons.style_rounded),
  GameEntry(id: 'gomoku', title: 'Гомоку', subtitle: 'Пять в ряд на поле 15×15', category: 'Логика', icon: Icons.grain_rounded),
  GameEntry(id: 'connect4', title: 'Четыре в ряд', subtitle: 'Быстрые партии за 2 минуты', category: 'Логика', icon: Icons.view_column_rounded),
  GameEntry(id: 'dots', title: 'Точки и квадраты', subtitle: 'Захват территории линиями', category: 'Логика', icon: Icons.check_box_outline_blank_rounded),
];

class GamesHubScreen extends StatefulWidget {
  const GamesHubScreen({
    super.key,
    required this.settings,
    required this.storage,
  });

  final AppSettings settings;
  final StorageService storage;

  @override
  State<GamesHubScreen> createState() => _GamesHubScreenState();
}

class _GamesHubScreenState extends State<GamesHubScreen> {
  int _tab = 0; // 0 = Каталог, 1 = Избранное, 2 = Рекорды
  String _filter = 'Все';
  final Set<String> _favorites = {'chess', 'air_hockey', 'connect4'};

  void _openGame(GameEntry entry, {required bool vsAi}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GamePlayScreen(
          settings: widget.settings,
          game: entry,
          vsAi: vsAi,
        ),
      ),
    );
  }

  void _showLaunchSheet(GameEntry entry) {
    final p = activePalette(widget.settings,
        platformBrightness: MediaQuery.platformBrightnessOf(context));
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.surfaceSolid,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(entry.icon, color: p.accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: p.onBg,
                          ),
                        ),
                        Text(
                          entry.subtitle,
                          style: TextStyle(fontSize: 13, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        if (_favorites.contains(entry.id)) {
                          _favorites.remove(entry.id);
                        } else {
                          _favorites.add(entry.id);
                        }
                      });
                      Navigator.pop(ctx);
                    },
                    icon: Icon(
                      _favorites.contains(entry.id)
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: _favorites.contains(entry.id)
                          ? Colors.amber
                          : p.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openGame(entry, vsAi: true);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: p.accentFg,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.smart_toy_rounded),
                      label: const Text('Против ИИ'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openGame(entry, vsAi: false);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.onBg,
                        side: BorderSide(color: p.borderSubtle),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.people_rounded),
                      label: const Text('На двоих'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = activePalette(widget.settings,
        platformBrightness: MediaQuery.platformBrightnessOf(context));
    final ts = widget.settings.themeSettings;
    const filters = ['Все', 'Настольные', 'Дуэли', 'Логика'];

    final baseList = _tab == 1
        ? kApprovedGames.where((g) => _favorites.contains(g.id)).toList()
        : kApprovedGames;
    final visible = _filter == 'Все' || _tab != 0
        ? baseList
        : baseList.where((g) => g.category == _filter).toList();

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
            'ИГРЫ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: p.onBg,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Старые мини-игры',
              icon: Icon(Icons.history_rounded, color: p.muted),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('Архив игр')),
                    body: GamesScreen(
                      settings: widget.settings,
                      storage: widget.storage,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: _tab == 2
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: kApprovedGames.map((g) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Row(
                      children: [
                        Icon(g.icon, color: p.accent),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            g.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: p.onBg,
                            ),
                          ),
                        ),
                        Text(
                          'ИИ · 2P',
                          style: TextStyle(fontSize: 12, color: p.muted),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )
            : Column(
                children: [
                  if (_tab == 0)
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: filters.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final f = filters[i];
                          final active = _filter == f;
                          return ChoiceChip(
                            label: Text(f),
                            selected: active,
                            onSelected: (_) => setState(() => _filter = f),
                            selectedColor: p.accent,
                            backgroundColor: p.surfaceSolid,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: active ? p.accentFg : p.onBg,
                            ),
                            side: BorderSide(
                              color: active ? p.accent : p.borderSubtle,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: visible.isEmpty
                        ? Center(
                            child: Text(
                              'Пока нет игр в избранном',
                              style: TextStyle(color: p.muted),
                            ),
                          )
                        : _filter == 'Все'
                            ? GridView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                                itemCount: visible.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: 10,
                                  crossAxisSpacing: 10,
                                  childAspectRatio: 1.28,
                                ),
                                itemBuilder: (_, i) {
                                  final g = visible[i];
                                  return InkWell(
                                    onTap: () => _showLaunchSheet(g),
                                    borderRadius: BorderRadius.circular(18),
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: p.surfaceSolid
                                            .withValues(alpha: ts.cardAlpha),
                                        borderRadius: BorderRadius.circular(18),
                                        border:
                                            Border.all(color: p.borderSubtle),
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(g.icon,
                                              size: 30, color: p.accent),
                                          const SizedBox(height: 8),
                                          Text(
                                            g.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w700,
                                              color: p.onBg,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: p.accent
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              'ИИ · 2P',
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: p.accent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              )
                            : ListView.builder(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 4, 16, 16),
                                itemCount: visible.length,
                                itemBuilder: (_, i) {
                                  final g = visible[i];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    child: InkWell(
                                      onTap: () => _showLaunchSheet(g),
                                      borderRadius: BorderRadius.circular(18),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 14),
                                        decoration: BoxDecoration(
                                          color: p.surfaceSolid
                                              .withValues(alpha: ts.cardAlpha),
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          border:
                                              Border.all(color: p.borderSubtle),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                color: p.accent
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Icon(g.icon,
                                                  color: p.accent, size: 22),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    g.title,
                                                    style: TextStyle(
                                                      fontSize: 14.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: p.onBg,
                                                    ),
                                                  ),
                                                  Text(
                                                    g.subtitle,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: p.muted,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Icon(Icons.chevron_right_rounded,
                                                color: p.muted),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
        bottomNavigationBar: FloatingNavBar(
          palette: p,
          style: ts.navStyle,
          selectedIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
          items: const [
            FloatingNavItem(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Каталог'),
            FloatingNavItem(icon: Icons.star_outline_rounded, activeIcon: Icons.star_rounded, label: 'Избранное'),
            FloatingNavItem(icon: Icons.emoji_events_outlined, activeIcon: Icons.emoji_events_rounded, label: 'Рекорды'),
          ],
        ),
      ),
    );
  }
}
