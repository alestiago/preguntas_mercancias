import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:ui_kit/gen/assets.gen.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../premium/widgets/premium_icon.dart';

enum AccountMethod { google, email }

typedef AccountDevice = ({
  String name,
  String activity,
  DateTime signedInAt,
  bool current,
});

typedef AccountPurchase = ({
  int daysLeft,
  DateTime endsAt,
  DateTime paidAt,
  String store,
  String price,
});

/// Details for a linked account with an active one-year Premium purchase.
/// The caller supplies the session snapshot and handles all mutations.
class AccountView extends StatelessWidget {
  const AccountView({
    super.key,
    required this.name,
    required this.email,
    required this.method,
    required this.purchase,
    required this.devices,
    required this.deviceLimit,
    required this.monthlyChanges,
    required this.changesLeft,
    required this.onCloseDevice,
    required this.onCloseOthers,
    required this.onRestore,
    required this.onSignOut,
    required this.onDelete,
    required this.onBack,
  }) : assert(deviceLimit > 0),
       assert(changesLeft >= 0 && changesLeft <= monthlyChanges);

  final String name;
  final String email;
  final AccountMethod method;
  final AccountPurchase purchase;
  final List<AccountDevice> devices;
  final int deviceLimit;
  final int monthlyChanges;
  final int changesLeft;
  final ValueChanged<AccountDevice> onCloseDevice;
  final VoidCallback onCloseOthers;
  final VoidCallback onRestore;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final dates = intl.DateFormat.yMMMd(l10n.localeName);
    final google = method == AccountMethod.google;
    final provider = google
        ? l10n.accountGoogleMethod
        : l10n.accountEmailMethod;
    return Scaffold(
      appBar: AppTopBar(
        leading: BackButton(onPressed: onBack),
        title: Text(l10n.accountSectionTitle),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppLayout.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppLayout.pageHorizontalInset,
                AppSpacing.space8,
                AppLayout.pageHorizontalInset,
                AppSpacing.space32,
              ),
              children: [
                AppPageHeader(
                  style: const AppPageHeaderStyle(
                    padding: EdgeInsets.zero,
                    titleTextStyle: TextStyle(
                      fontSize: 27,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.54,
                    ),
                  ),
                  title: Text(name),
                  badge: AppPill(
                    style: AppPillStyle.premium(context).merge(
                      AppPillStyle(
                        backgroundColor: colors.premium,
                        textStyle: TextStyle(color: colors.onPremium),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4,
                      children: [
                        PremiumIcon(size: 15, color: colors.premiumAccent),
                        Flexible(child: Text(l10n.entitlementPremium)),
                      ],
                    ),
                  ),
                  subtitleLeading: google
                      ? UiKitAssets.icons.google.svg(
                          width: 14,
                          height: 14,
                          semanticsLabel: provider,
                        )
                      : null,
                  subtitle: Text(email),
                ),
                const SizedBox(height: AppSpacing.space32),
                AppListSection(
                  label: Text(l10n.accountDevices),
                  style: const AppListSectionStyle(
                    labelSpacing: AppSpacing.space8,
                  ),
                  children: [
                    _DevicePanel(
                      devices: devices,
                      limit: deviceLimit,
                      dates: dates,
                      onClose: onCloseDevice,
                      onCloseOthers: onCloseOthers,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.accountChangesLeft(monthlyChanges, changesLeft),
                  style: theme.typography.label.copyWith(
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                    color: colors.onSurfaceMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.space28),
                AppListSection(
                  label: Text(l10n.entitlementPremium),
                  children: [
                    AppListRow(
                      title: Text(
                        l10n.premiumStatusDaysLeft(purchase.daysLeft),
                      ),
                      subtitle: Text(
                        l10n.accountPremiumExpiry(
                          dates.format(purchase.endsAt.toLocal()),
                        ),
                      ),
                    ),
                    AppListRow(
                      title: Text(l10n.accountPremiumYear),
                      subtitle: Text(
                        l10n.accountPaidAt(
                          dates.format(purchase.paidAt.toLocal()),
                          purchase.store,
                        ),
                      ),
                      trailing: Text(
                        purchase.price,
                        style: TextStyle(color: colors.onSurface),
                      ),
                    ),
                    AppListRow(
                      title: Text(l10n.accountRestore),
                      showsChevron: false,
                      onTap: onRestore,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space28),
                AppListSection(
                  label: Text(l10n.accountSectionTitle),
                  children: [
                    AppListRow(
                      title: Text(l10n.accountAccessMethod),
                      trailing: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.43,
                        ),
                        child: Text(provider, textAlign: TextAlign.end),
                      ),
                    ),
                    AppListRow(
                      title: Text(l10n.accountLocalSignOut),
                      subtitle: Text(l10n.accountLocalSignOutHint),
                      showsChevron: false,
                      onTap: () => _confirm(
                        context,
                        l10n.accountConfirmSignOut,
                        l10n.accountLocalSignOutHint,
                        l10n.signOut,
                        onSignOut,
                      ),
                    ),
                    AppListRow(
                      title: Text(
                        l10n.accountDelete,
                        style: TextStyle(color: colors.incorrect),
                      ),
                      subtitle: Text(l10n.accountDeleteHint),
                      showsChevron: false,
                      onTap: () => _confirm(
                        context,
                        l10n.accountConfirmDelete,
                        l10n.accountDeleteHint,
                        l10n.accountDelete,
                        onDelete,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context,
    String title,
    String hint,
    String action,
    VoidCallback onConfirm,
  ) async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(title),
      content: Text(hint),
      cancelLabel: Text(AppLocalizations.of(context).cancel),
      confirmLabel: Text(action),
    );
    if (confirmed && context.mounted) onConfirm();
  }
}

class _DevicePanel extends StatelessWidget {
  const _DevicePanel({
    required this.devices,
    required this.limit,
    required this.dates,
    required this.onClose,
    required this.onCloseOthers,
  });

  final List<AccountDevice> devices;
  final int limit;
  final intl.DateFormat dates;
  final ValueChanged<AccountDevice> onClose;
  final VoidCallback onCloseOthers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final used = devices.length;
    final multipleOthers =
        devices.where((device) => !device.current).length > 1;
    return AppSurface(
      style: const AppSurfaceStyle(padding: EdgeInsets.fromLTRB(16, 16, 16, 6)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppListSection(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.space12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.space12,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.space8,
                      children: [
                        Text(
                          l10n.accountOpenSessions,
                          style: theme.typography.bodyLarge.copyWith(
                            fontSize: 15.5,
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '$used',
                                style: theme.typography.title.copyWith(
                                  fontSize: 27,
                                  height: 1.2,
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(
                                text: ' ${l10n.accountSlotCount(limit)}',
                              ),
                            ],
                          ),
                          style: theme.typography.body.copyWith(
                            color: colors.onSurfaceMuted,
                          ),
                        ),
                      ],
                    ),
                    AppSlotMeter(
                      count: limit,
                      filled: used,
                      style: const AppSlotMeterStyle(gap: 6),
                    ),
                    Text(
                      used == limit
                          ? l10n.accountDevicesFull(limit)
                          : l10n.accountDeviceLimit(limit),
                      style: theme.typography.body.copyWith(
                        fontSize: 13.5,
                        height: 1.45,
                        color: colors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
              for (final device in devices)
                _DeviceRow(
                  device: device,
                  since: l10n.accountSessionStarted(
                    dates.format(device.signedInAt.toLocal()),
                  ),
                  onClose: () => onClose(device),
                ),
            ],
          ),
          for (var i = used; i < limit; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: AppEmptySlot(
                icon: const Icon(Icons.devices_outlined),
                title: Text(l10n.accountEmptySlot),
                subtitle: Text(l10n.accountEmptySlotHint),
              ),
            ),
          if (multipleOthers) ...[
            Divider(
              height: 12,
              thickness: AppLayout.hairline,
              color: colors.outline,
            ),
            AppButton(
              kind: AppButtonKind.quiet,
              style: AppButtonStyle.compact(context),
              onPressed: onCloseOthers,
              child: Text(l10n.accountCloseOthers),
            ),
          ],
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.device,
    required this.since,
    required this.onClose,
  });
  final AccountDevice device;
  final String since;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final control = device.current
        ? AppPill(
            style: AppPillStyle.success(context),
            child: Text(l10n.accountCurrentDevice),
          )
        : AppButton(
            kind: AppButtonKind.secondary,
            style: AppButtonStyle.compact(context)
                .merge(AppButtonStyle.destructive(context)),
            onPressed: onClose,
            child: Text(l10n.signOut),
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack =
            !device.current &&
            constraints.maxWidth < MediaQuery.textScalerOf(context).scale(300);
        return AppListRow(
          title: Text(device.name),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(device.activity),
              Text(since),
              if (stack) ...[const SizedBox(height: 8), control],
            ],
          ),
          trailing: stack ? null : control,
        );
      },
    );
  }
}
