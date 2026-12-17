# Administración de Repasar

Interfaz de solo lectura con usuarios y dispositivos ficticios. Usa Next.js, TypeScript, Mantine y Tabler. Comparte las fuentes Inter de `packages/ui_kit`.

Desde `apps/admin`, con Node 24 y pnpm 11, ejecuta `pnpm install --frozen-lockfile` y `pnpm dev`. Abre [el panel local](http://127.0.0.1:3000). Para comprobar los cambios, ejecuta `pnpm run check`, `pnpm test` y `pnpm build`.

Abre **Usuarios** en la barra lateral y busca una cuenta por nombre, correo o UID. Selecciona una fila para consultar **Cuenta** o **Progreso**. El enlace conserva el usuario y la pestaña. Progreso muestra un estado vacío hasta que se conecten los datos. En **Dispositivos** puedes buscar por equipo, filtrar por sesión y volver a la ficha del usuario. Las fechas están en UTC. Una sesión activa ocupa una plaza aunque el usuario lleve horas sin usarla. La actividad de los últimos diez minutos aparece en verde si la sesión sigue activa.

Al recargar se regeneran las fechas de prueba. El panel no necesita credenciales. Antes de conectarlo a datos reales, completa los TODO de autenticación del personal en `src/app/page.tsx` y de lectura de Firebase en `src/features/users/fakes.ts`.
