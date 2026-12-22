import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/parameter_style.dart';
import '../cubit/history_cubit.dart';

/// Bottom sheet for the "Filter by Time" action.
///
/// Dates are selected with Flutter's date picker followed by the time picker,
/// while the quick chips keep the original preset ranges available.
class HistoryFilterSheet extends StatefulWidget {
  const HistoryFilterSheet({
    super.key,
    required this.state,
    required this.onApply,
  });

  final HistoryState state;
  final void Function(
    DateTime from,
    DateTime to,
    MeasurementParameter parameter,
    HistoryRange? preset,
  )
  onApply;

  @override
  State<HistoryFilterSheet> createState() => _HistoryFilterSheetState();
}

class _HistoryFilterSheetState extends State<HistoryFilterSheet> {
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy · HH:mm');

  late DateTime _from;
  late DateTime _to;
  late MeasurementParameter _parameter;
  HistoryRange? _selectedPreset;
  String? _error;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _from =
        (widget.state.customFrom ?? now.subtract(widget.state.range.duration))
            .toLocal();
    _to = (widget.state.customTo ?? now).toLocal();
    _parameter = widget.state.parameter;
    _selectedPreset = widget.state.usesCustomRange ? null : widget.state.range;
  }

  String _format(DateTime value) => _dateTimeFormat.format(value);

  Future<void> _pickDateTime({required bool isStart}) async {
    final DateTime initial = isStart ? _from : _to;
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year - 5),
      lastDate: DateTime(initial.year + 2),
    );
    if (date == null || !mounted) return;

    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;

    final DateTime picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _from = picked;
      } else {
        _to = picked;
      }
      _selectedPreset = null;
      _error = null;
    });
  }

  void _applyPreset(HistoryRange range) {
    final DateTime now = DateTime.now();
    setState(() {
      _from = now.subtract(range.duration);
      _to = now;
      _selectedPreset = range;
      _error = null;
    });
  }

  void _apply() {
    if (!_from.isBefore(_to)) {
      setState(() => _error = 'Waktu selesai harus setelah waktu mulai.');
      return;
    }
    Navigator.of(context).pop();
    widget.onApply(_from, _to, _parameter, _selectedPreset);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Filter by Time', style: context.typography.sectionTitle),
            const SizedBox(height: 4),
            Text(
              'Pilih rentang tanggal dan waktu pengukuran.',
              style: context.typography.cardSubtitle,
            ),
            const SizedBox(height: 20),
            _DateTimeTile(
              label: 'Waktu Mulai',
              value: _format(_from),
              onTap: () => _pickDateTime(isStart: true),
            ),
            const SizedBox(height: 10),
            _DateTimeTile(
              label: 'Waktu Selesai',
              value: _format(_to),
              onTap: () => _pickDateTime(isStart: false),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: context.typography.badge.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 22),
            Text(
              'Rentang cepat',
              style: context.typography.badge.copyWith(
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final HistoryRange range in HistoryRange.values)
                  HistoryFilterChip(
                    label: range.label,
                    selected: _selectedPreset == range,
                    onTap: () => _applyPreset(range),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              'Parameter',
              style: context.typography.badge.copyWith(
                color: const Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final MeasurementParameter parameter
                    in MeasurementParameter.values)
                  HistoryFilterChip(
                    label: parameter.shortLabel,
                    icon: parameter.icon,
                    selected: parameter == _parameter,
                    onTap: () => setState(() => _parameter = parameter),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF102A43),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _apply,
              child: Text('Terapkan', style: context.typography.chipActive),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD5E3F3)),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.date_range_outlined,
                  size: 18,
                  color: Color(0xFF2878D0),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: context.typography.badge.copyWith(
                        fontSize: 10,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: context.typography.cardTitle.copyWith(
                        fontSize: 14,
                        color: const Color(0xFF102A43),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 20,
                color: Color(0xFF2878D0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HistoryFilterChip extends StatelessWidget {
  const HistoryFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF102A43) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected
                    ? const Color(0xFF102A43)
                    : const Color(0xFFD5E3F3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(
                    icon,
                    size: 15,
                    color: selected ? Colors.white : const Color(0xFF2878D0),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style:
                      (selected
                              ? context.typography.chipActive
                              : context.typography.chipInactive)
                          .copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
