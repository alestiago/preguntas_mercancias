import { useState } from "react";
import { ActionIcon, CopyButton, Select, Tooltip } from "@mantine/core";
import {
  IconArrowDown,
  IconArrowUp,
  IconCheck,
  IconCopy,
  IconDevices,
  IconFilter,
  IconMail,
  IconUser,
} from "@tabler/icons-react";
import { Hardware } from "./Hardware";
import { Search, UserAvatar } from "./controls";
import {
  type Account,
  type Device,
  formatDate,
  matches,
  mostRecentFirst,
  normalize,
  recentlyActive,
  relativeTime,
  sessionLabels,
  sessionLimit,
} from "./model";

type Row = { device: Device; owner: Account };
type OpenAccount = (account: Account) => void;

function DeviceTable({
  rows,
  now,
  openAccount,
}: {
  rows: Row[];
  now: number;
  openAccount?: OpenAccount;
}) {
  const [newest, setNewest] = useState(true);
  const Arrow = newest ? IconArrowDown : IconArrowUp;
  const sorted = rows.toSorted(
    (a, b) => mostRecentFirst(a.device, b.device) * (newest ? 1 : -1),
  );

  if (!rows.length)
    return (
      <div className="empty" role="status">
        <IconDevices size={32} />
        No hay dispositivos que mostrar.
      </div>
    );
  return (
    <table className="devices">
      <thead>
        <tr>
          <th>Dispositivo</th>
          {openAccount && <th>Usuario</th>}
          <th>Primer uso</th>
          <th aria-sort={newest ? "descending" : "ascending"}>
            <button onClick={() => setNewest(!newest)}>
              Última actividad <Arrow size={14} />
            </button>
          </th>
          <th>Sesión</th>
        </tr>
      </thead>
      <tbody>
        {sorted.map(({ device, owner }) => (
          <tr key={owner.uid + device.key}>
            <td>
              <div className="machine">
                <Hardware kind={device.kind} />
                <div>
                  <strong>{device.name}</strong>
                  <small>{device.platform}</small>
                </div>
              </div>
            </td>
            {openAccount && (
              <td className="owner">
                <button onClick={() => openAccount(owner)}>
                  <UserAvatar user={owner} size={29} />
                  {owner.name}
                </button>
              </td>
            )}
            <td className="first" data-label="Primer uso">
              {formatDate(device.firstSeen)}
            </td>
            <td className="activity" data-label="Última actividad">
              <div>
                <span
                  className={recentlyActive(device, now) ? "recent" : undefined}
                >
                  {relativeTime(device.lastActive, now)}
                </span>
                <small>{formatDate(device.lastActive, true)}</small>
              </div>
            </td>
            <td className="status">
              <span className={"pill " + device.session}>
                {sessionLabels[device.session]}
              </span>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

export function AccountMethod({ method }: { method: Account["method"] }) {
  if (method === "Google")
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
  return method === "Correo" ? <IconMail size={16} /> : <IconUser size={16} />;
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
              <AccountMethod method={user.method} />
              {user.method}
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

export function DeviceDirectory({
  accounts,
  now,
  openAccount,
}: {
  accounts: Account[];
  now: number;
  openAccount: OpenAccount;
}) {
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState("all");
  const rows = accounts
    .flatMap((owner) => owner.devices.map((device) => ({ owner, device })))
    .filter(
      ({ owner, device }) =>
        (status === "all" || status === device.session) &&
        (matches(owner, search) ||
          normalize(device.name + " " + device.platform).includes(
            normalize(search.trim()),
          )),
    );
  return (
    <section className="panel">
      <div className="filters">
        <Search
          value={search}
          onChange={setSearch}
          placeholder="Buscar por dispositivo o usuario"
        />
        <Select
          aria-label="Filtrar por sesión"
          leftSection={<IconFilter size={16} />}
          value={status}
          allowDeselect={false}
          onChange={(value) => setStatus(value ?? "all")}
          data={[
            { value: "all", label: "Todas las sesiones" },
            ...Object.entries(sessionLabels).map(([value, label]) => ({
              value,
              label,
            })),
          ]}
        />
      </div>
      <DeviceTable rows={rows} now={now} openAccount={openAccount} />
    </section>
  );
}
