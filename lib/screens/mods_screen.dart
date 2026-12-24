import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/classflow_models.dart';
import '../utils/theme_helper.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/themed_background.dart';

class ModItem {
  const ModItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.category,
  });

  final String id;
  final String name;
  final String subtitle;
  final String category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'category': category,
      };

  factory ModItem.fromJson(Map<String, dynamic> j) => ModItem(
        id: (j['id'] as String?) ??
            'mod_${DateTime.now().millisecondsSinceEpoch}',
        name: (j['name'] as String?) ?? 'Пользовательский мод',
        subtitle: (j['subtitle'] as String?) ?? 'Импортированный шаблон',
        category: (j['category'] as String?) ?? 'Виджеты',
      );
}

class ModsScreen extends StatefulWidget {
  const ModsScreen({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<ModsScreen> createState() => _ModsScreenState();
}

class _ModsScreenState extends State<ModsScreen> {
  static const _enabledKey = 'cf_user_mods_enabled_v3';
  static const _customKey = 'cf_user_mods_list_v3';

  int _tab = 0; // 0 = Установленные, 1 = Добавить
  String _filter = 'Все';
  Set<String> _enabled = {};
  List<ModItem> _mods = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEnabled = prefs.getStringList(_enabledKey);
    final savedMods = prefs.getString(_customKey);
    if (!mounted) return;
    setState(() {
      if (savedEnabled != null) _enabled = savedEnabled.toSet();
      if (savedMods != null && savedMods.isNotEmpty) {
        try {
          final list = jsonDecode(savedMods) as List<dynamic>;
          _mods = list
              .whereType<Map<String, dynamic>>()
              .map(ModItem.fromJson)
              .toList();
        } catch (_) {}
      }
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_enabledKey, _enabled.toList());
    await prefs.setString(
      _customKey,
      jsonEncode(_mods.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _openImportDialog() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Импорт мода (.json)'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText:
                '{"name":"Мой мод","subtitle":"Описание","category":"Виджеты"}',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Добавить'),
          ),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      try {
        final map = jsonDecode(ctrl.text.trim()) as Map<String, dynamic>;
        final item = ModItem.fromJson(map);
        setState(() {
          _mods.insert(0, item);
          _enabled.add(item.id);
          _tab = 0;
        });
        await _save();
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось прочитать JSON мода')),
        );
      }
    }
  }

  Future<void> _removeMod(ModItem mod) async {
    setState(() {
      _mods.removeWhere((m) => m.id == mod.id);
      _enabled.remove(mod.id);
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final p = activePalette(widget.settings,
        platformBrightness: MediaQuery.platformBrightnessOf(context));
    final ts = widget.settings.themeSettings;
    final filtered = _filter == 'Все'
        ? _mods
        : _mods.where((m) => m.category == _filter).toList();
    const filters = ['Все', 'Виджеты', 'Темы', 'Школа', 'Декор'];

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
            'МОДЫ',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: p.onBg,
            ),
          ),
        ),
        body: _tab == 1
            ? ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  InkWell(
                    onTap: _openImportDialog,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: p.accent.withValues(alpha: 0.65),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.upload_file_rounded,
                              size: 40, color: p.accent),
                          const SizedBox(height: 12),
                          Text(
                            'УСТАНОВИТЬ МОД',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.onBg,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Вставь JSON-шаблон мода. Все базовые виджеты уже встроены в раздел «Виджеты».',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: p.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: [
                  InkWell(
                    onTap: _openImportDialog,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: p.accent.withValues(alpha: 0.55),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: p.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.add_rounded, color: p.accent),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'УСТАНОВИТЬ МОД',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: p.onBg,
                                  ),
                                ),
                                Text(
                                  'Добавить пользовательский .json шаблон',
                                  style: TextStyle(fontSize: 12, color: p.muted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: p.muted),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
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
                  const SizedBox(height: 20),
                  if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: p.borderSubtle),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.extension_outlined,
                              size: 40, color: p.muted),
                          const SizedBox(height: 12),
                          Text(
                            'Пока пусто',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.onBg,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Здесь отображаются только твои загруженные моды. Все стандартные виджеты встроены в раздел «Виджеты».',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12.5, color: p.muted),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filtered.map((mod) {
                      final on = _enabled.contains(mod.id);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: p.surfaceSolid.withValues(alpha: ts.cardAlpha),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: on
                                ? p.accent.withValues(alpha: 0.45)
                                : p.borderSubtle,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: p.accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.extension_rounded,
                                  size: 21, color: p.accent),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mod.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: p.onBg,
                                    ),
                                  ),
                                  Text(
                                    mod.subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: p.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _removeMod(mod),
                              icon: Icon(Icons.delete_outline_rounded,
                                  color: p.muted, size: 20),
                            ),
                            Switch(
                              value: on,
                              activeThumbColor: Colors.white,
                              activeTrackColor: p.accent,
                              onChanged: (v) {
                                setState(() {
                                  if (v) {
                                    _enabled.add(mod.id);
                                  } else {
                                    _enabled.remove(mod.id);
                                  }
                                });
                                _save();
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
        bottomNavigationBar: FloatingNavBar(
          palette: p,
          style: ts.navStyle,
          selectedIndex: _tab,
          onSelected: (i) => setState(() => _tab = i),
          items: const [
            FloatingNavItem(
              icon: Icons.layers_outlined,
              activeIcon: Icons.layers_rounded,
              label: 'Установленные',
            ),
            FloatingNavItem(
              icon: Icons.add_circle_outline,
              activeIcon: Icons.add_circle_rounded,
              label: 'Добавить',
            ),
          ],
        ),
      ),
    );
  }
}
