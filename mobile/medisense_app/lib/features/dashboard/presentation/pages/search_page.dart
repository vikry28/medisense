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

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _queryController = TextEditingController();
  String _query = '';

  static const List<_QuickDestination> _quickDestinations = <_QuickDestination>[
    _QuickDestination(
      title: 'Live Telemetri & 3D Tubuh',
      subtitle: 'Pantau gelombang PPG, detak jantung, SpO2, dan model 3D',
      route: '/dashboard/telemetry',
      icon: Icons.view_in_ar_rounded,
      color: Color(0xFF005CAB),
    ),
    _QuickDestination(
      title: 'Riwayat & Tren Vital',
      subtitle: 'Grafik tren harian dan rekaman EKG historis',
      route: '/history',
      icon: Icons.show_chart_rounded,
      color: AppColors.brand,
    ),
    _QuickDestination(
      title: 'Ambang Peringatan',
      subtitle: 'Atur batas minimum dan maksimum detak jantung, SpO2 & suhu',
      route: '/alerts/config',
      icon: Icons.tune_rounded,
      color: AppColors.warning,
    ),
    _QuickDestination(
      title: 'Pasangkan Perangkat Baru',
      subtitle: 'Hubungkan sensor ESP32 MediSense dengan kode pairing',
      route: '/devices/pair',
      icon: Icons.add_link_rounded,
      color: AppColors.online,
    ),
    _QuickDestination(
      title: 'Edit Profil',
      subtitle: 'Perbarui nama lengkap dan zona waktu akun',
      route: '/profile/edit',
      icon: Icons.person_outline_rounded,
      color: AppColors.spo2,
    ),
  ];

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

    final List<_QuickDestination> matchedQuick = q.isEmpty
        ? _quickDestinations
        : _quickDestinations
              .where(
                (_QuickDestination item) =>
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
                    message: 'Coba kata kunci lain untuk perangkat atau metrik.',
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
                        for (final _QuickDestination item in matchedQuick)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _SearchCard(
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
                            child: _SearchCard(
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
                              onTap: () => context.push('/devices/${device.id}'),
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
                            child: _SearchCard(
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

class _QuickDestination {
  const _QuickDestination({
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
  final Color color;
}

class _SearchCard extends StatelessWidget {
  const _SearchCard({
    required this.brightness,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final Brightness brightness;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final Color adapted = AppColors.adaptive(brightness, iconColor);

    return Material(
      color: AppColors.cardBackground(brightness),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppColors.cardBorder(brightness)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: adapted.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: adapted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.cardTitle,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.typography.cardSubtitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing ??
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.secondaryText(brightness),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
