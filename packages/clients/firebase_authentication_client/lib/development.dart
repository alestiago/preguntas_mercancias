import 'package:flutter/foundation.dart';

import 'firebase_options_development.dart';
import 'src/firebase_authentication_project.dart';

/// Both web shells use the same project and return to their own origin.
FirebaseAuthenticationProject developmentAuthenticationProject() {
  if (!kIsWeb || !kDebugMode) return const FirebaseAuthenticationProject.none();
  return FirebaseAuthenticationProject(
    options: DefaultFirebaseOptions.currentPlatform,
    emailLinkUrl: '${Uri.base.origin}/',
  );
}
