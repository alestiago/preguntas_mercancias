FROM node:24-bookworm-slim AS build
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
RUN npm install -g pnpm@11.28.11
COPY pnpm-workspace.yaml ./
COPY apps/admin/package.json apps/admin/pnpm-lock.yaml apps/admin/
COPY packages/ts/firebase-client/package.json packages/ts/firebase-client/pnpm-lock.yaml packages/ts/firebase-client/
COPY packages/ts/kit/package.json packages/ts/kit/pnpm-lock.yaml packages/ts/kit/
COPY packages/ts/user-repositories/package.json packages/ts/user-repositories/pnpm-lock.yaml packages/ts/user-repositories/
RUN pnpm --filter repasar-admin... install --frozen-lockfile

COPY packages/ts/ packages/ts/
COPY packages/ui_kit/assets/fonts/inter/ packages/ui_kit/assets/fonts/inter/
COPY apps/admin/ apps/admin/
RUN BUILD_STANDALONE=1 pnpm --filter repasar-admin build

FROM node:24-bookworm-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1 PORT=8080 HOSTNAME=0.0.0.0 REPASAR_ADMIN_MODE=real
COPY --from=build --chown=node:node /app/apps/admin/.next/standalone ./
COPY --from=build --chown=node:node /app/apps/admin/.next/static ./apps/admin/.next/static
USER node
EXPOSE 8080
CMD ["node", "apps/admin/server.js"]
