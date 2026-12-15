import 'package:authentication_repository/authentication_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'authentication_errors.dart';
import 'firebase_authentication_client.dart';

/// A build selects one Firebase project. An unconfigured build skips the SDK.
final class FirebaseAuthenticationProject {
  FirebaseAuthenticationProject({
    required String apiKey,
    required String appId,
    required String messagingSenderId,
    required String projectId,
    required String authDomain,
    required this.emailLinkUrl,
    this.androidPackageName,
    this.iosBundleId,
  }) : _options = FirebaseOptions(
         apiKey: apiKey,
         appId: appId,
         messagingSenderId: messagingSenderId,
         projectId: projectId,
         authDomain: authDomain,
         iosBundleId: iosBundleId,
       ) {
    final url = Uri.tryParse(emailLinkUrl);
    if ([
          apiKey,
          appId,
          messagingSenderId,
          projectId,
          authDomain,
        ].any((value) => value.trim().isEmpty) ||
        url == null ||
        url.scheme != 'https' ||
        url.host.isEmpty) {
      throw ArgumentError(
        'Provide complete Firebase options and an HTTPS email link URL.',
      );
    }
  }

  const FirebaseAuthenticationProject.none()
    : _options = null,
      emailLinkUrl = '',
      androidPackageName = null,
      iosBundleId = null;

  factory FirebaseAuthenticationProject.fromEnvironment() {
    const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
    const appId = String.fromEnvironment('FIREBASE_APP_ID');
    const sender = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
    const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
    const domain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
    const url = String.fromEnvironment('FIREBASE_EMAIL_LINK_URL');
    const android = String.fromEnvironment('FIREBASE_ANDROID_PACKAGE_NAME');
    const ios = String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID');
    if ([
      apiKey,
      appId,
      sender,
      projectId,
      domain,
      url,
      android,
      ios,
    ].every((value) => value.isEmpty)) {
      return const FirebaseAuthenticationProject.none();
    }
    return FirebaseAuthenticationProject(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: sender,
      projectId: projectId,
      authDomain: domain,
      emailLinkUrl: url,
      androidPackageName: android.isEmpty ? null : android,
      iosBundleId: ios.isEmpty ? null : ios,
    );
  }

  final FirebaseOptions? _options;
  final String emailLinkUrl;
  final String? androidPackageName;
  final String? iosBundleId;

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
        iosBundleId: iosBundleId,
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
