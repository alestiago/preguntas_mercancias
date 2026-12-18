---
status: draft
updated: 2026-12-17
issue: sin asignar
---

# API de cuentas y Premium

La [API actual](../services/api/README.md) tiene contratos Connect y controladores probados con emuladores. La [persistencia](../packages/ts/README.md) usa Firebase Auth y Firestore. Las tablas siguientes describen el diseño lógico inicial. Proponemos permitir comprar como invitado y vincular Google o correo antes o después del pago. El progreso de estudio sigue en el dispositivo.

## Tablas propuestas

Cada tabla tiene una clave primaria `id`. Los campos `*_id` internos son claves foráneas. `?` indica un campo opcional.

| Tabla | Campos principales | Regla |
| --- | --- | --- |
| `users` | `firebase_uid`, `method` | UID único. Invitado, Google o correo. |
| `sessions` | `user_id`, `device_key`, `label`, `opened_at`, `last_seen_at`, `revoked_at?` | Una sesión activa por dispositivo y máximo **dos dispositivos por cuenta en cada producto** ([ADR 0014](../docs/decisions/0014-one-backend-many-products.md)). |
| `orders` | `user_id?`, `product`, `amount_minor`, `currency`, `checkout_ref`, `status` | El servidor fija el precio. Una referencia por pedido web. |
| `purchases` | `user_id?`, `order_id?`, `provider`, `payment_ref`, `product`, `paid_at`, `expires_at`, `refunded_at?` | Par proveedor y pago único. Una compra solo puede pertenecer a un usuario a la vez. |
| `recovery_codes` | `purchase_id`, `code_hash`, `expires_at`, `attempts`, `used_at?` | Código temporal de un solo uso para recuperar una compra web. |

## Orden de implementación

1. **Sesiones.** Verificar la identidad de Firebase. Implementar `Open`, `Current`, `List`, `Revoke` y `Replace`. Si ya hay dos dispositivos, pedir cuál sustituir. Comprobar el límite y hacer el cambio en una transacción.
2. **Compra.** Implementar `GetOffer` y `CreateCheckout`. El webhook verificado de Stripe registra cada pago una sola vez. `GetEntitlements` devuelve Premium y su vencimiento por producto si la compra sigue vigente y sin reembolso.
3. **Cuenta.** Añadir `DeleteAccount`. Revocar sesiones, invalidar códigos y eliminar la identidad. Desvincular pedidos y compras sin alterar los 365 días originales.
4. **Recuperación.** Añadir `StartRecovery` y `ConfirmRecovery`. Consultar el correo del recibo mediante la referencia de pago y enviar un código. Limitar intentos. Tras validarlo, reasignar la compra y consumir el código en una transacción. Si pertenece a otra cuenta vinculada, exigir prueba de ambas identidades y consentimiento.

**Pendiente.** Confirmar si [C03](PURCHASES_PLAN.md) seguirá limitado a la web o si la API también validará compras de Apple y Google. Definir qué referencias se conservan tras el borrado y durante cuánto tiempo.
