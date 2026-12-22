import 'package:material_ui/material_ui.dart';

/// Draggable pill used for onboarding and sign-in actions.
///
/// The widget owns the gesture animation and an optional loading state; the
/// host decides what completing the gesture means.
class SlideToStartButton extends StatefulWidget {
  const SlideToStartButton({
    super.key,
    required this.onCompleted,
    this.label = 'Geser untuk Mulai',
    this.loadingLabel = 'Memproses...',
    this.loading = false,
    this.enabled = true,
    this.height = 64,
    this.thumbSize = 52,
    this.trackColor = const Color(0xFF102A43),
    this.thumbColors = const <Color>[Color(0xFF2878D0), Color(0xFF3B98ED)],
    this.thumbIcon = Icons.arrow_forward_rounded,
    this.thumbIconColor = Colors.white,
    this.trailingIcon = Icons.check_circle_outline,
    this.showChevrons = true,
    this.onTrackTap,
  });

  final VoidCallback onCompleted;
  final String label;
  final String loadingLabel;
  final bool loading;
  final bool enabled;
  final double height;
  final double thumbSize;
  final Color trackColor;
  final List<Color> thumbColors;
  final IconData thumbIcon;
  final Color thumbIconColor;
  final IconData? trailingIcon;
  final bool showChevrons;
  final VoidCallback? onTrackTap;

  @override
  SlideToStartButtonState createState() => SlideToStartButtonState();
}

class SlideToStartButtonState extends State<SlideToStartButton>
    with TickerProviderStateMixin {
  static const double _padding = 6;
  static const double _completeThreshold = 0.7;

  late final AnimationController _slide;
  late final AnimationController _pulse;
  double _progress = 0;
  bool _gestureCompleted = false;

  bool get _interactive => widget.enabled && !widget.loading;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(_handleSlide);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didUpdateWidget(covariant SlideToStartButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_gestureCompleted && !widget.loading) {
      _gestureCompleted = false;
      reset();
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    _pulse.dispose();
    super.dispose();
  }

  /// Returns the thumb to its start position, for example after a validation
  /// error that happens before a loading state is emitted.
  void reset() {
    _slide.animateTo(0, curve: Curves.easeOut);
  }

  void _handleSlide() {
    if (!mounted) return;
    setState(() => _progress = _slide.value);
  }

  double get _travel {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final double width = box?.size.width ?? 0;
    return (width - _padding * 2 - widget.thumbSize).clamp(1, double.infinity);
  }

  void _onDragStart(DragStartDetails details) {
    if (!_interactive) return;
    _slide.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_interactive) return;
    final double next = (_slide.value + details.delta.dx / _travel).clamp(
      0.0,
      1.0,
    );
    _slide.value = next;
  }

  void _onDragEnd(DragEndDetails details) {
    if (!_interactive) return;
    final bool fastFlick = (details.primaryVelocity ?? 0) > 500;
    if (_progress >= _completeThreshold || fastFlick) {
      _gestureCompleted = true;
      _slide.animateTo(1, curve: Curves.easeOut).then((_) {
        if (!mounted || !_interactive) return;
        widget.onCompleted();
      });
    } else {
      reset();
    }
  }

  void _handleTap() {
    if (!_interactive || widget.onTrackTap == null) return;
    _gestureCompleted = true;
    _slide.animateTo(1, curve: Curves.easeOut).then((_) {
      if (!mounted || !_interactive) return;
      widget.onTrackTap!();
    });
  }

  @override
  Widget build(BuildContext context) {
    final double radius = widget.height / 2;
    final double labelInset = widget.thumbSize - 8;

    return Semantics(
      button: true,
      enabled: _interactive,
      label: widget.loading ? widget.loadingLabel : widget.label,
      child: GestureDetector(
        onHorizontalDragStart: _onDragStart,
        onHorizontalDragUpdate: _onDragUpdate,
        onHorizontalDragEnd: _onDragEnd,
        onTap: _handleTap,
        child: Container(
          width: double.infinity,
          height: widget.height,
          padding: const EdgeInsets.all(_padding),
          decoration: BoxDecoration(
            color: widget.trackColor.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: _progress,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: <Color>[
                            const Color(0xFF2878D0).withValues(alpha: 0.3),
                            const Color(0xFF18A999).withValues(alpha: 0.3),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.loading)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: const Color(0xFF18A999),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.loadingLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              else
                Padding(
                  padding: EdgeInsets.only(left: labelInset, right: labelInset),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          widget.label.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xE6FFFFFF),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                          ),
                        ),
                      ),
                      if (widget.showChevrons) ...<Widget>[
                        const SizedBox(width: 6),
                        _Chevrons(animation: _pulse),
                      ],
                    ],
                  ),
                ),
              if (!widget.loading && widget.trailingIcon != null)
                Positioned(
                  right: 6,
                  child: SizedBox(
                    width: widget.thumbSize - 16,
                    height: widget.thumbSize - 16,
                    child: Icon(
                      widget.trailingIcon,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.lerp(
                  Alignment.centerLeft,
                  Alignment.centerRight,
                  _progress,
                )!,
                child: Container(
                  width: widget.thumbSize,
                  height: widget.thumbSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.thumbColors,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(color: const Color(0x663B98ED), blurRadius: 14),
                    ],
                  ),
                  child: Icon(
                    widget.thumbIcon,
                    color: widget.thumbIconColor,
                    size: 24,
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

class _Chevrons extends StatelessWidget {
  const _Chevrons({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    const List<Color> colors = <Color>[
      Color(0xFF7DD3FC),
      Color(0xFFBAE6FD),
      Colors.white,
    ];

    // Keep the chevrons static unless a host explicitly drives the animation;
    // this avoids an always-running controller in widget tests.
    final double phase = animation.isAnimating ? animation.value : 0;

    return AnimatedBuilder(
      animation: animation,
      builder: (BuildContext context, Widget? child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int index = 0; index < colors.length; index++)
              Opacity(
                opacity: 0.3 + 0.7 * (1 - ((phase + index * 0.33) % 1)),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: colors[index],
                ),
              ),
          ],
        );
      },
    );
  }
}
