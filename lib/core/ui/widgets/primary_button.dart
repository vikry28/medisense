import 'package:material_ui/material_ui.dart';

/// Full-width filled button that shows a spinner while an action is running.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.expand = true,
    this.tone = PrimaryButtonTone.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final bool expand;
  final PrimaryButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final VoidCallback? handler = loading ? null : onPressed;

    final Widget child = loading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: tone == PrimaryButtonTone.primary
                  ? scheme.onPrimary
                  : scheme.onError,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 20),
                const SizedBox(width: 10),
              ],
              Flexible(child: Text(label, textAlign: TextAlign.center)),
            ],
          );

    final Widget button = tone == PrimaryButtonTone.danger
        ? FilledButton(
            onPressed: handler,
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            child: child,
          )
        : FilledButton(onPressed: handler, child: child);

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

enum PrimaryButtonTone { primary, danger }
