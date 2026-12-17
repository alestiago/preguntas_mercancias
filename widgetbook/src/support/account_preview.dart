import 'package:flutter/material.dart';
import 'package:quiz_app/component_library.dart';

import '../fixtures/widgetbook_fixtures.dart';
import 'callback_notification.dart';

/// Simulates remote sign-outs locally. No credentials or store are involved.
class AccountPreview extends StatefulWidget {
  const AccountPreview({
    super.key,
    required this.method,
    required this.onBack,
    this.sessions = deviceLimit,
  });

  static const deviceLimit = 2;

  final AccountMethod method;
  final int sessions;
  final VoidCallback onBack;

  @override
  State<AccountPreview> createState() => _AccountPreviewState();
}

class _AccountPreviewState extends State<AccountPreview> {
  late final _initialSessions = widget.sessions.clamp(
    1,
    AccountPreview.deviceLimit,
  );
  late final _devices = WidgetbookFixtures.accountDevices
      .take(_initialSessions)
      .toList();

  @override
  Widget build(BuildContext context) {
    const profile = WidgetbookFixtures.account;
    return AccountView(
      name: profile.name,
      email: profile.email,
      method: widget.method,
      purchase: WidgetbookFixtures.accountPurchase,
      devices: _devices,
      deviceLimit: AccountPreview.deviceLimit,
      monthlyChanges: 3,
      changesLeft: 2 - (_initialSessions - _devices.length),
      onCloseDevice: (device) => setState(() => _devices.remove(device)),
      onCloseOthers: () =>
          setState(() => _devices.removeWhere((device) => !device.current)),
      onRestore: () => showCallbackNotification(context, 'onRestore'),
      onSignOut: () => showCallbackNotification(context, 'onSignOut'),
      onDelete: () => showCallbackNotification(context, 'onDelete'),
      onBack: widget.onBack,
    );
  }
}
