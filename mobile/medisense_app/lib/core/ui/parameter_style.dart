import 'package:material_ui/material_ui.dart';

import '../models/alert.dart';
import '../models/measurement.dart';
import 'app_theme.dart';

/// Consistent colour and icon for each measured parameter.
extension MeasurementParameterStyle on MeasurementParameter {
  Color get color {
    switch (this) {
      case MeasurementParameter.heartRate:
        return AppColors.heartRate;
      case MeasurementParameter.spo2:
        return AppColors.spo2;
      case MeasurementParameter.temperature:
        return AppColors.temperature;
    }
  }

  IconData get icon {
    switch (this) {
      case MeasurementParameter.heartRate:
        return Icons.favorite_outline;
      case MeasurementParameter.spo2:
        return Icons.water_drop_outlined;
      case MeasurementParameter.temperature:
        return Icons.thermostat_outlined;
    }
  }

  String get shortLabel {
    switch (this) {
      case MeasurementParameter.heartRate:
        return 'Heart rate';
      case MeasurementParameter.spo2:
        return 'SpO2';
      case MeasurementParameter.temperature:
        return 'Temp';
    }
  }
}

extension AlertParameterStyle on AlertParameter {
  Color get color {
    switch (this) {
      case AlertParameter.heartRate:
        return AppColors.heartRate;
      case AlertParameter.spo2:
        return AppColors.spo2;
      case AlertParameter.temperature:
        return AppColors.temperature;
      case AlertParameter.deviceConnection:
        return AppColors.offline;
    }
  }

  IconData get icon {
    switch (this) {
      case AlertParameter.heartRate:
        return Icons.favorite_outline;
      case AlertParameter.spo2:
        return Icons.water_drop_outlined;
      case AlertParameter.temperature:
        return Icons.thermostat_outlined;
      case AlertParameter.deviceConnection:
        return Icons.sensors_off_outlined;
    }
  }
}
