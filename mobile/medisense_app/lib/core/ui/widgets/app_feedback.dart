import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../error/app_exception.dart';

String describeError(
  Object error, {
  String fallback = 'Something went wrong.',
}) {
  if (error is AppException) return error.userMessage;
  return fallback;
}

class AppVersionFooter extends StatelessWidget {
  const AppVersionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Text(
      AppConfig.isProduction
          ? 'MediSense'
          : 'MediSense · ${AppConfig.environmentName} · ${AppConfig.apiBaseUrl}',
      textAlign: TextAlign.center,
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
