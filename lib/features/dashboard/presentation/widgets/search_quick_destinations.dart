import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_theme.dart';

class SearchQuickDestination {
  const SearchQuickDestination({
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

const List<SearchQuickDestination> searchQuickDestinations =
    <SearchQuickDestination>[
      SearchQuickDestination(
        title: 'Live Telemetri & 3D Tubuh',
        subtitle: 'Pantau gelombang PPG, detak jantung, SpO2, dan model 3D',
        route: '/dashboard/telemetry',
        icon: Icons.view_in_ar_rounded,
        color: Color(0xFF005CAB),
      ),
      SearchQuickDestination(
        title: 'Riwayat & Tren Vital',
        subtitle: 'Grafik tren harian dan rekaman EKG historis',
        route: '/history',
        icon: Icons.show_chart_rounded,
        color: AppColors.brand,
      ),
      SearchQuickDestination(
        title: 'Ambang Peringatan',
        subtitle: 'Atur batas minimum dan maksimum detak jantung, SpO2 & suhu',
        route: '/alerts/config',
        icon: Icons.tune_rounded,
        color: AppColors.warning,
      ),
      SearchQuickDestination(
        title: 'Pasangkan Perangkat Baru',
        subtitle: 'Hubungkan sensor ESP32 MediSense dengan kode pairing',
        route: '/devices/pair',
        icon: Icons.add_link_rounded,
        color: AppColors.online,
      ),
      SearchQuickDestination(
        title: 'Edit Profil',
        subtitle: 'Perbarui nama lengkap dan zona waktu akun',
        route: '/profile/edit',
        icon: Icons.person_outline_rounded,
        color: AppColors.spo2,
      ),
    ];
