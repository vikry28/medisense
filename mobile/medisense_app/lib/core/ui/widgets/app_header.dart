import 'package:material_ui/material_ui.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppHeader({
    super.key,
    this.leading,
    this.title,
    this.titleWidget,
    this.subtitle,
    this.subtitleWidget,
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.backgroundColor,
    this.bottom,
    this.titleStyle,
    this.subtitleStyle,
    this.spacing = 12,
    this.actionSpacing = 10,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.toolbarHeight = kToolbarHeight,
    this.useSafeArea = true,
  });

  final Widget? leading;
  final String? title;
  final Widget? titleWidget;
  final String? subtitle;
  final Widget? subtitleWidget;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Widget? bottom;
  final TextStyle? titleStyle;
  final TextStyle? subtitleStyle;
  final double spacing;
  final double actionSpacing;
  final CrossAxisAlignment crossAxisAlignment;
  final double toolbarHeight;
  final bool useSafeArea;

  @override
  Size get preferredSize =>
      Size.fromHeight(toolbarHeight + (bottom == null ? 0 : 48));

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final Widget resolvedTitle =
        titleWidget ??
        Text(
          title ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              titleStyle ??
              TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: isDark
                    ? const Color(0xFFF9FAFB)
                    : const Color(0xFF0F172A),
                letterSpacing: -0.3,
                height: 1.2,
              ),
        );

    final Widget? resolvedSubtitle =
        subtitleWidget ??
        (subtitle == null
            ? null
            : Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    subtitleStyle ??
                    TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? const Color(0xFF94A3B8)
                          : const Color(0xFF8A96A3),
                      height: 1.2,
                    ),
              ));

    Widget row = SizedBox(
      height: toolbarHeight,
      child: Padding(
        padding: padding,
        child: Row(
          crossAxisAlignment: crossAxisAlignment,
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              SizedBox(width: spacing),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[resolvedTitle, ?resolvedSubtitle],
              ),
            ),
            for (int i = 0; i < actions.length; i++) ...<Widget>[
              if (i > 0) SizedBox(width: actionSpacing),
              actions[i],
            ],
          ],
        ),
      ),
    );

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (useSafeArea) SafeArea(bottom: false, child: row) else row,
        if (bottom != null)
          Padding(
            padding: padding,
            child: SizedBox(height: 48, child: bottom),
          ),
      ],
    );

    if (backgroundColor != null) {
      content = ColoredBox(color: backgroundColor!, child: content);
    }

    return content;
  }
}

/// Circular/squircle icon action button used in [AppHeader].
class AppHeaderIconAction extends StatelessWidget {
  const AppHeaderIconAction({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.showDot = false,
    this.size = 40,
    this.iconSize = 20,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.borderRadius = 16,
    this.dotColor = const Color(0xFFEF4444),
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final bool showDot;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final double borderRadius;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color resolvedBg =
        backgroundColor ??
        (isDark ? const Color(0xFF131F2B) : Colors.white);
    final Color resolvedIconColor =
        iconColor ??
        (isDark ? const Color(0xFFE2E8F0) : const Color(0xFF475569));
    final Color resolvedBorder =
        borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : const Color(0xFFF1F5F9));

    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: resolvedBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: resolvedBorder),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Icon(icon, size: iconSize, color: resolvedIconColor),
                if (showDot)
                  Positioned(
                    top: size * 0.25,
                    right: size * 0.25,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dotColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: resolvedBg, width: 2),
                      ),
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

/// Avatar leading widget commonly used in [AppHeader].
class AppHeaderAvatar extends StatelessWidget {
  const AppHeaderAvatar({
    super.key,
    this.imageUrl,
    this.imageProvider,
    this.fallbackText,
    this.size = 48,
    this.borderRadius = 16,
    this.borderColor = Colors.white,
    this.borderWidth = 2,
    this.backgroundColor = const Color(0xFFE2E8F0),
  });

  final String? imageUrl;
  final ImageProvider<Object>? imageProvider;
  final String? fallbackText;
  final double size;
  final double borderRadius;
  final Color borderColor;
  final double borderWidth;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object>? provider =
        imageProvider ?? (imageUrl != null ? NetworkImage(imageUrl!) : null);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: borderWidth),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: provider == null
          ? _fallback()
          : Image(
              image: provider,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _fallback(),
            ),
    );
  }

  Widget _fallback() {
    return Container(
      color: backgroundColor,
      alignment: Alignment.center,
      child: Text(
        (fallbackText != null && fallbackText!.isNotEmpty)
            ? fallbackText!
            : '?',
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: Color(0xFF475569),
        ),
      ),
    );
  }
}
