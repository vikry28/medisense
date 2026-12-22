import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../cubit/alerts_cubit.dart';

class AlertsFilterRow extends StatelessWidget {
  const AlertsFilterRow({super.key, required this.state});

  final AlertsState state;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (final AlertsFilter filter in AlertsFilter.values)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter.label),
              selected: state.filter == filter,
              onSelected: (_) => context.read<AlertsCubit>().setFilter(filter),
            ),
          ),
        const Spacer(),
        PopupMenuButton<AlertParameter?>(
          tooltip: 'Saring berdasarkan parameter',
          icon: Icon(
            state.parameter == null
                ? Icons.filter_alt_outlined
                : Icons.filter_alt,
          ),
          onSelected: (AlertParameter? parameter) =>
              context.read<AlertsCubit>().setParameter(parameter),
          itemBuilder: (BuildContext context) {
            return <PopupMenuEntry<AlertParameter?>>[
              CheckedPopupMenuItem<AlertParameter?>(
                value: null,
                checked: state.parameter == null,
                child: const Text('Semua parameter'),
              ),
              for (final AlertParameter parameter in AlertParameter.values)
                CheckedPopupMenuItem<AlertParameter?>(
                  value: parameter,
                  checked: state.parameter == parameter,
                  child: Text(parameter.label),
                ),
            ];
          },
        ),
      ],
    );
  }
}
