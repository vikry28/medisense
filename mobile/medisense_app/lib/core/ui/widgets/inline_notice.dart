import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

enum NoticeTone { info, warning, danger, success }

/// Compact contextual notice (offline snapshot, lead-off detector, gap).
class InlineNotice extends StatelessWidget {
  const InlineNotice({
    super.key,
    required this.message,
    this.tone = NoticeTone.info,
    this.icon,
    this.action,
  });

  final String message;
  final NoticeTone tone;
  final IconData? icon;
  final Widget? action;

  Color _color(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    switch (tone) {
      case NoticeTone.info:
        return scheme.primary;
      case NoticeTone.warning:
        return AppColors.warning;
      case NoticeTone.danger:
        return scheme.error;
      case NoticeTone.success:
        return AppColors.online;
    }
  }

  IconData get _defaultIcon {
    switch (tone) {
      case NoticeTone.info:
        return Icons.info_outline;
      case NoticeTone.warning:
        return Icons.warning_amber_rounded;
      case NoticeTone.danger:
        return Icons.error_outline;
      case NoticeTone.success:
        return Icons.check_circle_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = AppColors.adaptive(theme.brightness, _color(context));

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      child: Row(
        children: <Widget>[
          Icon(icon ?? _defaultIcon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          if (action != null) ...<Widget>[const SizedBox(width: 8), action!],
        ],
      ),
    );
  }
}
