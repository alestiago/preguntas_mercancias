# Administración de Repasar

Panel de solo lectura para consultar usuarios y dispositivos. Usa Next.js, TypeScript, Mantine y Tabler. Comparte las fuentes Inter de `packages/ui_kit`.

Desde `apps/admin`, con Node 24 y pnpm 11, ejecuta `pnpm install --frozen-lockfile` y `pnpm dev`. Abre [el panel local](http://127.0.0.1:3000). Para comprobar los cambios, ejecuta `pnpm run check`, `pnpm test` y `pnpm build`.

## Perfiles de VS Code

- **Admin (Fake)** inicia Next.js en [127.0.0.1:3217](http://127.0.0.1:3217) con cuentas ficticias y la identidad local `admin@example.com`. Funciona solo en desarrollo local.
- **Admin (Real)** solicita la URL HTTPS del servicio desplegado y abre Chrome para iniciar sesión con Google IAP. Sigue [DEPLOYMENT.md](DEPLOYMENT.md) para crear el servicio. La identidad de prueba está deshabilitada en producción y en Cloud Run.

Abre **Usuarios** en la barra lateral y busca una cuenta por nombre, correo o UID. Selecciona una fila para consultar **Cuenta** o **Progreso**. El enlace conserva el usuario y la pestaña. Progreso muestra un estado vacío hasta que se conecten los datos. En **Dispositivos** puedes buscar por equipo, filtrar por sesión y volver a la ficha del usuario. Las fechas están en UTC. Una sesión activa ocupa una plaza aunque el usuario lleve horas sin usarla. La actividad de los últimos diez minutos aparece en verde si la sesión sigue activa.

## Probar con Firebase local

El comando `pnpm dev` usa datos ficticios en memoria. Para probar todo el recorrido con Auth y Firestore, instala Firebase CLI y Java 21 y ejecuta estos comandos desde la raíz del repositorio.

```sh
pnpm install --frozen-lockfile
firebase emulators:start --project demo-repasar --only auth,firestore --config firebase.emulators.json
```

En otra terminal, desde la misma raíz, crea una cuenta de ejemplo y arranca el panel.

```sh
pnpm --filter @repasar/user-repositories seed:emulator
pnpm --filter repasar-admin dev:emulator
```

Abre [Usuarios](http://127.0.0.1:3000) y selecciona **Alba Demo**. Cada ejecución de la carga crea una cuenta con dos sesiones activas y una cerrada. Recarga la página para consultar de nuevo los datos.

El emulador es una opción de datos del modo Fake. El servidor obtiene las cuentas de Auth y el historial mediante [AccountSessionsRepository](../../packages/ts/user-repositories/src/accounts/account-sessions.ts). Carga hasta 20 usuarios por consulta. Los filtros de nombres y dispositivos actúan sobre las cuentas cargadas. Usa la búsqueda exacta por correo o UID para consultar el resto del directorio.
