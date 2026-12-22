import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/parameter_style.dart';
import '../../../../core/ui/widgets/section_card.dart';
import '../../../../core/utils/formatters.dart';

class AlertListCard extends StatelessWidget {
  const AlertListCard({super.key, required this.alert, this.onTap});

  final AlertModel alert;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color color = AppColors.adaptive(
      theme.brightness,
      alert.parameter.color,
    );
    final bool unread = alert.isUnread;

    return SectionCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(alert.parameter.icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        alert.parameter.label,
                        style: context.typography.cardTitle.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  alert.message,
                  style: context.typography.cardSubtitle.copyWith(
                    fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.schedule,
                      size: 13,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        alert.direction != null
                            ? '${relativeTime(alert.createdAt)} · ${alert.direction!.label}'
                            : relativeTime(alert.createdAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.meta,
                      ),
                    ),
                    if (unread) ...<Widget>[
                      const SizedBox(width: 8),
                      Text(
                        'Tandai dibaca',
                        style: context.typography.badge.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => context.push('/ai', extra: alert),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.auto_awesome_rounded,
                            size: 13,
                            color: Color(0xFF005CAB),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            'Jelaskan AI',
                            style: context.typography.badge.copyWith(
                              color: const Color(0xFF005CAB),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
