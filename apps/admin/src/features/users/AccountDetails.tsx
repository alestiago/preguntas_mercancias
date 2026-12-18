import { ActionIcon, CopyButton, Tooltip } from "@mantine/core";
import { IconCheck, IconCopy, IconMail, IconUser } from "@tabler/icons-react";
import { DeviceTable } from "../devices/DeviceTable";
import { accountKindLabels, formatDate } from "./format";
import { type Account, type AccountKind, sessionLimit } from "./model";

export function AccountKindIcon({ kind }: { kind: AccountKind }) {
  if (kind === "google")
    return (
      <svg width="15" height="15" viewBox="0 0 24 24" aria-hidden>
        <path
          d="M21 12a9 9 0 0 1-3 6.7"
          stroke="#4285f4"
          strokeWidth="4"
          fill="none"
        />
        <path
          d="M18 18.7A9 9 0 0 1 4 16"
          stroke="#34a853"
          strokeWidth="4"
          fill="none"
        />
        <path
          d="M4 16a9 9 0 0 1 0-8"
          stroke="#fbbc04"
          strokeWidth="4"
          fill="none"
        />
        <path
          d="M4 8a9 9 0 0 1 14.3-2.5"
          stroke="#ea4335"
          strokeWidth="4"
          fill="none"
        />
        <path d="M12 12h11" stroke="#4285f4" strokeWidth="4" />
      </svg>
    );
  return kind === "email" ? <IconMail size={16} /> : <IconUser size={16} />;
}

export function SessionCount({
  user,
  compact = false,
}: {
  user: Account;
  compact?: boolean;
}) {
  const active = user.devices.filter(
    (device) => device.session === "active",
  ).length;
  return (
    <div className="slots">
      <span aria-hidden>
        {Array.from({ length: sessionLimit }, (_, index) => (
          <i key={index} data-used={index < active} />
        ))}
      </span>
      {active} de {sessionLimit}
      {!compact && " sesiones activas"}
    </div>
  );
}

export function AccountDetails({ user, now }: { user: Account; now: number }) {
  return (
    <section className="details" aria-label="Cuenta">
      <div className="panel profile">
        <h2>Datos de la cuenta</h2>
        <dl>
          <div>
            <dt>UID de Firebase</dt>
            <dd>
              <code>{user.uid}</code>
              <CopyButton value={user.uid}>
                {({ copied, copy }) => (
                  <Tooltip label={copied ? "Copiado" : "Copiar UID"}>
                    <ActionIcon
                      size="sm"
                      color={copied ? "teal" : "gray"}
                      variant="subtle"
                      aria-label={copied ? "UID copiado" : "Copiar UID"}
                      onClick={copy}
                    >
                      {copied ? (
                        <IconCheck size={16} />
                      ) : (
                        <IconCopy size={16} />
                      )}
                    </ActionIcon>
                  </Tooltip>
                )}
              </CopyButton>
            </dd>
          </div>
          <div>
            <dt>Método de acceso</dt>
            <dd>
              <AccountKindIcon kind={user.kind} />
              {accountKindLabels[user.kind]}
            </dd>
          </div>
          <div>
            <dt>Fecha de registro</dt>
            <dd>{formatDate(user.created)}</dd>
          </div>
        </dl>
      </div>
      <div className="panel history">
        <div className="sectionHeading">
          <h2>
            Dispositivos <span className="count">{user.devices.length}</span>
          </h2>
          <SessionCount user={user} />
        </div>
        <DeviceTable
          rows={user.devices.map((device) => ({ device, owner: user }))}
          now={now}
        />
      </div>
    </section>
  );
}
