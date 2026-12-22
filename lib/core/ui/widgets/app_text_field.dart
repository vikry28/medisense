import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AppTextFieldStyle {
  const AppTextFieldStyle({
    this.fillColor,
    this.hoverColor,
    this.borderColor,
    this.enabledBorderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderRadius = const BorderRadius.all(Radius.circular(14)),
    this.contentPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 16,
    ),
    this.textStyle,
    this.labelStyle,
    this.hintStyle,
    this.errorStyle,
    this.helperStyle,
    this.iconColor,
    this.iconColumnWidth,
  });

  static const AppTextFieldStyle material = AppTextFieldStyle();

  /// Compact field used by the auth screens: 16px rounded corners, 12px text
  /// and a 40px leading icon column that matches the HTML mock-up.
  static const AppTextFieldStyle auth = AppTextFieldStyle(
    fillColor: Color(0x0DF8FAFC),
    borderColor: Color(0xFFE2E8F0),
    enabledBorderColor: Color(0xFFE2E8F0),
    focusedBorderColor: Color(0xFF2878D0),
    errorBorderColor: Color(0xFFFB7185),
    borderRadius: BorderRadius.all(Radius.circular(16)),
    contentPadding: EdgeInsets.only(right: 16, top: 10, bottom: 10),
    textStyle: TextStyle(
      color: Color(0xFF1E293B),
      fontSize: 12,
      fontWeight: FontWeight.w500,
    ),
    labelStyle: TextStyle(
      color: Color(0xFF334155),
      fontSize: 12,
      fontWeight: FontWeight.w600,
    ),
    hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
    errorStyle: TextStyle(color: Color(0xFFF43F5E), fontSize: 11),
    helperStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 10),
    iconColor: Color(0xFF94A3B8),
    iconColumnWidth: 40,
  );

  final Color? fillColor;
  final Color? hoverColor;
  final Color? borderColor;
  final Color? enabledBorderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry contentPadding;
  final TextStyle? textStyle;
  final TextStyle? labelStyle;
  final TextStyle? hintStyle;
  final TextStyle? errorStyle;
  final TextStyle? helperStyle;
  final Color? iconColor;
  final double? iconColumnWidth;

  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: borderRadius,
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

/// Modular `TextFormField` with a label, icons, custom feedback and optional
/// password visibility toggle.
///
/// Validation is owned by the outer `FormField` so the error can be rendered
/// as a separate row with an icon instead of the default inline error text.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.showVisibilityToggle = false,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
    this.maxLength,
    this.counterText,
    this.autofocus = false,
    this.maxLines = 1,
    this.helperText,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.style = AppTextFieldStyle.material,
    this.visibilityShowTooltip = 'Show password',
    this.visibilityHideTooltip = 'Hide password',
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? Function(String? value)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final bool showVisibilityToggle;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final String? counterText;
  final bool autofocus;
  final int maxLines;
  final String? helperText;
  final AutovalidateMode autovalidateMode;
  final AppTextFieldStyle style;
  final String visibilityShowTooltip;
  final String visibilityHideTooltip;

  @override
  State<AppTextField> createState() => AppTextFieldState();
}

class AppTextFieldState extends State<AppTextField> {
  bool _visible = false;

  bool get _obscured => widget.obscureText && !_visible;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppTextFieldStyle style = widget.style;
    final Color fallbackBorder = theme.colorScheme.outlineVariant;
    final Color border =
        style.enabledBorderColor ?? style.borderColor ?? fallbackBorder;
    final Color focused = style.focusedBorderColor ?? theme.colorScheme.primary;
    final Color error = style.errorBorderColor ?? theme.colorScheme.error;
    final Color iconColor =
        style.iconColor ?? theme.colorScheme.onSurfaceVariant;

    return FormField<String>(
      initialValue: widget.controller.text,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (FormFieldState<String> field) {
        final bool hasError = field.hasError;
        final InputDecoration decoration = InputDecoration(
          filled: style.fillColor != null
              ? true
              : theme.inputDecorationTheme.filled,
          fillColor: style.fillColor,
          hoverColor: style.hoverColor,
          hintText: widget.hint,
          hintStyle: style.hintStyle,
          counterText: widget.counterText,
          contentPadding: style.contentPadding,
          prefixIcon: widget.prefixIcon == null
              ? null
              : (style.iconColumnWidth == null
                    ? Icon(widget.prefixIcon, size: 18, color: iconColor)
                    : SizedBox(
                        width: style.iconColumnWidth,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 14),
                            child: Icon(
                              widget.prefixIcon,
                              size: 16,
                              color: iconColor,
                            ),
                          ),
                        ),
                      )),
          suffixIcon: widget.showVisibilityToggle
              ? IconButton(
                  tooltip: _visible
                      ? widget.visibilityHideTooltip
                      : widget.visibilityShowTooltip,
                  onPressed: () => setState(() => _visible = !_visible),
                  icon: Icon(
                    _visible
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 16,
                    color: iconColor,
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                )
              : widget.suffixIcon,
          border: style.border(border),
          enabledBorder: style.border(border),
          focusedBorder: style.border(focused, 1.2),
          errorBorder: style.border(error),
          focusedErrorBorder: style.border(error, 1.2),
          errorStyle: const TextStyle(
            height: 0,
            fontSize: 0,
            color: Colors.transparent,
          ),
          errorMaxLines: 1,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (widget.label != null) ...<Widget>[
              Text(widget.label!, style: style.labelStyle),
              const SizedBox(height: 4),
            ],
            TextFormField(
              controller: widget.controller,
              enabled: widget.enabled,
              readOnly: widget.readOnly,
              onTap: widget.onTap,
              inputFormatters: widget.inputFormatters,
              maxLength: widget.maxLength,
              autofocus: widget.autofocus,
              obscureText: _obscured,
              autocorrect: false,
              enableSuggestions: !widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              autofillHints: widget.autofillHints,
              textCapitalization: widget.textCapitalization,
              maxLines: widget.maxLines,
              style: style.textStyle,
              autovalidateMode: AutovalidateMode.disabled,
              decoration: decoration,
              onChanged: (String value) {
                field.didChange(value);
                widget.onChanged?.call(value);
              },
              onFieldSubmitted: widget.onFieldSubmitted,
            ),
            if (hasError) ...<Widget>[
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Icon(Icons.error_outline, size: 13, color: error),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(field.errorText ?? '', style: style.errorStyle),
                  ),
                ],
              ),
            ] else if (widget.helperText != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(widget.helperText!, style: style.helperStyle),
            ],
          ],
        );
      },
    );
  }
}

class PasswordField extends StatelessWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.validator,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofillHints,
    this.helperText,
    this.enabled = true,
    this.autofocus = false,
    this.visibilityShowTooltip = 'Show password',
    this.visibilityHideTooltip = 'Hide password',
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final Iterable<String>? autofillHints;
  final String? helperText;
  final bool enabled;
  final bool autofocus;
  final String visibilityShowTooltip;
  final String visibilityHideTooltip;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller,
      label: label,
      validator: validator,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      autofillHints: autofillHints,
      helperText: helperText,
      enabled: enabled,
      autofocus: autofocus,
      prefixIcon: Icons.lock_outline,
      obscureText: true,
      showVisibilityToggle: true,
      visibilityShowTooltip: visibilityShowTooltip,
      visibilityHideTooltip: visibilityHideTooltip,
    );
  }
}
