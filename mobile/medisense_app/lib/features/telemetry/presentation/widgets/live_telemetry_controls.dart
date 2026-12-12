import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_typography.dart';

class LiveTelemetryControls extends StatelessWidget {
  const LiveTelemetryControls({
    super.key,
    required this.isPaused,
    required this.onTogglePause,
    required this.onMarkEvent,
  });

  final bool isPaused;
  final VoidCallback onTogglePause;
  final VoidCallback onMarkEvent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _ControlButton(
                  label: isPaused ? 'Lanjutkan Visual' : 'Pause Visual',
                  icon: isPaused
                      ? Icons.play_circle_outline
                      : Icons.pause_circle_outline,
                  filled: false,
                  onTap: onTogglePause,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ControlButton(
                  label: 'Tandai Event',
                  icon: Icons.bookmark_add_outlined,
                  filled: true,
                  onTap: onMarkEvent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Menjeda visualisasi tidak menghentikan akuisisi data sensor '
            'perangkat ESP32 ke server.',
            textAlign: TextAlign.center,
            style: context.typography.meta.copyWith(
              fontSize: 10,
              color: const Color(0xFF8C98A6),
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: filled ? const Color(0xFF005CAB) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: filled ? Colors.transparent : const Color(0xFFE2E8F0),
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: filled
                      ? const Color(0x33005CAB)
                      : const Color(0x0A000000),
                  blurRadius: filled ? 8 : 2,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  size: 18,
                  color: filled ? Colors.white : const Color(0xFF475569),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.typography.sectionAction.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: filled ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
