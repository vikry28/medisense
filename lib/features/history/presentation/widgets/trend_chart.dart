import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import 'history_view_data.dart';

/// Six-capsule chart with a selected-day tooltip, matching the history design.
class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.points,
    this.initialSelectedIndex = 2,
    this.onPointSelected,
  });

  final List<HistoryChartPoint> points;
  final int initialSelectedIndex;
  final ValueChanged<int>? onPointSelected;

  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  static const double _canvasHeight = 192;
  static const List<double> _yAxisPositions = <double>[0.10, 0.35, 0.62, 0.88];
  static const List<String> _yAxisLabels = <String>['150', '130', '100', '70'];

  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = _clamp(widget.initialSelectedIndex, widget.points.length);
  }

  @override
  void didUpdateWidget(covariant TrendChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selectedIndex = _clamp(_selectedIndex, widget.points.length);
  }

  int _clamp(int index, int length) {
    if (length == 0) return 0;
    if (index < 0) return 0;
    if (index >= length) return length - 1;
    return index;
  }

  void _select(int index) {
    setState(() => _selectedIndex = index);
    widget.onPointSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) return const SizedBox.shrink();

    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 20, 8, 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground(brightness),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder(brightness)),
        boxShadow: isDark
            ? null
            : const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0A0F172A),
                  blurRadius: 20,
                  offset: Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SizedBox(
            height: _canvasHeight,
            child: Stack(
              children: <Widget>[
                for (int i = 0; i < _yAxisLabels.length; i++)
                  Positioned(
                    top: _canvasHeight * _yAxisPositions[i] - 6,
                    left: 0,
                    right: 0,
                    height: 12,
                    child: Row(
                      children: <Widget>[
                        SizedBox(
                          width: 32,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(
                              _yAxisLabels[i],
                              style: context.typography.meta.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ),
                        ),
                        const Expanded(
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: Color(0xFFE2E8F0),
                          ),
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  left: 32,
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          return Row(
                            children: <Widget>[
                              for (int i = 0; i < widget.points.length; i++)
                                Expanded(
                                  child: _ChartColumn(
                                    point: widget.points[i],
                                    active: i == _selectedIndex,
                                    onTap: () => _select(i),
                                  ),
                                ),
                            ],
                          );
                        },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 32, right: 8),
            child: Row(
              children: <Widget>[
                for (int i = 0; i < widget.points.length; i++)
                  Expanded(
                    child: _DateButton(
                      point: widget.points[i],
                      active: i == _selectedIndex,
                      onTap: () => _select(i),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartColumn extends StatelessWidget {
  const _ChartColumn({
    required this.point,
    required this.active,
    required this.onTap,
  });

  final HistoryChartPoint point;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double height = _heightOf(point);
    final double bottom = _bottomOf(point);

    return Semantics(
      button: true,
      selected: active,
      label: '${point.day}/${point.month}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: <Widget>[
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 192 * bottom),
                child: Container(
                  width: active ? 16 : 20,
                  height: 192 * height,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFF102A43)
                        : const Color(0xB3EFF6FF),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: active
                        ? const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      _CapsuleDot(active: active, bottom: false),
                      _CapsuleDot(active: active, bottom: true),
                    ],
                  ),
                ),
              ),
            ),
            if (active)
              Positioned(
                bottom: 192 * bottom + 192 * height + 8,
                child: _ChartTooltip(
                  primary: point.primary ?? '--',
                  secondary: point.secondary ?? '--',
                ),
              ),
          ],
        ),
      ),
    );
  }

  double _heightOf(HistoryChartPoint point) =>
      point.height.clamp(0.2, 0.85).toDouble();

  double _bottomOf(HistoryChartPoint point) =>
      point.bottom.clamp(0.0, 0.35).toDouble();
}

class _CapsuleDot extends StatelessWidget {
  const _CapsuleDot({required this.active, required this.bottom});

  final bool active;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    final Color color = bottom
        ? const Color(0xFF18A999)
        : const Color(0xFF2878D0);
    return Container(
      width: active ? 12 : 14,
      height: active ? 12 : 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: active ? Border.all(color: Colors.white) : null,
      ),
    );
  }
}

class _ChartTooltip extends StatelessWidget {
  const _ChartTooltip({required this.primary, required this.secondary});

  final String primary;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF1F5F9)),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    primary,
                    style: context.typography.metricValue.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF102A43),
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFBBF24),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    secondary,
                    style: context.typography.badge.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF102A43),
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.favorite_rounded,
                    size: 10,
                    color: Color(0xFF2878D0),
                  ),
                ],
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -4,
          left: 0,
          right: 0,
          child: Center(
            child: Transform.rotate(
              angle: 0.7853981634,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    right: BorderSide(color: Color(0xFFF1F5F9)),
                    bottom: BorderSide(color: Color(0xFFF1F5F9)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({
    required this.point,
    required this.active,
    required this.onTap,
  });

  final HistoryChartPoint point;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(active ? 12 : 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(active ? 12 : 8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF102A43) : Colors.transparent,
            borderRadius: BorderRadius.circular(active ? 12 : 8),
            boxShadow: active
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                point.day,
                style: context.typography.badge.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : const Color(0xFF334155),
                ),
              ),
              Text(
                point.month,
                style: context.typography.meta.copyWith(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: active
                      ? const Color(0xFFE2E8F0)
                      : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
