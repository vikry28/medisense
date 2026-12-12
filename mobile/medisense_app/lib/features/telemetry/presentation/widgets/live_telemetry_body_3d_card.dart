import 'package:material_ui/material_ui.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

import '../../../../core/models/measurement.dart';
import '../../../../core/ui/app_theme.dart';
import '../../../../core/ui/app_typography.dart';

enum Body3dModelType {
  patient(
    label: 'Pasien',
    assetPath: 'assets/models/medisense_human_patient.glb',
  ),
  rigged(
    label: 'Anatomi',
    assetPath: 'assets/models/medisense_human_rigged.glb',
  );

  const Body3dModelType({required this.label, required this.assetPath});

  final String label;
  final String assetPath;
}

class LiveTelemetryBody3dCard extends StatefulWidget {
  const LiveTelemetryBody3dCard({
    super.key,
    required this.measurement,
    required this.isLive,
    this.isPaused = false,
    this.viewerBuilder,
  });

  final Measurement? measurement;
  final bool isLive;
  final bool isPaused;

  /// Optional override for testing the card without a platform WebView.
  final Widget Function(BuildContext context, String src, bool autoRotate)?
  viewerBuilder;

  @override
  State<LiveTelemetryBody3dCard> createState() =>
      _LiveTelemetryBody3dCardState();
}

class _LiveTelemetryBody3dCardState extends State<LiveTelemetryBody3dCard> {
  Body3dModelType _selectedModel = Body3dModelType.patient;
  bool _autoRotate = true;

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final bool isDark = brightness == Brightness.dark;
    final int bpm = widget.measurement?.heartRate ?? 78;
    final int spo2 = widget.measurement?.spo2 ?? 98;
    final double temperature = widget.measurement?.temperature ?? 36.7;
    final bool shouldRotate = _autoRotate && !widget.isPaused;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: AppColors.cardBackground(brightness),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.cardBorder(brightness)),
          boxShadow: isDark
              ? null
              : const <BoxShadow>[
                  BoxShadow(
                    color: Color(0x0F172A14),
                    blurRadius: 30,
                    offset: Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.view_in_ar_rounded,
                    size: 18,
                    color: Color(0xFF005CAB),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Visualisasi 3D Tubuh',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.cardTitle.copyWith(
                          fontSize: 15,
                          color: AppColors.primaryText(brightness),
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'Pemetaan sensor telemetri real-time',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typography.cardSubtitle.copyWith(
                          fontSize: 11,
                          color: AppColors.secondaryText(brightness),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _LiveStatusBadge(isLive: widget.isLive),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _ModelSelectorPill(
                      selected: _selectedModel,
                      onChanged: (Body3dModelType type) {
                        setState(() => _selectedModel = type);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _RotateToggleChip(
                  active: shouldRotate,
                  enabled: !widget.isPaused,
                  onTap: () => setState(() => _autoRotate = !_autoRotate),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                height: 250,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Color(0xFFF8FAFC),
                      Color(0xFFECF4FA),
                    ],
                  ),
                ),
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: widget.viewerBuilder != null
                          ? widget.viewerBuilder!(
                              context,
                              _selectedModel.assetPath,
                              shouldRotate,
                            )
                          : ModelViewer(
                              key: ValueKey<String>(_selectedModel.assetPath),
                              src: _selectedModel.assetPath,
                              alt: 'Model 3D Telemetri Tubuh MediSense',
                              ar: false,
                              autoRotate: shouldRotate,
                              autoRotateDelay: 0,
                              rotationPerSecond: '20deg',
                              cameraControls: true,
                              disableZoom: false,
                              backgroundColor: Colors.transparent,
                              interactionPrompt: InteractionPrompt.none,
                              loading: Loading.eager,
                            ),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: IgnorePointer(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _HudVitalChip(
                              dotColor: const Color(0xFFF43F5E),
                              label: '$bpm BPM',
                            ),
                            const SizedBox(height: 6),
                            _HudVitalChip(
                              dotColor: const Color(0xFF0D9488),
                              label: '$spo2% SpO2',
                            ),
                            const SizedBox(height: 6),
                            _HudVitalChip(
                              dotColor: const Color(0xFFD97706),
                              label: '${temperature.toStringAsFixed(1)}°C',
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: IgnorePointer(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Icon(
                                Icons.touch_app_outlined,
                                size: 12,
                                color: Color(0xFF475569),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Geser untuk putar · Cubit untuk zoom',
                                style: context.typography.meta.copyWith(
                                  fontSize: 9.5,
                                  color: const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveStatusBadge extends StatelessWidget {
  const _LiveStatusBadge({required this.isLive});

  final bool isLive;

  @override
  Widget build(BuildContext context) {
    final Color fg = isLive ? const Color(0xFF047857) : const Color(0xFF475569);
    final Color bg = isLive ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            isLive ? '3D Live' : 'Standby',
            style: context.typography.badge.copyWith(
              fontSize: 10.5,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModelSelectorPill extends StatelessWidget {
  const _ModelSelectorPill({
    required this.selected,
    required this.onChanged,
  });

  final Body3dModelType selected;
  final ValueChanged<Body3dModelType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: Body3dModelType.values.map((Body3dModelType type) {
          final bool active = type == selected;
          return GestureDetector(
            onTap: () => onChanged(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: active ? const Color(0xFF071926) : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                type.label,
                style: context.typography.badge.copyWith(
                  fontSize: 11,
                  color: active ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RotateToggleChip extends StatelessWidget {
  const _RotateToggleChip({
    required this.active,
    required this.enabled,
    required this.onTap,
  });

  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE0F2FE) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.threesixty_rounded,
              size: 13,
              color: active
                  ? const Color(0xFF005CAB)
                  : const Color(0xFF64748B),
            ),
            const SizedBox(width: 4),
            Text(
              active ? 'Auto Putar' : 'Diam',
              style: context.typography.badge.copyWith(
                fontSize: 10.5,
                color: active
                    ? const Color(0xFF005CAB)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HudVitalChip extends StatelessWidget {
  const _HudVitalChip({
    required this.dotColor,
    required this.label,
  });

  final Color dotColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0A0F172A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: context.typography.badge.copyWith(
              fontSize: 10.5,
              color: const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}
