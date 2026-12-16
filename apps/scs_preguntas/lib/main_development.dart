import 'firebase_options_development.dart';
import 'main.dart' as app;

/// Signs in with repaso-stg, the development Firebase project.
Future<void> main() => app.runScsApp(DefaultFirebaseOptions.currentPlatform);
