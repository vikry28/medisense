import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/di/service_locator.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/widgets/app_header.dart';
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

class _HistoryViewState extends State<_HistoryView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadAll() {
    final String? deviceId = context
        .read<DevicesCubit>()
        .state
        .selectedDeviceId;
    context.read<HistoryCubit>().load(deviceId: deviceId);
    context.read<EcgHistoryCubit>().load(deviceId: deviceId);
  }

  void _switchTab() {
    final int next = _tabController.index == 0 ? 1 : 0;
    setState(() => _tabController.index = next);
  }

  Future<void> _openDevicePicker() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: DeviceSelector(
              state: sheetContext.read<DevicesCubit>().state,
              onManage: () => sheetContext.push('/devices'),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showingTrends = _tabController.index == 0;

    final Brightness brightness = Theme.of(context).brightness;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(brightness),
      appBar: AppHeader(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        title: 'History',
        titleStyle: context.typography.greetingTitle.copyWith(
          fontSize: 17,
          color: AppColors.primaryText(brightness),
          height: 1.2,
        ),
        subtitleWidget: BlocBuilder<DevicesCubit, DevicesState>(
          builder: (BuildContext context, DevicesState state) {
            return Text(
              state.selectedDevice?.name ?? 'Pilih perangkat',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.typography.cardSubtitle.copyWith(
                fontSize: 12,
                color: AppColors.secondaryText(brightness),
              ),
            );
          },
        ),
        actions: <Widget>[
          AppHeaderIconAction(
            icon: Icons.sensors_outlined,
            tooltip: 'Ganti perangkat',
            iconSize: 18,
            onTap: _openDevicePicker,
            backgroundColor: brightness == Brightness.dark
                ? const Color(0xFF1E2D3D)
                : const Color(0xFF22323A),
            iconColor: Colors.white,
          ),
          AppHeaderIconAction(
            icon: showingTrends
                ? Icons.monitor_heart_outlined
                : Icons.show_chart,
            tooltip: showingTrends ? 'Lihat ECG' : 'Lihat tren',
            iconSize: 18,
            backgroundColor: brightness == Brightness.dark
                ? const Color(0xFF1E2D3D)
                : const Color(0xFF22323A),
            iconColor: Colors.white,
            onTap: _switchTab,
          ),
        ],
      ),
      body: BlocListener<DevicesCubit, DevicesState>(
        listenWhen: (DevicesState previous, DevicesState current) {
          return previous.selectedDeviceId != current.selectedDeviceId;
        },
        listener: (BuildContext context, DevicesState state) => _loadAll(),
        child: TabBarView(
          controller: _tabController,
          children: const <Widget>[TrendTab(), EcgTab()],
        ),
      ),
    );
  }
}
