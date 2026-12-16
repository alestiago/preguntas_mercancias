import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/src/settings/cubit/premium_status_cubit.dart';
import 'package:quiz_app_test/quiz_app_test.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';

void main() {
  final now = DateTime.utc(2026, 12, 14, 10);

  Purchase premium({DateTime? endsAt, StorePlatform? store}) => Purchase(
    entitlement: Entitlement.premium,
    store: store ?? StorePlatform.playStore,
    endsAt: endsAt,
  );

  Future<PremiumStatus> statusOf(List<Purchase> purchases) async {
    final cubit = PremiumStatusCubit(
      entitlementRepository: FakeEntitlementRepository.closedAfterTest(
        purchases: purchases,
      ),
      now: () => now,
    );
    addTearDown(cubit.close);
    await pumpEventQueue();
    return cubit.state;
  }

  test('says nothing without a purchase', () async {
    expect(await statusOf(const []), const NoPremium());
  });

  test('says how many whole days are left, and until when', () async {
    final endsAt = now.add(const Duration(days: 365, hours: 8));

    expect(
      await statusOf([premium(endsAt: endsAt)]),
      ActivePremium(endsAt: endsAt, daysLeft: 365),
    );
  });

  test('has 0 days left on the last day', () async {
    final endsAt = now.add(const Duration(hours: 3));

    expect(
      await statusOf([premium(endsAt: endsAt)]),
      ActivePremium(endsAt: endsAt, daysLeft: 0),
    );
  });

  test('counts the purchase that runs longest', () async {
    final later = now.add(const Duration(days: 200));

    expect(
      await statusOf([
        premium(endsAt: now.add(const Duration(days: 20))),
        premium(endsAt: later, store: StorePlatform.web),
      ]),
      ActivePremium(endsAt: later, daysLeft: 200),
    );
  });

  test('has no end when a purchase never ends', () async {
    expect(
      await statusOf([
        premium(endsAt: now.add(const Duration(days: 20))),
        premium(store: StorePlatform.web),
      ]),
      const ActivePremium(),
    );
  });

  test('says when it ended, once every purchase has', () async {
    final ended = now.subtract(const Duration(days: 2));

    expect(
      await statusOf([
        premium(endsAt: now.subtract(const Duration(days: 400))),
        premium(endsAt: ended, store: StorePlatform.web),
      ]),
      EndedPremium(endedAt: ended),
    );
  });
}
