import 'package:flutter/material.dart';
import '../models/theme_settings.dart';
import '../theme/palettes.dart';

class FloatingNavItem {
  const FloatingNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  final IconData icon;
  final IconData? activeIcon;
  final String label;
}

class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.palette,
    required this.style,
    this.scrollable = false,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ThemePalette palette;
  final NavBarStyle style;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final radius = switch (style) {
      NavBarStyle.capsule => 34.0,
      NavBarStyle.soft => 18.0,
      NavBarStyle.square => 8.0,
      NavBarStyle.glass => 28.0,
    };

    final bgColor = switch (style) {
      NavBarStyle.glass => palette.surfaceSolid.withValues(alpha: 0.62),
      _ => palette.surfaceSolid.withValues(alpha: 0.96),
    };

    final rowChildren = List<Widget>.generate(items.length, (i) {
      final item = items[i];
      final active = i == selectedIndex;
      final pill = AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: scrollable ? 16 : 12,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: active
              ? palette.accent.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(radius - 6),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              active ? (item.activeIcon ?? item.icon) : item.icon,
              size: 20,
              color: active ? palette.accent : palette.muted,
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? palette.accent : palette.muted,
              ),
            ),
          ],
        ),
      );

      final btn = InkWell(
        borderRadius: BorderRadius.circular(radius - 6),
        onTap: () => onSelected(i),
        child: pill,
      );

      return scrollable ? Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: btn,
      ) : Expanded(child: btn);
    });

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: style == NavBarStyle.glass
                  ? Colors.white.withValues(alpha: 0.18)
                  : palette.borderSubtle,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: scrollable
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: rowChildren,
                  ),
                )
              : Row(children: rowChildren),
        ),
      ),
    );
  }
}
