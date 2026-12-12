import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_typography.dart';

class DashboardMetricFilter extends StatelessWidget {
  const DashboardMetricFilter({
    super.key,
    required this.metrics,
    required this.selected,
    required this.onSelected,
  });

  final List<String> metrics;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        itemCount: metrics.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final bool active = index == selected;
          return GestureDetector(
            onTap: () => onSelected(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF0B1F35) : Colors.white,
                borderRadius: BorderRadius.circular(999),
                border: active
                    ? null
                    : Border.all(color: const Color(0xFFF1F5F9)),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                metrics[index],
                style:
                    (active
                            ? context.typography.chipActive
                            : context.typography.chipInactive)
                        .copyWith(
                          fontSize: 12,
                          fontWeight: active
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: active
                              ? Colors.white
                              : const Color(0xFF475569),
                        ),
              ),
            ),
          );
        },
      ),
    );
  }
}
