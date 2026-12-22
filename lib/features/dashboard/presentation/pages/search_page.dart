import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/models/alert.dart';
import '../../../../core/models/device.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';
import '../../../../core/ui/parameter_style.dart';
import '../../../../core/ui/widgets/app_header.dart';
import '../../../../core/ui/widgets/app_text_field.dart';
import '../../../../core/ui/widgets/empty_state.dart';
import '../../../../core/ui/widgets/status_pill.dart';
import '../../../../core/utils/formatters.dart';
import '../../../alerts/presentation/cubit/alerts_cubit.dart';
import '../../../devices/presentation/cubit/devices_cubit.dart';
import '../widgets/search_quick_destinations.dart';
import '../widgets/search_result_card.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final String q = _query.trim().toLowerCase();

    final List<Device> devices = context.watch<DevicesCubit>().state.devices;
    final List<AlertModel> alerts = context.watch<AlertsCubit>().state.alerts;

    final List<Device> matchedDevices = q.isEmpty
        ? devices
        : devices
              .where(
                (Device d) =>
                    d.name.toLowerCase().contains(q) ||
                    d.deviceCode.toLowerCase().contains(q) ||
                    d.type.toLowerCase().contains(q),
              )
              .toList();

    final List<AlertModel> matchedAlerts = q.isEmpty
        ? alerts.take(5).toList()
        : alerts
              .where(
                (AlertModel a) =>
                    a.message.toLowerCase().contains(q) ||
                    a.parameter.label.toLowerCase().contains(q),
              )
              .take(8)
              .toList();

    final List<SearchQuickDestination> matchedQuick = q.isEmpty
        ? searchQuickDestinations
        : searchQuickDestinations
              .where(
                (SearchQuickDestination item) =>
                    item.title.toLowerCase().contains(q) ||
                    item.subtitle.toLowerCase().contains(q),
              )
              .toList();

    final bool nothingFound =
        matchedDevices.isEmpty && matchedAlerts.isEmpty && matchedQuick.isEmpty;

    return Scaffold(
      appBar: AppHeader(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        leading: AppHeaderIconAction(
          icon: Icons.arrow_back_ios_new_rounded,
          tooltip: 'Kembali',
          size: 40,
          iconSize: 18,
          onTap: () => Navigator.of(context).maybePop(),
        ),
        title: 'Pencarian',
        subtitle: 'Perangkat, peringatan & pintasan',
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: AppTextField(
              controller: _queryController,
              hint: 'Cari perangkat, peringatan, atau fitur…',
              prefixIcon: Icons.search_rounded,
              autofocus: true,
              textInputAction: TextInputAction.search,
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus',
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _queryController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              onChanged: (String value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: nothingFound
                ? const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Tidak ada hasil',
                    message:
                        'Coba kata kunci lain untuk perangkat atau metrik.',
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    children: <Widget>[
                      if (matchedQuick.isNotEmpty) ...<Widget>[
                        Text(
                          'Pintasan Fitur',
                          style: context.typography.sectionTitle,
                        ),
                        const SizedBox(height: 10),
                        for (final SearchQuickDestination item in matchedQuick)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SearchResultCard(
                              brightness: brightness,
                              icon: item.icon,
                              iconColor: item.color,
                              title: item.title,
                              subtitle: item.subtitle,
                              onTap: () => context.push(item.route),
                            ),
                          ),
                        const SizedBox(height: 8),
                      ],
                      if (matchedDevices.isNotEmpty) ...<Widget>[
                        Text(
                          'Perangkat Terhubung',
                          style: context.typography.sectionTitle,
                        ),
                        const SizedBox(height: 10),
                        for (final Device device in matchedDevices)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SearchResultCard(
                              brightness: brightness,
                              icon: Icons.sensors_rounded,
                              iconColor: device.isOnline
                                  ? AppColors.online
                                  : AppColors.offline,
                              title: device.name,
                              subtitle: device.deviceCode,
                              trailing: StatusPill(
                                label: device.status.label,
                                tone: device.isOnline
                                    ? StatusTone.positive
                                    : StatusTone.neutral,
                                dense: true,
                              ),
                              onTap: () =>
                                  context.push('/devices/${device.id}'),
                            ),
                          ),
                        const SizedBox(height: 8),
                      ],
                      if (matchedAlerts.isNotEmpty) ...<Widget>[
                        Text(
                          'Peringatan Terbaru',
                          style: context.typography.sectionTitle,
                        ),
                        const SizedBox(height: 10),
                        for (final AlertModel alert in matchedAlerts)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SearchResultCard(
                              brightness: brightness,
                              icon: alert.parameter.icon,
                              iconColor: alert.parameter.color,
                              title: alert.parameter.label,
                              subtitle:
                                  '${alert.message} · ${relativeTime(alert.createdAt)}',
                              onTap: () => context.push('/alerts'),
                            ),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
