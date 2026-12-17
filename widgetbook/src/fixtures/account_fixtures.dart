part of 'widgetbook_fixtures.dart';

const _account = (
  name: 'Lucía Gómez',
  email: 'lucia.gomez@example.com',
  premiumUntil: 'Hasta el 16 dic 2027.',
);

final _accountDevices = <AccountDevice>[
  (
    name: 'Pixel 8 · Android',
    activity: 'Este dispositivo · activo ahora',
    signedInAt: DateTime(2026, 12, 16),
    current: true,
  ),
  (
    name: 'Chrome · Mac',
    activity: 'Web · activo hace 3 días',
    signedInAt: DateTime(2026, 12, 2),
    current: false,
  ),
];

final AccountPurchase _accountPurchase = (
  daysLeft: 365,
  endsAt: DateTime(2027, 12, 16),
  paidAt: DateTime(2026, 12, 16),
  store: 'Google Play',
  price: '9,99 €',
);
