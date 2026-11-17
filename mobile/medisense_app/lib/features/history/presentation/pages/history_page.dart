import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../dashboard/presentation/widgets/device_selector.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';
import '../cubit/ecg_history_cubit.dart';
import '../cubit/history_cubit.dart';
import '../widgets/ecg_tab.dart';
import '../widgets/trend_tab.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<HistoryCubit>(
          create: (BuildContext context) => getIt<HistoryCubit>(),
        ),
        BlocProvider<EcgHistoryCubit>(
          create: (BuildContext context) => getIt<EcgHistoryCubit>(),
        ),
      ],
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadAll();
    });
  }

  void _loadAll() {
    final String? deviceId = context
        .read<DevicesCubit>()
        .state
        .selectedDeviceId;
    context.read<HistoryCubit>().load(deviceId: deviceId);
    context.read<EcgHistoryCubit>().load(deviceId: deviceId);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('History')),
        body: BlocListener<DevicesCubit, DevicesState>(
          listenWhen: (DevicesState previous, DevicesState current) {
            return previous.selectedDeviceId != current.selectedDeviceId;
          },
          listener: (BuildContext context, DevicesState state) => _loadAll(),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: BlocBuilder<DevicesCubit, DevicesState>(
                  builder: (BuildContext context, DevicesState state) {
                    return DeviceSelector(
                      state: state,
                      onManage: () => context.push('/devices'),
                    );
                  },
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TabBar(
                  tabs: <Widget>[
                    Tab(text: 'Trends'),
                    Tab(text: 'ECG'),
                  ],
                ),
              ),
              const Expanded(
                child: TabBarView(children: <Widget>[TrendTab(), EcgTab()]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
