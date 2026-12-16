import 'package:authentication_repository/authentication_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'authentication_errors.dart';
import 'firebase_authentication_client.dart';

/// A build selects one Firebase project. An unconfigured build skips the SDK.
final class FirebaseAuthenticationProject {
  FirebaseAuthenticationProject({
    required FirebaseOptions options,
    required this.emailLinkUrl,
    this.androidPackageName,
  }) : _options = options {
    final url = Uri.tryParse(emailLinkUrl);
    // A web build served from this machine has a local HTTP origin.
    final localLink =
        url?.scheme == 'http' &&
        const {'localhost', '127.0.0.1', '::1'}.contains(url?.host);
    if ([
          options.apiKey,
          options.appId,
          options.messagingSenderId,
          options.projectId,
          if (kIsWeb) options.authDomain ?? '',
        ].any((value) => value.trim().isEmpty) ||
        url == null ||
        (url.scheme != 'https' && !localLink) ||
        url.host.isEmpty) {
      throw ArgumentError(
        'Provide complete Firebase options and an HTTPS email link URL.',
      );
    }
  }

  /// The project an app shell signs in with. Email links return to the web
  /// app's own origin. From a native app they return to the project's
  /// Firebase domain, naming the app to open: [androidPackageName] on
  /// Android, the options' bundle ID on iOS.
  factory FirebaseAuthenticationProject.forApp(
    FirebaseOptions options, {
    required String androidPackageName,
    @visibleForTesting bool isWeb = kIsWeb,
  }) => FirebaseAuthenticationProject(
    options: options,
    emailLinkUrl: isWeb
        ? '${Uri.base.origin}/'
        : 'https://${options.projectId}.firebaseapp.com/',
    androidPackageName: isWeb ? null : androidPackageName,
  );

  const FirebaseAuthenticationProject.none()
    : _options = null,
      emailLinkUrl = '',
      androidPackageName = null;

  final FirebaseOptions? _options;
  final String emailLinkUrl;
  final String? androidPackageName;

  /// Call once after the Flutter binding is ready. A missing project returns
  /// null so the app can leave sign-in disabled and offer anonymous practice.
  Future<AuthenticationClient?> startClient({
    @visibleForTesting
    Future<firebase.FirebaseAuth> Function(FirebaseOptions)? initialize,
  }) async {
    final options = _options;
    if (options == null) return null;
    return withAuthenticationErrors(() async {
      final auth = await (initialize ?? _initialize)(options);
      return FirebaseAuthenticationClient.start(
        auth: auth,
        emailLinkUrl: emailLinkUrl,
        androidPackageName: androidPackageName,
        iosBundleId: options.iosBundleId,
      );
    });
  }

  static Future<firebase.FirebaseAuth> _initialize(
    FirebaseOptions options,
  ) async {
    final app = await Firebase.initializeApp(options: options);
    return firebase.FirebaseAuth.instanceFor(app: app);
  }
}
