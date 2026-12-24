import 'package:flutter/material.dart';
import '../models/classflow_models.dart';
import '../theme/palettes.dart';
import '../utils/theme_helper.dart';
import '../widgets/mascot_badge.dart';

class HubHomeScreen extends StatelessWidget {
  const HubHomeScreen({
    super.key,
    required this.settings,
    required this.onOpenSchool,
    required this.onOpenWidgets,
    required this.onOpenGames,
    required this.onOpenMods,
    required this.onOpenThemes,
    required this.onOpenSettings,
    required this.onEditTitle,
  });

  final AppSettings settings;
  final VoidCallback onOpenSchool;
  final VoidCallback onOpenWidgets;
  final VoidCallback onOpenGames;
  final VoidCallback onOpenMods;
  final VoidCallback onOpenThemes;
  final VoidCallback onOpenSettings;
  final VoidCallback onEditTitle;

  @override
  Widget build(BuildContext context) {
    final p = activePalette(settings,
        platformBrightness: MediaQuery.platformBrightnessOf(context));
    final ts = settings.themeSettings;
    final title = (settings.appTitle.isEmpty || settings.appTitle == 'ClassFlow')
        ? 'ГЛАВНАЯ'
        : settings.appTitle.toUpperCase();

    final tiles = [
      _HubTile(
        label: 'ШКОЛА',
        icon: Icons.school_rounded,
        accent: const Color(0xFF3B82F6),
        onTap: onOpenSchool,
      ),
      _HubTile(
        label: 'ВИДЖЕТЫ',
        icon: Icons.widgets_rounded,
        accent: const Color(0xFF8B5CF6),
        onTap: onOpenWidgets,
      ),
      _HubTile(
        label: 'ИГРЫ',
        icon: Icons.sports_esports_rounded,
        accent: const Color(0xFF10B981),
        onTap: onOpenGames,
      ),
      _HubTile(
        label: 'МОДЫ',
        icon: Icons.extension_rounded,
        accent: const Color(0xFFF59E0B),
        onTap: onOpenMods,
      ),
      _HubTile(
        label: 'ТЕМЫ',
        icon: Icons.palette_rounded,
        accent: const Color(0xFFEC4899),
        onTap: onOpenThemes,
      ),
      _HubTile(
        label: 'НАСТРОЙКИ',
        icon: Icons.settings_rounded,
        accent: const Color(0xFF94A3B8),
        onTap: onOpenSettings,
      ),
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          children: [
            // Top bar: theme-adaptive mascot top-left + centered editable title
            SizedBox(
              height: 48,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: MascotBadge(
                      palette: p,
                      size: 38,
                      onTap: onOpenThemes,
                    ),
                  ),
                  GestureDetector(
                    onTap: onEditTitle,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        color: p.onBg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Compact 2x3 card grid
            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                itemCount: tiles.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: 1.18,
                ),
                itemBuilder: (context, idx) {
                  final tile = tiles[idx];
                  return _HubCard(
                    tile: tile,
                    palette: p,
                    cardAlpha: ts.cardAlpha,
                    radius: ts.radiusValue(20).clamp(6.0, 28.0),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HubTile {
  const _HubTile({
    required this.label,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
}

class _HubCard extends StatelessWidget {
  const _HubCard({
    required this.tile,
    required this.palette,
    required this.cardAlpha,
    required this.radius,
  });

  final _HubTile tile;
  final ThemePalette palette;
  final double cardAlpha;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: tile.onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          decoration: BoxDecoration(
            color: palette.surfaceSolid.withValues(alpha: cardAlpha),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: palette.borderSubtle, width: 1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: Stack(
              children: [
                Positioned(
                  right: -18,
                  top: -18,
                  child: Container(
                    width: 104,
                    height: 104,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tile.accent.withValues(alpha: 0.14),
                    ),
                    child: Center(
                      child: Container(
                        width: 54,
                        height: 54,
                        margin: const EdgeInsets.only(right: 14, top: 14),
                        decoration: BoxDecoration(
                          color: tile.accent.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          tile.icon,
                          size: 28,
                          color: tile.accent,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 4,
                        decoration: BoxDecoration(
                          color: tile.accent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        tile.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                          color: palette.onBg,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
