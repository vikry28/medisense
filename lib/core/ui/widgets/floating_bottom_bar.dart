import 'package:material_ui/material_ui.dart';

/// Item configuration for [FloatingBottomBar].
class FloatingBottomBarItem {
  const FloatingBottomBarItem({
    required this.icon,
    this.selectedIcon,
    this.tooltip,
    this.badgeVisible = false,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String? tooltip;
  final bool badgeVisible;
}

class FloatingBottomBar extends StatelessWidget {
  const FloatingBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    required this.items,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;
  final List<FloatingBottomBarItem> items;

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1.0,
      child: Container(
        height: 60,
        constraints: const BoxConstraints(maxWidth: 280, minWidth: 260),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF071926),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
            width: 1.0,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: const Color(0xFF071926).withValues(alpha: 0.25),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List<Widget>.generate(items.length, (int index) {
            final FloatingBottomBarItem item = items[index];
            final bool isSelected = index == selectedIndex;
            return _FloatingBottomBarItemView(
              item: item,
              isSelected: isSelected,
              onTap: () => onTap(index),
            );
          }),
        ),
      ),
    );
  }
}

class _FloatingBottomBarItemView extends StatelessWidget {
  const _FloatingBottomBarItemView({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final FloatingBottomBarItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final IconData iconData = isSelected
        ? (item.selectedIcon ?? item.icon)
        : item.icon;

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.tooltip,
      child: Tooltip(
        message: item.tooltip ?? '',
        child: Material(
          color: Colors.transparent,
          child: InkResponse(
            onTap: onTap,
            customBorder: const CircleBorder(),
            highlightShape: BoxShape.circle,
            splashColor: Colors.white.withValues(alpha: 0.15),
            highlightColor: Colors.white.withValues(alpha: 0.05),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOutCubic,
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? const Color(0xFF0B3B4E)
                    : Colors.transparent,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Icon(
                    iconData,
                    size: 22,
                    color: isSelected ? Colors.white : const Color(0xFF7E94A4),
                  ),
                  if (item.badgeVisible)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE04A5F),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
