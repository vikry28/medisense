import 'package:material_ui/material_ui.dart';

import '../../config/app_config.dart';
import '../../logging/app_exception.dart';
import '../app_typography.dart';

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
    return Text(
      AppConfig.isProduction
          ? 'MediSense'
          : 'MediSense · ${AppConfig.environmentName} · ${AppConfig.apiBaseUrl}',
      textAlign: TextAlign.center,
      style: context.typography.meta,
    );
  }
}
