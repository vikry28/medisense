import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/di/service_locator.dart';
import 'core/logging/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  await configureDependencies();
  runApp(const MediSenseApp());
}
