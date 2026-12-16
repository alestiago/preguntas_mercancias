import 'package:firebase_authentication_client/development.dart';

import 'main.dart' as app;

Future<void> main() =>
    app.runScsApp(authentication: developmentAuthenticationProject());
