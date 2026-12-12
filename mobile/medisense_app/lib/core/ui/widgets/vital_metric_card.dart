import 'package:material_ui/material_ui.dart';

import '../app_typography.dart';

class VitalMetricCard extends StatelessWidget {
  const VitalMetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    this.statusLabel,
    this.statusColor = const Color(0xFF047857),
    this.statusBackgroundColor = const Color(0xFFECFDF5),
    this.trendIcon,
    this.trendText,
    this.trendColor = const Color(0xFF059669),
    this.timeLabel,
    this.onDetail,
    this.detailTooltip,
    this.iconColor = const Color(0xFF0D9488),
    this.iconBackgroundColor = const Color(0xFFF0FDFA),
    this.iconRingColor = const Color(0x80CCFBF1),
    this.backgroundColor = Colors.white,
    this.borderColor = const Color(0xCCF1F5F9),
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(14),
    this.showDivider = true,
    this.layout = VitalMetricCardLayout.compact,
    this.detailButtonColor = const Color(0xFFC6EDF1),
    this.detailIconColor = const Color(0xFF1E293B),
  });

  final IconData icon;
  final String label;
  final String value;
  final String? unit;
  final String? statusLabel;
  final Color statusColor;
  final Color statusBackgroundColor;
  final IconData? trendIcon;
  final String? trendText;
  final Color trendColor;
  final String? timeLabel;
  final VoidCallback? onDetail;
  final String? detailTooltip;
  final Color iconColor;
  final Color iconBackgroundColor;
  final Color iconRingColor;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool showDivider;
  final VitalMetricCardLayout layout;
  final Color detailButtonColor;
  final Color detailIconColor;

  @override
  Widget build(BuildContext context) {
    final Widget card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0F172A14),
            blurRadius: 30,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: layout == VitalMetricCardLayout.horizontal
          ? _HorizontalContent(card: this)
          : _CompactContent(card: this),
    );

    return card;
  }
}

enum VitalMetricCardLayout { compact, horizontal }

class _CompactContent extends StatelessWidget {
  const _CompactContent({required this.card});

  final VitalMetricCard card;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _MetricIcon(card: card),
            if (card.statusLabel != null)
              Flexible(child: _StatusPill(card: card)),
          ],
        ),
        const SizedBox(height: 12),
        _Label(text: card.label),
        const SizedBox(height: 2),
        _ValueRow(card: card),
        if (card.trendText != null) ...<Widget>[
          const SizedBox(height: 4),
          _Trend(card: card),
        ],
        if (card.showDivider ||
            card.timeLabel != null ||
            card.onDetail != null) ...<Widget>[
          const SizedBox(height: 12),
          if (card.showDivider)
            Container(height: 1, color: const Color(0xFFF8FAFC)),
          if (card.showDivider) const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: card.timeLabel == null
                    ? const SizedBox.shrink()
                    : Text(
                        card.timeLabel!,
                        style: context.typography.meta.copyWith(
                          fontSize: 10,
                          color: const Color(0xFF94A3B8),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              if (card.onDetail != null)
                _DetailArrowButton(
                  onTap: card.onDetail!,
                  label: card.detailTooltip ?? 'Detail ${card.label}',
                  color: card.detailButtonColor,
                  iconColor: card.detailIconColor,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _HorizontalContent extends StatelessWidget {
  const _HorizontalContent({required this.card});

  final VitalMetricCard card;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        _MetricIcon(card: card),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  _Label(text: card.label, fontSize: 12),
                  if (card.statusLabel != null) _StatusPill(card: card),
                ],
              ),
              const SizedBox(height: 2),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  _ValueRow(card: card, valueSize: 20),
                  if (card.trendText != null) _Trend(card: card, fontSize: 11),
                ],
              ),
            ],
          ),
        ),
        if (card.timeLabel != null) ...<Widget>[
          const SizedBox(width: 8),
          Text(
            card.timeLabel!,
            style: context.typography.meta.copyWith(
              fontSize: 10,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
        if (card.onDetail != null) ...<Widget>[
          const SizedBox(width: 10),
          _DetailArrowButton(
            onTap: card.onDetail!,
            label: card.detailTooltip ?? 'Detail ${card.label}',
            color: card.detailButtonColor,
            iconColor: card.detailIconColor,
          ),
        ],
      ],
    );
  }
}

class _MetricIcon extends StatelessWidget {
  const _MetricIcon({required this.card});

  final VitalMetricCard card;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: card.iconBackgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: card.iconRingColor, width: 2),
      ),
      child: Icon(card.icon, size: 22, color: card.iconColor),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.card});

  final VitalMetricCard card;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: card.statusBackgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        card.statusLabel!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.typography.badge.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: card.statusColor,
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, this.fontSize = 11});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.typography.meta.copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF8C98A6),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({required this.card, this.valueSize = 24});

  final VitalMetricCard card;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        Text(
          card.value,
          style: context.typography.metricValue.copyWith(
            fontSize: valueSize,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
            letterSpacing: -0.5,
            height: 1.1,
          ),
        ),
        if (card.unit != null) ...<Widget>[
          const SizedBox(width: 4),
          Text(
            card.unit!,
            style: context.typography.metricUnit.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
      ],
    );
  }
}

class _Trend extends StatelessWidget {
  const _Trend({required this.card, this.fontSize = 10});

  final VitalMetricCard card;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (card.trendIcon != null) ...<Widget>[
          Icon(card.trendIcon, size: fontSize + 3, color: card.trendColor),
          const SizedBox(width: 2),
        ],
        Flexible(
          child: Text(
            card.trendText!,
            style: context.typography.badge.copyWith(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: card.trendColor,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _DetailArrowButton extends StatelessWidget {
  const _DetailArrowButton({
    required this.onTap,
    required this.label,
    required this.color,
    required this.iconColor,
  });

  final VoidCallback onTap;
  final String label;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.north_east, size: 16, color: iconColor),
          ),
        ),
      ),
    );
  }
}
