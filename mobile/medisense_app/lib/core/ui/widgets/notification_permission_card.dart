import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../permissions/notification_permission.dart';
import '../app_theme.dart';
import '../widgets/section_card.dart';
import '../widgets/status_pill.dart';

/// Shows the current notification permission and lets the user fix a denied
/// state without leaving the app.
class NotificationPermissionCard extends StatefulWidget {
  const NotificationPermissionCard({
    super.key,
    this.service = const NotificationPermissionService(),
  });

  final NotificationPermissionService service;

  @override
  State<NotificationPermissionCard> createState() =>
      _NotificationPermissionCardState();
}

class _NotificationPermissionCardState
    extends State<NotificationPermissionCard> {
  NotificationPermissionState _state = NotificationPermissionState.unavailable;
  bool _busy = true;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final NotificationPermissionState state = await widget.service.status();
    if (!mounted) return;
    setState(() {
      _state = state;
      _busy = false;
    });
  }

  Future<void> _act() async {
    setState(() => _busy = true);
    if (_state == NotificationPermissionState.denied) {
      final NotificationPermissionState result = await widget.service.request();
      if (!mounted) return;
      setState(() {
        _state = result;
        _busy = false;
      });
      return;
    }

    final bool opened = await widget.service.openSettings();
    if (mounted && !opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka pengaturan sistem.')),
      );
    }
    await _refresh();
  }

  (String, String, IconData, StatusTone) get _copy {
    switch (_state) {
      case NotificationPermissionState.granted:
        return (
          'Notifikasi diizinkan',
          'Peringatan ambang dapat sampai ke Anda di latar belakang.',
          Icons.notifications_active_outlined,
          StatusTone.positive,
        );
      case NotificationPermissionState.denied:
        return (
          'Notifikasi nonaktif',
          'Izinkan notifikasi untuk menerima peringatan ambang tanda vital.',
          Icons.notifications_off_outlined,
          StatusTone.negative,
        );
      case NotificationPermissionState.permanentlyDenied:
      case NotificationPermissionState.restricted:
        return (
          'Notifikasi diblokir',
          'Aktifkan notifikasi di pengaturan sistem untuk menerima peringatan.',
          Icons.block_outlined,
          StatusTone.warning,
        );
      case NotificationPermissionState.unavailable:
        return (
          'Status notifikasi tidak tersedia',
          'Periksa pengaturan perangkat jika peringatan tidak masuk.',
          Icons.help_outline,
          StatusTone.neutral,
        );
    }
  }

  String? get _actionLabel {
    switch (_state) {
      case NotificationPermissionState.granted:
        return null;
      case NotificationPermissionState.denied:
        return 'Izinkan';
      case NotificationPermissionState.permanentlyDenied:
      case NotificationPermissionState.restricted:
      case NotificationPermissionState.unavailable:
        return 'Pengaturan';
    }
  }

  @override
  Widget build(BuildContext context) {
    final (String title, String message, IconData icon, StatusTone tone) =
        _copy;
    final String? actionLabel = _actionLabel;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SectionCard(
      title: title,
      subtitle: 'Izin sistem untuk peringatan kesehatan',
      trailing: StatusPill(
        label: _state == NotificationPermissionState.granted
            ? 'Aktif'
            : 'Perlu tindakan',
        tone: tone,
        icon: icon,
        dense: true,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: <Widget>[
          Icon(
            icon,
            color: AppColors.adaptive(
              Theme.of(context).brightness,
              scheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
          if (_busy)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (actionLabel != null)
            TextButton(onPressed: _act, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
