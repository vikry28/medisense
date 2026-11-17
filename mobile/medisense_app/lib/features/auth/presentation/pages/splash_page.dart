import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/ui/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  static const String _logoAsset = 'assets/image/logo.png';
  static const String _version = 'v1.0.0';

  static const List<_SplashStep> _steps = <_SplashStep>[
    _SplashStep(0, 'Preparing secure storage…'),
    _SplashStep(0.3, 'Restoring your session…'),
    _SplashStep(0.6, 'Loading device telemetry…'),
    _SplashStep(0.85, 'Connecting to health services…'),
    _SplashStep(1, 'System ready & encrypted.'),
  ];

  late final AnimationController _progress;
  late final AnimationController _pulse;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _progress = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addListener(_handleProgress);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _progress.forward();
  }

  @override
  void dispose() {
    _progress.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _handleProgress() {
    int next = 0;
    for (int index = 0; index < _steps.length; index++) {
      if (_progress.value >= _steps[index].at) next = index;
    }
    if (next != _step && mounted) setState(() => _step = next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF072E2B), Color(0xFF041B22)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              _BackdropGlow(animation: _pulse),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _Logo(animation: _pulse, asset: _logoAsset),
                      const SizedBox(height: 30),
                      const Text(
                        'MediSense',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Smart health monitoring',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.66),
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 380),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(AppRadii.card),
                          border: Border.all(
                            color: AppColors.ecg.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.lock_outline,
                                  size: 16,
                                  color: AppColors.ecg,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Initializing your monitor',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            for (int index = 0; index < _steps.length; index++)
                              _StepRow(
                                step: _steps[index],
                                active: index == _step,
                                done: index < _step || _progress.isCompleted,
                              ),
                            const SizedBox(height: 18),
                            AnimatedBuilder(
                              animation: _progress,
                              builder: (BuildContext context, Widget? child) {
                                return Column(
                                  children: <Widget>[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.pill,
                                      ),
                                      child: LinearProgressIndicator(
                                        value: _progress.value,
                                        minHeight: 5,
                                        backgroundColor: Colors.white
                                            .withValues(alpha: 0.12),
                                        color: AppColors.ecg,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        '${(_progress.value * 100).round()}%',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: Colors.white.withValues(
                                                alpha: 0.6,
                                              ),
                                            ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        '$_version · ${AppConfig.environmentName}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.45),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashStep {
  const _SplashStep(this.at, this.label);

  final double at;
  final String label;
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.step,
    required this.active,
    required this.done,
  });

  final _SplashStep step;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final Color color = done
        ? AppColors.ecg
        : active
        ? Colors.white
        : Colors.white.withValues(alpha: 0.32);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: active
                  ? <BoxShadow>[
                      BoxShadow(
                        color: AppColors.ecg.withValues(alpha: 0.8),
                        blurRadius: 10,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style:
                  Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: active ? FontWeight.w600 : null,
                  ) ??
                  const TextStyle(),
              child: Text(step.label),
            ),
          ),
          if (done)
            Icon(Icons.check, size: 14, color: AppColors.ecg)
          else if (active)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.ecg,
              ),
            ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.animation, required this.asset});

  final Animation<double> animation;
  final String asset;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double glow = 0.18 + 0.14 * math.sin(animation.value * math.pi);
        return Container(
          width: 148,
          height: 148,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.05),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: AppColors.ecg.withValues(alpha: glow),
                blurRadius: 42,
                spreadRadius: 8,
              ),
            ],
            border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
          ),
          padding: const EdgeInsets.all(18),
          child: Image.asset(asset, fit: BoxFit.contain),
        );
      },
    );
  }
}

class _BackdropGlow extends StatelessWidget {
  const _BackdropGlow({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        final double opacity =
            0.10 + 0.06 * math.sin(animation.value * math.pi);
        return IgnorePointer(
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: 360,
              height: 360,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    AppColors.ecg.withValues(alpha: opacity),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
